# Auditoría e investigación de incidentes en Microsoft 365

[English](README.md) · [Scripts de PowerShell](../README.md)

Preparé estas consultas para investigar incidentes. En SharePoint partía de la URL de un sitio y quería saber qué había pasado con sus archivos. En el caso de MFA tenía una hora y quería ver qué inicios de sesión y cambios en el directorio se habían registrado alrededor de ese momento.

Los dos ejemplos consultan el registro unificado de auditoría de Purview desde Exchange Online PowerShell. Los datos de los ejemplos son ficticios.

## Actividad de archivos en SharePoint

[Get-SharePointFileActivity.ps1](Get-SharePointFileActivity.ps1)

La primera consulta acumulaba los resultados en memoria. Al ampliar el periodo de búsqueda, dividí la consulta en intervalos y fui volcando cada página a un CSV. Con la ruta, el archivo, la operación, el usuario, la IP y el agente de usuario podía seguir la pista de un archivo a lo largo del tiempo.

```powershell
.\Get-SharePointFileActivity.ps1 -SiteUrl 'https://contoso.sharepoint.com/sites/demo' `
    -StartDate (Get-Date).AddDays(-2) -EndDate (Get-Date) -WindowDays 1 `
    -OutCsv '.\demo-files.csv'
```

Con `-SPOAdminUrl` se intenta obtener el identificador del sitio para filtrar en origen. Si no está disponible, se compara la URL localmente. Solo se consulta `SharePointFileOperation`. La versión que dejo aquí continúa aunque todos los usuarios de una página estén excluidos. Cada página se ordena por separado. Para reconstruir la secuencia completa hay que ordenar el CSV por `Fecha`.

## Actividad alrededor de una solicitud de MFA

[Find-MfaActivity-Combined.ps1](Find-MfaActivity-Combined.ps1)

Empecé consultando los inicios de sesión y la auditoría de directorio de Entra desde Graph. Después añadí Purview. En este ejemplo busco desde las 11:30 hasta las 12:30, hora de Madrid. Conservo también la hora UTC para poder contrastar los registros con la hora comunicada a IT.

```powershell
.\Find-MfaActivity-Combined.ps1 -LocalDateTime '2026-01-15 12:00' `
    -TimeZoneId 'Europe/Madrid' -WindowMinutes 30 -ExportCsv
```

Empezaría sin `-OnlySms`. Ese filtro busca términos como “phone” o “MFA” y una coincidencia por sí sola no demuestra que se enviara un SMS. En los eventos de directorio, el usuario es quien inició la acción y puede ser distinto del afectado. Si la consulta sale vacía, conviene revisar los avisos de cada fuente.

## Antes de ejecutar

Utiliza una sesión independiente con ExchangeOnlineManagement y permisos de consulta de auditoría. Para resolver el identificador del sitio se usa Microsoft.Online.SharePoint.PowerShell. El segundo ejemplo requiere Microsoft.Graph.Authentication y Microsoft.Graph.Reports, solicita `AuditLog.Read.All` y `Directory.Read.All` y desconecta sesiones de Graph y Exchange. Elige rutas nuevas para las exportaciones. Pueden sobrescribir archivos y contener datos personales.

## Qué haría hoy de otra manera

Revisaría la paginación con eventos conocidos, incluidos los que caen justo entre dos intervalos. La consulta combinada todavía pide una sola página de hasta 5.000 registros de Purview **antes de filtrar**. Ahora avisa si se llena. Recorrería las páginas, comprobaría duplicados por identificador y registraría qué fuentes se consultaron correctamente, incluso cuando devolviesen cero filas.

Scripts y documentación de **Pablo Esparza**.
