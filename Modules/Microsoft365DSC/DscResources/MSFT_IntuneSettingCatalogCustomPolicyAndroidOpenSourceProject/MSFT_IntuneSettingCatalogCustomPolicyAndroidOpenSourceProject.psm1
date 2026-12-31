using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class IntuneSettingCatalogCustomPolicyAndroidOpenSourceProject : M365DSCIntuneSettingCatalogResourceBase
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

    [IntuneSettingCatalogCustomPolicyAndroidOpenSourceProject] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [IntuneSettingCatalogCustomPolicyAndroidOpenSourceProject]::new()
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

        $this.SetPolicy()
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return ([M365DSCIntuneSettingCatalogResourceBase] $this).GetExportInstances()
    }

    hidden [System.String] GetPlatform()
    {
        return 'aosp'
    }

    hidden [System.String] GetTechnologies()
    {
        return 'android'
    }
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
