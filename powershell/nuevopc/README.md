# NuevoPC · Setting up Windows workstations

[PowerShell projects](../README.md)

Setting up a Windows PC meant installing the applications, applying the same settings across machines and adding each device to the inventory. A PC with two monitors needed three separate asset records.

I wrote NuevoPC to bring those tasks together. A batch file ran the steps in order, and PowerShell handled the parts that needed information from Windows or input from the technician. This was one of the last projects I developed on my own without AI assistance.

## May 2024

The [main batch file](2024-05/nuevoPC.cmd) is the best place to start. It checks for administrator privileges, calls the local account and inventory scripts, applies desktop settings and policies, removes unwanted software and installs applications with Chocolatey. It ends with a policy refresh and a reminder of the work still to do by hand.

The inventory was the part where the technician and the script shared the work. Windows could supply the hardware details. The technician knew which asset label was on each device and where it was going.

| Task | Where to look |
| --- | --- |
| Record a PC and its monitors in a CSV file | [Local inventory](2024-05/Scripts/inventario.ps1) reads the BIOS serial number, uses the UUID as a fallback and prompts for each monitor’s asset label. |
| Update an existing record or create a new one | [SharePoint inventory](2024-05/Scripts/inventario_online.ps1) uses interactive sign-in, offers a location lookup and searches for the asset label before writing to the list. |
| Prepare the workstation | [Local account](2024-05/Scripts/adminlocal.ps1), [Start menu](2024-05/Scripts/start_layout.ps1), [Windows and OneDrive settings](2024-05/Scripts/regedit_policy.ps1) and [application removal](2024-05/Scripts/bloat.ps1). |
| Install applications | Compare the [Chocolatey package list](2024-05/Scripts/install_packages.ps1) with the [Windows 10 batch file](2024-05/W10/plataformado.cmd) and the [earlier WinGet approach](2024-05/Antiguo/nuevoPC.cmd). |

## About this archive

The [May 2024 snapshot](2024-05/) preserves the original Spanish scripts, including repeated files and relative paths. For example, the main batch file looks for `inventario_online.ps1` alongside itself, while the archived file sits under `Scripts/`.

**This is a historical code sample.** The scripts can change local accounts, policies, services and installed software. Organisation and account names, tenant IDs, the SharePoint address, list names and a branded filename have been replaced with examples. The archive excludes installers, policy exports, desktop assets, inventory data and external helpers. It is incomplete as a deployment package.
