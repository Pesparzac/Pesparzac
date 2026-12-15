REM Instalando aplicaciones...
START /B /WAIT powershell.exe -executionpolicy bypass -file .\winget.ps1
winget install Google.Chrome --accept-source-agreements
winget install Mozilla.Firefox --accept-source-agreements
winget install Adobe.Acrobat.Reader.64-bit --accept-source-agreements
winget install 7zip.7zip --accept-source-agreements
winget install libreoffice --accept-source-agreements
winget install -e --id Notepad++.Notepad++