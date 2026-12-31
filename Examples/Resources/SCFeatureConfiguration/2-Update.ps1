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
        SCFeatureConfiguration 'SCFeatureConfiguration-Example'
        {
            Name                     = "Collection policy for Microsoft Copilot"
            Comment                  = "Collects the prompts of all users"
            Mode                     = "Enable"
            Activities               = @("UploadText")
            EnforcementPlanes        = @("Browser")
            SensitiveTypeIds         = @("All")
            ExcludedSensitiveTypeIds = @("All Full Names", "All Physical Addresses") # Updated Property
            IsIngestionEnabled       = $false
            Locations                = @(
                MSFT_SCFeatureConfigurationLocation{
                    Workload       = "Applications"
                    Location       = "52655"
                    LocationSource = "SaaS"
                    LocationType   = "Individual"
                    Inclusions     = @(
                        MSFT_SCFeatureConfigurationLocationMember{
                            Type     = "Tenant"
                            Identity = "All"
                        }
                    )
                    Exclusions     = @(
                        MSFT_SCFeatureConfigurationLocationMember{
                            Type     = "Group"
                            Identity = "Contoso Executives"
                        }
                    )
                }
            )
            PolicyRBACScopes         = @("New York Office")
            Ensure                   = "Present"
            ApplicationId            = $ApplicationId
            TenantId                 = $TenantId
            CertificateThumbprint    = $CertificateThumbprint
        }
    }
}
