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

[NuevoPC](powershell/nuevopc/README.md) — How I used batch files and PowerShell to set up Windows PCs and record each computer and monitor in the asset inventory.

[GAC Deployment 2019](powershell/gac-deployment/README.md) — How I used PowerShell to update shared .NET Framework libraries across IIS servers and verify each installed version while keeping the applications available. [Español](powershell/gac-deployment/guia.es.md)

`Windows Server` `IIS` `PowerShell` `Bash` `Endpoint Management`

### ☁️ Microsoft 365 & Identity

[Microsoft 365 user offboarding](powershell/m365-offboarding/README.md) · [Español](powershell/m365-offboarding/guia.es.md) — How I adapted an existing PowerShell script to block sign-in, remove licences and handle the mailbox when someone left.

[Microsoft 365 audit and investigation](powershell/m365-audit/README.md) · [Español](powershell/m365-audit/guia.es.md) — How I used Purview and Microsoft Graph to review SharePoint file activity and investigate events around an MFA prompt.

`Microsoft Graph` `Entra ID` `Exchange Online` `SharePoint` `Microsoft Purview` `Power Automate`

### 🧠 Applied AI

Experiments and reusable solutions exploring how generative AI can support business processes, knowledge management and software development.

- [Development protocols](docs/llm-protocols/) — How I decide what goes into a release, when an agent must stop and who can authorise it to resume.
- [WordPress applications](docs/llm-protocols/ai-assisted-development/#wordpress-applications) — How I take a browser prototype through to a plugin that checks permissions on the server.
- [Skill creation and review](docs/llm-protocols/skill-creation/en.md) · [Español](docs/llm-protocols/skill-creation/es.md) — How I check whether a skill will work outside the conversation where I wrote it.
- [AutoVal](skills/autoval/) — How I check whether an automation does what its author intended without running it. The [worked example](skills/autoval/README.md#your-first-review) shows what happens when a script receives an empty list.

`AI Skills` `LLMs` `API Integration` `Workflow Automation`

### 🛠️ Tools & Utilities

Small applications, spreadsheets and miscellaneous utilities that make everyday work a little easier.

- [Vivero](https://github.com/Pesparzac/Vivero) — I use this personal project tracker to turn ideas into tasks and keep research and notes with each project. [HTML mock-up](https://github.com/Pesparzac/Vivero/blob/main/mockup/index.html) · [Español](https://github.com/Pesparzac/Vivero/blob/main/docs/manual-usuario.md)

`Excel` `VBA` `JavaScript` `HTML`

## About these projects

Most of these projects started with a problem I needed to solve at work, usually with limited time, budget or both (mostly both 😅).

Where relevant, I've included the original requirements, the reasoning behind my decisions and what I'd do differently today.

[Licensing and attribution](LICENSE.md) · CC BY 4.0 for documentation · MIT for code
