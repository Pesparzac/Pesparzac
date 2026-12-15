@ECHO OFF
OPENFILES > NUL
IF %ERRORLEVEL% EQU 0 (
  REM Usuario ADMINISTRADOR. Seguimos...
) ELSE (
  REM Ejecuta el script con permisos de ADMINISTRADOR. Pulsa cualquier tecla para continuar...
  PAUSE
  EXIT /B 1
)
@ECHO ON

REM Estableciendo imágenes corporativas...
XCOPY Lockscreen.jpg %SystemRoot%\Web\Screen  
REG ADD HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP
REG ADD HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP /v LockScreenImagePath /t REG_SZ /d "C:\Windows\Web\Screen\Lockscreen.jpg" /f
REG ADD HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP /v LockScreenImageUrl /t REG_SZ /d "C:\Windows\Web\Screen\Lockscreen.jpg" /f
REG ADD HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP /v LockScreenImageStatus /t REG_DWORD /d 1 /f

XCOPY Example.scr %SystemRoot%\System32

REM Estableciendo políticas de seguridad y privacidad...
XCOPY GroupPolicy %SystemRoot%\System32\GroupPolicy /E /H /C /I /Q
OOSU10.EXE suconfig.cfg /quiet
REG ADD HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System /v dontdisplaylastusername /t REG_DWORD /d 1 /f
REG ADD HKLM\SYSTEM\CurrentControlSet\Control\CI\Policy /v VerifiedAndReputablePolicyState /t REG_DWORD /d 2 /f
GPUPDATE /FORCE

REM Desinstalando aplicaciones innecesarias...
START /B /WAIT powershell.exe -executionpolicy bypass -file .\bloat.ps1

REM Instalando aplicaciones...
START /B /WAIT powershell.exe -executionpolicy bypass -file .\winget.ps1
winget install Google.Chrome --accept-source-agreements
winget install Mozilla.Firefox --accept-source-agreements
winget install Adobe.Acrobat.Reader.64-bit --accept-source-agreements
winget install 7zip.7zip --accept-source-agreements
winget install libreoffice --accept-source-agreements
winget install -e --id Notepad++.Notepad++
START /B /WAIT msiexec /i Teams.msi /qn

REM Estableciendo autologin de Microsoft 365...
START /B /WAIT powershell.exe -executionpolicy bypass -file .\onedrive.ps1
REM reg delete HKCU\Software\Microsoft\OneDrive /v SilentBusinessConfigCompleted /f
reg add HKLM\SOFTWARE\Policies\Microsoft\OneDrive /v SilentAccountConfig /t REG_DWORD /d 0x1 /f

REM Creando un admin local en el equipo...
START /B /WAIT powershell.exe -executionpolicy bypass -file .\adminlocal.ps1

REM Inventariando equipo...
START /B /WAIT powershell.exe -executionpolicy bypass -file .\inventario.ps1

REM Recuerda instalar Supremo y antivirus.