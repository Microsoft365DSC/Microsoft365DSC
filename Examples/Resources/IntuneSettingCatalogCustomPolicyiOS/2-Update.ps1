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
        IntuneSettingCatalogCustomPolicyiOS 'IntuneSettingCatalogCustomPolicyiOS-Example'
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
            Description           = "Restrictions and passcode for managed iPhones and iPads";
            Ensure                = "Present";
            Name                  = "iOS Device Restrictions";
            RoleScopeTagIds       = @("Default");
            Settings              = @(
                MSFT_MicrosoftGraphdeviceManagementConfigurationSetting{
                    SettingInstance = MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance{
                        GroupSettingCollectionValue = @(
                            MSFT_MicrosoftGraphDeviceManagementConfigurationGroupSettingValue{
                                Children = @(
                                    MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance{
                                        ChoiceSettingValue  = MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue{
                                            Value = 'com.apple.applicationaccess_allowairdrop_false'
                                        }
                                        odataType           = '#microsoft.graph.deviceManagementConfigurationChoiceSettingInstance'
                                        SettingDefinitionId = 'com.apple.applicationaccess_allowairdrop'
                                    }
                                    MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance{
                                        odataType                    = '#microsoft.graph.deviceManagementConfigurationSimpleSettingCollectionInstance'
                                        SettingDefinitionId          = 'com.apple.applicationaccess_blockedappbundleids'
                                        SimpleSettingCollectionValue = @(
                                            MSFT_MicrosoftGraphDeviceManagementConfigurationSimpleSettingValue{
                                                odataType   = '#microsoft.graph.deviceManagementConfigurationStringSettingValue'
                                                StringValue = 'com.contoso.chat'
                                            }
                                            MSFT_MicrosoftGraphDeviceManagementConfigurationSimpleSettingValue{
                                                odataType   = '#microsoft.graph.deviceManagementConfigurationStringSettingValue'
                                                StringValue = 'com.contoso.game'
                                            }
                                        )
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
                                        odataType           = '#microsoft.graph.deviceManagementConfigurationSimpleSettingInstance'
                                        SettingDefinitionId = 'passcode_minimumlength'
                                        SimpleSettingValue  = MSFT_MicrosoftGraphDeviceManagementConfigurationSimpleSettingValue{
                                            IntValue  = 8 # Updated Property
                                            odataType = '#microsoft.graph.deviceManagementConfigurationIntegerSettingValue'
                                        }
                                    }
                                    MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance{
                                        ChoiceSettingValue  = MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue{
                                            Value = 'passcode_requirepasscode_true'
                                        }
                                        odataType           = '#microsoft.graph.deviceManagementConfigurationChoiceSettingInstance'
                                        SettingDefinitionId = 'passcode_requirepasscode'
                                    }
                                )
                            }
                        )
                        odataType                   = '#microsoft.graph.deviceManagementConfigurationGroupSettingCollectionInstance'
                        SettingDefinitionId         = 'passcode_passcode'
                    }
                }
            );
            ApplicationId         = $ApplicationId;
            TenantId              = $TenantId;
            CertificateThumbprint = $CertificateThumbprint;
        }
    }
}
