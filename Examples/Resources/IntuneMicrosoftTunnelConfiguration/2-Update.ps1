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
        IntuneMicrosoftTunnelConfiguration 'IntuneMicrosoftTunnelConfiguration-Example'
        {
            AdvancedSettings      = @(
                MSFT_MicrosoftGraphKeyValuePair2{
                    Name  = "max-connections"
                    Value = "2000"
                }
            );
            DefaultDomainSuffix   = "contoso.com";
            Description           = "VPN server settings for the data centers in Zurich and Bern"; # Updated Property
            DisableUdpConnections = $false;
            DisplayName           = "Data Center Zurich";
            DnsServers            = @("10.0.0.10", "10.0.0.11");
            ListenPort            = 443;
            Network               = "172.16.0.0/16";
            RoleScopeTagIds       = @("Default");
            RouteExcludes         = @("10.1.0.0/16");
            RouteIncludes         = @("10.0.0.0/8");
            SplitDNS              = @("contoso.com");
            Ensure                = "Present";
            ApplicationId         = $ApplicationId;
            TenantId              = $TenantId;
            CertificateThumbprint = $CertificateThumbprint;
        }
    }
}
