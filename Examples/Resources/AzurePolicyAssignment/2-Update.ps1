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
        AzurePolicyAssignment "AzurePolicyAssignment-Example"
        {
            Name                  = "company-locations";
            ScopeId               = "/subscriptions/<subscription-id>";
            DefinitionVersion     = "1.*.*";
            Description           = "Limits resources to the locations of the company.";
            DisplayName           = "Company locations";
            EnforcementMode       = "Default"; # Updated Property
            IdentityType          = "SystemAssigned";
            Location              = "westeurope";
            Metadata              = '{"assignedBy":"Platform Team"}';
            NonComplianceMessages = @(
                MSFT_AzurePolicyNonComplianceMessage{
                    Message = "Resources are only allowed in the locations of the company."
                }
            );
            NotScopes             = @("/subscriptions/<subscription-id>/resourceGroups/global-services");
            Overrides             = @(
                MSFT_AzurePolicyOverride{
                    Kind  = "policyEffect"
                    Value = "audit"
                }
            );
            Parameters            = '{"listOfAllowedLocations":{"value":["westeurope"]}}';
            PolicyDefinition      = "Allowed locations";
            ResourceSelectors     = @(
                MSFT_AzurePolicyResourceSelector{
                    Name      = "Storage accounts"
                    Selectors = @(
                        MSFT_AzurePolicySelector{
                            Kind = "resourceType"
                            In   = @("Microsoft.Storage/storageAccounts")
                        }
                    )
                }
            );
            Ensure                = "Present";
            SubscriptionId        = "<subscription-id>";
            ApplicationId         = $ApplicationId;
            TenantId              = $TenantId;
            CertificateThumbprint = $CertificateThumbprint;
        }
    }
}
