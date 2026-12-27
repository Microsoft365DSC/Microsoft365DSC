# PlacesRoom

## Description

This resource configures a room in Microsoft Places.

Creating a room also creates its mailbox with the address in `EmailAddress`. The address cannot be changed afterwards. Removing a room deletes the mailbox.

A room requires a parent, which is the floor in `ParentFloor` or the section in `ParentSection`. Microsoft Graph only lists floors and sections when the setting `EnableBuildings` of `PlacesTenantSettings` is turned on. A change of the setting can take up to 12 hours.
