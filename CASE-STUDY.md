# Identity Governance Case Study: AJET Labs Ltd

A fictional company of 50 people in a Microsoft Entra ID tenant, used to simulate how identity governance works day to day.

## Company model
| Department | People | Contractors | Group |
|---|---|---|---|
| Finance | 17 | 1 | GRP-Finance |
| HR | 13 | 1 | GRP-HR |
| IT | 20 | 2 | GRP-IT |

All contractors are also members of GRP-Contractors, with an end date recorded.

## Access matrix (design)
| Role group | Groups | Standard access | Privileged access |
|---|---|---|---|
| Finance staff | GRP-Finance | Finance applications and shared folders | None |
| HR staff | GRP-HR | HR records and HR systems | None |
| IT staff | GRP-IT | IT tools and documentation | None |
| Helpdesk analysts | GRP-IT | IT tools | Helpdesk Administrator role (assigned directly with a script, reviewed in each access review) |
| Contractors | Department group plus GRP-Contractors | Limited to their project | None, and access ends on the contract end date |

## Workflow
```mermaid
flowchart TD
    A[HR or manager request] --> B[Ticket opened in GitHub Issues]
    B --> C{Request type}
    C -->|Joiner| D[Create account, add to department group, force password change and MFA]
    C -->|Mover| E[Add new department group, remove old group, update department]
    C -->|Contractor| F[Create account, add to contractor group, record contract end date]
    C -->|Leaver| G[Block sign-in, revoke sessions, remove groups, keep account]
    D --> H[Verify and close ticket]
    E --> H
    F --> H
    G --> H
    H --> I[Periodic access review using PowerShell report]
    I --> J{Finding}
    J -->|Yes| K[Fix and document in audit findings]
    J -->|No| L[Record a clean result]
```

## Scenarios
(to be completed as I run them)

## Audit findings
(to be completed after the access review)

## Limitations
This runs on a Microsoft Entra ID Free tenant, so access packages with approvals, formal access reviews and Privileged Identity Management are not available unless I use a trial.
