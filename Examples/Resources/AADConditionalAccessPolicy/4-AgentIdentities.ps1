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
        AADConditionalAccessPolicy 'AADConditionalAccessPolicy-Example'
        {
            DisplayName                     = "Block high-risk agent identities";
            State                           = "disabled";
            Ensure                          = "Present";
            IncludeApplications             = @("All");
            IncludeAgentIdServicePrincipals = @("All");
            ExcludeAgentIdServicePrincipals = @("Invoice processor");
            AgentIdRiskLevels               = @("high");
            GrantControlOperator            = "OR";
            BuiltInControls                 = @("block");
            ApplicationId                   = $ApplicationId
            TenantId                        = $TenantId
            CertificateThumbprint           = $CertificateThumbprint
        }
    }
}
