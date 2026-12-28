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
        TeamsOnlinePSTNGateway 'TeamsOnlinePSTNGateway-Example'
        {
            Identity                            = "sbc.contoso.com"
            BypassMode                          = "Always"
            Description                         = "Session border controller for the Zurich and Geneva offices" # Updated Property
            Enabled                             = $true
            FailoverResponseCodes               = "408,503,504"
            FailoverTimeSeconds                 = 10
            ForwardCallHistory                  = $true
            ForwardPai                          = $false
            GatewayLbrEnabledUserOverride       = $false
            GatewaySiteId                       = "Amsterdam"
            GatewaySiteLbrEnabled               = $true
            InboundPstnNumberTranslationRules   = @("AddPlusPrefix")
            InboundTeamsNumberTranslationRules  = @("StripCountryCode")
            InviteWithReplaces                  = "OptimisticallySupported"
            IPAddressVersion                    = "IPv4"
            MaxConcurrentSessions               = 100
            MediaBypass                         = $true
            MediaRelayRoutingLocationOverride   = "US"
            OutboundPstnNumberTranslationRules  = @("StripCountryCode")
            OutboundTeamsNumberTranslationRules = @("AddPlusPrefix")
            PidfLoSupported                     = $false
            ProxySbc                            = "proxy.contoso.com"
            SendSipOptions                      = $true
            SipSignalingPort                    = 5067
            Ensure                              = "Present"
            ApplicationId                       = $ApplicationId
            TenantId                            = $TenantId
            CertificateThumbprint               = $CertificateThumbprint
        }
    }
}
