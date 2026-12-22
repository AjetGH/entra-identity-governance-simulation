# Scripts

## New-GovernanceUsers.ps1

This script creates the 50 fictional employees in my Microsoft Entra ID tenant. It reads a list of people from a CSV file and does the setup work for me, so I don't have to create 50 accounts by hand.

### What it does, step by step
1. Reads the list of people from `data/employees.csv`.
2. Asks me to type a temporary password. The password is not saved in the script.
3. Connects to Microsoft Graph with permission to create users and groups.
4. Creates the groups `GRP-Finance`, `GRP-HR`, `GRP-IT` and `GRP-Contractors`, if they don't already exist.
5. Creates each person with their department, job title and employee type.
6. Makes every new user change their password the first time they sign in.
7. Adds each person to their department group. Contractors are also added to `GRP-Contractors`.
8. Skips anyone who already exists, so it is safe to run twice.
9. Saves a log of the result for each person in `reports/create-users-log.csv`.

### How to run it
Test first, because a dry run changes nothing:
```
powershell -ExecutionPolicy Bypass -File .\scripts\New-GovernanceUsers.ps1 -DryRun
```
Then create the users:
```
powershell -ExecutionPolicy Bypass -File .\scripts\New-GovernanceUsers.ps1
```
Sign in with an admin account when the browser opens, and approve the permissions.

### What you need
- Windows PowerShell and the Microsoft Graph modules (Authentication, Users, Groups, Identity.DirectoryManagement)
- An Entra ID tenant and an admin account
- The file `data/employees.csv`

### Things to know
- This script changes things in the tenant, so I use `-DryRun` first.
- All new users share the same temporary password until they sign in for the first time. That is fine for a lab and not good practice in a real company.
- The employees are fictional.


## Add-HelpdeskRole.ps1
Assigns the Helpdesk Administrator role to three helpdesk analysts (sbankole, jumeh, roladipo) using Microsoft Graph PowerShell.
- Needs the Microsoft.Graph.Identity.Governance module and the RoleManagement.ReadWrite.Directory permission.
- The assignment is permanent (active). On the Free license I cannot make it eligible or time-limited.
