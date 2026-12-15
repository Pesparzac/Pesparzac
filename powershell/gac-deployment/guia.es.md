# Despliegue de librerías en la GAC · 2019

[English](README.md) · [Scripts de PowerShell](../README.md)

En 2019 necesitaba actualizar librerías compartidas de .NET Framework en varios servidores IIS y comprobar qué equipos tenían la versión de archivo esperada. Automaticé el trabajo en PowerShell para poder centrar la revisión en las incidencias.

Los scripts leen una lista de servidores, consultan el sistema operativo en Directorio Activo y comprueban la conectividad. En cada servidor compatible copian las DLL y un script auxiliar, instalan o desinstalan las librerías en la caché global de ensamblados (GAC), reinician IIS y registran el resultado.

| Tarea | Script principal | Auxiliar |
| --- | --- | --- |
| Actualizar | [ActualizaListaServidores.ps1](ActualizaListaServidores.ps1) | [Add-GAC.ps1](Add-GAC.ps1) |
| Desinstalar | [DesinstalaListaServidores.ps1](DesinstalaListaServidores.ps1) | [Del-GAC.ps1](Del-GAC.ps1) |

**Ejemplo histórico.** Los scripts originales están pensados para Windows Server 2008 y 2012 y reinician IIS automáticamente. Se excluyen las listas de servidores, los registros y las DLL.
