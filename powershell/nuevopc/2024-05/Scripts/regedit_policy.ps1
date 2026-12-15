# Pantalla de bloqueo
# Son comandos de CMD
REG ADD HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP
REG ADD HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP /v LockScreenImagePath /t REG_SZ /d "C:\Windows\Web\Screen\Lockscreen.jpg" /f
REG ADD HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP /v LockScreenImageUrl /t REG_SZ /d "C:\Windows\Web\Screen\Lockscreen.jpg" /f
REG ADD HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP /v LockScreenImageStatus /t REG_DWORD /d 1 /f

# Ocultamos el último nombre de usuario en la pantalla de inicio
New-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' -Name 'dontdisplaylastusername' -Value '1' -PropertyType DWORD -Force | Out-Null

# Habilitamos Smart App Control (seguridad de aplicaciones de Windows)
New-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\CI\Policy' -Name 'VerifiedAndReputablePolicyState'-Value '2' -PropertyType DWORD -Force | Out-Null

# Habilitamos el menú contextual clásico
$RegKey = "Menu Contextual"
$registryPath = "HKLM:\SOFTWARE\Microsoft\Active Setup\Installed Components"
If ( !(Test-Path $registryPath\$RegKey) ) { New-Item -Path $registryPath -Name "$RegKey" -Force; }

New-ItemProperty -Path $registryPath\$RegKey -Name 'StubPath' `    -Value '"C:\Windows\System32\reg.exe" Add "HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32" /f /ve"' -PropertyType 'String' –Force
New-ItemProperty -Path $registryPath\$RegKey -Name 'Version' -Value "1,0,0" -PropertyType 'String' –Force

# En caso de querer el menú contextual reducido de Windows 11
# Remove-Item -Path "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32"

# OneDrive
$HKLMregistryPath = 'HKLM:\SOFTWARE\Policies\Microsoft\OneDrive'##Path to HKLM keys
$DiskSizeregistryPath = 'HKLM:\SOFTWARE\Policies\Microsoft\OneDrive\DiskSpaceCheckThresholdMB'##Path to max disk size key

# Organización A
$TenantGUID = '00000000-0000-0000-0000-000000000001'

# Organización B
# $TenantGUID = '00000000-0000-0000-0000-000000000002'

# Organización C
# $TenantGUID = '00000000-0000-0000-0000-000000000003'

if(!(Test-Path $HKLMregistryPath)){New-Item -Path $HKLMregistryPath -Force}
if(!(Test-Path $DiskSizeregistryPath)){New-Item -Path $DiskSizeregistryPath -Force}

New-ItemProperty -Path $HKLMregistryPath -Name 'SilentAccountConfig' -Value '1' -PropertyType DWORD -Force | Out-Null # Autologin OneDrive
New-ItemProperty -Path $DiskSizeregistryPath -Name $TenantGUID -Value '102400' -PropertyType DWORD -Force | Out-Null # Set max OneDrive threshold before prompting

# Establecemos el backup de Escritorio, Documentos e Imágenes por defecto
New-ItemProperty -Path $HKLMregistryPath -Name 'KFMSilentOptInDesktop' -Value '1' -PropertyType DWORD -Force | Out-Null
New-ItemProperty -Path $HKLMregistryPath -Name 'KFMSilentOptInDocuments' -Value '1' -PropertyType DWORD -Force | Out-Null
New-ItemProperty -Path $HKLMregistryPath -Name 'KFMSilentOptInPictures' -Value '1' -PropertyType DWORD -Force | Out-Null