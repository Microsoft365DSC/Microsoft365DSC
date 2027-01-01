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
        SCRetentionComplianceRule 'SCRetentionComplianceRule-Example'
        {
            Name                                = "ctaptr-4f2d8a7c-6b1e-4c39-9d5a-2e7f0b8c1a64"
            Policy                              = "Payment Data Labeling"
            ApplyComplianceTag                  = "Financial Records"
            ContentContainsSensitiveInformation = @(
                MSFT_SCDLPSensitiveInformation{
                    name     = "Credit Card Number"
                    mincount = "5"
                }
                MSFT_SCDLPSensitiveInformation{
                    name     = "International Banking Account Number (IBAN)"
                    mincount = "5"
                }
            )
            Ensure                              = "Present"
            ApplicationId                       = $ApplicationId
            TenantId                            = $TenantId
            CertificateThumbprint               = $CertificateThumbprint
        }
    }
}
