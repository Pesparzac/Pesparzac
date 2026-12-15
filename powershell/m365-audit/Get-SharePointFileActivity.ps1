param(
    [Parameter(Mandatory=$true)]
    [string]$SiteUrl,

    [Parameter(Mandatory=$false)]
    [datetime]$StartDate = (Get-Date).AddDays(-179),

    [Parameter(Mandatory=$false)]
    [datetime]$EndDate = (Get-Date),

    [Parameter(Mandatory=$false)]
    [string]$OutCsv = ".\SharePoint_FilteredAllOps.csv",

    [Parameter(Mandatory=$false)]
    [string[]]$ExcludeUsers = @(),

    [Parameter(Mandatory=$false)]
    [int]$WindowDays = 7,

    # --- P2: resolver GUID del site desde el propio script ---
    # Requiere SharePoint Online Management Shell (Get-SPOSite).
    # Pasa la URL de administración tipo: https://<tenant>-admin.sharepoint.com
    [Parameter(Mandatory=$false)]
    [string]$SPOAdminUrl = $null,

    [Parameter(Mandatory=$false)]
    [switch]$ResolveSiteId = $true,    # Si se indica, el script intentará obtener el GUID del site

    # --- P4: control del CSV por ventanas ---
    # Por defecto, sobrescribe el CSV si ya existe. Si desactivas -Overwrite, siempre hace append.
    [Parameter(Mandatory=$false)]
    [switch]$Overwrite = $true
)

# --- Utilidades mínimas ---
function Normalize-Url([string]$url) {
    if ([string]::IsNullOrWhiteSpace($url)) { return $null }
    $u = $url.Trim()
    if ($u.EndsWith('/')) { $u = $u.TrimEnd('/') }
    return $u.ToLowerInvariant()
}

$targetUrlNorm = Normalize-Url $SiteUrl

# --- Conexión simple y efectiva a Exchange Online ---
try {
    Connect-ExchangeOnline -ShowBanner:$false -ErrorAction Stop
} catch {
    throw "Error conectando a Exchange Online: $($_.Exception.Message)"
}


# --- Validaciones básicas de fechas ---
if ($StartDate -gt $EndDate) {
    throw ("Fecha inválida: StartDate {0:u} es mayor que EndDate {1:u}" -f $StartDate, $EndDate)
}
if ($WindowDays -lt 1) { $WindowDays = 1 }

# --- P2: Intentar resolver el GUID del site (SiteId) si se solicita ---

$SiteIdGuid = $null
	if ($ResolveSiteId -and $SPOAdminUrl) {
	try {
		# --- Obtener GUID del site de manera simple y directa ---
		# Cargar módulo
		Import-Module Microsoft.Online.SharePoint.PowerShell -ErrorAction Stop

		# Conectar a SPO Admin
		Connect-SPOService -Url $SPOAdminUrl -ErrorAction Stop

		# Obtener información del site
		$site = Get-SPOSite -Identity $SiteUrl -ErrorAction Stop

		# Devolver el GUID correcto (varía por versión)
		if ($site.PSObject.Properties.Name -contains 'SiteId') {
			$SiteIdGuid = $site.SiteId
		} elseif ($site.PSObject.Properties.Name -contains 'Id') {
			$SiteIdGuid = $site.Id
		} else {
			throw "No se encontró propiedad SiteId ni Id en el objeto devuelto por Get-SPOSite."
		}

	} catch {
		Write-Warning ("No se pudo resolver el GUID del site: {0}" -f $_.Exception.Message)
	}
	}


# --- Preparar CSV (P4) ---
$csvExists = Test-Path -LiteralPath $OutCsv
if ($csvExists -and $Overwrite) {
    if ([IO.Path]::GetExtension($OutCsv) -ne ".csv" -or !(Test-Path -LiteralPath $OutCsv -PathType Leaf)) { throw "Se requiere un archivo CSV" }
    Remove-Item -LiteralPath $OutCsv -Force -ErrorAction Stop
    $csvExists = $false
}

# Función local para volcado incremental (append por página/ventana)
function Write-PageToCsv([object[]]$objects, [string]$path) {
    if (-not $objects) { return }
    # Si el CSV no existe, se crean cabeceras; si existe, se hace append
    if (Test-Path -LiteralPath $path) {
        $objects | Export-Csv -Path $path -NoTypeInformation -Encoding UTF8 -Delimiter ';' -Append
    } else {
        $objects | Export-Csv -Path $path -NoTypeInformation -Encoding UTF8 -Delimiter ';'
    }
}

# --- Normaliza a UTC para la API ---
$StartUtc = $StartDate.ToUniversalTime()
$EndUtc   = $EndDate.ToUniversalTime()

# --- Itera por ventanas de N días (P4 con append incremental) ---
$from = $StartUtc
[int]$totalRows = 0

while ($from -lt $EndUtc) {
    $to = $from.AddDays($WindowDays)
    if ($to -gt $EndUtc) { $to = $EndUtc }

    # Nuevo SessionId por ventana
    $sessionId = [guid]::NewGuid()

    do {
        # Llamada principal al UAL (si tenemos GUID, filtramos en servidor con -SiteIds)
        if ($SiteIdGuid) {
            $page = Search-UnifiedAuditLog `
                -StartDate $from `
                -EndDate $to `
                -RecordType SharePointFileOperation `
                -SiteIds $SiteIdGuid `
                -SessionId $sessionId `
                -SessionCommand ReturnLargeSet `
                -ResultSize 5000 -ErrorAction Stop
        } else {
            $page = Search-UnifiedAuditLog `
                -StartDate $from `
                -EndDate $to `
                -RecordType SharePointFileOperation `
                -SessionId $sessionId `
                -SessionCommand ReturnLargeSet `
                -ResultSize 5000 -ErrorAction Stop
        }

        $pageCount = @($page | Where-Object { $null -ne $_ }).Count
        # Exclusión temprana por usuarios (sin parsear AuditData)
        if ($ExcludeUsers.Count -gt 0 -and $page) {
            $page = $page | Where-Object {
                if ($null -eq $_.UserIds) { return $true }
                $uids = @($_.UserIds)
                ($uids | Where-Object { $ExcludeUsers -contains $_ }).Count -eq 0
            }
        }

        if ($page) {
            # Transformación -> objetos ligeros
            $batch = $page | ForEach-Object {
                $a = $_.AuditData | ConvertFrom-Json
                [pscustomobject]@{
                    Fecha     = $_.CreationDate
                    Usuario   = $a.UserId
                    Operacion = $_.Operations
                    Sitio     = $a.SiteUrl
                    Ruta      = $a.SourceRelativeUrl
                    Archivo   = $a.SourceFileName
                    IP        = $a.ClientIP
                    UserAgent = $a.UserAgent
                }
            }

            # Si NO hubo -SiteIds (no resolvimos GUID), filtramos por URL exacta normalizada
            if (-not $SiteIdGuid) {
                $batch = $batch | Where-Object { Normalize-Url($_.Sitio) -eq $targetUrlNorm }
            }

            # Orden por fecha en el lote (opcional; al final Excel ordena fácil)
            $batch = $batch | Sort-Object Fecha

            # Volcado incremental (append por ventana/página)
            Write-PageToCsv -objects $batch -path $OutCsv
            $totalRows += ($batch | Measure-Object).Count
        }
    } while ($pageCount -gt 0)

    # Siguiente ventana
    $from = $to
}

Write-Host ("Registros exportados (tras excluir): {0}" -f $totalRows)
Write-Host ("Rango solicitado (UTC): {0:u} -> {1:u}" -f $StartUtc, $EndUtc)
if ($ExcludeUsers.Count -gt 0) { Write-Host ("Excluidos: {0}" -f ($ExcludeUsers -join ', ')) }
if ($totalRows) { Write-Host "CSV: $OutCsv" }
