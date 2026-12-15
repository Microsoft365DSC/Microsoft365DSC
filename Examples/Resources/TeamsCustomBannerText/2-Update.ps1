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
        TeamsCustomBannerText 'TeamsCustomBannerText-Example'
        {
            Id                    = "6b1a9c5e-4b1d-4f2a-9c3e-1a2b3c4d5e01"
            Description           = "Banner for the compliance recording policies" # Updated Property
            Text                  = "This call is recorded for compliance purposes."
            Ensure                = "Present"
            ApplicationId         = $ApplicationId
            TenantId              = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }
    }
}
