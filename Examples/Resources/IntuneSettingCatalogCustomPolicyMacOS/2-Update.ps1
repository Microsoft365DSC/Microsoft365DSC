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
        IntuneSettingCatalogCustomPolicyMacOS 'IntuneSettingCatalogCustomPolicyMacOS-Example'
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
            Description           = "Restrictions and login items for managed Macs";
            Ensure                = "Present";
            Name                  = "macOS Device Restrictions";
            RoleScopeTagIds       = @("Default");
            Settings              = @(
                MSFT_MicrosoftGraphdeviceManagementConfigurationSetting{
                    SettingInstance = MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance{
                        GroupSettingCollectionValue = @(
                            MSFT_MicrosoftGraphDeviceManagementConfigurationGroupSettingValue{
                                Children = @(
                                    MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance{
                                        ChoiceSettingValue  = MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue{
                                            Value = 'com.apple.applicationaccess_allowairdrop_true' # Updated Property
                                        }
                                        odataType           = '#microsoft.graph.deviceManagementConfigurationChoiceSettingInstance'
                                        SettingDefinitionId = 'com.apple.applicationaccess_allowairdrop'
                                    }
                                )
                            }
                        )
                        odataType                   = '#microsoft.graph.deviceManagementConfigurationGroupSettingCollectionInstance'
                        SettingDefinitionId         = 'com.apple.applicationaccess_com.apple.applicationaccess'
                    }
                }
                MSFT_MicrosoftGraphdeviceManagementConfigurationSetting{
                    SettingInstance = MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance{
                        GroupSettingCollectionValue = @(
                            MSFT_MicrosoftGraphDeviceManagementConfigurationGroupSettingValue{
                                Children = @(
                                    MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance{
                                        GroupSettingCollectionValue = @(
                                            MSFT_MicrosoftGraphDeviceManagementConfigurationGroupSettingValue{
                                                Children = @(
                                                    MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance{
                                                        ChoiceSettingValue  = MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue{
                                                            Value = 'com.apple.loginitems.managed_autolaunchedapplicationdictionary-managed_item_hide_true'
                                                        }
                                                        odataType           = '#microsoft.graph.deviceManagementConfigurationChoiceSettingInstance'
                                                        SettingDefinitionId = 'com.apple.loginitems.managed_autolaunchedapplicationdictionary-managed_item_hide'
                                                    }
                                                    MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance{
                                                        odataType           = '#microsoft.graph.deviceManagementConfigurationSimpleSettingInstance'
                                                        SettingDefinitionId = 'com.apple.loginitems.managed_autolaunchedapplicationdictionary-managed_item_path'
                                                        SimpleSettingValue  = MSFT_MicrosoftGraphDeviceManagementConfigurationSimpleSettingValue{
                                                            odataType   = '#microsoft.graph.deviceManagementConfigurationStringSettingValue'
                                                            StringValue = '/Applications/Company Portal.app'
                                                        }
                                                    }
                                                )
                                            }
                                        )
                                        odataType                   = '#microsoft.graph.deviceManagementConfigurationGroupSettingCollectionInstance'
                                        SettingDefinitionId         = 'com.apple.loginitems.managed_autolaunchedapplicationdictionary-managed'
                                    }
                                )
                            }
                        )
                        odataType                   = '#microsoft.graph.deviceManagementConfigurationGroupSettingCollectionInstance'
                        SettingDefinitionId         = 'com.apple.loginitems.managed_com.apple.loginitems.managed'
                    }
                }
            );
            ApplicationId         = $ApplicationId;
            TenantId              = $TenantId;
            CertificateThumbprint = $CertificateThumbprint;
        }
    }
}
