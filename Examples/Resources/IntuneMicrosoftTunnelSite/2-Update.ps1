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
        IntuneMicrosoftTunnelSite 'IntuneMicrosoftTunnelSite-Example'
        {
            Description                     = "Tunnel servers in Zurich and Bern"; # Updated Property
            DisplayName                     = "Zurich";
            InternalNetworkProbeUrl         = "https://intranet.contoso.com";
            MicrosoftTunnelConfiguration    = "Data Center Zurich";
            PublicAddress                   = "vpn.contoso.com";
            RoleScopeTagIds                 = @("Default");
            UpgradeAutomatically            = $true;
            UpgradeWindowEndTime            = "05:00:00";
            UpgradeWindowStartTime          = "01:00:00";
            UpgradeWindowUtcOffsetInMinutes = 60;
            Ensure                          = "Present";
            ApplicationId                   = $ApplicationId;
            TenantId                        = $TenantId;
            CertificateThumbprint           = $CertificateThumbprint;
        }
    }
}
