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
        SCComplianceTag 'SCComplianceTag-Example'
        {
            Name                  = "Supplier Contracts"
            Comment               = "Starts a disposition review seven years after the contract was created"
            RetentionAction       = "KeepAndDelete"
            RetentionDuration     = "2555"
            RetentionType         = "CreationAgeInDays"
            ReviewerEmail         = @("records.manager@$TenantId")
            AutoApprovalPeriod    = 30
            Ensure                = "Present"
            ApplicationId         = $ApplicationId
            TenantId              = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }
    }
}
