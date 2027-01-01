# EXODistributionGroup

## Description

This resource configures Exchange Online distribution groups and mail-enabled security groups.

If using with AADAdministrativeUnit, specify a membership either in EXODistributionGroup->AdministrativeUnits or in AADAdministrativeUnit->Members, but not in both. Otherwise the two resources undo the changes of each other. If AADAdministrativeUnit->Members contains the group, do not use DependsOn from the group to the administrative unit, because neither of them can be created then.

**Please note:** The administrative units are changed with Microsoft Graph. Exchange Online shows a change after about one minute. Restricted management administrative units do not support distribution groups and mail-enabled security groups.
