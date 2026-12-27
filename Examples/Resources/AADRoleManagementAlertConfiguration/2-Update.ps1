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
        AADRoleManagementAlertConfiguration 'AADRoleManagementAlertConfiguration-Example'
        {
            AlertName                                   = "TooManyGlobalAdminsAssignedToTenantAlert"
            IsEnabled                                   = $true
            GlobalAdminCountThreshold                   = 5 # Updated Property
            PercentageOfGlobalAdminsOutOfRolesThreshold = 20
            ApplicationId                               = $ApplicationId
            TenantId                                    = $TenantId
            CertificateThumbprint                       = $CertificateThumbprint
        }
    }
}
