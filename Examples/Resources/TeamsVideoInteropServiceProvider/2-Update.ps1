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
        TeamsVideoInteropServiceProvider 'TeamsVideoInteropServiceProvider-Example'
        {
            Identity                          = "Fabrikam Video Interop"
            AadApplicationIds                 = "<application-id>"
            AllowAppGuestJoinsAsAuthenticated = $true
            InstructionUri                    = "https://vtc.fabrikam.com/join" # Updated Property
            TenantKey                         = "contoso.vtc@m.fabrikam.com"
            Ensure                            = "Present"
            ApplicationId                     = $ApplicationId
            TenantId                          = $TenantId
            CertificateThumbprint             = $CertificateThumbprint
        }
    }
}
