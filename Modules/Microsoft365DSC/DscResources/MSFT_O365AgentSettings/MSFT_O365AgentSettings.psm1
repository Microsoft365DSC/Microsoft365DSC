using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class O365AgentSettings : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Only valid value is ''Yes''.')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty()]
    [System.ComponentModel.Description('Configures which types of apps, agents, and plugins users can see and install.')]
    [MSFT_MicrosoftGraphCopilotPolicySettingAllowedAgentTypesValueObject] $AllowedAgentTypes

    [DscProperty()]
    [System.ComponentModel.Description('Configures who can share Agent Builder agents with anyone in the organization.')]
    [MSFT_MicrosoftGraphCopilotPolicySettingAgentSharingValueObject] $Sharing

    [DscProperty()]
    [System.ComponentModel.Description('Configures who can access agents and plugins.')]
    [MSFT_MicrosoftGraphCopilotPolicySettingAgentUserAccessValueObject] $UserAccess

    [DscProperty()]
    [System.ComponentModel.Description('Credentials for the Microsoft Graph delegated permissions.')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID tenant used for authentication.')]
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

    [O365AgentSettings] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [O365AgentSettings]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message 'Getting configuration of the agent settings'

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            Confirm-M365DSCDependencies

            $this.AddTelemetry('Get')

            $valueObjects = $this.GetValueObjects()
            $results = @{
                IsSingleInstance = 'Yes'
            }

            $agentTypes = $valueObjects.AllowedAgentTypes
            if ($null -ne $agentTypes)
            {
                $results.AllowedAgentTypes = @{
                    AreISVAppsAllowed                          = $agentTypes.areISVAppsAllowed
                    AreMicrosoftAppsAllowed                    = $agentTypes.areMicrosoftAppsAllowed
                    AreMicrosoftCertifiedThirdPartyAppsAllowed = $agentTypes.areMicrosoftCertifiedThirdPartyAppsAllowed
                    AreTenantScopedAppsAllowed                 = $agentTypes.areTenantScopedAppsAllowed
                }
            }

            $agentSharing = $valueObjects.Sharing
            if ($null -ne $agentSharing)
            {
                $assignment = $agentSharing.organizationWideSharingAssignment
                $results.Sharing = @{
                    AgentSharingLimit                 = @{
                        Default = $agentSharing.agentSharingLimit.default
                    }
                    IsSharingWithGroupsEnabled        = $agentSharing.isSharingWithGroupsEnabled
                    IsUserSharingLimitEnabled         = $agentSharing.isUserSharingLimitEnabled
                    OrganizationWideSharingAssignment = @{
                        Members                = $this.GetAssignmentMembers($assignment.members)
                        UserAssignmentCategory = $assignment.userAssignmentCategory
                    }
                }
            }

            $agentUserAccess = $valueObjects.UserAccess
            if ($null -ne $agentUserAccess)
            {
                $results.UserAccess = @{
                    Members                = $this.GetAssignmentMembers($agentUserAccess.members)
                    UserAssignmentCategory = $agentUserAccess.userAssignmentCategory
                }
            }

            return $this.AsResult($results)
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

        Write-Verbose -Message 'Setting configuration of the agent settings'

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
            $boundParameters.Remove('IsSingleInstance') | Out-Null
            $boundParameters = Rename-M365DSCCimInstanceParameter -Properties $boundParameters

            # The service rejects a sharing limit without its range.
            if ($null -ne $boundParameters.sharing.agentSharingLimit)
            {
                $currentLimit = $this.GetValueObjects().Sharing.agentSharingLimit
                $boundParameters.sharing.agentSharingLimit.minValue = $currentLimit.minValue
                $boundParameters.sharing.agentSharingLimit.maxValue = $currentLimit.maxValue
            }

            $valueObjectTypes = @{
                allowedAgentTypes = '#microsoft.graph.copilotPolicySettingAllowedAgentTypesValueObject'
                sharing           = '#microsoft.graph.copilotPolicySettingAgentSharingValueObject'
                userAccess        = '#microsoft.graph.copilotPolicySettingAgentUserAccessValueObject'
            }
            foreach ($settingName in $boundParameters.Keys)
            {
                Write-Verbose -Message "Updating the agent setting '$settingName'"
                $valueObject = $boundParameters.$settingName
                $valueObject.'@odata.type' = $valueObjectTypes.$settingName
                Update-MgBetaCopilotAdminPolicySetting -CopilotPolicySettingId "microsoft.agent.$($settingName.ToLowerInvariant())" `
                    -BodyParameter @{
                        valueObject = $valueObject
                    } `
                    -ErrorAction Stop | Out-Null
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

    [string] Export()
    {
        if ($this.RequiresPowerShellCore())
        {
            return [string] $this.InvokeInPowerShellCore('Export')
        }

        $ConnectionMode = $this.Connect('MicrosoftGraph')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        try
        {
            if ($null -ne $Global:M365DSCExportResourceInstancesCount)
            {
                $Global:M365DSCExportResourceInstancesCount++
            }

            $Params = @{
                IsSingleInstance = 'Yes'
            }
            $Results = $this.GetForExport($Params)

            if ($null -ne $Results.AllowedAgentTypes)
            {
                $Results.AllowedAgentTypes = Get-M365DSCDRGComplexTypeToString `
                    -ComplexObject $Results.AllowedAgentTypes `
                    -CIMInstanceName 'MSFT_MicrosoftGraphCopilotPolicySettingAllowedAgentTypesValueObject'
            }

            $complexMapping = @(
                @{
                    Name            = 'AgentSharingLimit'
                    CimInstanceName = 'MicrosoftGraphCopilotPolicySettingAgentSharingLimit'
                    IsRequired      = $false
                }
                @{
                    Name            = 'OrganizationWideSharingAssignment'
                    CimInstanceName = 'MicrosoftGraphCopilotPolicySettingUserAssignment'
                    IsRequired      = $false
                }
                @{
                    Name            = 'Members'
                    CimInstanceName = 'MicrosoftGraphCopilotPolicySettingAssignmentMember'
                    IsRequired      = $false
                }
            )
            if ($null -ne $Results.Sharing)
            {
                $Results.Sharing = Get-M365DSCDRGComplexTypeToString `
                    -ComplexObject $Results.Sharing `
                    -CIMInstanceName 'MSFT_MicrosoftGraphCopilotPolicySettingAgentSharingValueObject' `
                    -ComplexTypeMapping $complexMapping
            }
            if ($null -ne $Results.UserAccess)
            {
                $Results.UserAccess = Get-M365DSCDRGComplexTypeToString `
                    -ComplexObject $Results.UserAccess `
                    -CIMInstanceName 'MSFT_MicrosoftGraphCopilotPolicySettingAgentUserAccessValueObject' `
                    -ComplexTypeMapping $complexMapping
            }

            $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                -ConnectionMode $ConnectionMode `
                -ModulePath $this.GetModulePath() `
                -Results $Results `
                -Credential $this.Credential `
                -NoEscape @('AllowedAgentTypes', 'Sharing', 'UserAccess')
            Save-M365DSCPartialExport -Content $currentDSCBlock `
                -FileName $Global:PartialExportFileName
            Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite

            return $currentDSCBlock
        }
        catch
        {
            Write-M365DSCHost -Message $Global:M365DSCEmojiRedX

            $this.LogError($_, 'Error during Export:')

            throw
        }
    }

    hidden [System.Collections.Hashtable] GetValueObjects()
    {
        $batchRequests = @()
        foreach ($settingName in @('AllowedAgentTypes', 'Sharing', 'UserAccess'))
        {
            $batchRequests += @{
                id     = $settingName
                method = 'GET'
                url    = "/copilot/admin/policySettings/microsoft.agent.$($settingName.ToLowerInvariant())"
            }
        }
        $batchResponses = Invoke-M365DSCGraphBatchRequest -Requests $batchRequests

        $valueObjects = @{}
        foreach ($batchRequest in $batchRequests)
        {
            $response = $batchResponses | Where-Object -Property id -EQ $batchRequest.id
            if ($response.status -ne 200)
            {
                throw "Reading the agent setting '$($batchRequest.id)' failed with status '$($response.status)'. $($response.body.error.message)"
            }
            $valueObjects[$batchRequest.id] = $response.body.valueObject
        }
        return $valueObjects
    }

    hidden [System.Object[]] GetAssignmentMembers([System.Object[]] $Members)
    {
        $assignmentMembers = @()
        foreach ($member in $Members)
        {
            $assignmentMembers += @{
                DirectoryObjectId   = $member.directoryObjectId
                DirectoryObjectType = $member.directoryObjectType
            }
        }
        return $assignmentMembers
    }
}

class MSFT_MicrosoftGraphCopilotPolicySettingAllowedAgentTypesValueObject
{
    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether apps, agents, and plugins built by external publishers are allowed.')]
    [System.Nullable[System.Boolean]] $AreISVAppsAllowed

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether apps, agents, and plugins built by Microsoft are allowed.')]
    [System.Nullable[System.Boolean]] $AreMicrosoftAppsAllowed

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether only apps, agents, and plugins from certified external publishers are allowed when external publishers are enabled.')]
    [System.Nullable[System.Boolean]] $AreMicrosoftCertifiedThirdPartyAppsAllowed

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether apps, agents, and plugins built by the organization are allowed.')]
    [System.Nullable[System.Boolean]] $AreTenantScopedAppsAllowed
}

class MSFT_MicrosoftGraphCopilotPolicySettingAgentSharingLimit
{
    [DscProperty()]
    [System.ComponentModel.Description('Default value.')]
    [System.String] $Default
}

class MSFT_MicrosoftGraphCopilotPolicySettingAssignmentMember
{
    [DscProperty()]
    [System.ComponentModel.Description('Identifier of the assigned user or group.')]
    [System.String] $DirectoryObjectId

    [DscProperty()]
    [System.ComponentModel.Description('Directory object type of the assignment member.')]
    [ValidateSet('user', 'group', 'agentAppId', 'agentUser')]
    [System.String] $DirectoryObjectType
}

class MSFT_MicrosoftGraphCopilotPolicySettingUserAssignment
{
    [DscProperty()]
    [System.ComponentModel.Description('Users and groups explicitly included in the assignment.')]
    [MSFT_MicrosoftGraphCopilotPolicySettingAssignmentMember[]] $Members

    [DscProperty()]
    [System.ComponentModel.Description('Category that determines which users are assigned.')]
    [ValidateSet('everyone', 'noOne', 'specificUsers')]
    [System.String] $UserAssignmentCategory
}

class MSFT_MicrosoftGraphCopilotPolicySettingAgentSharingValueObject
{
    [DscProperty()]
    [System.ComponentModel.Description('Supported range and default for the per-user agent sharing limit.')]
    [MSFT_MicrosoftGraphCopilotPolicySettingAgentSharingLimit] $AgentSharingLimit

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether sharing agents with groups is enabled.')]
    [System.Nullable[System.Boolean]] $IsSharingWithGroupsEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the per-user agent sharing limit is enabled.')]
    [System.Nullable[System.Boolean]] $IsUserSharingLimitEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Assignment that identifies the users and groups that can share agents across the organization.')]
    [MSFT_MicrosoftGraphCopilotPolicySettingUserAssignment] $OrganizationWideSharingAssignment
}

class MSFT_MicrosoftGraphCopilotPolicySettingAgentUserAccessValueObject
{
    [DscProperty()]
    [System.ComponentModel.Description('Users and groups explicitly granted access.')]
    [MSFT_MicrosoftGraphCopilotPolicySettingAssignmentMember[]] $Members

    [DscProperty()]
    [System.ComponentModel.Description('Category that determines which users have access.')]
    [ValidateSet('everyone', 'noOne', 'specificUsers')]
    [System.String] $UserAssignmentCategory
}
