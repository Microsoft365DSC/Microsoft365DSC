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
        IntuneSettingCatalogCustomPolicyAndroidOpenSourceProject 'IntuneSettingCatalogCustomPolicyAndroidOpenSourceProject-Example'
        {
            Assignments           = @(
                MSFT_DeviceManagementConfigurationPolicyAssignments{
                    dataType                                   = "#microsoft.graph.allDevicesAssignmentTarget"
                    deviceAndAppManagementAssignmentFilterType = "none"
                }
                MSFT_DeviceManagementConfigurationPolicyAssignments{
                    dataType         = "#microsoft.graph.exclusionGroupAssignmentTarget"
                    groupDisplayName = "Intune Excluded Devices"
                }
            );
            Description           = "Restrictions and password for Android devices without Google Mobile Services";
            Ensure                = "Present";
            Name                  = "AOSP Device Restrictions";
            RoleScopeTagIds       = @("Default");
            Settings              = @(
                MSFT_MicrosoftGraphdeviceManagementConfigurationSetting{
                    SettingInstance = MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance{
                        ChoiceSettingValue  = MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue{
                            Children = @(
                                MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance{
                                    odataType           = '#microsoft.graph.deviceManagementConfigurationSimpleSettingInstance'
                                    SettingDefinitionId = 'com.android.devicerestrictionpolicy.passwordminimumlengthaosp'
                                    SimpleSettingValue  = MSFT_MicrosoftGraphDeviceManagementConfigurationSimpleSettingValue{
                                        IntValue  = 8 # Updated Property
                                        odataType = '#microsoft.graph.deviceManagementConfigurationIntegerSettingValue'
                                    }
                                }
                            )
                            Value    = 'com.android.devicerestrictionpolicy.passwordrequiredtypeaosp_numeric'
                        }
                        odataType           = '#microsoft.graph.deviceManagementConfigurationChoiceSettingInstance'
                        SettingDefinitionId = 'com.android.devicerestrictionpolicy.passwordrequiredtypeaosp'
                    }
                }
                MSFT_MicrosoftGraphdeviceManagementConfigurationSetting{
                    SettingInstance = MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance{
                        ChoiceSettingValue  = MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue{
                            Value = 'com.android.devicerestrictionpolicy.screencaptureblockedaosp_true'
                        }
                        odataType           = '#microsoft.graph.deviceManagementConfigurationChoiceSettingInstance'
                        SettingDefinitionId = 'com.android.devicerestrictionpolicy.screencaptureblockedaosp'
                    }
                }
            );
            ApplicationId         = $ApplicationId;
            TenantId              = $TenantId;
            CertificateThumbprint = $CertificateThumbprint;
        }
    }
}
