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
        SCSensitivityLabel 'SCSensitivityLabel-Example'
        {
            Name                                        = "Merger Documents"
            DisplayName                                 = "Merger Documents"
            ToolTip                                     = "Use for documents about planned acquisitions"
            ContentType                                 = @("File", "Email")
            EncryptionEnabled                           = $true
            EncryptionProtectionType                    = "Template"
            EncryptionRightsDefinitions                 = "contoso.com:VIEW,VIEWRIGHTSDATA"
            EncryptionOfflineAccessDays                 = 0
            EncryptionContentExpiredOnDateInDaysOrNever = "Never"
            ApplyDynamicWatermarkingEnabled             = $true
            DynamicWatermarkDisplay                     = "Confidential `${Consumer.PrincipalName} `${Device.DateTime}"
            Ensure                                      = "Present"
            ApplicationId                               = $ApplicationId
            TenantId                                    = $TenantId
            CertificateThumbprint                       = $CertificateThumbprint
        }
    }
}
