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
        IntuneSettingCatalogCustomPolicyLinux 'IntuneSettingCatalogCustomPolicyLinux-Example'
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
            Description           = "Update window and channel of Defender on Linux servers";
            Ensure                = "Present";
            Name                  = "Linux Defender Updates";
            RoleScopeTagIds       = @("Default");
            Settings              = @(
                MSFT_MicrosoftGraphdeviceManagementConfigurationSetting{
                    SettingInstance = MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance{
                        ChoiceSettingValue  = MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue{
                            Value = 'linux_features_platformupdatecontrols_enabled'
                        }
                        odataType           = '#microsoft.graph.deviceManagementConfigurationChoiceSettingInstance'
                        SettingDefinitionId = 'linux_features_platformupdatecontrols'
                    }
                }
                MSFT_MicrosoftGraphdeviceManagementConfigurationSetting{
                    SettingInstance = MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance{
                        ChoiceSettingCollectionValue = @(
                            MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue{
                                Value = 'linux_platformupdatecontrols_schedule_daysofweek_0'
                            }
                            MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue{
                                Value = 'linux_platformupdatecontrols_schedule_daysofweek_6'
                            }
                        )
                        odataType                    = '#microsoft.graph.deviceManagementConfigurationChoiceSettingCollectionInstance'
                        SettingDefinitionId          = 'linux_platformupdatecontrols_schedule_daysofweek'
                    }
                }
                MSFT_MicrosoftGraphdeviceManagementConfigurationSetting{
                    SettingInstance = MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance{
                        ChoiceSettingValue  = MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue{
                            Value = 'linux_platformupdatecontrols_schedule_starttime_1'
                        }
                        odataType           = '#microsoft.graph.deviceManagementConfigurationChoiceSettingInstance'
                        SettingDefinitionId = 'linux_platformupdatecontrols_schedule_starttime'
                    }
                }
                MSFT_MicrosoftGraphdeviceManagementConfigurationSetting{
                    SettingInstance = MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance{
                        ChoiceSettingValue  = MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue{
                            Value = 'linux_platformupdatecontrols_schedule_endtime_5'
                        }
                        odataType           = '#microsoft.graph.deviceManagementConfigurationChoiceSettingInstance'
                        SettingDefinitionId = 'linux_platformupdatecontrols_schedule_endtime'
                    }
                }
                MSFT_MicrosoftGraphdeviceManagementConfigurationSetting{
                    SettingInstance = MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance{
                        ChoiceSettingValue  = MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue{
                            Value = 'linux_safedeploymentplan_channel_delayed' # Updated Property
                        }
                        odataType           = '#microsoft.graph.deviceManagementConfigurationChoiceSettingInstance'
                        SettingDefinitionId = 'linux_safedeploymentplan_channel'
                    }
                }
            );
            ApplicationId         = $ApplicationId;
            TenantId              = $TenantId;
            CertificateThumbprint = $CertificateThumbprint;
        }
    }
}
