<#
New-GovernanceUsers.ps1
Creates the fictional employees from a CSV file in a Microsoft Entra ID tenant,
creates the department groups, and adds each person to the right groups.
Run from the repository root:
  .\scripts\New-GovernanceUsers.ps1 -DryRun    (shows what would happen)
  .\scripts\New-GovernanceUsers.ps1            (creates the users)
Permissions needed: User.ReadWrite.All, Group.ReadWrite.All,
GroupMember.ReadWrite.All, Directory.Read.All
#>

param(
    [string]$CsvPath = ".\data\employees.csv",
    [string]$OutputFolder = ".\reports",
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

# 1. Read the employee list
if (-not (Test-Path $CsvPath)) {
    Write-Host "Cannot find $CsvPath. Run this from the repository root."
    return
}
$employees = Import-Csv -Path $CsvPath
Write-Host "Loaded $(@($employees).Count) people from $CsvPath"

# 2. Ask for the temporary password (never stored in the script)
$securePassword = Read-Host "Enter a temporary password (12+ characters, no names in it)" -AsSecureString
$tempPassword = [System.Net.NetworkCredential]::new("", $securePassword).Password

# 3. Connect to Microsoft Graph
Connect-MgGraph -Scopes "User.ReadWrite.All","Group.ReadWrite.All","GroupMember.ReadWrite.All","Directory.Read.All" -NoWelcome
$domain = (Get-MgDomain | Where-Object { $_.IsDefault }).Id
Write-Host "Tenant domain: $domain"

# 4. Helper: find a group or create it
function Get-OrCreateGroup {
    param([string]$Name)
    $existing = Get-MgGroup -Filter "displayName eq '$Name'"
    if ($existing) {
        return ($existing | Select-Object -First 1)
    }
    if ($DryRun) {
        Write-Host "[DryRun] Would create group $Name"
        return $null
    }
    $nick = $Name -replace "[^a-zA-Z0-9]", ""
    return New-MgGroup -DisplayName $Name -MailEnabled:$false -MailNickname $nick -SecurityEnabled:$true
}

# 5. Helper: add a user to a group (retries because new users take a moment to appear)
function Add-UserToGroup {
    param($Group, [string]$UserId)
    if ($null -eq $Group) { return }
    for ($i = 1; $i -le 5; $i++) {
        try {
            New-MgGroupMember -GroupId $Group.Id -DirectoryObjectId $UserId
            return
        }
        catch {
            if ($_.Exception.Message -like "*already exist*") { return }
            Start-Sleep -Seconds 3
        }
    }
    Write-Host "Could not add user to $($Group.DisplayName)"
}

# 6. Make sure the groups exist
$groupNames = "GRP-Finance","GRP-HR","GRP-IT","GRP-Contractors"
$groups = @{}
foreach ($name in $groupNames) {
    $groups[$name] = Get-OrCreateGroup -Name $name
}

# 7. Create each user
$log = foreach ($e in $employees) {
    $upn = "$($e.Username)@$domain"
    $displayName = "$($e.FirstName) $($e.LastName)"
    $result = ""
    try {
        $existing = Get-MgUser -Filter "userPrincipalName eq '$upn'"
        if ($existing) {
            $result = "Skipped (already exists)"
        }
        elseif ($DryRun) {
            $result = "DryRun (would create)"
        }
        else {
            $userParams = @{
                DisplayName       = $displayName
                GivenName         = $e.FirstName
                Surname           = $e.LastName
                UserPrincipalName = $upn
                MailNickname      = $e.Username
                AccountEnabled    = $true
                Department        = $e.Department
                JobTitle          = $e.JobTitle
                EmployeeType      = $e.EmployeeType
                PasswordProfile   = @{ Password = $tempPassword; ForceChangePasswordNextSignIn = $true }
            }
            $newUser = New-MgUser @userParams
            Add-UserToGroup -Group $groups["GRP-$($e.Department)"] -UserId $newUser.Id
            if ($e.EmployeeType -eq "Contractor") {
                Add-UserToGroup -Group $groups["GRP-Contractors"] -UserId $newUser.Id
            }
            $result = "Created"
        }
    }
    catch {
        $result = "Error: $($_.Exception.Message)"
    }
    Write-Host "$displayName - $result"
    [PSCustomObject]@{
        Username     = $e.Username
        DisplayName  = $displayName
        Department   = $e.Department
        EmployeeType = $e.EmployeeType
        Result       = $result
    }
}

# 8. Save a log and show a summary
New-Item -ItemType Directory -Path $OutputFolder -Force | Out-Null
$logPath = Join-Path $OutputFolder "create-users-log.csv"
$log | Export-Csv -Path $logPath -NoTypeInformation
Write-Host ""
$log | Group-Object Result | Select-Object Count, Name | Format-Table -AutoSize
Write-Host "Log saved to $logPath"

Disconnect-MgGraph | Out-Null