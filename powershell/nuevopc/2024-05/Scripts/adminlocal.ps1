# Crea un usuario local administrador

$pwd = Read-Host -AsSecureString "Contraseña de la cuenta local"
New-LocalUser "ExampleAdmin" -Password $pwd -FullName "ExampleAdmin" -Description "Administrador local de ejemplo"

Add-LocalGroupMember -Group "Administradores" -Member "ExampleAdmin"

