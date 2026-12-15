param(
    [Parameter(Mandatory=$true)]
    [string]$LocalDateTime,          # Ej.: "2026-01-15 12:00"
    [Parameter(Mandatory=$false)]
    [string]$TimeZoneId = "Europe/Madrid",
    [Parameter(Mandatory=$false)]
    [int]$WindowMinutes = 240,
    [Parameter(Mandatory=$false)]
    [switch]$OnlySms,
    [Parameter(Mandatory=$false)]
    [string[]]$IncludeUsers,
    [Parameter(Mandatory=$false)]
    [string[]]$ExcludeUsers,
    [Parameter(Mandatory=$false)]
    [string[]]$TenantIds,
    [Parameter(Mandatory=$false)]
    [string[]]$ExoOrganizations,
    [Parameter(Mandatory=$false)]
    [switch]$ExportCsv,
    [Parameter(Mandatory=$false)]
    [string]$CsvPath = ".\MFA_Combined.csv",
    [Parameter(Mandatory=$false)]
    [switch]$ExportJson,
    [Parameter(Mandatory=$false)]
    [string]$JsonPath = ".\MFA_Combined.json"
)

Import-Module Microsoft.Graph.Authentication -ErrorAction Stop
Import-Module Microsoft.Graph.Reports -ErrorAction Stop
Import-Module ExchangeOnlineManagement -ErrorAction Stop

# --- Tiempo ---
try { $tz = [System.TimeZoneInfo]::FindSystemTimeZoneById($TimeZoneId) } catch { throw "TimeZoneId inválido: $TimeZoneId" }
try { $localDt = [datetime]::Parse($LocalDateTime) } catch { throw "LocalDateTime inválido. Usa 'yyyy-MM-dd HH:mm'." }

$startLocal = $localDt.AddMinutes(-1 * [math]::Abs($WindowMinutes))
$endLocal   = $localDt.AddMinutes([math]::Abs($WindowMinutes))
$startUtc = [System.TimeZoneInfo]::ConvertTimeToUtc($startLocal, $tz)
$endUtc   = [System.TimeZoneInfo]::ConvertTimeToUtc($endLocal, $tz)

Write-Host ("Ventana local: {0} — {1}" -f $startLocal, $endLocal)
Write-Host ("Ventana UTC  : {0:o} — {1:o}" -f $startUtc, $endUtc)

function Build-DateFilter($fieldName, $fromUtc, $toUtc) {
    $from = $fromUtc.ToString("o"); $to = $toUtc.ToString("o")
    "$fieldName ge $from and $fieldName le $to"
}

# --- Conexiones Graph ---
function Connect-GraphTenant($tid) {
    $scopes = @("AuditLog.Read.All","Directory.Read.All")
    if ([string]::IsNullOrWhiteSpace($tid)) { Connect-MgGraph -Scopes $scopes | Out-Null }
    else { Connect-MgGraph -Scopes $scopes -TenantId $tid | Out-Null }
}
function Disconnect-GraphIfConnected { try { Disconnect-MgGraph | Out-Null } catch {} }

# --- Consulta Graph por tenant ---
function Query-GraphTenant($tid, $fromUtc, $toUtc, $onlySms) {
    Disconnect-GraphIfConnected
    Connect-GraphTenant -tid $tid

    $rows = @()

    # Sign-ins (propiedades seguras; sin campos beta)
    $signInFilter = Build-DateFilter -fieldName "createdDateTime" -fromUtc $fromUtc -toUtc $toUtc
    $signIns = @()
    try {
        $page = Get-MgAuditLogSignIn -All -Filter $signInFilter `
            -Property "createdDateTime,userPrincipalName,userDisplayName,userId,ipAddress,clientAppUsed,appDisplayName,resourceDisplayName,conditionalAccessStatus,status,riskDetail,riskLevelAggregated" `
            -ErrorAction Stop
        if ($page) { $signIns += $page }
    } catch { Write-Warning "[$tid] Sign-ins: $($_.Exception.Message)" }

    # Filtrado OnlySms: best-effort sin authenticationDetails (evitar beta),
    # usamos 'status.additionalDetails' u otros indicadores textuales
    if ($onlySms -and $signIns.Count -gt 0) {
        $smsPat = '(?i)(mfa|multi[- ]?factor|verification code|sms|text|phone)'
        $signIns = $signIns | Where-Object {
            ($_.status -and [string]$_.status.additionalDetails -match $smsPat) -or
            ([string]$_.clientAppUsed -match $smsPat) -or
            ([string]$_.appDisplayName -match $smsPat)
        }
    }

    # Directory Audits
    $dirAuditFilter = Build-DateFilter -fieldName "activityDateTime" -fromUtc $fromUtc -toUtc $toUtc
    $directoryAudits = @()
    try {
        $page2 = Get-MgAuditLogDirectoryAudit -All -Filter $dirAuditFilter `
            -Property "activityDateTime,activityDisplayName,category,initiatedBy,loggedByService,targetResources" `
            -ErrorAction Stop
        if ($page2) { $directoryAudits += $page2 }
    } catch { Write-Warning "[$tid] Directory Audits: $($_.Exception.Message)" }

    $keywords = @('multi-factor','multifactor','mfa','second factor','two-factor','strong authentication','verification code','sms','text','phone','security info','auth method','authentication method','password reset','sspr')
    $pattern = '(?i)(' + (($keywords | ForEach-Object {[regex]::Escape($_)}) -join '|') + ')'
    $directoryAuditsMfaish = if ($onlySms) {
        $directoryAudits | Where-Object { [string]$_.activityDisplayName -match '(?i)(verification code|sms|text|phone|strong authentication|multi[- ]?factor|mfa)' }
    } else {
        $directoryAudits | Where-Object { [string]$_.activityDisplayName -match $pattern }
    }

    foreach ($s in $signIns) {
        $whenLocal = [System.TimeZoneInfo]::ConvertTimeFromUtc(([datetimeoffset]$s.createdDateTime).UtcDateTime, $tz)
        $rows += [pscustomobject]@{
            Source                 = 'SignIn'
            TenantOrOrg            = $tid
            WhenUtc                = $s.createdDateTime
            WhenLocal              = $whenLocal
            UserPrincipalName      = $s.userPrincipalName
            UserDisplayName        = $s.userDisplayName
            UserId                 = $s.userId
            IPAddress              = $s.ipAddress
            AppDisplayName         = $s.appDisplayName
            ResourceDisplayName    = $s.resourceDisplayName
            ClientAppUsed          = $s.clientAppUsed
            AuthDetails            = ''
            Operation              = ''
            Workload               = 'AzureAD (SignIn)'
            CAStatus               = $s.conditionalAccessStatus
            Status                 = if ($s.status) { $s.status.errorCode.ToString() + ':' + $s.status.additionalDetails } else { '' }
            RiskDetail             = $s.riskDetail
            RiskLevelAggregated    = $s.riskLevelAggregated
        }
    }

    foreach ($a in $directoryAuditsMfaish) {
        $initiatedUpn  = if ($a.initiatedBy -and $a.initiatedBy.user) { $a.initiatedBy.user.userPrincipalName } else { $null }
        $initiatedDisp = if ($a.initiatedBy -and $a.initiatedBy.user) { $a.initiatedBy.user.displayName } else { $null }
        $targets = if ($a.targetResources) { ($a.targetResources | ForEach-Object { $_.displayName }) -join '; ' } else { $null }
        $whenLocal = [System.TimeZoneInfo]::ConvertTimeFromUtc(([datetimeoffset]$a.activityDateTime).UtcDateTime, $tz)
        $rows += [pscustomobject]@{
            Source                 = 'DirectoryAudit'
            TenantOrOrg            = $tid
            WhenUtc                = $a.activityDateTime
            WhenLocal              = $whenLocal
            UserPrincipalName      = $initiatedUpn
            UserDisplayName        = $initiatedDisp
            UserId                 = ''
            IPAddress              = ''
            AppDisplayName         = $a.loggedByService
            ResourceDisplayName    = $targets
            ClientAppUsed          = ''
            AuthDetails            = $a.activityDisplayName
            Operation              = $a.activityDisplayName
            Workload               = 'AzureAD (DirectoryAudit)'
            CAStatus               = ''
            Status                 = $a.category
            RiskDetail             = ''
            RiskLevelAggregated    = ''
        }
    }

    $rows
}

# --- UAL (Exchange Online / Compliance) ---
function Disconnect-EXO { try { Disconnect-ExchangeOnline -Confirm:$false -ErrorAction SilentlyContinue } catch {} }
function Connect-EXO($org) {
    if ([string]::IsNullOrWhiteSpace($org)) { Connect-ExchangeOnline -ShowBanner:$false | Out-Null }
    else { Connect-ExchangeOnline -Organization $org -ShowBanner:$false | Out-Null }
}

function Query-UALOrg($org, $fromUtc, $toUtc, $onlySms) {
    Disconnect-EXO
    try { Connect-EXO -org $org } catch { Write-Warning "[$org] Conexión EXO: $($_.Exception.Message)"; return @() }

    $rows = @()
    try {
        $raw = Search-UnifiedAuditLog -StartDate $fromUtc -EndDate $toUtc -ResultSize 5000 -ErrorAction Stop
        if (@($raw).Count -ge 5000) { Write-Warning "UAL puede estar incompleto. Reduce la ventana de búsqueda." }
    } catch {
        Write-Warning "[$org] UAL: $($_.Exception.Message)"; return $rows
    }

    $parsed = @()
    foreach ($r in $raw) { try { $parsed += ($r.AuditData | ConvertFrom-Json -ErrorAction Stop) } catch { Write-Warning "Registro UAL ilegible." } }

    $patternMfa = '(?i)(verification code|multi[- ]?factor|mfa|strong authentication|sms|text|phone|security info|auth(entication)? method|password reset|sspr)'
    $hits = if ($onlySms) {
        $parsed | Where-Object {
            (($_.Operation -as [string]) -match '(?i)(verification code|sms|text|phone)') -or
            (($_ | ConvertTo-Json -Depth 6) -match '(?i)(verification code|sms|text|phone)')
        }
    } else {
        $parsed | Where-Object {
            (($_.Workload -as [string]) -match '(?i)azure active directory|entra') -or
            (($_.Operation -as [string]) -match $patternMfa) -or
            (($_ | ConvertTo-Json -Depth 6) -match $patternMfa)
        }
    }

    foreach ($h in $hits) {
        $whenUtc = ([datetimeoffset]::Parse([string]$h.CreationTime, [cultureinfo]::InvariantCulture, [Globalization.DateTimeStyles]::AssumeUniversal)).UtcDateTime
        $whenLocal = [System.TimeZoneInfo]::ConvertTimeFromUtc($whenUtc, $tz)
        $rows += [pscustomobject]@{
            Source                 = 'UnifiedAuditLog'
            TenantOrOrg            = $org
            WhenUtc                = $whenUtc
            WhenLocal              = $whenLocal
            UserPrincipalName      = $h.UserId
            UserDisplayName        = $h.UserKey
            UserId                 = ''
            IPAddress              = $h.ClientIP
            AppDisplayName         = $h.AppId
            ResourceDisplayName    = ''
            ClientAppUsed          = ''
            AuthDetails            = ''
            Operation              = $h.Operation
            Workload               = $h.Workload
            CAStatus               = ''
            Status                 = $h.ResultStatus
            RiskDetail             = $h.AADOperationType
            RiskLevelAggregated    = ''
        }
    }

    $rows
}

# --- Ejecución ---
$graphTenants = if ($TenantIds) { $TenantIds } else { @('') }
$exoOrgs = if ($ExoOrganizations) { $ExoOrganizations } else { @('') }

$all = @()
foreach ($tid in $graphTenants) { $all += Query-GraphTenant -tid $tid -fromUtc $startUtc -toUtc $endUtc -onlySms:$OnlySms }
foreach ($org in $exoOrgs)    { $all += Query-UALOrg     -org $org -fromUtc $startUtc -toUtc $endUtc -onlySms:$OnlySms }

if ($IncludeUsers) { $all = $all | Where-Object { $IncludeUsers -contains $_.UserPrincipalName } }
if ($ExcludeUsers) { $all = $all | Where-Object { $ExcludeUsers -notcontains $_.UserPrincipalName } }

$results = $all | Sort-Object WhenUtc

if ($results.Count -eq 0) {
    Write-Host "Sin coincidencias en los datos recuperados. Revisa los avisos de cada fuente. Amplía WindowMinutes, desactiva -OnlySms y/o consulta otros tenants/organizaciones." -ForegroundColor Yellow
} else {
    $results | Format-Table -AutoSize
}

if ($ExportCsv) {
    $results | Export-Csv -NoTypeInformation -Encoding UTF8 -Delimiter ';' -Path $CsvPath
    Write-Host "Exportado CSV: $CsvPath" -ForegroundColor Green
}
if ($ExportJson) {
    $results | ConvertTo-Json -Depth 6 | Out-File -FilePath $JsonPath -Encoding UTF8
    Write-Host "Exportado JSON: $JsonPath" -ForegroundColor Green
}

Disconnect-GraphIfConnected
try { Disconnect-EXO } catch {}
