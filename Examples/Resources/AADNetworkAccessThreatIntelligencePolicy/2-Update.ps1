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
        AADNetworkAccessThreatIntelligencePolicy 'AADNetworkAccessThreatIntelligencePolicy-Example'
        {
            Name                  = "Malicious Destination Control";
            Description           = "Blocks destinations with a high threat severity and subsidiaries"; # Updated Property
            PolicyRules           = @(
                MSFT_MicrosoftGraphNetworkAccessThreatIntelligenceRule{
                    Name               = "Allow partner portal"
                    Description        = "Allows the partner portal after a security review"
                    Priority           = 100
                    Action             = "allow"
                    Settings           = MSFT_MicrosoftGraphNetworkAccessThreatIntelligenceRuleSettings{
                        Status = "enabled"
                    }
                    MatchingConditions = MSFT_MicrosoftGraphNetworkAccessThreatIntelligenceMatchingConditions{
                        Destinations = @(
                            MSFT_MicrosoftGraphNetworkAccessThreatIntelligenceDestination{
                                odataType = "#microsoft.graph.networkaccess.threatIntelligenceFqdnDestination"
                                Values    = @("partners.fabrikam.com")
                            }
                        )
                    }
                }
            );
            Ensure                = "Present";
            ApplicationId         = $ApplicationId;
            TenantId              = $TenantId;
            CertificateThumbprint = $CertificateThumbprint;
        }
    }
}
