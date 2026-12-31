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
        AzurePolicySetDefinition "AzurePolicySetDefinition-Example"
        {
            Name                   = "company-locations";
            ScopeId                = "/subscriptions/<subscription-id>";
            DisplayName            = "Company locations";
            Description            = "Limits resources and resource groups to the locations of the company."; # Updated Property
            Metadata               = '{"category":"General"}';
            Parameters             = '{"allowedLocations":{"type":"Array","metadata":{"displayName":"Allowed locations","description":"The locations that are allowed for resources."},"defaultValue":["westeurope"]}}';
            PolicyDefinitionGroups = @(
                MSFT_AzurePolicyDefinitionGroup{
                    Category    = "General"
                    DisplayName = "Locations"
                    Name        = "Locations"
                }
            );
            PolicyDefinitions      = @(
                MSFT_AzurePolicyDefinitionReference{
                    DefinitionVersion           = "1.*.*"
                    GroupNames                  = @("Locations")
                    Parameters                  = '{"listOfAllowedLocations":{"value":"[parameters(''allowedLocations'')]"}}'
                    PolicyDefinition            = "Allowed locations"
                    PolicyDefinitionReferenceId = "allowed-locations"
                }
                MSFT_AzurePolicyDefinitionReference{
                    GroupNames                  = @("Locations")
                    Parameters                  = '{"listOfAllowedLocations":{"value":"[parameters(''allowedLocations'')]"}}'
                    PolicyDefinition            = "Allowed locations for resource groups"
                    PolicyDefinitionReferenceId = "allowed-locations-resource-groups"
                }
            );
            Version                = "1.0.0";
            Ensure                 = "Present";
            SubscriptionId         = "<subscription-id>";
            ApplicationId          = $ApplicationId;
            TenantId               = $TenantId;
            CertificateThumbprint  = $CertificateThumbprint;
        }
    }
}
