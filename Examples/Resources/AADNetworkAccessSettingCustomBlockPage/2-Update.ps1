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
        AADNetworkAccessSettingCustomBlockPage "AADNetworkAccessSettingCustomBlockPage-Example"
        {
            IsSingleInstance      = "Yes";
            State                 = "enabled";
            Configuration         = MSFT_MicrosoftGraphNetworkAccessMarkdownBlockMessageConfiguration{
                Body = "Access to this page is blocked. [Contact the service desk](https://contoso.com)"; # Updated Property
            };
            ApplicationId         = $ApplicationId;
            TenantId              = $TenantId;
            CertificateThumbprint = $CertificateThumbprint;
        }
    }
}
