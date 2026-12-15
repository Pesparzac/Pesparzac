# Microsoft 365 audit and investigation

[Español](guia.es.md) · [PowerShell scripts](../README.md)

I wrote these PowerShell queries while investigating incidents. For SharePoint I had a site URL and wanted to see what had happened to the files. For MFA the starting point was a time. I wanted to see which sign-ins and directory changes were recorded around it.

Both examples use the Microsoft Purview unified audit log through Exchange Online PowerShell. The second also queries Microsoft Graph. The examples below use fictitious inputs. I've left out the incident records and exports.

## SharePoint file activity

[Get-SharePointFileActivity.ps1](Get-SharePointFileActivity.ps1)

My first query collected the results in memory. As the date range grew, I split it into smaller windows and wrote each page to a CSV. I kept the path, file name, user, operation, IP address and user agent so I could follow the same file through several events.

```powershell
.\Get-SharePointFileActivity.ps1 -SiteUrl 'https://contoso.sharepoint.com/sites/demo' `
    -StartDate (Get-Date).AddDays(-2) -EndDate (Get-Date) -WindowDays 1 `
    -OutCsv '.\demo-files.csv'
```

With `-SPOAdminUrl` the script tries to resolve the site ID and filter at source. Otherwise it compares the site URL locally. It only requests `SharePointFileOperation` records. A page can contain nothing but excluded users, so the loop now checks the original page size before deciding whether to stop. Rows are sorted within each page. Sort the complete CSV by `Fecha` to reconstruct the sequence.

## Activity around an MFA prompt

[Find-MfaActivity-Combined.ps1](Find-MfaActivity-Combined.ps1)

I started with Entra sign-ins and directory audits, then added the unified audit log. The example searches half an hour either side of noon in Madrid. I kept both UTC and local time so I could compare the export with the time reported to IT.

```powershell
.\Find-MfaActivity-Combined.ps1 -LocalDateTime '2026-01-15 12:00' `
    -TimeZoneId 'Europe/Madrid' -WindowMinutes 30 -ExportCsv
```

I start with the full window. `-OnlySms` looks for words such as “phone” and “MFA”. A match alone cannot establish that an SMS was sent. For directory events the user column identifies the initiator, who may be different from the person affected. Check the source warnings before interpreting an empty result.

## Running the examples

Use a separate PowerShell session with ExchangeOnlineManagement and audit search access. Site ID lookup also uses Microsoft.Online.SharePoint.PowerShell. The combined query needs Microsoft.Graph.Authentication and Microsoft.Graph.Reports and requests `AuditLog.Read.All` and `Directory.Read.All`. It disconnects existing Graph and Exchange sessions. Choose fresh output paths. The scripts can overwrite files, and exports can contain personal data.

## What I'd do differently today

I'd test pagination against a known set of events, including busy windows and events on the boundary between two searches. The combined query still reads a single page of up to 5,000 Purview records **before** filtering. It warns when that page fills up. I'd page through the results, check for duplicates by event ID and record which sources completed, even when they returned zero rows.

Scripts and notes by **Pablo Esparza**.
