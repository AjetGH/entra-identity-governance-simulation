# Reports

Sanitized example output from the scripts. Real names, tenant domain and personal accounts have been replaced with generic values.

| File | Produced by | What it shows |
|---|---|---|
| create-users-log.csv | New-GovernanceUsers.ps1 | The result for each of the 50 fictional people created (all Created) |
| iam-access-report-after-roles.csv | Get-IamAccessReport.ps1 (in the iam-powershell-reporting repo) | One row per user: account status, department, job title, groups and administrative roles, after the Helpdesk Administrator role was assigned |
| iam-access-summary-after-roles.txt | Get-IamAccessReport.ps1 | Totals and audit flags, including the number of users with administrative roles |

## Reading the "after roles" report
- The AdminRoles column lists Helpdesk Administrator for the three helpdesk analysts, plus the lab admin accounts.
- Admin accounts appear in the "no group" and "no department" flags. These are expected false positives, because administrative accounts sit outside department groups.
- The roles were assigned with Add-HelpdeskRole.ps1 (see the scripts folder).
