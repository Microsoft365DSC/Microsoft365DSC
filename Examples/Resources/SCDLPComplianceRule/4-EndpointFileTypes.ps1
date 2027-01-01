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
            Name                           = "Payment data in office documents"
            Policy                         = "Endpoint Payment Data"
            ContentFileTypeMatches         = @("Word processing", "Spreadsheet")
            ExceptIfContentFileTypeMatches = @("Archive")
            EndpointDlpRestrictions        = @(
                MSFT_SCDLPEndpointDlpRestriction{
                    Setting = "Print"
                    Value   = "Audit"
                }
            )
            Priority                       = 0
            Ensure                         = "Present"
            ApplicationId                  = $ApplicationId
            TenantId                       = $TenantId
            CertificateThumbprint          = $CertificateThumbprint
        }
    }
}
