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
        AADNetworkAccessCloudFirewallPolicy 'AADNetworkAccessCloudFirewallPolicy-Example'
        {
            Name                  = "Branch Egress Control";
            Description           = "Restricts outbound traffic from the branch offices and subsidiaries"; # Updated Property
            Settings              = MSFT_MicrosoftGraphNetworkAccessCloudFirewallPolicySettings{
                DefaultAction = "allow"
            };
            PolicyRules           = @(
                MSFT_MicrosoftGraphNetworkAccessCloudFirewallRule{
                    Name               = "Block legacy file sharing"
                    Description        = "Blocks file sharing traffic to the internet"
                    Priority           = 100
                    Action             = "block"
                    Settings           = MSFT_MicrosoftGraphNetworkAccessCloudFirewallRuleSettings{
                        Status = "enabled"
                    }
                    MatchingConditions = MSFT_MicrosoftGraphNetworkAccessCloudFirewallMatchingConditions{
                        Sources      = MSFT_MicrosoftGraphNetworkAccessCloudFirewallSourceMatching{
                            Addresses = @(
                                MSFT_MicrosoftGraphNetworkAccessCloudFirewallAddress{
                                    odataType = "#microsoft.graph.networkaccess.cloudFirewallSourceIpAddress"
                                    Values    = @("10.20.0.0/16")
                                }
                            )
                            Ports     = @("1024-65535")
                        }
                        Destinations = MSFT_MicrosoftGraphNetworkAccessCloudFirewallDestinationMatching{
                            Addresses = @(
                                MSFT_MicrosoftGraphNetworkAccessCloudFirewallAddress{
                                    odataType = "#microsoft.graph.networkaccess.cloudFirewallDestinationIpAddress"
                                    Values    = @("203.0.113.0/24")
                                }
                            )
                            Ports     = @("139", "445")
                            Protocols = @("tcp", "udp")
                        }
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
