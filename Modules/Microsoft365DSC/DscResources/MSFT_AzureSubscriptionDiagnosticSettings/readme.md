# AzureSubscriptionDiagnosticSettings

## Description

This resource configures a diagnostic setting that exports the activity log of an Azure subscription.

**Please note:** The export contains the subscriptions that the account can read.

**Please note:** `Categories` contains the enabled categories. Other categories are disabled when `Categories` is configured.

**Please note:** The service accepts either `Categories` or `CategoryGroups`. Configuring one of them removes the other one.
