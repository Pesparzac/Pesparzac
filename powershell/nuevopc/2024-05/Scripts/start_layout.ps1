# Default profile path
$defaultProfile = "C:\Users\default\AppData\Local\Packages\Microsoft.Windows.StartMenuExperienceHost_cw5n1h2txyewy\LocalState"
# Create folder if it doesn't exist
if(-not(Test-Path $defaultProfile)) {
   new-item $defaultProfile -ItemType Directory -Force
}
# Copy file
# Copy-Item -Path ".\Temas\start.bin" -Destination $defaultProfile -Force
Copy-Item -Path ".\Temas\start2.bin" -Destination $defaultProfile -Force