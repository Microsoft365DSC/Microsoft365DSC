
# AADGroupAssignmentSchedule

## Description

This resource configures an active assignment of a user, group or service principal to a group in Privileged Identity Management (PIM) for Groups.

**Please note:** The service refuses to update or remove an assignment that is active for less than 5 minutes. It also refuses to remove the last owner of a group.

**Please note:** The settings of the group in PIM decide whether a permanent assignment is allowed and how long an assignment can last. Use the resource `AADPIMGroupSetting` to configure them.

**Please note:** A schedule that expires `afterDuration` without a `StartDateTime` in `ScheduleInfo` is created again each time it ends and the tenant no longer lists it. Set a start date to keep an ended schedule from being created again.
