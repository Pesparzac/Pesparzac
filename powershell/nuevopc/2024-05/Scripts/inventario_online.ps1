
$confirm = Read-Host `n¿Quieres inventariar el equipo? [S] Sí [N] No  
if($confirm -notmatch "[sS]") 
{ 
    Write-Output "Seguimos el proceso de plataformado..."
    Exit 
} 

if (!(Get-Module -ListAvailable -Name Pnp.PowerShell)) {
Install-Module PnP.PowerShell -RequiredVersion 1.12.0 -Force
}

Import-Module Pnp.Powershell

# SharePoint y listas de inventario

$SiteURL = "https://example.invalid/sites/it"
$listaInventario = "Activos de ejemplo"
$listaUbicaciones = "Ubicaciones de ejemplo"
 
# Connect to PnP Online
Connect-PnPOnline -Url $SiteURL -Interactive


# Funciones

function Actualiza-Inventario {
    param ([string]$Tabla, $Fila)

    # Comprobamos si el objeto ya existe antes de tratar de insertarlo
    # The query is a CAML query - https://pnp.github.io/powershell/cmdlets/Get-PnPListItem.html#example-6        
    try {
        $listItem = Get-PnpListItem -List $Tabla `
            -Query "<View><ViewFields><FieldRef Name='Title'/></ViewFields><Query><Where><Eq><FieldRef Name='Title'/><Value Type='Text'>$($Fila.Title)</Value></Eq></Where></Query></View>"
    } catch {
        # Write-Warning "Error buscando el objeto."
        Write-Warning $_.Exception.Message
        continue
    }
 
    if ($listItem) {
        Write-Output "Actualizando objeto..."
        try {
            Set-PnPListItem -List $Tabla -Values $Fila -Identity $listItem.Id -ErrorAction Stop | Out-Null
        } catch {
            Write-Warning "Error actualizando objeto."
        }
    } else {
        Write-Output "Creando nuevo objeto..."
        try {
            Add-PnPListItem -List $Tabla -Values $Fila -ErrorAction Stop | Out-Null
        } catch {
            Write-Warning "Error añadiendo objeto a la lista."
        }
    }
}

function Busca-IdUbica {
    param([Int32]$id)
    
    try {
        $ubicacion = Get-PnpListItem -List $listaUbicaciones -Id $id

        $ubicacion
    } catch {
        Write-Host "La búsqueda no ha devuelto ningún resultado."
    }

}


function Busca-TextoUbica {
    param([String]$texto)
    
    $ubicaciones = Get-PnPListItem -List $listaUbicaciones `
        -Query "@
                <View><ViewFields><FieldRef Name='LinkTitle'/></ViewFields>
                <Query><Where><Contains>
                    <FieldRef Name='LinkTitle'/><Value Type='Text'>$texto</Value> 
                </Contains></Where></Query></View>"

    if ($ubicaciones.Count -gt 0) {
        $ubicaciones

    } else {
        Write-Host "La búsqueda no ha devuelto ningún resultado."
    }
}

# Ubicación

$Loop = $true

while ($Loop) {
    $IdUbicacion = ""
    $BuscaUbicacion = Read-Host `nSi conoces el id introdúcelo a continuación. En caso contrario, pulsa B para Buscar o X para NO incluir ubicación
    
    if ($BuscaUbicacion -match "[xX]"){
        $Loop = $false

    } elseif ($BuscaUbicacion -match "^\d+$") {
        # Si es número -> buscar y confirmar
        Busca-IdUbica -id $BuscaUbicacion
        
        $confirm = Read-Host `n¿Es correcta la ubicación? [S] Sí [N] No
        if ($confirm -match "[sS]") {
            $IdUbicacion = $BuscaUbicacion
            $Loop = $false
        }

    } elseif ($BuscaUbicacion -match "[bB]") {
    
        # Preguntamos la Ubicación
        $TextoBuscar = Read-Host Introduce un parámetro de búsqueda de ubicación
        Busca-TextoUbica -texto $TextoBuscar
    }
}




# Defino el objeto de referencia para añadir un nuevo item al inventario
$Item = @{
    "Title" = ""
    "field_1" = "" # Nombre
    "field_2" = "En uso" # Estado
    "field_3" = "" # Fabricante
    "field_4" = "" # Modelo
    "field_5" = "" # Tipo de activo
    "field_6" = "" # S/N
    "field_7" = "" # Observaciones
    "Ubicaci_x00f3_n" = $IdUbicacion # Ubicación
#    "Factura" = $null
    "field_11" = "" # Propietario actual
    "field_12" = "" # Propietario anterior
}

# Creamos los objetos específicos de PC y Monitor
$PC = $Item.Clone()
$Monitor = $Item.Clone()


#Comenzamos con el PC
$PC.Title = Read-Host "Etiqueta del PC"

# Número de serie: Algunos equipos no tienen número de serie (o no se puede leer). En ese caso incluimos el UUID.
$PC.field_6 = (Get-CimInstance Win32_BIOS).SerialNumber
if (($PC.field_6.length -eq 1) -or ($PC.SN -like '*O.E.M*')) {$PC.field_6 = (Get-CimInstance -Class Win32_ComputerSystemProduct).UUID}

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
    $PC.field_5 = "Sobremesa" } else {
    $PC.field_5 = "Portátil" }


Get-CimInstance -ClassName Win32_ComputerSystem |
    ForEach-Object {
        $PC.field_1 = $_.Name.ToString()
        $PC.field_3 = $_.Manufacturer.ToString()
        $PC.field_4 = $_.Model.ToString()
        $PC.field_11 = $env:UserName.ToString()
        $PC.field_12 = $_.PrimaryOwnerName
        
        #Observaciones
        $PC.field_7 = "S.O.: " + (Get-CimInstance win32_operatingsystem).Caption +" - "
        $PC.field_7 += "Memoria: " + [math]::ceiling($_.TotalPhysicalMemory/1GB) + "GB - "
        $PC.field_7 +=  "Procesador: " + (Get-CimInstance win32_processor).Name + " - "
        $PC.field_7 +=  "Instalado el: " + ((Get-CimInstance win32_operatingsystem).InstallDate).ToString("yyyyMMdd")
    }

# Export-Csv -InputObject $PC -Path "./Excel_inventario.csv" -NoTypeInformation -Append -Encoding UTF8 -Delimiter ';'

Actualiza-Inventario -Tabla $listaInventario -Fila $PC

Get-CimInstance WmiMonitorID -Namespace root\wmi |
     ForEach-Object {
        Try {
         #Reseteo el valor de monitor por si hubiera varios
         $Monitor = $Item.psobject.Copy()
         
         $Monitor.field_5 = "Monitor"
         $Monitor.field_3 = [System.Text.Encoding]::ASCII.GetString($_.ManufacturerName).Trim(0x00)
         $Monitor.field_4 = [System.Text.Encoding]::ASCII.GetString($_.UserFriendlyName).Trim(0x00)
         $Monitor.field_6 = [System.Text.Encoding]::ASCII.GetString($_.SerialNumberID).Trim(0x00)
         $Monitor.field_1 = $Monitor.Fabricante + [System.Text.Encoding]::ASCII.GetString($_.ProductCodeID).Trim(0x00)
         $Monitor.field_11 = $env:UserName
         $Monitor.field_12 = $PC.Propietarioanterior
         $Monitor.field_7 = "Equipo: " + $PC.Nombre

         # El valor PsComputerName no se recoge en algunos equipos
         # $Monitor.Observaciones = "Equipo: " + $_.PsComputerName
         
         $Monitor.Title = Read-Host ("Introduce la etiqueta del monitor " + $Monitor.Nombre)
         
         Actualiza-Inventario -Tabla $listaInventario -Fila $Monitor
         # Export-Csv -InputObject $Monitor -Path "./Excel_inventario.csv" -NoTypeInformation -Append -Encoding UTF8 -Delimiter ';'
         
         } catch {}
     }

     Disconnect-PnPOnline


