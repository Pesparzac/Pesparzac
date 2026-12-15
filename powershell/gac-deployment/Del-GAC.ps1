<#
.Synopsis
   Del-GAC
.DESCRIPTION
   Desinstala la librería indicada de la GAC del equipo local.
.EXAMPLE
   .\Del-GAC.ps1 -Libreria c:\Temp\Ejemplo.DLL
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
        (New-Object System.EnterpriseServices.Internal.Publish).GacRemove($Libreria)
    }
    End
    {
    }
