# AADGroup

## Description

This resource configures an Entra Security group, or a Microsoft 365 group, with either assigned or dynamic membership. IMPORTANT: It does not support mail enabled security groups or mail enabled groups that are not unified or dynamic groups. Instead the EXODistributionGroup resource can be used. To configure the mail related attributes of a Microsoft 365 (Unified) group after it is created, the EXOGroupSettings resource can be used.

If using with AADUser, be aware that if AADUser->MemberOf is being specified and the referenced group is configured with AADGroup->Member then a conflict may arise if the two don't match. It is usually best to choose only one of them. See AADUser

If using with AADAdministrativeUnit, specify a membership either in AADGroup->AdministrativeUnits or in AADAdministrativeUnit->Members, but not in both. Otherwise the two resources undo the changes of each other. If AADAdministrativeUnit->Members contains the group, do not use DependsOn from the group to the administrative unit, because neither of them can be created then.

**Please note:** After a group is added to a restricted management administrative unit, only administrators with a role for this administrative unit can change or delete it.
