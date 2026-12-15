# Defino el objeto de referencia para añadir un nuevo item al inventario

$Item = [pscustomobject]@{
    "Etiqueta" = ""
    "Nombre" = ""
    "Estado" = "En Uso"
    "Fabricante" = ""
    "Modelo" = ""
    "Tipo_activo" = ""
    "SN" = ""
    "Observaciones" = ""
    "Ubicacion" = ""
    "Factura" = ""
    "Propietarioactual" = ""
    "Propietarioanterior" = ""
}

# Creamos los objetos específicos de PC y Monitor
$PC = $Item.psobject.Copy()
$Monitor = $Item.psobject.Copy()


#Comenzamos con el PC
$PC.Etiqueta = Read-Host "Etiqueta del PC"

# Número de serie: Algunos equipos no tienen número de serie (o no se puede leer). En ese caso incluimos el UUID.
$PC.SN = (Get-CimInstance Win32_BIOS).SerialNumber
if (($PC.SN.length -eq 1) -or ($PC.SN -like '*O.E.M*')) {$PC.SN = (Get-CimInstance -Class Win32_ComputerSystemProduct).UUID}

<# ChassisTypes nos indica el tipo de dispositivo:
    # Sobremesas:
    3: Desktop
    4: Low profile desktop (SFF)
    5: Pizza Box
    6: Mini Tower
    7: Tower
    8: Portable

    # Portátiles:
    9: Laptop
    10: Notebook
    14: Sub-Notebook

   Para ser prácticos comprobaremos si es menor de 9 !#>
if ((Get-CimInstance Win32_SystemEnclosure | Select -Expand ChassisTypes) -lt 9) {
    $PC.Tipo_Activo = "Sobremesa" } else {
    $PC.Tipo_Activo = "Portátil" }


Get-CimInstance -ClassName Win32_ComputerSystem |
    ForEach-Object {
        $PC.Nombre = $_.Name.ToString()
        $PC.Fabricante = $_.Manufacturer.ToString()
        $PC.Modelo = $_.Model.ToString()
        $PC.Propietarioactual = $env:UserName.ToString()
        $PC.Propietarioanterior = $_.PrimaryOwnerName
        
        #Observaciones
        $PC.Observaciones = "S.O.: " + (Get-CimInstance win32_operatingsystem).Caption +" - "
        $PC.Observaciones += "Memoria: " + [math]::ceiling($_.TotalPhysicalMemory/1GB) + "GB - "
        $PC.Observaciones +=  "Procesador: " + (Get-CimInstance win32_processor).Name + " - "
        $PC.Observaciones +=  "Instalado el: " + ((Get-CimInstance win32_operatingsystem).InstallDate).ToString("yyyyMMdd")
    }

Export-Csv -InputObject $PC -Path "./Excel_inventario.csv" -NoTypeInformation -Append -Encoding UTF8 -Delimiter ';'

Get-CimInstance WmiMonitorID -Namespace root\wmi |
     ForEach-Object {
        Try {
         #Reseteo el valor de monitor por si hubiera varios
         $Monitor = $Item.psobject.Copy()
         
         $Monitor.Tipo_activo = "Monitor"
         $Monitor.Fabricante = [System.Text.Encoding]::ASCII.GetString($_.ManufacturerName).Trim(0x00)
         $Monitor.Modelo = [System.Text.Encoding]::ASCII.GetString($_.UserFriendlyName).Trim(0x00)
         $Monitor.SN = [System.Text.Encoding]::ASCII.GetString($_.SerialNumberID).Trim(0x00)
         $Monitor.Nombre = $Monitor.Fabricante + [System.Text.Encoding]::ASCII.GetString($_.ProductCodeID).Trim(0x00)
         $Monitor.Propietarioactual = $env:UserName
         $Monitor.Propietarioanterior = $PC.Propietarioanterior
         $Monitor.Observaciones = "Equipo: " + $PC.Nombre

         # El valor PsComputerName no se recoge en algunos equipos
         # $Monitor.Observaciones = "Equipo: " + $_.PsComputerName
         
         $Monitor.Etiqueta = Read-Host ("Introduce la etiqueta del monitor " + $Monitor.Nombre)
         Export-Csv -InputObject $Monitor -Path "./Excel_inventario.csv" -NoTypeInformation -Append -Encoding UTF8 -Delimiter ';'
         
         } catch {}
     }

     # get-printer | WHERE {$_.PortName -like "USB*"} | select * | fl
