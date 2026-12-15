# Microsoft 365 user offboarding

[Español](guia.es.md) · [PowerShell scripts](../README.md)

I had two reasons to run a Microsoft 365 offboarding script. Sometimes I knew someone was leaving because the departure had been reported to IT. Other times I had a list of accounts flagged for inactivity. In both cases my priorities were to block sign-in and reclaim the licences.

## Context

I started with a copy of the [AdminDroid Team's PowerShell script](https://github.com/admindroid-community/powershell-scripts/blob/master/Automate%20M365%20User%20Offboarding/M365UserOffBoarding.ps1) in 2024. It offered a choice of actions. I adapted it into two routines so I could run a predefined set of steps for one account or a whole list.

| Routine | Input | What was different |
| --- | --- | --- |
| [Soft · inactivity](Invoke-InactivityOffboarding.ps1) | Accounts already selected for review | Used Microsoft Graph Beta. Included steps for directory roles and application assignments. Left mail aliases and the phone field alone. |
| [Advanced · reported departure](Invoke-UserOffboarding.ps1) | Accounts identified in a departure notice | Used Microsoft Graph v1.0. Also cleared the profile phone field, removed secondary SMTP addresses, hid the mailbox from address lists and set an automatic reply. |

The names made more sense to me at the time. “Soft” still disabled accounts, attempted to convert mailboxes to shared mailboxes and removed licences. It didn't measure inactivity or decide who should be offboarded.

## Process

I supplied user principal names (UPNs) directly or in a single-column CSV without a header. The scripts connected to Microsoft Graph and Exchange Online using an application certificate. For each account they looked up the user and mailbox, disabled sign-in, processed groups, attempted the mailbox conversion, removed licences and requested session revocation.

A failed conversion was recorded separately. I still wanted the script to attempt licence removal. For a batch, the useful output was a CSV with a row per account, alongside separate logs for unknown users and errors.

## What I'd do differently today

- Add a preview showing the account, licences and proposed changes before a batch runs. I'd include the reason for the offboarding in the report.
- Verify the account and licence state afterwards. A completed loop tells me very little about which changes actually took effect.
- Test each routine against a small set of known memberships. In the Soft copy I reviewed, the group and directory role functions expected a membership list that the script never loaded. An empty result could easily look like a successful check.

**Before running.** Both scripts make live changes without a preview. Soft leaves group membership and directory roles unevaluated. It can still remove group ownership and application assignments.
