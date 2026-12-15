# Pablo Esparza

### IT Manager | IT Governance - Cybersecurity | Automation & AI

```powershell
PS C:\> Get-AboutMe

Name     : Pablo Esparza
Role     : IT Manager
Location : Pamplona, Spain
Focus    : {IT Governance, Cybersecurity, Automation, AI}
```

I started in technical support, moved into systems administration and now lead IT at an organisation with more than 1,600 people. Much of my work today involves Microsoft 365, identity management and helping colleagues use AI in their day-to-day work.

I've always enjoyed figuring out how things work and how to make them work better. Preferably without having to do the same thing twice.

And I have a soft spot for PowerShell.

## What you'll find here

### 🖥️ Systems & Automation

PowerShell and Bash scripts developed over the years to automate repetitive tasks, simplify administration and improve reliability.

[NuevoPC](powershell/nuevopc/README.md) — A PC with two monitors meant three entries in the asset register. NuevoPC handled the paperwork as well as the Windows setup.

[GAC Deployment 2019](powershell/gac-deployment/README.md) — Updating shared .NET Framework libraries one IIS node at a time kept the applications available while I checked each version. [Español](powershell/gac-deployment/guia.es.md)

`Windows Server` `IIS` `PowerShell` `Bash` `Endpoint Management`

### ☁️ Microsoft 365 & Identity

PowerShell scripts for managing access to Microsoft 365 and piecing together what happened from sign-in records and audit logs.

[Microsoft 365 user offboarding](powershell/m365-offboarding/README.md) · [Español](powershell/m365-offboarding/guia.es.md) — Two routines for blocking sign-in and reclaiming licences, one for reported departures and the other for accounts flagged for inactivity.

[Microsoft 365 audit and investigation](powershell/m365-audit/README.md) · [Español](powershell/m365-audit/guia.es.md) — One investigation started with a SharePoint site URL and the other with the time someone received an MFA prompt.

`Microsoft Graph` `Entra ID` `Exchange Online` `SharePoint` `Microsoft Purview` `Power Automate`

### 🧠 Applied AI

Experiments and reusable solutions exploring how generative AI can support business processes, knowledge management and software development.

- [Development protocols](docs/llm-protocols/) — How I decide what goes into a release, when an agent must stop and who can give it the go-ahead.
- [WordPress applications](docs/llm-protocols/ai-assisted-development/#wordpress-applications) — From an HTML prototype to a plugin that enforces permissions on the server.
- [Skill creation and review](docs/llm-protocols/skill-creation/en.md) · [Español](docs/llm-protocols/skill-creation/es.md) — Does the skill still work outside the conversation where I wrote it?
- [AutoVal](skills/autoval/) — Checks scripts, spreadsheets and workflows against their requirements without running them. The [worked example](skills/autoval/README.md#your-first-review) shows what happens when a script receives an empty list.

`AI Skills` `LLMs` `API Integration` `Workflow Automation`

### 🛠️ Tools & Utilities

Small applications, spreadsheets and miscellaneous utilities that make everyday work a little easier.

- [Vivero](https://github.com/Pesparzac/Vivero) — I use this personal project tracker to turn ideas into tasks and keep research and notes with each project. [HTML mock-up](https://github.com/Pesparzac/Vivero/blob/main/mockup/index.html) · [Español](https://github.com/Pesparzac/Vivero/blob/main/docs/manual-usuario.md)

`Excel` `VBA` `JavaScript` `HTML`

## About these projects

Most of these projects started with a problem I needed to solve at work, usually with limited time, budget or both (mostly both 😅).

Where relevant, I've included the original requirements, the reasoning behind my decisions and what I'd do differently today.

[Licensing and attribution](LICENSE.md) · CC BY 4.0 for documentation · MIT for code
