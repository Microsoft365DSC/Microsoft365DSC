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
        AzurePolicyExemption "AzurePolicyExemption-Example"
        {
            Name                      = "company-locations-migration";
            ScopeId                   = "/subscriptions/<subscription-id>/resourceGroups/migration";
            AssignmentScopeValidation = "Default";
            Description               = "Allows other locations until the migration is completed.";
            DisplayName               = "Migration project";
            ExemptionCategory         = "Waiver";
            ExpiresOn                 = "2030-06-30T22:00:00.0000000Z";
            Metadata                  = '{"requestedBy":"Platform Team"}';
            PolicyAssignment          = "Company locations";
            ResourceSelectors         = @(
                MSFT_AzurePolicyResourceSelector{
                    Name      = "Northern Europe"
                    Selectors = @(
                        MSFT_AzurePolicySelector{
                            Kind = "resourceLocation"
                            In   = @("northeurope")
                        }
                    )
                }
            );
            Ensure                    = "Present";
            SubscriptionId            = "<subscription-id>";
            ApplicationId             = $ApplicationId;
            TenantId                  = $TenantId;
            CertificateThumbprint     = $CertificateThumbprint;
        }
    }
}
