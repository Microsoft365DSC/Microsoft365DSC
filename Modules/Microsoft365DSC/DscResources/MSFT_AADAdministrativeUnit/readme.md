# AADAdministrativeUnit

## Description

This resource configures an Azure AD Administrative Unit.

**Please note:** `Visibility` can only be set when the administrative unit is created.

If using with AADGroup, AADUser or EXODistributionGroup, specify a membership either in AADAdministrativeUnit->Members or in the property AdministrativeUnits of the group or user, but not in both. Otherwise the two resources undo the changes of each other.
