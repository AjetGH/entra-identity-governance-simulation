# Assigns the Helpdesk Administrator role to the three helpdesk analysts
Connect-MgGraph -Scopes "RoleManagement.ReadWrite.Directory","User.Read.All" -NoWelcome
$domain = (Get-MgDomain | Where-Object { $_.IsDefault }).Id
$role = Get-MgRoleManagementDirectoryRoleDefinition -Filter "displayName eq 'Helpdesk Administrator'"
foreach ($name in "sbankole","jumeh","roladipo") {
    $user = Get-MgUser -Filter "userPrincipalName eq '$name@$domain'"
    New-MgRoleManagementDirectoryRoleAssignment -PrincipalId $user.Id -RoleDefinitionId $role.Id -DirectoryScopeId "/"
    Write-Host "Assigned Helpdesk Administrator to $($user.DisplayName)"
}
Disconnect-MgGraph | Out-Null