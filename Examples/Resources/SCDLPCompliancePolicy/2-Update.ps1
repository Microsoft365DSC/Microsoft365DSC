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
        SCDLPCompliancePolicy 'SCDLPCompliancePolicy-Example'
        {
            Name                                  = "Customer Financial Data Protection"
            Comment                               = "Blocks sharing of credit card numbers outside the finance department" # Updated Property
            DisplayName                           = "Customer Financial Data Protection"
            Priority                              = 1
            ExchangeLocation                      = @("All")
            ExchangeSenderMemberOfException       = @("SalesandMarketing@$TenantId")
            Mode                                  = "TestWithoutNotifications"
            PolicyRBACScopes                      = @("New York Office")
            Ensure                                = "Present"
            ApplicationId                         = $ApplicationId
            TenantId                              = $TenantId
            CertificateThumbprint                 = $CertificateThumbprint
        }
    }
}
