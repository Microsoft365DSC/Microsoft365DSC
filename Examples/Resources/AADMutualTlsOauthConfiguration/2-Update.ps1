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
        AADMutualTlsOauthConfiguration 'AADMutualTlsOauthConfiguration-Example'
        {
            CertificateAuthorities = @(
                MSFT_MicrosoftGraphCertificateAuthority2{
                    Certificate                       = "MIIC9jCCAd6gAwIBAgIJANT8GmsCL5AfMA0GCSqGSIb3DQEBCwUAMBoxGDAWBgNVBAMTD0NvbnRvc28gUm9vdCBDQTAeFw0yNjEyMDEwMDAwMDBaFw0zNjEyMDEwMDAwMDBaMBoxGDAWBgNVBAMTD0NvbnRvc28gUm9vdCBDQTCCASIwDQYJKoZIhvcNAQEBBQADggEPADCCAQoCggEBAPDBGZcVtbh8G64rnW8zLxIdFgmC87Goem0wTCa6rlAqkD9URjux17SLye22BSFKlajHHkNpBDq3pI2yoF6ZjfdgbS0M4GuHW3CBDLDw0dB7lfPeyHZb4jVNkspDFtjLWmY1Rx2MeyMz1rAwXwNXWHDfLhffHhkGRD/aMec6Oh8xdfk5V5+UPcc48B5f55V/LHzZThLgV5mgQRhy28x0b2TyCIYSoAeYzgkaVq3fRs0VUGiFcjoUEb/UpLD4d3utZwsUPBZhdQaxce6OL6RUwCJf3YMF/z12o7W/lCIWEq7aG6RK+aa0FsrjsabW6yf52OKcKD3goGeb2u1AMsemKDUCAwEAAaM/MD0wDAYDVR0TBAUwAwEB/zAOBgNVHQ8BAf8EBAMCAQYwHQYDVR0OBBYEFEjI4oJHZlgBc58KxES1A88pth+uMA0GCSqGSIb3DQEBCwUAA4IBAQAnMjOzJjS65FPFNuvp+2ZWsuapNqDtS6rXZ5JZWzM7MLRjtNt445rDg/Hen84UxQLrQUoFGsah0+dG7V9LPgb8iGbFHxOsKqfRTsjglVNiIeAODknfcd28MW5vgEeVodWBsIBLS0TKJxCbC9dyFJE4ye2tIB5zpSNEscSGd0RaTZYqcXr6/zQUR7iHEf5By5IuvWAAbEYwpheWVgS5IhqTkxzSsYQV3DdSmLdSIZxMjQixXRCEOWZr3MgkQXNZVYqkE59EbkgajI0GEsJ4BjqG1mafjIFthc4qcVwaTyRnTe6Nibn8l4DOqNhW6ZRYZcLrdHH8/OnqnsV/oF5VQoda"
                    CertificateRevocationListUrl      = "http://crl.contoso.com/root-2027.crl" # Updated Property
                    DeltaCertificateRevocationListUrl = "http://crl.contoso.com/root-delta.crl"
                    IsRootAuthority                   = $true
                }
            );
            DisplayName            = "Contoso Device Authorities";
            TlsClientAuthParameter = "tls_client_auth_san_dns";
            Ensure                 = "Present";
            ApplicationId          = $ApplicationId;
            TenantId               = $TenantId;
            CertificateThumbprint  = $CertificateThumbprint;
        }
    }
}
