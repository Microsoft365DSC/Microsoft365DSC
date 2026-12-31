<#
This example is used to test new resources and showcase the usage of new resources being worked on.
It is not meant to use as a production baseline.
#>

Configuration Example
{
    param
    (
        [Parameter()]
        [System.String]
        $ApplicationId,

        [Parameter()]
        [System.String]
        $TenantId,

        [Parameter()]
        [System.String]
        $CertificateThumbprint
    )

    Import-DscResource -ModuleName Microsoft365DSC

    Node localhost
    {
        AzureSubscriptionDiagnosticSettings "AzureSubscriptionDiagnosticSettings-Example"
        {
            Name                        = "activity-log";
            SubscriptionId              = "<subscription-id>";
            Categories                  = @(
                MSFT_AzureDiagnosticSettingsCategory{
                    Category = "Administrative"
                    enabled  = $true
                }
                MSFT_AzureDiagnosticSettingsCategory{
                    Category = "Security"
                    enabled  = $true # Updated Property
                }
            );
            EventHubAuthorizationRuleId = "/subscriptions/<subscription-id>/resourceGroups/monitoring/providers/Microsoft.EventHub/namespaces/contoso-monitoring/authorizationRules/RootManageSharedAccessKey";
            EventHubName                = "activity-log";
            StorageAccountId            = "/subscriptions/<subscription-id>/resourceGroups/monitoring/providers/Microsoft.Storage/storageAccounts/contosoactivitylog";
            WorkspaceId                 = "/subscriptions/<subscription-id>/resourceGroups/monitoring/providers/Microsoft.OperationalInsights/workspaces/contoso-monitoring";
            Ensure                      = "Present";
            ApplicationId               = $ApplicationId;
            TenantId                    = $TenantId;
            CertificateThumbprint       = $CertificateThumbprint;
        }
    }
}
