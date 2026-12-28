<#
This example updates an existing certificate-based application configuration.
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
        AADCertificateBasedApplicationConfiguration "AADCertificateBasedApplicationConfiguration-Example"
        {
            Description                   = "Updated: Trusted certificate authorities from Contoso";
            DisplayName                   = "Contoso Root CA Configuration";
            Ensure                        = "Present";
            TrustedCertificateAuthorities = @(
                MSFT_AADCertificateBasedApplicationConfigurationTrustedCertificateAuthority{
                    Certificate     = "<base64-encoded-certificate>"
                    IsRootAuthority = $true
                }
                MSFT_AADCertificateBasedApplicationConfigurationTrustedCertificateAuthority{
                    Certificate     = "<base64-encoded-certificate-2>"
                    IsRootAuthority = $false
                }
            );
            ApplicationId                 = $ApplicationId;
            TenantId                      = $TenantId;
            CertificateThumbprint         = $CertificateThumbprint;
        }
    }
}
