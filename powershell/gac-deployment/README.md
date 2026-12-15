# GAC deployment · 2019

[Español](README.es.md) · [PowerShell scripts](../README.md)

In 2019 I needed to update shared .NET Framework libraries across multiple IIS servers and check which machines had the expected file version. I automated the work in PowerShell so that I could review the exceptions afterwards.

The scripts read a server list, check the operating system in Active Directory and test connectivity. They copy the DLLs and a helper to each eligible server, install or remove the assemblies in the Global Assembly Cache (GAC), restart IIS and log the results.

| Task | Main script | Helper |
| --- | --- | --- |
| Update | [ActualizaListaServidores.ps1](ActualizaListaServidores.ps1) | [Add-GAC.ps1](Add-GAC.ps1) |
| Remove | [DesinstalaListaServidores.ps1](DesinstalaListaServidores.ps1) | [Del-GAC.ps1](Del-GAC.ps1) |

**Historical example.** The original scripts target Windows Server 2008 and 2012 and automatically restart IIS. Server lists, logs and DLLs are excluded.
