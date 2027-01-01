using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class IntuneDeviceCompliancePolicyAndroidOpenSourceProject : M365DSCIntuneResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('Represents the assignment to the Intune policy.')]
    [MSFT_DeviceManagementConfigurationPolicyAssignments[]] $Assignments

    [DscProperty()]
    [System.ComponentModel.Description('Admin provided description of the Device Configuration.')]
    [System.String] $Description

    [DscProperty(Key)]
    [System.ComponentModel.Description('Admin provided name of the device configuration.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for an entity. Read-only.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('Minimum Android security patch level.')]
    [System.String] $MinAndroidSecurityPatchLevel

    [DscProperty()]
    [System.ComponentModel.Description('Maximum Android version.')]
    [System.String] $OsMaximumVersion

    [DscProperty()]
    [System.ComponentModel.Description('Minimum Android version.')]
    [System.String] $OsMinimumVersion

    [DscProperty()]
    [System.ComponentModel.Description('Minimum password length. Valid values 4 to 16')]
    [System.Nullable[System.Int32]] $PasswordMinimumLength

    [DscProperty()]
    [System.ComponentModel.Description('Minutes of inactivity before a password is required. Valid values 1 to 8640')]
    [System.Nullable[System.Int32]] $PasswordMinutesOfInactivityBeforeLock

    [DscProperty()]
    [System.ComponentModel.Description('Require a password to unlock device.')]
    [System.Nullable[System.Boolean]] $PasswordRequired

    [DscProperty()]
    [System.ComponentModel.Description('Type of characters in password. Possible values are: deviceDefault, required, numeric, numericComplex, alphabetic, alphanumeric, alphanumericWithSymbols, lowSecurityBiometric, customPassword.')]
    [ValidateSet('deviceDefault', 'required', 'numeric', 'numericComplex', 'alphabetic', 'alphanumeric', 'alphanumericWithSymbols', 'lowSecurityBiometric', 'customPassword')]
    [System.String] $PasswordRequiredType

    [DscProperty()]
    [System.ComponentModel.Description('List of Scope Tags for this Entity instance.')]
    [System.String[]] $RoleScopeTagIds

    [DscProperty()]
    [System.ComponentModel.Description('The list of scheduled action per rule for this compliance policy. This is a required property when creating any individual per-platform compliance policies.')]
    [MSFT_ScheduledActionConfigurations[]] $ScheduledActionsForRule

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the device should not be rooted. When TRUE, if the device is detected as rooted it will be reported non-compliant. When FALSE, the device is not reported as non-compliant regardless of device rooted state. Default is FALSE.')]
    [System.Nullable[System.Boolean]] $SecurityBlockJailbrokenDevices

    [DscProperty()]
    [System.ComponentModel.Description('Require encryption on Android devices.')]
    [System.Nullable[System.Boolean]] $StorageRequireEncryption

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the policy should exist.')]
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

    [IntuneDeviceCompliancePolicyAndroidOpenSourceProject] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [IntuneDeviceCompliancePolicyAndroidOpenSourceProject]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Intune Device Compliance Policy for Android Open Source Project with DisplayName {$($this.DisplayName)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Id -ne $this.Id)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $getValue = $null
                if (-not [System.String]::IsNullOrEmpty($this.Id))
                {
                    $getValue = Get-MgBetaDeviceManagementDeviceCompliancePolicy -DeviceCompliancePolicyId $this.Id `
                        -ExpandProperty 'scheduledActionsForRule($expand=scheduledActionConfigurations)' `
                        -ErrorAction SilentlyContinue
                }

                if ($null -eq $getValue -and -not [System.String]::IsNullOrEmpty($this.DisplayName))
                {
                    $getValue = Get-MgBetaDeviceManagementDeviceCompliancePolicy `
                        -Filter "displayName eq '$($this.DisplayName -replace "'", "''")' and isof('microsoft.graph.aospDeviceOwnerCompliancePolicy')" `
                        -ExpandProperty 'scheduledActionsForRule($expand=scheduledActionConfigurations)' `
                        -ErrorAction SilentlyContinue | Select-Object -First 1
                }

                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the Intune Device Compliance Policy for Android Open Source Project with DisplayName {$($this.DisplayName)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Intune Device Compliance Policy for Android Open Source Project with DisplayName {$($this.DisplayName)}"

            $result = @{
                Description                           = $getValue.Description
                DisplayName                           = $getValue.DisplayName
                Id                                    = $getValue.Id
                MinAndroidSecurityPatchLevel          = $getValue.minAndroidSecurityPatchLevel
                OsMaximumVersion                      = $getValue.osMaximumVersion
                OsMinimumVersion                      = $getValue.osMinimumVersion
                PasswordMinimumLength                 = $getValue.passwordMinimumLength
                PasswordMinutesOfInactivityBeforeLock = $getValue.passwordMinutesOfInactivityBeforeLock
                PasswordRequired                      = $getValue.passwordRequired
                PasswordRequiredType                  = $getValue.passwordRequiredType
                RoleScopeTagIds                       = Resolve-M365DSCIntuneRoleScopeTagNames -CurrentValues $getValue.RoleScopeTagIds -DesiredValues $this.RoleScopeTagIds
                ScheduledActionsForRule               = Get-M365DSCIntuneScheduledAction -Policy $getValue
                SecurityBlockJailbrokenDevices        = $getValue.securityBlockJailbrokenDevices
                StorageRequireEncryption              = $getValue.storageRequireEncryption
                Ensure                                = 'Present'
            }

            $assignmentResult = Get-M365DSCIntuneAssignments -Instance $getValue -ScriptBlock {
                Get-MgBetaDeviceManagementDeviceCompliancePolicyAssignment -DeviceCompliancePolicyId $getValue.Id -ErrorAction SilentlyContinue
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

        Write-Verbose -Message "Setting configuration of the Intune Device Compliance Policy for Android Open Source Project with DisplayName {$($this.DisplayName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            $currentInstance = $this.Get().ToHashtable()

            $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

            if ($boundParameters.ContainsKey('RoleScopeTagIds'))
            {
                $boundParameters.RoleScopeTagIds = Resolve-M365DSCIntuneRoleScopeTagIds -RoleScopeTagIds $this.RoleScopeTagIds
            }

            $boundParameters = Rename-M365DSCCimInstanceParameter -Properties $boundParameters

            $scheduledActions = @()
            if ($this.Ensure -eq 'Present')
            {
                $scheduledActions = ConvertTo-M365DSCIntuneScheduledAction -ScheduledActions $boundParameters.ScheduledActionsForRule `
                    -AddBlockAction:($boundParameters.ScheduledActionsForRule.Count -eq 0)
            }

            $boundParameters.Remove('ScheduledActionsForRule') | Out-Null
            $boundParameters.Remove('Id') | Out-Null
            $boundParameters.Remove('Assignments') | Out-Null
            $boundParameters.Add('@odata.type', '#microsoft.graph.aospDeviceOwnerCompliancePolicy')

            if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating the Intune Device Compliance Policy for Android Open Source Project with DisplayName {$($this.DisplayName)}"

                $createParameters = $boundParameters
                $createParameters.scheduledActionsForRule = $scheduledActions

                $createdInstance = New-MgBetaDeviceManagementDeviceCompliancePolicy -BodyParameter $createParameters

                $assignmentsHash = ConvertTo-IntunePolicyAssignment -IncludeDeviceFilter:$true -Assignments $this.Assignments
                if ($createdInstance.Id)
                {
                    Update-DeviceConfigurationPolicyAssignment `
                        -DeviceConfigurationPolicyId $createdInstance.Id `
                        -Targets $assignmentsHash `
                        -Repository 'deviceManagement/deviceCompliancePolicies'
                }
            }
            elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Updating the Intune Device Compliance Policy for Android Open Source Project with DisplayName {$($this.DisplayName)}"

                $updateParameters = $boundParameters

                Update-MgBetaDeviceManagementDeviceCompliancePolicy -DeviceCompliancePolicyId $currentInstance.Id -BodyParameter $updateParameters | Out-Null

                if ($this.GetBoundParameters().ContainsKey('ScheduledActionsForRule'))
                {
                    Invoke-MgBetaScheduleDeviceManagementDeviceCompliancePolicyActionForRule `
                        -DeviceCompliancePolicyId $currentInstance.Id `
                        -DeviceComplianceScheduledActionForRules $scheduledActions
                }

                if ($this.GetBoundParameters().ContainsKey('Assignments'))
                {
                    $assignmentsHash = ConvertTo-IntunePolicyAssignment -IncludeDeviceFilter:$true -Assignments $this.Assignments
                    if ($currentInstance.Id)
                    {
                        Update-DeviceConfigurationPolicyAssignment `
                            -DeviceConfigurationPolicyId $currentInstance.Id `
                            -Targets $assignmentsHash `
                            -Repository 'deviceManagement/deviceCompliancePolicies'
                    }
                }
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing the Intune Device Compliance Policy for Android Open Source Project with DisplayName {$($this.DisplayName)}"

                Remove-MgBetaDeviceManagementDeviceCompliancePolicy -DeviceCompliancePolicyId $currentInstance.Id | Out-Null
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

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-M365DSCExportCachedCollection -Collection 'deviceCompliancePolicies' `
            -ODataType 'microsoft.graph.aospDeviceOwnerCompliancePolicy' `
            -Filter $this.Filter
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

class MSFT_ScheduledActionConfigurations
{
    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier of the action configuration.')]
    [System.String] $id

    [DscProperty()]
    [System.ComponentModel.Description('Number of hours to wait till the action will be enforced. Valid values 0 to 8760.')]
    [System.Nullable[System.UInt32]] $gracePeriodHours

    [DscProperty()]
    [System.ComponentModel.Description('The action to take.')]
    [ValidateSet('notification', 'block', 'retire', 'remoteLock', 'pushNotification')]
    [System.String] $actionType

    [DscProperty()]
    [System.ComponentModel.Description('The notification Message template to use.')]
    [System.String] $notificationTemplateId

    [DscProperty()]
    [System.ComponentModel.Description('A list of group IDs to specify who to CC this notification message to.')]
    [System.String[]] $notificationMessageCCList
}
