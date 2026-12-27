# PlacesWorkspace

## Description

This resource configures a workspace in Microsoft Places.

Creating a workspace also creates its mailbox with the address in `EmailAddress`. The address cannot be changed afterwards. Removing a workspace deletes the mailbox.

A workspace requires the section in `ParentSection` as its parent. Microsoft Graph only lists sections when the setting `EnableBuildings` of `PlacesTenantSettings` is turned on. A change of the setting can take up to 12 hours.
