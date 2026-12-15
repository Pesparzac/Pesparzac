<#
Adapted by Pablo Esparza from the AdminDroid Team script
Automate Microsoft 365 User Offboarding with PowerShell (2024 copy)
https://blog.admindroid.com/automate-microsoft-365-user-offboarding-with-powershell
Changes live accounts. No simulation.
#>
param(
    [Parameter(Mandatory)][string]$TenantId,
    [Parameter(Mandatory)][string]$ClientId,
    [Parameter(Mandatory)][string]$CertificateThumbprint,
    [Parameter(Mandatory)][string]$Organizacion,
    [string]$CSVFilePath,
    [string]$UPNs
)

# ====== CONEXIÓN MODULOS GRAPH ====== #
Function ConnectModules
{
	## Comprobamos la disponibilidad del módulo Microsoft Graph
    $MsGraphModule =  Get-Module Microsoft.Graph -ListAvailable
    if($MsGraphModule -eq $null)
    { 
        Write-host "Important: Microsoft Graph module is unavailable. It is mandatory to have this module installed in the system to run the script successfully." 
        $confirm = Read-Host Are you sure you want to install Microsoft Graph  module? [Y] Yes [N] No  
        if($confirm -match "[yY]") 
        { 
            Write-host "Installing Microsoft Graph module..."
            Install-Module Microsoft.Graph -Scope CurrentUser -AllowClobber
            Write-host "Microsoft Graph module is installed in the machine successfully" -ForegroundColor Magenta 
        } 
        else
        { 
            Write-host "Exiting. `nNote: Microsoft Graph module must be available in your system to run the script" -ForegroundColor Red
            Exit 
        } 
    }
    
	## Comprobamos la disponibilidad del módulo Exchange Online
	$ExchangeOnlineModule =  Get-Module ExchangeOnlineManagement -ListAvailable
    if($ExchangeOnlineModule -eq $null)
    { 
        Write-host "Important: Exchange Online module is unavailable. It is mandatory to have this module installed in the system to run the script successfully." 
        $confirm = Read-Host Are you sure you want to install Exchange Online module? [Y] Yes [N] No  
        if($confirm -match "[yY]") 
        { 
            Write-host "Installing Exchange Online module..."
            Install-Module -Name ExchangeOnlineManagement -Scope CurrentUser
            Write-host "Exchange Online Module is installed in the machine successfully" -ForegroundColor Magenta 
        } 
        else
        { 
            Write-host "Exiting. `nNote: Exchange Online module must be available in your system to run the script" 
            Exit 
        } 
    }
    
	## Cerramos cualquier conexion previa de los modulos para evitar errores
	Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null
    Disconnect-ExchangeOnline -Confirm:$false
	
	## Establecemos conexion con el tenant
    Write-Host "Connecting modules(Microsoft Graph and Exchange Online module)...`n"
    try{
            Connect-MgGraph -TenantId $TenantId -ClientId $ClientId -CertificateThumbprint $CertificateThumbprint -ErrorAction SilentlyContinue -ErrorVariable ConnectionError|Out-Null
            if($ConnectionError -ne $null)
            {    
                Write-Host $ConnectionError -Foregroundcolor Red
                Exit
            }
            $Scopes = (Get-MgContext).Scopes
            $ApplicationPermissions=@("Directory.ReadWrite.All","AppRoleAssignment.ReadWrite.All","User.EnableDisableAccount.All","RoleManagement.ReadWrite.Directory")
            foreach($Permission in $ApplicationPermissions)
            {
                if($Scopes -notcontains $Permission)
                {
                    Write-Host "Note: Your application required the following graph application permissions: Directory.ReadWrite.All,AppRoleAssignment.ReadWrite.All,User.EnableDisableAccount.All,RoleManagement.ReadWrite.Directory" -ForegroundColor Yellow
                    Exit
                }
            }
            Connect-ExchangeOnline -AppId $ClientId -CertificateThumbprint $CertificateThumbprint  -Organization $Organizacion -ShowBanner:$false
    }
    catch{
        Write-Host $_.Exception.message -ForegroundColor Red
        Exit
    }
    
	Write-Host "Microsoft Graph PowerShell module is connected successfully" -ForegroundColor Cyan
    Write-Host "Exchange Online module is connected successfully" -ForegroundColor Cyan
}

# ====== DESHABILITAMOS CUENTA DE USUARIO ====== #
Function DisableUser
{
    try{
        Update-MgUser -UserId $UPN -AccountEnabled:$false -ErrorAction Stop
        $Script:DisableUserAction = "Success"
    }
    catch
    {
        $Script:DisableUserAction = "Failed"
        $ErrorLog = "$($UPN) - Disable User Action - "+$Error[0].Exception.Message
        $ErrorLog>>$ErrorsLogFile
    }
}

# ====== ELIMINAMOS NÚMERO TELEFÓNICO ====== #
Function RemoveMobileNumber
{
    try{
        Update-MgUser -UserId $UPN -MobilePhone ' '
        $Script:RemoveMobileNumberAction = "Success"
    }
    catch
    {
        $Script:RemoveMobileNumberAction = "Failed"
        $ErrorLog = "$($UPN) - Remove Mobile Number Action - "+$Error[0].Exception.Message
        $ErrorLog>>$ErrorsLogFile
    }
}

# ====== RETIRAMOS PERMISOS EN GRUPOS ====== #
Function RemoveGroupMemberships
{
    #Remove memberships from group 

	$Memberships = Get-MgUserMemberOf -UserId $UPN
    $groupMemberships = $Memberships|?{$_.AdditionalProperties.'@odata.type' -eq '#microsoft.graph.group'}
    foreach($Membership in $groupMemberships)
    {
        try{ 
            Remove-MgGroupMemberByRef -GroupId $Membership.Id -DirectoryObjectId $UserId -ErrorAction SilentlyContinue -ErrorVariable MemberRemovalErr
            if($MemberRemovalErr)
            {
                Remove-DistributionGroupMember -Identity $Membership.Id  -Member $UserId -BypassSecurityGroupManagerCheck -Confirm:$false
            }
        }
        catch
        {
            $ErrorLog = "$($UPN) - GroupId($($Membership.Id)) - Remove Group Memberships Action - "+$Error[0].Exception.Message
            $ErrorLog>>$ErrorsLogFile
        }
    }
    #Remove ownerships from group
    $UserOwnerships = Get-MgUserOwnedObject -UserId $UPN|?{$_.AdditionalProperties.'@odata.type' -eq '#microsoft.graph.group'}
    foreach($UserOwnership in $UserOwnerships)
    {
        try{
            Remove-MgGroupOwnerByRef -GroupId $UserOwnership.Id -DirectoryObjectId $UserId -ErrorAction SilentlyContinue -ErrorVariable OwnerRemovalErr
            if($OwnerRemovalErr)
            {
                $ErrorLog = "$($UPN) - GroupId($($UserOwnership.Id)) - Remove Group Memberships Action - "+$OwnerRemovalErr.Exception.Message
                $ErrorLog>>$ErrorsLogFile
            }
        }
        catch
        {
            $ErrorLog = "$($UPN) - GroupId($($UserOwnership.Id)) - Remove Group Memberships Action - "+$Error[0].Exception.Message
            $ErrorLog>>$ErrorsLogFile
        }
    }
    $DistributionGroupOwnerships = Get-DistributionGroup | where {$_.ManagedBy -contains "$UserId"}
    foreach($DistributionGroupOwnership in $DistributionGroupOwnerships)
    {
        Set-DistributionGroup -Identity $DistributionGroupOwnership.Identity -BypassSecurityGroupManagerCheck -ManagedBy @{Remove=$UPN} -ErrorAction SilentlyContinue -ErrorVariable OwnerRemovalErr
        if($OwnerRemovalErr)
        {
            $ErrorLog = "$($UPN) - GroupId($($DistributionGroupOwnership.ExternalDirectoryObjectId)) - Remove Group Memberships Action - "+$OwnerRemovalErr.Exception.Message
            $ErrorLog>>$ErrorsLogFile
        }
    }
    if($ErrorLog -eq $null)
    {
        $Script:RemoveGroupMembershipsAction = "Success"
    }
    elseif($groupMemberships -eq $null -and $UserOwnerships -eq $null -and $DistributionGroupOwnerships -eq $null)
    {
        $Script:RemoveGroupMembershipsAction = "No group memberships"
    }
    else
    {
        $Script:RemoveGroupMembershipsAction = "Failed"
    }

}

# ====== RETIRAMOS LOS ALIAS ====== #
Function RemoveEmailAlias
{
    if($MailBoxAvailability -eq 'No')
    {
        $Script:RemoveEmailAliasAction = "No Exchange license assigned to user"
        return
    }
    try{
        $EmailAliases=Get-Mailbox $UPN| select -ExpandProperty emailaddresses| ?{$_.StartsWith("smtp")}
        if($EmailAliases -eq $null)
        {
            $Script:RemoveEmailAliasAction = "No alias"
        }
        else
        {
            Set-Mailbox $UPN -EmailAddresses @{Remove=$EmailAliases} -WarningAction SilentlyContinue
            $Script:RemoveEmailAliasAction = "Success"
        }
    }
    catch
    {
        $Script:RemoveEmailAliasAction = "Failed"
        $ErrorLog = "$($UPN) - Remove Email Alias Action - "+$Error[0].Exception.Message
        $ErrorLog>>$ErrorsLogFile
    }
}

# ====== CONVERSION A BUZÓN COMPARTIDO ====== #
Function ConvertToSharedMailbox
{
    if($MailBoxAvailability -eq 'No')
    {
        $Script:ConvertToSharedMailboxAction = "No Exchange license assigned to user"
        return
    }
    try{
        Set-Mailbox -Identity $UPN -ErrorAction Stop -Type Shared -WarningAction SilentlyContinue
        $Script:ConvertToSharedMailboxAction = "Success"
    }
    catch
    {
        $Script:ConvertToSharedMailboxAction = "Failed"
        $ErrorLog = "$($UPN) - Convert To Shared Mailbox Action - "+$Error[0].Exception.Message
        $ErrorLog>>$ErrorsLogFile
    }
}

# ====== RETIRAMOS LICENCIAS ASIGNADAS ====== #
Function RemoveLicense
{
    $Licenses = Get-MgUserLicenseDetail -UserId $UPN
    if($Licenses -ne $null)
    {
        Set-MgUserLicense -UserId $UPN -RemoveLicenses @($Licenses.SkuId) -AddLicenses @() -ErrorAction SilentlyContinue -ErrorVariable LicenseError | Out-Null
        if($LicenseError)
        {
            $Script:RemoveLicenseAction = "Failed"
            $ErrorLog = "$($UPN) - Remove License Action - "+$LicenseError.Exception.Message 
            $ErrorLog>>$ErrorsLogFile
        }
        else
        {
            $Script:RemoveLicenseAction = "Removed licenses - $($Licenses.SkuPartNumber -join ',')"
        }
    }
    else
    {
        $Script:RemoveLicenseAction = "No license"
    }
}

# ====== CERRAMOS TODAS LAS SESIONES ABIERTAS ====== #
Function SignOutFromAllSessions
{
    Revoke-MgUserSignInSession -UserId $UPN | Out-Null
    $Script:SignOutFromAllSessionsAction = "Success"
}

# ====== DESCONECTAMOS LOS MODULOS ====== #
Function Disconnect_Modules
{
    Disconnect-MgGraph -ErrorAction SilentlyContinue|  Out-Null
    Disconnect-ExchangeOnline -Confirm:$false
    Exit
}

# ====== MENSAJE FUERA DE LA OFICINA ====== #
Function OutOfOfficeMessage
{
	Set-MailboxAutoReplyConfiguration -Identity $UPN -AutoReplyState Enabled -InternalMessage "Fuera de la oficina" -ExternalMessage "Fuera de la oficina"
	$Script:OutOfOfficeMessage = "Success"
}

# ====== OCULTAMOS UPN ====== #

Function HideFromAddressList
{
    try{
        Set-Mailbox -Identity $UPN -HiddenFromAddressListsEnabled $true 
        $Script:HideFromAddressListAction = "Success"
    }
    catch
    {
        $Script:HideFromAddressListAction = "Failed"
        $ErrorLog = "$($UPN) - Hide From Address List Action - "+$Error[0].Exception.Message
        $ErrorLog>>$ErrorsLogFile
    }
}

# ====== FUNCION PRINCIPAL ====== #
Function main
{
	## Conectamos con los modulos necesarios
    ConnectModules
	
    ## En caso de usar un archivo CSV importamos su información.
    if($CSVFilePath -ne "") {
        $CSVFilePath = $CSVFilePath.Trim()
        try{
            $UPNCSVFile = Import-Csv -Path $CSVFilePath -Header UserPrincipalName
            [array]$UPNs = $UPNCSVFile.UserPrincipalName
        }
        catch
        {
            Write-Host $_.Exception.Message -ForegroundColor Red
            Exit
        }
    }
    elseif($UPNs -ne "") {
        [array]$UPNs = $UPNs.Split(',')
    }
    else {
        $UPNs = Read-Host `nEnter the UserPrincipalName of the user you want to offboard
        if($UPNs -ne "")
        {
            [array]$UPNs = $UPNs -split ','
        }
        else
        {
            Write-Host You must provide UPN of the user to offboard. -ForegroundColor Red
            Disconnect_Modules
        }
    }
    
	## Variables usadas para la creacion del fichero csv de los resultados
	$Location = Get-Location
    $ExportCSV =  "$Location\M365UserOffBoarding_StatusFile_$((Get-Date -format yyyy-MMM-dd-ddd` hh-mm-ss` tt).ToString()).csv"

    $InvalidUserLogFile = "$Location\InvalidUsersLogFile$((Get-Date -format yyyy-MMM-dd-ddd` hh-mm-ss` tt).ToString()).txt"
    $ErrorsLogFile = "$Location\ErrorsLogFile$((Get-Date -format yyyy-MMM-dd-ddd` hh-mm-ss` tt).ToString()).txt"
    $AvailabiltyOfInvalidUser = $false
	
	## Recorremos los diferentes UPNs almacenados en el array correspondiente
    Foreach($UPN in $UPNs)
    {
		### Eliminamos los espacios al inicio y al final de cada UPN
        $UPN = $UPN.Trim()
        Write-Progress "Processing $UPN" -Status "Comprobando usuario..." -PercentComplete 5
		
		### Comprobamos si el UPN existe y extraemos su id
        $User = Get-MgUser -UserId $UPN -ErrorAction SilentlyContinue 
        $UserId = $User.Id
        if($User -eq $null)
        {
            $InvalidUser= "$UPN"
            $InvalidUser>>$InvalidUserLogFile
            Continue
        }
		
		### Almacenemos la informacion del buzón del UPN
        $MailBox = Get-Mailbox -Identity $UPN -RecipientTypeDetails UserMailbox -ErrorAction SilentlyContinue
		
		## Comprobamos si tiene un buzón de correos o no
        if($MailBox -ne $null)
        {
            $MailBoxAvailability = "Yes"
        }
        else
        {
            $MailBoxAvailability = "No"
        }
        
		### Deshabilitamos el UPN
        Write-Progress "Processing $UPN" -Status "Deshabilitando usuario..." -PercentComplete 15
        DisableUser

		### Retiramos el número telefónico
        Write-Progress "Processing $UPN" -Status "Borrando número de teléfono..." -PercentComplete 30
        RemoveMobileNumber

		### Retiramos pertenencias y responsabilidades de grupo
        Write-Progress "Processing $UPN" -Status "Borrando de grupos..." -PercentComplete 45
        RemoveGroupMemberships

		### Eliminamos los alias asignados al UPN
        Write-Progress "Processing $UPN" -Status "Borrando alias..." -PercentComplete 60
        RemoveEmailAlias

		### Ocultamos email
		Write-Progress "Processing $UPN" -Status "Ocultando email..." -PercentComplete 65
		HideFromAddressList
		
		### Convertimos su buzón a un buzón compartido
        Write-Progress "Processing $UPN" -Status "Convirtiendo buzón en compartido..." -PercentComplete 75
        ConvertToSharedMailbox

		### Retiramos las licencias
        Write-Progress "Processing $UPN" -Status "Quitando licencias..." -PercentComplete 90
        RemoveLicense

		### Cerramos las diferentes sesiones
        Write-Progress "Processing $UPN" -Status "Cerrando sesiones abiertas..." -PercentComplete 95
        SignOutFromAllSessions
		
		### Configuramos mensaje Fuera de oficina
		Write-Progress "Processing $UPN" -Status "Mensaje Fuera de oficina..." -PercentComplete 100
        OutOfOfficeMessage

        if($MailBoxAvailability -eq "No")
        {
            $MailBoxAvailability = "No Exchange license assigned to user"
        }
        $Result = [PSCustomObject]@{
            'UPN'=$UPN;'Disable User'=$DisableUserAction;'Remove Mobile Number'=$RemoveMobileNumberAction;
            'Remove Group Memberships'=$RemoveGroupMembershipsAction;'Exchange User'=$MailBoxAvailability;
            'Remove Email Alias'=$RemoveEmailAliasAction;
            'ConvertToSharedMailbox'=$ConvertToSharedMailboxAction;'Remove License' =$RemoveLicenseAction;'SignOut From All Sessions'=$SignOutFromAllSessionsAction;'Out of Office message'=$OutOfOfficeMessage; } 
        $Result | Export-csv -Path $ExportCSV -Append -NoTypeInformation
        $Variables = @("DisableUserAction","ResetPasswordToRandomAction","ResetOfficeNameAction","RemoveMobileNumberAction","RemoveGroupMembershipsAction","MailBoxAvailability","RemoveEmailAliasAction","ConvertToSharedMailboxAction","RemoveLicenseAction","SignOutFromAllSessionsAction","OutOfOfficeMessage")
        $Variables | ForEach-Object {Clear-Variable -Name $_ -ErrorAction SilentlyContinue}
    }

    Write-Host `nProcessing finished. Review status and error files. -ForegroundColor Green
    if(Test-Path -Path $ExportCSV) {
        Write-Host `nStatus file available in -NoNewline -Foregroundcolor Yellow; Write-Host " $ExportCSV" 

    }
    if(Test-Path -Path $InvalidUserLogFile) {
        Write-Host `nInvalid users log file available in -NoNewline -Foregroundcolor Yellow; Write-Host " $InvalidUserLogFile" 
    }
    if(Test-Path -Path $ErrorsLogFile) {
        Write-Host `nErrors log file available in -NoNewline -Foregroundcolor Yellow; Write-Host " $ErrorsLogFile .You can see the reason for failed actions." 
    }


    Disconnect_Modules
}

. main
