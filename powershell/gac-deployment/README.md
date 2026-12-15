# GAC deployment · 2019

[Español](guia.es.md) · [PowerShell scripts](../README.md)

In 2019 I needed to update shared .NET Framework libraries across multiple IIS servers and check which machines had the expected file version. I automated the work in PowerShell so that I could review the exceptions afterwards.

The scripts read a server list, check the operating system in Active Directory and test connectivity. They copy the DLLs and a helper to each eligible server, install or remove the assemblies in the Global Assembly Cache (GAC), restart IIS and log the results.

| Task | Main script | Helper |
| --- | --- | --- |
| Update | [ActualizaListaServidores.ps1](ActualizaListaServidores.ps1) | [Add-GAC.ps1](Add-GAC.ps1) |
| Remove | [DesinstalaListaServidores.ps1](DesinstalaListaServidores.ps1) | [Del-GAC.ps1](Del-GAC.ps1) |

## Context

The libraries belonged to a cross-cutting identity component that every application published on those servers used. Installing them in the GAC was a development decision outside my remit. Because every site depended on them, restarting IIS as a whole was cleaner than recycling individual application pools.

## Rollout

1. **Pre-production.** The update ran after the scheduled maintenance had been announced.
2. **Production, node 1.** During the scheduled maintenance, node 1 of every server was taken out of publication, updated and verified. The script compares the installed version with the version of the source DLL.
3. **Production, node 2.** Node 1 was published again, node 2 was taken out of publication, and the update and verification were repeated.

One node stayed published at all times.

## What I'd do differently today

- **One script driven by a manifest.** I'd replace the two near-identical scripts and their helpers with a single script that takes `-Action Install|Remove` and a manifest. The manifest would list each DLL with its full assembly name (version and public key token) and its SHA-256 hash. The script would compare each server with the manifest and change only what differs, so it could be rerun safely after a partial failure.
- **Everything through the remoting session.** I'd copy the files with `Copy-Item -ToSession` and install them within the same `Invoke-Command`. That removes the administrative share, the PSDrive, `Start-Process`, the copied helper and the hard-coded `D:` drive. Each run would use its own temporary folder and delete it at the end.

**Historical example, adapted for publication.** These are not the exact versions used in production. Names, paths and environment-specific details have been changed or removed. The scripts target Windows Server 2008 and 2012 and restart IIS automatically. Server lists, logs and DLLs are excluded.
