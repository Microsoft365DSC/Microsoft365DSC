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
        AADPublicKeyInfrastructureCertificateBasedAuthConfiguration 'AADPublicKeyInfrastructureCertificateBasedAuthConfiguration-Example'
        {
            CertificateAuthorities = @(
                MSFT_MicrosoftGraphCertificateAuthorityDetail{
                    Certificate                       = "<base64-encoded-certificate>"
                    CertificateAuthorityType          = "root"
                    CertificateRevocationListUrl      = "http://pki.contoso.com/employee-root.crl"
                    DeltaCertificateRevocationListUrl = "http://pki.contoso.com/employee-root-delta.crl"
                    IsIssuerHintEnabled               = $true # Updated Property
                }
            );
            DisplayName            = "Contoso Employee PKI";
            Ensure                 = "Present";
            ApplicationId          = $ApplicationId;
            TenantId               = $TenantId;
            CertificateThumbprint  = $CertificateThumbprint;
        }
    }
}
