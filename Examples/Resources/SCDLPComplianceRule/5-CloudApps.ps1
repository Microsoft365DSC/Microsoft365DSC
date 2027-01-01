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
        SCDLPComplianceRule 'SCDLPComplianceRule-Example'
        {
            Name                                = "Payment data in cloud apps"
            Policy                              = "Cloud App Payment Data"
            ContentContainsSensitiveInformation = MSFT_SCDLPContainsSensitiveInformation{
                SensitiveInformation = @(
                    MSFT_SCDLPSensitiveInformation{
                        name = "Credit Card Number"
                    }
                )
            }
            ThirdPartyAppDlpRestrictions        = @(
                MSFT_SCDLPThirdPartyAppDlpRestriction{
                    App     = "Box"
                    Setting = "SendMatch"
                    Value   = "On"
                }
            )
            Ensure                              = "Present"
            ApplicationId                       = $ApplicationId
            TenantId                            = $TenantId
            CertificateThumbprint               = $CertificateThumbprint
        }
    }
}
