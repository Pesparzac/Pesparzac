<#
.Synopsis
   Add-GAC
.DESCRIPTION
   Instala la librería indicada en la GAC del equipo local.
.EXAMPLE
   .\Add-GAC.ps1 -Libreria c:\Temp\Ejemplo.DLL
#>
    [CmdletBinding()]
    [OutputType([int])]
    Param
    (
        # Ruta de la DLL.
        [Parameter(Mandatory=$true,
                   Position=0)]
        $Libreria
    )

    Begin
    {
        
    }
    Process
    {
        [System.Reflection.Assembly]::Load("System.EnterpriseServices, Version=4.0.0.0, Culture=neutral, PublicKeyToken=b03f5f7f11d50a3a")
        (New-Object System.EnterpriseServices.Internal.Publish).GacInstall($Libreria)
    }
    End
    {
    }
