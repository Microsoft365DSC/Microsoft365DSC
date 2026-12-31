# AADRoleManagementPolicyRule

## Description

Azure AD Role Management Policy Rule

## Export only changed roles

The export contains the rules of every role. Use the following filter to export only the roles whose settings were changed at least once:

```powershell
Export-M365DSCConfiguration -Components @('AADRoleManagementPolicyRule') -Filters @{
    AADRoleManagementPolicyRule = 'lastModifiedDateTime ne null'
}
```

A role that is not part of the configuration is not monitored. The filter cannot be combined with other conditions.
