<#
This example is used to test new resources and showcase the usage of new resources being worked on.
It is not meant to use as a production baseline.
#>

Configuration Example
{
    param
    (
        [Parameter()]
        [System.Management.Automation.PSCredential]
        $Credential
    )

    Import-DscResource -ModuleName Microsoft365DSC

    Node localhost
    {
        IntuneCloudCertificationAuthority 'IntuneCloudCertificationAuthority-Example'
        {
            DisplayName                                 = "Contoso Root CA";
            Description                                 = "Root authority for device and user certificates"; # Updated Property
            CloudCertificationAuthorityType             = "rootCertificationAuthority";
            CertificationAuthorityStatus                = "active";
            CertificateKeySize                          = "rsa4096";
            CloudCertificationAuthorityHashingAlgorithm = "sha512";
            CommonName                                  = "Contoso Root CA";
            OrganizationName                            = "Contoso";
            OrganizationUnit                            = "IT";
            LocalityName                                = "Redmond";
            StateName                                   = "Washington";
            CountryName                                 = "US";
            ExtendedKeyUsages                           = @(
                MSFT_MicrosoftGraphextendedKeyUsage{
                    Name             = "Client auth"
                    ObjectIdentifier = "1.3.6.1.5.5.7.3.2"
                }
            );
            RoleScopeTagIds                             = @("Default");
            ValidityPeriodInYears                       = 10;
            Ensure                                      = "Present";
            Credential                                  = $Credential;
        }
    }
}
