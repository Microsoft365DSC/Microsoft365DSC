<#
This example updates an App Configuration Device Policy.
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
        IntuneAppConfigurationDevicePolicy "IntuneAppConfigurationDevicePolicy-Example"
        {
            Assignments                 = @(
                MSFT_DeviceManagementConfigurationPolicyAssignments{
                    dataType         = '#microsoft.graph.groupAssignmentTarget'
                    groupDisplayName = 'Intune Pilot Devices'
                }
                MSFT_DeviceManagementConfigurationPolicyAssignments{
                    dataType         = '#microsoft.graph.exclusionGroupAssignmentTarget'
                    groupDisplayName = 'Intune Excluded Devices'
                }
            );
            Description                 = "";
            DisplayName                 = "Outlook for Android - Managed Configuration";
            Ensure                      = "Present";
            Id                          = "0000000-0000-0000-0000-000000000000";
            ConnectedAppsEnabled        = $true;
            CredentialProviderRoleState = "allowed";
            PackageId                   = "app:com.microsoft.office.outlook"
            PayloadJson                 = "Base64 encoded settings"
            PermissionActions           = @(
                MSFT_MicrosoftGraphAndroidPermissionAction{
                    Action     = "prompt"
                    Permission = "android.permission.READ_CALENDAR"
                }
            ) # Updated property
            ProfileApplicability        = "default"
            RoleScopeTagIds             = @("0");
            TargetedMobileApps          = @("<mobile-app-id>");
            ApplicationId               = $ApplicationId;
            TenantId                    = $TenantId;
            CertificateThumbprint       = $CertificateThumbprint;
        }
    }
}
