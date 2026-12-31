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
        AzureSecurityContact "AzureSecurityContact-Example"
        {
            SubscriptionId        = "<subscription-id>";
            Emails                = @("security@contoso.com", "soc@contoso.com");
            IsEnabled             = $true;
            NotificationsByRole   = MSFT_AzureSecurityContactNotificationsByRole{
                Roles = @("Owner")
                State = "On"
            };
            NotificationsSources  = @(
                MSFT_AzureSecurityContactNotificationsSource{
                    MinimalSeverity = "Medium" # Updated Property
                    SourceType      = "Alert"
                }
                MSFT_AzureSecurityContactNotificationsSource{
                    MinimalRiskLevel = "Critical"
                    SourceType       = "AttackPath"
                }
            );
            Phone                 = "+12142754038";
            Ensure                = "Present";
            ApplicationId         = $ApplicationId;
            TenantId              = $TenantId;
            CertificateThumbprint = $CertificateThumbprint;
        }
    }
}
