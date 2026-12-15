choco feature enable -n allowGlobalConfirmation

# Google actualiza constantemente el instalador en su URL, por lo que el checksum no coincide con el almacenado por chocolatey
choco install googlechrome --ignore-checksums
choco install firefox
choco install adobereader
choco install 7zip
choco install notepadplusplus
choco install libreoffice-fresh
choco install microsoft-teams.install --params "'/AllUsers'"
choco install powertoys
# choco install onenote

<# Pendiente de revisión

# Instalamos el módulo de actualizaciones de Windows de PowerShell para poder usarlo a futuro
Set-PSRepository -Name 'PSGallery' -InstallationPolicy Trusted
Install-Module PSWindowsUpdate -Force
!#>