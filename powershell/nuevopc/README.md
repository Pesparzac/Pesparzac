# NuevoPC · Setting up Windows workstations

[PowerShell projects](../README.md)

Setting up a Windows PC meant installing the applications, applying the same settings across machines and adding each device to the inventory. A PC with two monitors needed three separate asset records.

I wrote NuevoPC to bring those tasks together. A batch file ran the steps in order, and PowerShell handled the parts that needed information from Windows or input from the technician. This was one of the last projects I developed on my own without AI assistance.

## Context

Until 2024 I was the organisation's only IT person. Its staff work across many locations, so each new PC had to arrive ready to use, configured like the rest and already recorded in the inventory. My first approach was a hardware standardisation policy, with specific laptop models and predefined images. That wasn't possible because demand varies too much under the organisation's business model, so I moved to a list of approved hardware based on a set of requirements, regardless of brand or model, and to setting up each PC with a script.

## Process

1. **Preparation.** I set up each PC at the local office, running NuevoPC from a USB drive.
2. **Inventory.** While the script ran, I entered the asset labels and the destination when it asked for them.
3. **Manual steps.** The remote support tool and the antivirus were installed by hand at the end.
4. **Shipping.** The PC went to its location by courier. Later I added a welcome letter with simple instructions for the first start-up.

## The original version

The [main batch file](2024-05/nuevoPC.cmd) is the best place to start. It checks for administrator privileges, calls the inventory script, applies desktop settings and policies, removes unwanted software and installs applications with Chocolatey. It ends with a policy refresh and a reminder of the work still to do by hand.

The inventory was the part where the technician and the script shared the work. Windows could supply the hardware details. The technician knew which asset label was on each device and where it was going.

| Task | Where to look |
| --- | --- |
| Record a PC and its monitors in a CSV file | [Local inventory](2024-05/Scripts/inventario.ps1) reads the BIOS serial number, uses the UUID as a fallback and prompts for each monitor’s asset label. |
| Prepare the workstation | [Start menu](2024-05/Scripts/start_layout.ps1), [Windows and OneDrive settings](2024-05/Scripts/regedit_policy.ps1) and [application removal](2024-05/Scripts/bloat.ps1). |
| Install applications | Compare the [Chocolatey package list](2024-05/Scripts/install_packages.ps1) with the [Windows 10 batch file](2024-05/W10/plataformado.cmd) and the [earlier WinGet approach](2024-05/Antiguo/nuevoPC.cmd). |

## How it evolved

NuevoPC is still in use and a colleague now maintains it. These changes are not part of this snapshot.

- **From a batch file to PowerShell modules.** Later, the batch file gave way to a PowerShell script with configuration files and logs. The current version runs its phases from separate modules, with settings kept in one configuration file per organisation.
- **Checks before touching a PC.** A prerequisite script parses every script and loads every module before a deployment starts. Deployments can run unattended and resume after an interruption.
- **WinGet instead of Chocolatey** for installing applications.
- **Security.** I configured Windows LAPS through local policy, with Microsoft Entra ID as the backup destination. The current version also turns on BitLocker with the recovery key stored in Entra ID and applies a local security baseline. Secrets are kept in a separate file, and a check confirms that the package contains none before it is shared.
- **Inventory.** I tried writing directly to a SharePoint list, but the results were inconsistent. The current version produces a file ready to paste into the list.

## What I'd do differently today

I'd write each record straight to the SharePoint list through Microsoft Graph, instead of producing a file to paste. The technician would only enter the asset label and the location, and Windows would supply the rest.

## About this archive

The [May 2024 snapshot](2024-05/) retains the Spanish scripts, including repeated files and relative paths. For publication, I removed the local account setup and the experimental SharePoint script. The main batch file now calls the CSV inventory script.

**Historical example, adapted for publication.** These are not the exact versions used in production. Organisation names, tenant IDs and a branded filename have been replaced with examples. The scripts can change policies, services and installed software. The archive excludes installers, policy exports, desktop assets, inventory data and external helpers, so it is incomplete as a deployment package.
