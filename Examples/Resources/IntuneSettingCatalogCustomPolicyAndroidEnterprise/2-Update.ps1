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
        IntuneSettingCatalogCustomPolicyAndroidEnterprise 'IntuneSettingCatalogCustomPolicyAndroidEnterprise-Example'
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
            Description           = "Restrictions and password for corporate-owned Android devices";
            Ensure                = "Present";
            Name                  = "Android Enterprise Device Restrictions";
            RoleScopeTagIds       = @("Default");
            Settings              = @(
                MSFT_MicrosoftGraphdeviceManagementConfigurationSetting{
                    SettingInstance = MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance{
                        ChoiceSettingValue  = MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue{
                            Children = @(
                                MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance{
                                    odataType           = '#microsoft.graph.deviceManagementConfigurationSimpleSettingInstance'
                                    SettingDefinitionId = 'com.android.devicerestrictionpolicy.passwordminimumlength'
                                    SimpleSettingValue  = MSFT_MicrosoftGraphDeviceManagementConfigurationSimpleSettingValue{
                                        IntValue  = 8 # Updated Property
                                        odataType = '#microsoft.graph.deviceManagementConfigurationIntegerSettingValue'
                                    }
                                }
                            )
                            Value    = 'com.android.devicerestrictionpolicy.passwordrequiredtype_numeric'
                        }
                        odataType           = '#microsoft.graph.deviceManagementConfigurationChoiceSettingInstance'
                        SettingDefinitionId = 'com.android.devicerestrictionpolicy.passwordrequiredtype'
                    }
                }
                MSFT_MicrosoftGraphdeviceManagementConfigurationSetting{
                    SettingInstance = MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance{
                        ChoiceSettingValue  = MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue{
                            Value = 'com.android.devicerestrictionpolicy.screencaptureblocked_true'
                        }
                        odataType           = '#microsoft.graph.deviceManagementConfigurationChoiceSettingInstance'
                        SettingDefinitionId = 'com.android.devicerestrictionpolicy.screencaptureblocked'
                    }
                }
                MSFT_MicrosoftGraphdeviceManagementConfigurationSetting{
                    SettingInstance = MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance{
                        ChoiceSettingCollectionValue = @(
                            MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue{
                                Value = 'com.android.devicerestrictionpolicy.stayonpluggedmodes_ac'
                            }
                            MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue{
                                Value = 'com.android.devicerestrictionpolicy.stayonpluggedmodes_usb'
                            }
                        )
                        odataType                    = '#microsoft.graph.deviceManagementConfigurationChoiceSettingCollectionInstance'
                        SettingDefinitionId          = 'com.android.devicerestrictionpolicy.stayonpluggedmodes'
                    }
                }
            );
            ApplicationId         = $ApplicationId;
            TenantId              = $TenantId;
            CertificateThumbprint = $CertificateThumbprint;
        }
    }
}
