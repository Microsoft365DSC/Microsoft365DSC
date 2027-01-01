# AADUser

## Description

This resource allows users to create Azure AD Users and assign them licenses, roles and/or groups.

If using with AADGroup, be aware that if AADUser->MemberOf is being specified and the referenced group is configured with AADGroup->Member then a conflict may arise if the two don't match. It is usually best to choose only one of them. See AADGroup

If using with AADAdministrativeUnit, specify a membership either in AADUser->AdministrativeUnits or in AADAdministrativeUnit->Members, but not in both. Otherwise the two resources undo the changes of each other. If AADAdministrativeUnit->Members contains the user, do not use DependsOn from the user to the administrative unit, because neither of them can be created then.

**Please note:** After a user is added to a restricted management administrative unit, only administrators with a role for this administrative unit can change or delete the user.
