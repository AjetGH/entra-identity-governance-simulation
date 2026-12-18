# Identity Governance Simulation (Microsoft Entra ID)

A simulation of identity governance for a fictional company of 50 people (AJET Labs Ltd), built in a Microsoft Entra ID tenant. It covers onboarding, department transfers, contractor access, privileged roles, periodic access reviews and audit findings.

**Status:** In progress

See [CASE-STUDY.md](CASE-STUDY.md) for the access matrix, workflow diagram and findings.

## Scope
- 50 fictional identities: 46 employees and 4 contractors in Finance, HR and IT
- Role-based access through security groups
- Joiner, mover and leaver processes recorded as tickets
- Contractor access with an end date
- Privileged roles for selected IT staff
- Periodic access reviews using my PowerShell and Microsoft Graph report
- Audit findings documented honestly

## Plan and progress
- [x] Created the repo, company design, access matrix and workflow diagram
- [x] Created the 50 identities with a PowerShell script
- [ ] Assigned department groups and privileged roles
- [ ] Ran the transfer, contractor and leaver scenarios
- [ ] Ran the access review and wrote the audit findings
- [ ] Optional: tested licensed governance features in a trial

## Folder layout
| Folder | Contents |
|---|---|
| data/ | Fictional employee list |
| scripts/ | PowerShell scripts |
| reports/ | Sanitized example reports |
| screenshots/ | Evidence |

## Limitations
This runs on a Microsoft Entra ID Free tenant. Features such as access packages with approval workflows, formal access reviews and Privileged Identity Management need paid licenses and are only covered if I use a trial.

## Troubleshooting log
(add each problem and how I fixed it)

## What I learned
(to be written at the end)
