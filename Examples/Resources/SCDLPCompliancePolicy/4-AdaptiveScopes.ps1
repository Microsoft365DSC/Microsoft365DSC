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
            Name                               = "Finance Payment Data"
            Comment                            = "Protects payment data of the finance department"
            Mode                               = "TestWithoutNotifications"
            EndpointDlpAdaptiveScopes          = @("Finance Zurich Users")
            EndpointDlpAdaptiveScopesException = @("Finance Contractors")
            ExchangeAdaptiveScopes             = @("Finance Zurich Users")
            ExchangeAdaptiveScopesException    = @("Finance Contractors")
            OneDriveAdaptiveScopes             = @("Finance Zurich Users")
            OneDriveAdaptiveScopesException    = @("Finance Contractors")
            SharePointAdaptiveScopes           = @("Finance Sites")
            SharePointAdaptiveScopesException  = @("Finance Archive Sites")
            TeamsAdaptiveScopes                = @("Finance Zurich Users")
            TeamsAdaptiveScopesException       = @("Finance Contractors")
            Ensure                             = "Present"
            ApplicationId                      = $ApplicationId
            TenantId                           = $TenantId
            CertificateThumbprint              = $CertificateThumbprint
        }
    }
}
