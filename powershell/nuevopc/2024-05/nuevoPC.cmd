@ECHO OFF
OPENFILES > NUL
IF %ERRORLEVEL% EQU 0 (
  echo Usuario ADMINISTRADOR. Seguimos...
) ELSE (
  echo Ejecuta el script con permisos de ADMINISTRADOR. Pulsa cualquier tecla para continuar...
  PAUSE
  EXIT /B 1
)

echo Creando un admin local en el equipo...
START /B /WAIT powershell.exe -executionpolicy bypass -file .\Scripts\adminlocal.ps1

echo Inventariando equipo...
START /B /WAIT powershell.exe -executionpolicy bypass -file .\inventario_online.ps1

echo Estableciendo tema corporativo...
:: Imagen bloqueo pantalla
XCOPY Temas\Example.scr %SystemRoot%\System32
:: Protector de pantalla
XCOPY Temas\Lockscreen.jpg %SystemRoot%\Web\Screen
:: Men£ inicio
START /B /WAIT powershell.exe -executionpolicy bypass -file .\Scripts\start_layout.ps1

echo Estableciendo pol¡ticas de seguridad y privacidad...
:: El listado de las pol¡ticas de GPEdit se encuentra en GPEdit.txt
XCOPY GroupPolicy %SystemRoot%\System32\GroupPolicy /E /H /C /I /Q

START /B /WAIT powershell.exe -executionpolicy bypass -file .\Scripts\regedit_policy.ps1

echo Desinstalando aplicaciones innecesarias...
START /B /WAIT powershell.exe -executionpolicy bypass -file .\Scripts\bloat.ps1

echo Instalando aplicaciones corporativas...
START /B /WAIT powershell.exe -executionpolicy bypass -file .\Scripts\chocolatey.ps1
:: Recargamos variables de entorno para utilizar Chocolatey
:: START /WAIT CMD /K CALL .\Scripts\recargavariables.cmd
CALL .\Scripts\recargavariables.cmd
START /B /WAIT powershell.exe -executionpolicy bypass -file .\Scripts\install_packages.ps1

GPUPDATE /FORCE

echo Recuerda instalar Supremo y antivirus.