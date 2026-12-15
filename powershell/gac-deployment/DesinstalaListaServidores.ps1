<#
.Synopsis
   Desinstalación de librerías de la GAC en una lista de servidores
.DESCRIPTION
   Este script desinstala las librerías indicadas de la GAC de los servidores remotos.
.EXAMPLE
   .\DesinstalaListaServidores.ps1 -Servidores .\servidores.txt -CarpetaLibrerias .\
.INPUTS
   Entradas a este cmdlet:
        - Servidores: indica la ruta con la lista de servidores en los que se desinstalarán las librerías
        - CarpetaLibrerias: indica la ruta a la carpeta donde se encuentran las librerías que desinstalaremos (no es necesario que sea exclusiva para las librerías)

   
.NOTES
   Autor: Pablo Esparza
   Version: 
        0.1 - 2019/06/24: Primera versión.
        0.2 - 2019/07/02: Añado comprobación de la desinstalación.
                
   Requerimientos:
        - Windows PowerShell v. 4.0
        - Ser ejecutado por un usuario con permisos sobre el servidor remoto
        - Conectividad necesaria:
            - ICMP: para probar la conexión con el servidor
            - CIFS: para la copia de archivos
            - TCP/5985: para iniciar la sesión remota PowerShell
        - En el servidor remoto tiene que existir la unidad D: donde poder copiar los archivos necesarios en la carpeta D:\GAC
#>

Param
(
    # Ruta del fichero con la lista de servidores.
    [Parameter(Mandatory=$true,
                Position=0)]
    [ValidateNotNull()]
    [ValidateNotNullOrEmpty()]
    $Servidores,

    # Ruta de la carpeta que contiene las DLL.
    [Parameter(Mandatory=$true,
                Position=1)]
    [ValidateNotNull()]
    [ValidateNotNullOrEmpty()]
    [string]
    $CarpetaLibrerias
)

Begin {
    $ErrorActual = $ErrorActionPreference

    #Comprobar la ruta al fichero de servidores
    if (!(Test-Path $Servidores)) {
        Write-Output "Error al acceder al fichero de servidores, revise la ruta indicada."
        Exit
    }

    #Comprobar la ruta a la carpeta de las librerías
    if (!(Test-Path $CarpetaLibrerias)) {
        Write-Output "Error al acceder a la carpeta de las librerías, revise la ruta indicada."
        Exit
    }

    $arrayDLL = @(Get-ChildItem -Path $CarpetaLibrerias -Filter *.dll)
    $directorio_temporal = "D:\GAC"
    $directorio_remoto_temporal = "D$\GAC"

    #Comprobación inicial de las librerías a desinstalar.
    if ($arrayDLL.Count -gt 0) {
        Write-Output "Listado de DLLs que se van a ELIMINAR: `n"
        Write-Host -ForegroundColor Yellow ($arrayDLL -join "`n")

        $Respuesta = Read-Host -Prompt "`n`n¿Deseas continuar? [S/N]"
        if (!($Respuesta.ToUpper().Trim() -like "S"))
        {
            Exit
        }

    } else {
        Write-Host "El directorio indicado no contiene ficheros *.dll"
        Exit
    }

}

Process {

    Import-Module ActiveDirectory
 
    #Leo la lista de servidores y la guardo sin saltos de línea vacíos
    $Lista_servidores = get-content $Servidores | ? {$_.trim() -ne "" }

    #Creo un fichero para almacenar los servidores no procesados
    $noprocesados = ".\$(Get-Date -f yyyyMMdd)_ServidoresNoProcesados.txt"

    #Creo un fichero de log 
    $log = ".\$(Get-Date -f yyyyMMdd)_LogGAC.txt"

    Foreach ($Servidor in $Lista_servidores){
        
        try {
			#Creo un flag que nos servirá para ver si debemos ejecutar o no el proceso de desinstalación de DLL
			$Ejecutar = $false
			
            $objeto_server = Get-ADComputer -Identity $Servidor -Properties Name,operatingSystem

            #Comprobamos la versión de sistema operativo
            if (($objeto_server.operatingSystem -Like ("Windows Server 2008*")) -or ($objeto_server.operatingSystem -Like ("Windows Server 2012*"))) {
				#Si es Windows 2008 o 2012 sabemos que es compatible con la desinstalación
			
                #Prueba de conexión
				if (Test-Connection -ComputerName $Servidor -Quiet) {
                    $Ejecutar = $true
				    Write-Output ("Procesando servidor $Servidor - Sistema operativo: " + $objeto_server.operatingSystem + ".")
				} else {
				    Write-Output "Error al conectar al servidor."
                    Add-Content $noprocesados ("$Servidor - Error de Conexión: " + $objeto_server.operatingSystem + ". `n")				
                    $Ejecutar = $false
                }
			

            } else {
				#No es 2008 ni 2012, no se ejecuta el proceso
				$Ejecutar = $false
				
				#Lo indicamos y añadimos a la lista de no procesados.
				Write-Output ("$Servidor es un servidor " + $objeto_server.operatingSystem + " y no está soportado. Desinstalar manualmente.`n")
				Add-Content $noprocesados ("$Servidor - Sistema operativo no compatible: " + $objeto_server.operatingSystem + ". `n")
            }

        }

        catch {
			#Ha habido un error porque no se encuentra el nombre de servidor, no se ejecuta el proceso
			$Ejecutar = $false
			Write-Output "$Servidor no es un nombre de servidor válido (comprueba espacios y caracteres extraños). `n"
            Add-Content $noprocesados ("$Servidor - Nombre de servidor no encontrado `n")
        }
		
		#Si todo ha ido bien comenzamos el proceso de desinstalación de dll
		if ($Ejecutar) {
            
			try {
			#Creamos la sesión remota
			Write-Output "[$Servidor - $(Get-Date -Format "dd/MM/yy hh:mm:ss")] Creamos la sesión con el servidor remoto"
			$sesion = New-PSSession -ComputerName $Servidor
			if (!$sesion) {
				Write-Output "[$Servidor - $(Get-Date -Format "dd/MM/yy hh:mm:ss")] Error al crear la sesión. Revisa el servidor."
                Add-Content $noprocesados ("$Servidor - Error al crear la sesión `n")
				$Error[0]
			}

            
		    #Si no existe la carpeta remota la creamos
		    if (!(Invoke-Command -Session $sesion -ScriptBlock {Test-Path $args} -ArgumentList $directorio_temporal)) {
			    Write-Output "[$Servidor - $(Get-Date -Format "dd/MM/yy hh:mm:ss")] No existe la carpeta $directorio_temporal en el servidor remoto"
			    $comando_crear_temp = Invoke-Command -Session $sesion -ScriptBlock {New-Servidor -Path $args -ServidorType Directory} -ArgumentList $directorio_temporal
			    Write-Output "[$Servidor - $(Get-Date -Format "dd/MM/yy hh:mm:ss")] Se ha creado la carpeta $directorio_temporal en el servidor remoto"
		    }

		    #Copiamos las dependencias y librerías a la carpeta temporal remota
		    $destino = "\\$Servidor\" +$directorio_remoto_temporal
		    Write-Output "[$Servidor - $(Get-Date -Format ""dd/MM/yy hh:mm:ss"")] Copiando dependencias a la carpeta $destino"
		
		    #Creamos el PSDrive remoto
		    $PsDrive_Temporal=New-PSDrive -Name TemporalRemoto -PSProvider FileSystem -Root $destino

		    #Copiamos los archivos auxiliares
		    Copy-Item $PSScriptRoot\Del-GAC.ps1 -Destination TemporalRemoto:\ 

            foreach ($Libreria in $arrayDLL)
            {
		        #Copiamos la librería
                Write-Output "[$Servidor - $Libreria.Name - $(Get-Date -Format ""dd/MM/yy hh:mm:ss"")] Copiando la librería a la carpeta $destino"
		        Copy-Item $Libreria.FullName -Destination TemporalRemoto:\ 
            }

		    #Quitamos el PSDrive
		    Remove-PSDrive -Name TemporalRemoto

            #Repito bucle para separar la creación de PSDrive y copia de ficheros del procesamiento propiamente dicho
            foreach ($Libreria in $arrayDLL)
            {
		        #Eliminamos la librería
		        $ruta_archivodll = $directorio_temporal + "\" + $Libreria.Name
		        Write-Output "[$Servidor - $Libreria.name - $(Get-Date -Format "dd/MM/yy hh:mm:ss")] Eliminamos la librería $ruta_archivodll de la GAC"
		        $resultado_gac=Invoke-Command -Session $sesion -ScriptBlock {Start-Process powershell.exe -Verb runas -ArgumentList "D:\GAC\Del-GAC.ps1 -Libreria $args"} -ArgumentList $ruta_archivodll

                Add-Content $log ("[$Servidor - $Libreria.name - $(Get-Date -Format "dd/MM/yy hh:mm:ss")] Eliminamos la librería $ruta_archivodll de la GAC `n")
                Add-Content $log ($resultado_gac + "`n`n")
		    }

		    #Reiniciamos el IIS
		    Write-Output "[$Servidor - $Libreria.name - $(Get-Date -Format "dd/MM/yy hh:mm:ss")] Reiniciamos el servidor IIS"
		    $resultado_IIS=Invoke-Command -Session $sesion -ScriptBlock {iisreset}

            Add-Content $log ("[$Servidor - $Libreria.name - $(Get-Date -Format "dd/MM/yy hh:mm:ss")] Reiniciamos el servidor IIS `n")
			Add-Content $log ($resultado_IIS + "`n`n")
            
            Write-Output $resultado_IIS

            #Comprobación
            foreach ($Libreria in $ArrayDLL) {
                
                #Elimino la extensión de la librería para buscarla en la GAC
                $Buscar = $Libreria.Name -replace ".{4}$"

                #Buscamos la librería en el servidor
                $verInstalada = Invoke-Command -Session $sesion -ScriptBlock {param($Buscar) ([System.Reflection.Assembly]::LoadWithPartialName($Buscar))} -ArgumentList $Buscar

                if ($verInstalada -eq $null) {
                Write-Host -ForegroundColor Green ("[$Servidor - $libreria.name: Ha sido desinstalada correctamente `n")
                Add-Content $log ("[$Servidor - $libreria.name: Ha sido desinstalada correctamente `n")

                } else {
                Write-Host -ForegroundColor Red ("[$Servidor - $libreria.name: ERROR - La librería sigue existiendo. `n")
                Add-Content $noprocesados ("[$Servidor - $libreria.name: ERROR - La librería sigue existiendo. `n")
                }
            }

            # Eliminamos la sesión creada
            Remove-PSSession -Session $sesion

            } catch {
			    Write-Output "[$Servidor - $(Get-Date -Format "dd/MM/yy hh:mm:ss")] Error: $_.Exception.Message `n"
                Add-Content $noprocesados ("$Servidor - Error: $_.Exception.Message `n")
			    $Error[0]
		    }
        }
    }
    
    Write-Host -ForegroundColor Red "`n`n`nRecuerda revisar la lista de servidores no procesados $noprocesados `n"

}