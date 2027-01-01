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
            Name                      = "Open Invoices"
            Comment                   = "Becomes a financial record one year after the last modification"
            RetentionAction           = "Keep"
            RetentionDuration         = "365"
            RetentionType             = "ModificationAgeInDays"
            ComplianceTagForNextStage = "Financial Records"
            Ensure                    = "Present"
            ApplicationId             = $ApplicationId
            TenantId                  = $TenantId
            CertificateThumbprint     = $CertificateThumbprint
        }
    }
}
