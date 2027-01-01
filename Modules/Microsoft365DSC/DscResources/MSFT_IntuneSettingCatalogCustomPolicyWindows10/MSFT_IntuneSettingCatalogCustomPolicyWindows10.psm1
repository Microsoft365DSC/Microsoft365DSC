using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class IntuneSettingCatalogCustomPolicyWindows10 : M365DSCIntuneSettingCatalogResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('Policy description')]
    [System.String] $Description

    [DscProperty(Key)]
    [System.ComponentModel.Description('Policy name')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('List of Scope Tags for this Entity instance.')]
    [System.String[]] $RoleScopeTagIds

    [DscProperty()]
    [System.ComponentModel.Description('Platforms for this policy. Possible values are: none, android, iOS, macOS, windows10X, windows10, linux, unknownFutureValue.')]
    [ValidateSet('none', 'android', 'iOS', 'macOS', 'windows10X', 'windows10', 'linux', 'unknownFutureValue')]
    [System.String] $Platforms

    [DscProperty()]
    [System.ComponentModel.Description('Technologies for this policy. Possible values are: none, mdm, windows10XManagement, configManager, appleRemoteManagement, microsoftSense, exchangeOnline, edgeMAM, linuxMdm, enrollment, endpointPrivilegeManagement, unknownFutureValue.')]
    [ValidateSet('none', 'mdm', 'windows10XManagement', 'configManager', 'appleRemoteManagement', 'microsoftSense', 'exchangeOnline', 'linuxMdm', 'enrollment', 'endpointPrivilegeManagement', 'unknownFutureValue')]
    [System.String] $Technologies

    [DscProperty()]
    [System.ComponentModel.Description('Template reference information')]
    [MSFT_MicrosoftGraphdeviceManagementConfigurationPolicyTemplateReference] $TemplateReference

    [DscProperty()]
    [System.ComponentModel.Description('Policy settings')]
    [MSFT_MicrosoftGraphdeviceManagementConfigurationSetting[]] $Settings

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for an entity. Read-only.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('Represents the assignment to the Intune policy.')]
    [MSFT_DeviceManagementConfigurationPolicyAssignments[]] $Assignments

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the policy exists, absent ensures it is removed.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the account to authenticate with.')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Entra ID tenant used for authentication. Format contoso.onmicrosoft.com')]
    [System.String] $TenantId

    [DscProperty()]
    [System.ComponentModel.Description('Secret of the Entra ID application to authenticate with.')]
    [System.Management.Automation.PSCredential] $ApplicationSecret

    [DscProperty()]
    [System.ComponentModel.Description('Thumbprint of the Entra ID application''s authentication certificate to use for authentication.')]
    [System.String] $CertificateThumbprint

    [DscProperty()]
    [System.ComponentModel.Description('Username can be made up to anything but password will be used for CertificatePassword')]
    [System.Management.Automation.PSCredential] $CertificatePassword

    [DscProperty()]
    [System.ComponentModel.Description('Path to certificate used in service principal usually a PFX file.')]
    [System.String] $CertificatePath

    [DscProperty()]
    [System.ComponentModel.Description('Managed ID being used for authentication.')]
    [System.Nullable[System.Boolean]] $ManagedIdentity

    [DscProperty()]
    [System.ComponentModel.Description('Access token used for authentication.')]
    [System.String[]] $AccessTokens

    [System.String] $Filter

    [IntuneSettingCatalogCustomPolicyWindows10] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [IntuneSettingCatalogCustomPolicyWindows10]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Intune Setting Catalog Custom Policy for $($this.GetPlatform()) with Id {$($this.Id)} and Name {$($this.Name)}"

        return $this.GetPolicy()
    }

    [void] Set()
    {
        if ($this.RequiresPowerShellCore())
        {
            $null = $this.InvokeInPowerShellCore('Set')
            return
        }

        Write-Verbose -Message "Setting configuration of the Intune Setting Catalog Custom Policy for $($this.GetPlatform()) with Id {$($this.Id)} and Name {$($this.Name)}"

        #TODO: Remove during the next breaking change
        if ($this.Ensure -eq 'Present')
        {
            $definitionIds = @([IntuneSettingCatalogCustomPolicyWindows10]::GetTextDefinitionIdsWithIntValue($this.Settings.SettingInstance) | Select-Object -Unique)
            if ($definitionIds.Count -gt 0)
            {
                throw "The policy {$($this.Name)} contains IntValue for settings that expect a text. Use StringValue for {$($definitionIds -join ', ')}."
            }
        }

        $this.SetPolicy()
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    [System.Collections.Hashtable] GetCompareParameters()
    {
        $compareParameters = ([M365DSCIntuneSettingCatalogResourceBase] $this).GetCompareParameters()
        $compareParameters.ExcludedProperties += 'TemplateReference'
        #TODO: Remove during the next breaking change
        $compareParameters.PostProcessing = {
            param($DesiredValues, $CurrentValues, $ValuesToCheck, $PostProcessingArgs)

            if ([M365DSCResourceBase]::IsReportContext($PostProcessingArgs))
            {
                return [System.Tuple[Hashtable, Hashtable, Hashtable]]::new($DesiredValues, $CurrentValues, $ValuesToCheck)
            }

            [M365DSCIntuneSettingCatalogResourceBase]::RemovePlainTextSecrets($DesiredValues)

            $definitionIds = @()
            foreach ($setting in $DesiredValues.Settings)
            {
                if ([IntuneSettingCatalogCustomPolicyWindows10]::GetTextDefinitionIdsWithIntValue($setting.SettingInstance).Count -gt 0)
                {
                    $definitionIds += $setting.SettingInstance.SettingDefinitionId
                }
            }

            if ($definitionIds.Count -gt 0)
            {
                $CurrentValues.Settings = [IntuneSettingCatalogCustomPolicyWindows10]::ConvertTextToIntValue($CurrentValues.Settings, $definitionIds)
            }

            return [System.Tuple[Hashtable, Hashtable, Hashtable]]::new($DesiredValues, $CurrentValues, $ValuesToCheck)
        }

        return $compareParameters
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return ([M365DSCIntuneSettingCatalogResourceBase] $this).GetExportInstances()
    }

    hidden [System.String] GetPlatform()
    {
        return 'windows10'
    }

    hidden [System.String] GetTechnologies()
    {
        return 'mdm'
    }

    hidden [System.String] GetPolicyFilter()
    {
        $templateFamily = 'none'
        if (-not [System.String]::IsNullOrEmpty($this.TemplateReference.TemplateFamily))
        {
            $templateFamily = $this.TemplateReference.TemplateFamily
        }

        return "platforms eq 'windows10' and technologies eq 'mdm' and templateReference/templateFamily eq '$templateFamily'"
    }

    #TODO: Remove during the next breaking change
    # Includes the settings of the children.
    hidden static [System.String[]] GetTextDefinitionIdsWithIntValue([System.Object[]] $SettingInstances)
    {
        $valueNames = @(
            'ChoiceSettingCollectionValue'
            'ChoiceSettingValue'
            'GroupSettingCollectionValue'
            'GroupSettingValue'
            'SimpleSettingCollectionValue'
            'SimpleSettingValue'
        )

        $definitionIds = @()
        foreach ($settingInstance in $SettingInstances)
        {
            foreach ($valueName in $valueNames)
            {
                foreach ($settingValue in $settingInstance.$valueName)
                {
                    if ($null -ne $settingValue.IntValue -and $settingValue.odataType -like '*StringSettingValue')
                    {
                        $definitionIds += $settingInstance.SettingDefinitionId
                    }
                    $definitionIds += [IntuneSettingCatalogCustomPolicyWindows10]::GetTextDefinitionIdsWithIntValue($settingValue.Children)
                }
            }
        }

        return $definitionIds
    }

    #TODO: Remove during the next breaking change
    # Returns a copy of the settings in which the texts of the given definitions are an IntValue, if they can be read as a number.
    hidden static [System.Object[]] ConvertTextToIntValue([System.Object[]] $Settings, [System.String[]] $DefinitionIds)
    {
        $result = @()
        foreach ($setting in $Settings)
        {
            $copy = Get-M365DSCDRGComplexTypeToHashtable -ComplexObject $setting
            if ($copy.SettingInstance.SettingDefinitionId -in $DefinitionIds)
            {
                [IntuneSettingCatalogCustomPolicyWindows10]::ConvertTextToIntValue($copy)
            }
            $result += $copy
        }

        return $result
    }

    #TODO: Remove during the next breaking change
    hidden static [void] ConvertTextToIntValue([System.Object] $Node)
    {
        if ($Node -is [System.Collections.IDictionary])
        {
            $number = $Node['StringValue'] -as [System.UInt32]
            if ($Node['odataType'] -like '*StringSettingValue' -and $null -ne $number -and -not [System.String]::IsNullOrWhiteSpace($Node['StringValue']))
            {
                $Node['IntValue'] = $number
                $Node.Remove('StringValue')
            }

            foreach ($value in @($Node.Values))
            {
                [IntuneSettingCatalogCustomPolicyWindows10]::ConvertTextToIntValue($value)
            }
        }
        elseif ($Node -is [System.Array])
        {
            foreach ($item in $Node)
            {
                [IntuneSettingCatalogCustomPolicyWindows10]::ConvertTextToIntValue($item)
            }
        }
    }
}

class MSFT_MicrosoftGraphdeviceManagementConfigurationPolicyTemplateReference
{
    [DscProperty()]
    [System.ComponentModel.Description('Template Display Name of the referenced template. This property is read-only.')]
    [System.String] $TemplateDisplayName

    [DscProperty()]
    [System.ComponentModel.Description('Template Display Version of the referenced Template. This property is read-only.')]
    [System.String] $TemplateDisplayVersion

    [DscProperty()]
    [System.ComponentModel.Description('Template Family of the referenced Template. This property is read-only. Possible values are: none, endpointSecurityAntivirus, endpointSecurityDiskEncryption, endpointSecurityFirewall, endpointSecurityEndpointDetectionAndResponse, endpointSecurityAttackSurfaceReduction, endpointSecurityAccountProtection, endpointSecurityApplicationControl, endpointSecurityEndpointPrivilegeManagement, enrollmentConfiguration, appQuietTime, baseline, unknownFutureValue, deviceConfigurationScripts.')]
    [ValidateSet('none', 'endpointSecurityAntivirus', 'endpointSecurityDiskEncryption', 'endpointSecurityFirewall', 'endpointSecurityEndpointDetectionAndResponse', 'endpointSecurityAttackSurfaceReduction', 'endpointSecurityAccountProtection', 'endpointSecurityApplicationControl', 'endpointSecurityEndpointPrivilegeManagement', 'enrollmentConfiguration', 'appQuietTime', 'baseline', 'unknownFutureValue', 'deviceConfigurationScripts')]
    [System.String] $TemplateFamily

    [DscProperty()]
    [System.ComponentModel.Description('Template id')]
    [System.String] $TemplateId
}

class MSFT_MicrosoftGraphdeviceManagementConfigurationSetting
{
    [DscProperty()]
    [System.ComponentModel.Description('Setting Instance')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance] $SettingInstance

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for an entity. Read-only.')]
    [System.String] $Id
}

class MSFT_DeviceManagementConfigurationPolicyAssignments
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The type of the target assignment.')]
    [ValidateSet('#microsoft.graph.cloudPcManagementGroupAssignmentTarget', '#microsoft.graph.groupAssignmentTarget', '#microsoft.graph.allLicensedUsersAssignmentTarget', '#microsoft.graph.allDevicesAssignmentTarget', '#microsoft.graph.exclusionGroupAssignmentTarget', '#microsoft.graph.configurationManagerCollectionAssignmentTarget')]
    [System.String] $dataType

    [DscProperty()]
    [System.ComponentModel.Description('The type of filter of the target assignment i.e. Exclude or Include. Possible values are:none, include, exclude.')]
    [ValidateSet('none', 'include', 'exclude')]
    [System.String] $deviceAndAppManagementAssignmentFilterType

    [DscProperty()]
    [System.ComponentModel.Description('The Id of the filter for the target assignment.')]
    [System.String] $deviceAndAppManagementAssignmentFilterId

    [DscProperty()]
    [System.ComponentModel.Description('The display name of the filter for the target assignment.')]
    [System.String] $deviceAndAppManagementAssignmentFilterDisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The group Id that is the target of the assignment.')]
    [System.String] $groupId

    [DscProperty()]
    [System.ComponentModel.Description('The group Display Name that is the target of the assignment.')]
    [System.String] $groupDisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The collection Id that is the target of the assignment.(ConfigMgr)')]
    [System.String] $collectionId
}

class MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance
{
    [DscProperty()]
    [System.ComponentModel.Description('Setting Definition Id')]
    [System.String] $SettingDefinitionId

    [DscProperty()]
    [System.ComponentModel.Description('Setting Instance Template Reference')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstanceTemplateReference] $SettingInstanceTemplateReference

    [DscProperty()]
    [System.ComponentModel.Description('Choice setting collection value')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue[]] $ChoiceSettingCollectionValue

    [DscProperty()]
    [System.ComponentModel.Description('Choice setting value')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue] $ChoiceSettingValue

    [DscProperty()]
    [System.ComponentModel.Description('A collection of GroupSetting values')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationGroupSettingValue[]] $GroupSettingCollectionValue

    [DscProperty()]
    [System.ComponentModel.Description('GroupSetting value')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationGroupSettingValue] $GroupSettingValue

    [DscProperty()]
    [System.ComponentModel.Description('Simple setting collection instance value')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationSimpleSettingValue[]] $SimpleSettingCollectionValue

    [DscProperty()]
    [System.ComponentModel.Description('Simple setting instance value')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationSimpleSettingValue] $SimpleSettingValue

    [DscProperty()]
    [System.ComponentModel.Description('The type of the entity.')]
    [ValidateSet('#microsoft.graph.deviceManagementConfigurationChoiceSettingCollectionInstance', '#microsoft.graph.deviceManagementConfigurationChoiceSettingInstance', '#microsoft.graph.deviceManagementConfigurationGroupSettingCollectionInstance', '#microsoft.graph.deviceManagementConfigurationGroupSettingInstance', '#microsoft.graph.deviceManagementConfigurationSettingGroupCollectionInstance', '#microsoft.graph.deviceManagementConfigurationSettingGroupInstance', '#microsoft.graph.deviceManagementConfigurationSimpleSettingCollectionInstance', '#microsoft.graph.deviceManagementConfigurationSimpleSettingInstance')]
    [System.String] $odataType
}

class MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstanceTemplateReference
{
    [DscProperty()]
    [System.ComponentModel.Description('Setting instance template id')]
    [System.String] $SettingInstanceTemplateId
}

class MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue
{
    [DscProperty()]
    [System.ComponentModel.Description('Child settings.')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance[]] $Children

    [DscProperty()]
    [System.ComponentModel.Description('Choice setting value: an OptionDefinition ItemId.')]
    [System.String] $Value

    [DscProperty()]
    [System.ComponentModel.Description('Setting value template reference')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationSettingValueTemplateReference] $SettingValueTemplateReference

    [DscProperty()]
    [System.ComponentModel.Description('The type of the entity.')]
    [ValidateSet('#microsoft.graph.deviceManagementConfigurationChoiceSettingValue', '#microsoft.graph.deviceManagementConfigurationGroupSettingValue', '#microsoft.graph.deviceManagementConfigurationSimpleSettingValue')]
    [System.String] $odataType
}

class MSFT_MicrosoftGraphDeviceManagementConfigurationGroupSettingValue
{
    [DscProperty()]
    [System.ComponentModel.Description('Collection of child setting instances contained within this GroupSetting')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance[]] $Children

    [DscProperty()]
    [System.ComponentModel.Description('Setting value template reference')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationSettingValueTemplateReference] $SettingValueTemplateReference

    [DscProperty()]
    [System.ComponentModel.Description('Choice setting value: an OptionDefinition ItemId.')]
    [System.String] $Value

    [DscProperty()]
    [System.ComponentModel.Description('The type of the entity.')]
    [ValidateSet('#microsoft.graph.deviceManagementConfigurationChoiceSettingValue', '#microsoft.graph.deviceManagementConfigurationGroupSettingValue', '#microsoft.graph.deviceManagementConfigurationSimpleSettingValue')]
    [System.String] $odataType
}

class MSFT_MicrosoftGraphDeviceManagementConfigurationSimpleSettingValue
{
    [DscProperty()]
    [System.ComponentModel.Description('Value of the integer setting.')]
    [System.Nullable[System.UInt32]] $IntValue

    [DscProperty()]
    [System.ComponentModel.Description('Value of the string setting.')]
    [System.String] $StringValue

    [DscProperty()]
    [System.ComponentModel.Description('Gets or sets a value indicating the encryption state of the Value property. Possible values are: invalid, notEncrypted, encryptedValueToken.')]
    [ValidateSet('invalid', 'notEncrypted', 'encryptedValueToken')]
    [System.String] $ValueState

    [DscProperty()]
    [System.ComponentModel.Description('The type of the entity.')]
    [ValidateSet('#microsoft.graph.deviceManagementConfigurationIntegerSettingValue', '#microsoft.graph.deviceManagementConfigurationStringSettingValue', '#microsoft.graph.deviceManagementConfigurationSecretSettingValue')]
    [System.String] $odataType

    [DscProperty()]
    [System.ComponentModel.Description('Setting value template reference')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationSettingValueTemplateReference] $SettingValueTemplateReference

    [DscProperty()]
    [System.ComponentModel.Description('Child settings.')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance[]] $Children
}

class MSFT_MicrosoftGraphDeviceManagementConfigurationSettingValueTemplateReference
{
    [DscProperty()]
    [System.ComponentModel.Description('Setting value template id')]
    [System.String] $settingValueTemplateId

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether to update policy setting value to match template setting default value')]
    [System.Nullable[System.Boolean]] $useTemplateDefault
}
