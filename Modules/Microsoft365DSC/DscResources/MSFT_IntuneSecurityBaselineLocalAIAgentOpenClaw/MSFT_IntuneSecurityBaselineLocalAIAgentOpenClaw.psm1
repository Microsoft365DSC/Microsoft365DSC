using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class IntuneSecurityBaselineLocalAIAgentOpenClaw : M365DSCIntuneResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('Allow the Windows Subsystem for Linux (0: Disabled, 1: Enabled).')]
    [ValidateSet('0', '1')]
    [System.Nullable[System.Int32]] $AllowWSL

    [DscProperty()]
    [System.ComponentModel.Description('Allow WSL1 (0: Disabled, 1: Enabled).')]
    [ValidateSet('0', '1')]
    [System.Nullable[System.Int32]] $AllowWSL1

    [DscProperty()]
    [System.ComponentModel.Description('Represents the assignment to the Intune policy.')]
    [MSFT_DeviceManagementConfigurationPolicyAssignments[]] $Assignments

    [DscProperty()]
    [System.ComponentModel.Description('Policy description')]
    [System.String] $Description

    [DscProperty(Key)]
    [System.ComponentModel.Description('Policy name')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('Firewall Rule Name.')]
    [MSFT_MicrosoftGraphIntuneSettingsCatalogFirewallRuleName_IntuneSecurityBaselineLocalAIAgentOpenClaw[]] $FirewallRuleName

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for an entity. Read-only.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('List of Scope Tags for this Entity instance.')]
    [System.String[]] $RoleScopeTagIds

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

    [IntuneSecurityBaselineLocalAIAgentOpenClaw] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [IntuneSecurityBaselineLocalAIAgentOpenClaw]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Intune Security Baseline Local AI Agent OpenClaw with Id {$($this.Id)} and DisplayName {$($this.DisplayName)}"

        try
        {
            $settings = $null
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Name -ne $this.DisplayName)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $getValue = $null
                if (-not [System.String]::IsNullOrEmpty($this.Id))
                {
                    $getValue = Get-MgBetaDeviceManagementConfigurationPolicy `
                        -DeviceManagementConfigurationPolicyId $this.Id `
                        -ExpandProperty 'settings($expand=settingDefinitions)' `
                        -ErrorAction SilentlyContinue
                    $settings = $getValue.settings
                }

                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the Intune Security Baseline Local AI Agent OpenClaw with Id {$($this.Id)}"

                    if (-not [System.String]::IsNullOrEmpty($this.DisplayName))
                    {
                        $getValue = Get-MgBetaDeviceManagementConfigurationPolicy `
                            -All `
                            -Filter "Name eq '$($this.DisplayName -replace "'", "''")'" `
                            -ErrorAction SilentlyContinue
                    }
                }

                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the Intune Security Baseline Local AI Agent OpenClaw with DisplayName {$($this.DisplayName)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
                $settings = $getValue.settings
            }

            $resolvedId = $getValue.Id
            Write-Verbose -Message "Found the Intune Security Baseline Local AI Agent OpenClaw with Id {$resolvedId} and DisplayName {$($this.DisplayName)}"

            # Retrieve policy specific settings
            if ($null -eq $settings)
            {
                [array] $settings = Get-MgBetaDeviceManagementConfigurationPolicySetting `
                    -DeviceManagementConfigurationPolicyId $resolvedId `
                    -ExpandProperty 'settingDefinitions' `
                    -All `
                    -ErrorAction Stop
            }

            $policySettings = @{}
            $policySettings = Export-IntuneSettingCatalogPolicySettings -Settings $settings -ReturnHashtable $policySettings

            $complexFirewallRuleName = $this.GetComplexValue($policySettings, 'FirewallRuleName')
            $policySettings.Remove('FirewallRuleName') | Out-Null

            $result = @{
                Description      = $getValue.Description
                DisplayName      = $getValue.Name
                RoleScopeTagIds  = Resolve-M365DSCIntuneRoleScopeTagNames -CurrentValues $getValue.RoleScopeTagIds -DesiredValues $this.RoleScopeTagIds
                Id               = $getValue.Id
                FirewallRuleName = $complexFirewallRuleName
                Ensure           = 'Present'
            }
            $result += $policySettings

            $assignmentResult = Get-M365DSCIntuneAssignments -Instance $getValue -ScriptBlock {
                Get-MgBetaDeviceManagementConfigurationPolicyAssignment -DeviceManagementConfigurationPolicyId $resolvedId -ErrorAction SilentlyContinue
            }
            $result.Add('Assignments', $assignmentResult)

            return $this.AsResult($result)
        }
        catch
        {
            $this.LogError($_, 'Error retrieving data:')

            throw
        }
    }

    [void] Set()
    {
        if ($this.RequiresPowerShellCore())
        {
            $null = $this.InvokeInPowerShellCore('Set')
            return
        }

        Write-Verbose -Message "Setting configuration of the Intune Security Baseline Local AI Agent OpenClaw with DisplayName {$($this.DisplayName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            $currentInstance = $this.Get().ToHashtable()
            $BoundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

            $resolvedRoleScopeTagIds = $this.RoleScopeTagIds
            if ($BoundParameters.ContainsKey('RoleScopeTagIds'))
            {
                $resolvedRoleScopeTagIds = Resolve-M365DSCIntuneRoleScopeTagIds -RoleScopeTagIds $this.RoleScopeTagIds
            }

            $templateReferenceId = '71e50109-7880-44df-bfc0-ebd3e36c4c85_1'
            $platforms = 'windows10'
            $technologies = 'mdm'

            if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating the Intune Security Baseline Local AI Agent OpenClaw with DisplayName {$($this.DisplayName)}"
                $BoundParameters.Remove('Assignments') | Out-Null

                $settings = Get-IntuneSettingCatalogPolicySetting `
                    -DSCParams ([System.Collections.Hashtable]$BoundParameters) `
                    -TemplateId $templateReferenceId

                $createParameters = @{
                    name              = $this.DisplayName
                    description       = $this.Description
                    templateReference = @{ templateId = $templateReferenceId }
                    platforms         = $platforms
                    technologies      = $technologies
                    settings          = $settings
                    roleScopeTagIds   = $resolvedRoleScopeTagIds
                }

                $policy = New-MgBetaDeviceManagementConfigurationPolicy -BodyParameter $createParameters

                if ($policy.Id)
                {
                    $assignmentsHash = ConvertTo-IntunePolicyAssignment -IncludeDeviceFilter:$true -Assignments $this.Assignments
                    Update-DeviceConfigurationPolicyAssignment `
                        -DeviceConfigurationPolicyId $policy.Id `
                        -Targets $assignmentsHash `
                        -Repository 'deviceManagement/configurationPolicies'
                }
            }
            elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Updating the Intune Security Baseline Local AI Agent OpenClaw with Id {$($currentInstance.Id)} and DisplayName {$($this.DisplayName)}"
                $BoundParameters.Remove('Assignments') | Out-Null

                $settings = Get-IntuneSettingCatalogPolicySetting `
                    -DSCParams ([System.Collections.Hashtable]$BoundParameters) `
                    -TemplateId $templateReferenceId

                Update-IntuneDeviceConfigurationPolicy `
                    -DeviceConfigurationPolicyId $currentInstance.Id `
                    -Name $this.DisplayName `
                    -Description $this.Description `
                    -TemplateReferenceId $templateReferenceId `
                    -Platforms $platforms `
                    -Technologies $technologies `
                    -Settings $settings `
                    -RoleScopeTagIds $resolvedRoleScopeTagIds

                if ($this.GetBoundParameters().ContainsKey('Assignments'))
                {
                    $assignmentsHash = ConvertTo-IntunePolicyAssignment -IncludeDeviceFilter:$true -Assignments $this.Assignments
                    Update-DeviceConfigurationPolicyAssignment `
                        -DeviceConfigurationPolicyId $currentInstance.Id `
                        -Targets $assignmentsHash `
                        -Repository 'deviceManagement/configurationPolicies'
                }
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing the Intune Security Baseline Local AI Agent OpenClaw with Id {$($currentInstance.Id)} and DisplayName {$($this.DisplayName)}"
                Remove-MgBetaDeviceManagementConfigurationPolicy -DeviceManagementConfigurationPolicyId $currentInstance.Id
            }
        }
        catch
        {
            $this.LogError($_, 'Error updating data:')

            throw
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    [System.Collections.Hashtable] GetCompareParameters()
    {
        return $this.GetSettingsCatalogCompareParameters()
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return $this.GetSettingsCatalogPolicies('71e50109-7880-44df-bfc0-ebd3e36c4c85_1')
    }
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

class MSFT_MicrosoftGraphIntuneSettingsCatalogFirewallRuleName_IntuneSecurityBaselineLocalAIAgentOpenClaw
{
    [DscProperty()]
    [System.ComponentModel.Description('Enabled (0: Disabled, 1: Enabled).')]
    [ValidateSet('0', '1')]
    [System.Nullable[System.Int32]] $Enabled

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name. Length must be between 0 and 87516 characters.')]
    [ValidateLength(0, 87516)]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('Interface Types (RemoteAccess: RemoteAccess, Wireless: Wireless, Lan: Lan, MobileBroadband: MobileBroadband, MBB: MBB, All: All).')]
    [ValidateSet('RemoteAccess', 'Wireless', 'Lan', 'MobileBroadband', 'MBB', 'All')]
    [System.String[]] $InterfaceTypes

    [DscProperty()]
    [System.ComponentModel.Description('File Path. Length must be between 0 and 87516 characters.')]
    [ValidateLength(0, 87516)]
    [System.String] $FilePath

    [DscProperty()]
    [System.ComponentModel.Description('Remote Port Ranges. Length must be between 0 and 87516 characters.')]
    [ValidateLength(0, 87516)]
    [System.String[]] $RemotePortRanges

    [DscProperty()]
    [System.ComponentModel.Description('Edge Traversal (0: Disabled, 1: Enabled).')]
    [ValidateSet('0', '1')]
    [System.Nullable[System.Int32]] $EdgeTraversal

    [DscProperty()]
    [System.ComponentModel.Description('Local User Authorized List. Length must be between 0 and 87516 characters.')]
    [ValidateLength(0, 87516)]
    [System.String[]] $LocalUserAuthorizedList

    [DscProperty()]
    [System.ComponentModel.Description('Network Types (1: FW_PROFILE_TYPE_DOMAIN:  This value represents the profile for networks that are connected to domains., 2: FW_PROFILE_TYPE_STANDARD:  This value represents the standard profile for networks. These networks are classified as private by the administrators in the server host. The classification happens the first time the host connects to the network. Usually these networks are behind Network Address Translation (NAT) devices, routers, and other edge devices, and they are in a private location, such as a home or an office. AND FW_PROFILE_TYPE_PRIVATE:  This value represents the profile for private networks, which is represented by the same value as that used for FW_PROFILE_TYPE_STANDARD., 4: FW_PROFILE_TYPE_PUBLIC:  This value represents the profile for public networks. These networks are classified as public by the administrators in the server host. The classification happens the first time the host connects to the network. Usually these networks are those at airports, coffee shops, and other public places where the peers in the network or the network administrator are not trusted., 2147483647: FW_PROFILE_TYPE_ALL:  This value represents all these network sets and any future network sets., -2147483648: FW_PROFILE_TYPE_CURRENT:  This value represents the current profiles to which the firewall and advanced security components determine the host is connected at the moment of the call. This value can be specified only in method calls, and it cannot be combined with other flags.).')]
    [ValidateSet('1', '2', '4', '2147483647', '-2147483648')]
    [System.Int32[]] $Profiles

    [DscProperty()]
    [System.ComponentModel.Description('Package Family Name. Length must be between 0 and 87516 characters.')]
    [ValidateLength(0, 87516)]
    [System.String] $PackageFamilyName

    [DscProperty()]
    [System.ComponentModel.Description('Policy App Id. Length must be between 0 and 87516 characters.')]
    [ValidateLength(0, 87516)]
    [System.String] $PolicyAppId

    [DscProperty()]
    [System.ComponentModel.Description('Description. Length must be between 0 and 87516 characters.')]
    [ValidateLength(0, 87516)]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('Local Address Ranges. Length must be between 0 and 87516 characters.')]
    [ValidateLength(0, 87516)]
    [System.String[]] $LocalAddressRanges

    [DscProperty()]
    [System.ComponentModel.Description('Local Port Ranges. Length must be between 0 and 87516 characters.')]
    [ValidateLength(0, 87516)]
    [System.String[]] $LocalPortRanges

    [DscProperty()]
    [System.ComponentModel.Description('Action (0: Block, 1: Allow).')]
    [ValidateSet('0', '1')]
    [System.Nullable[System.Int32]] $Type

    [DscProperty()]
    [System.ComponentModel.Description('Protocol. Value must be between 0 and 255.')]
    [ValidateRange(0, 255)]
    [System.Nullable[System.Int32]] $Protocol

    [DscProperty()]
    [System.ComponentModel.Description('Direction (IN: The rule applies to inbound traffic., OUT: The rule applies to outbound traffic.).')]
    [ValidateSet('IN', 'OUT')]
    [System.String] $Direction

    [DscProperty()]
    [System.ComponentModel.Description('ICMP Types And Codes. Length must be between 0 and 87516 characters.')]
    [ValidateLength(0, 87516)]
    [System.String[]] $IcmpTypesAndCodes

    [DscProperty()]
    [System.ComponentModel.Description('Service Name. Length must be between 0 and 87516 characters.')]
    [ValidateLength(0, 87516)]
    [System.String] $ServiceName

    [DscProperty()]
    [System.ComponentModel.Description('Remote Address Ranges. Length must be between 0 and 87516 characters.')]
    [ValidateLength(0, 87516)]
    [System.String[]] $RemoteAddressRanges

    [DscProperty()]
    [System.ComponentModel.Description('Reusable groups. Length must be between 0 and 87516 characters.')]
    [ValidateLength(0, 87516)]
    [System.String[]] $RemoteAddressDynamicKeywords
}
