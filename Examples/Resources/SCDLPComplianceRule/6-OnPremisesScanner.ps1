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
            Name                                = "Payment data on file servers"
            Policy                              = "File Server Payment Data"
            ContentContainsSensitiveInformation = MSFT_SCDLPContainsSensitiveInformation{
                SensitiveInformation = @(
                    MSFT_SCDLPSensitiveInformation{
                        name = "Credit Card Number"
                    }
                )
            }
            OnPremisesScannerDlpRestrictions    = @(
                MSFT_SCDLPOnPremisesScannerDlpRestriction{
                    Setting = "RestrictAccess"
                    Value   = "RemoveOversharing"
                }
            )
            Disabled                            = $true
            Ensure                              = "Present"
            ApplicationId                       = $ApplicationId
            TenantId                            = $TenantId
            CertificateThumbprint               = $CertificateThumbprint
        }
    }
}
