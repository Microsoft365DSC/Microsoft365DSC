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
        IntuneDeviceCompliancePolicyAndroidOpenSourceProject 'IntuneDeviceCompliancePolicyAndroidOpenSourceProject-Example'
        {
            Assignments                           = @(
                MSFT_DeviceManagementConfigurationPolicyAssignments{
                    dataType                                   = "#microsoft.graph.allDevicesAssignmentTarget"
                    deviceAndAppManagementAssignmentFilterType = "none"
                }
                MSFT_DeviceManagementConfigurationPolicyAssignments{
                    dataType         = "#microsoft.graph.exclusionGroupAssignmentTarget"
                    groupDisplayName = "Intune Excluded Devices"
                }
            );
            Description                           = "Compliance baseline for Android devices without Google services";
            DisplayName                           = "Android AOSP Device Compliance";
            MinAndroidSecurityPatchLevel          = "2026-06-01";
            OsMaximumVersion                      = "16";
            OsMinimumVersion                      = "13"; # Updated Property
            PasswordMinimumLength                 = 6;
            PasswordMinutesOfInactivityBeforeLock = 5;
            PasswordRequired                      = $true;
            PasswordRequiredType                  = "numericComplex";
            RoleScopeTagIds                       = @("0");
            ScheduledActionsForRule               = @(
                MSFT_ScheduledActionConfigurations{
                    actionType       = "block"
                    gracePeriodHours = 24
                }
                MSFT_ScheduledActionConfigurations{
                    actionType       = "remoteLock"
                    gracePeriodHours = 72
                }
            );
            SecurityBlockJailbrokenDevices        = $true;
            StorageRequireEncryption              = $true;
            Ensure                                = "Present";
            ApplicationId                         = $ApplicationId;
            TenantId                              = $TenantId;
            CertificateThumbprint                 = $CertificateThumbprint;
        }
    }
}
