using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class IntuneMaintenanceWindowsPolicyWindows10 : M365DSCResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('Represents the assignment to the Intune policy.')]
    [MSFT_DeviceManagementConfigurationPolicyAssignments[]] $Assignments

    [DscProperty()]
    [System.ComponentModel.Description('Specify the day of the month on which the maintenance window runs when the monthly schedule type is day-based. Value must be between 1 and 28.')]
    [ValidateRange(1, 28)]
    [System.Nullable[System.Int32]] $DayOfMonth

    [DscProperty()]
    [System.ComponentModel.Description('Select the day of the week on which the maintenance window runs when the monthly schedule type is week-based (1: Sunday, 2: Monday, 3: Tuesday, 4: Wednesday, 5: Thursday, 6: Friday, 7: Saturday).')]
    [ValidateSet('1', '2', '3', '4', '5', '6', '7')]
    [System.Nullable[System.Int32]] $DayOfTheWeek

    [DscProperty()]
    [System.ComponentModel.Description('Policy description')]
    [System.String] $Description

    [DscProperty(Key)]
    [System.ComponentModel.Description('Policy name')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('Specify the duration of the maintenance window in hours. Value must be between 2 and 24 hours.')]
    [ValidateRange(2, 24)]
    [System.Nullable[System.Int32]] $Duration

    [DscProperty()]
    [System.ComponentModel.Description('Enable the maintenance window. The automatic update actions selected in UpdateAction can begin only during the window, and an action that begins during the window can continue after it ends (0: Off, 1: On).')]
    [ValidateSet('0', '1')]
    [System.Nullable[System.Int32]] $EnableMaintenanceWindows

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for an entity. Read-only.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('Select the type of monthly schedule for the maintenance window when the repeat schedule is monthly (1: DayBased, 2: WeekBased, 3: LastDayOfMonth).')]
    [ValidateSet('1', '2', '3')]
    [System.Nullable[System.Int32]] $MonthlyScheduleType

    [DscProperty()]
    [System.ComponentModel.Description('Select how often the maintenance window repeats. None configures a one-time window (1: None, 2: Daily, 3: Weekly, 4: Monthly).')]
    [ValidateSet('1', '2', '3', '4')]
    [System.Nullable[System.Int32]] $RepeatSchedule

    [DscProperty()]
    [System.ComponentModel.Description('List of Scope Tags for this Entity instance.')]
    [System.String[]] $RoleScopeTagIds

    [DscProperty()]
    [System.ComponentModel.Description('Specify the start date for the maintenance window in YYYY-MM-DD format. Windows uses this date only for a window that does not repeat. A repeating window starts on the earliest date that matches its schedule. Length must be between 10 and 10 characters.')]
    [ValidateLength(10, 10)]
    [System.String] $StartDate

    [DscProperty()]
    [System.ComponentModel.Description('Specify the start time for the maintenance window in HH:MM format (24-hour clock), in the local time of each device. Length must be between 5 and 5 characters.')]
    [ValidateLength(5, 5)]
    [System.String] $StartTime

    [DscProperty()]
    [System.ComponentModel.Description('Select the automatic update actions that can begin only during the maintenance window. Actions that are not selected follow the other applicable Windows Update policies (1: DownloadInstallRestart, 2: InstallRestart, 3: RestartOnly).')]
    [ValidateSet('1', '2', '3')]
    [System.Nullable[System.Int32]] $UpdateAction

    [DscProperty()]
    [System.ComponentModel.Description('Select the week of the month on which the maintenance window runs when the monthly schedule type is week-based (1: First, 2: Second, 3: Third, 4: Fourth, 5: Last).')]
    [ValidateSet('1', '2', '3', '4', '5')]
    [System.Nullable[System.Int32]] $WeekInMonth

    [DscProperty()]
    [System.ComponentModel.Description('Select one or more days of the week on which the maintenance window runs when the repeat schedule is weekly (1: Sunday, 2: Monday, 4: Tuesday, 8: Wednesday, 16: Thursday, 32: Friday, 64: Saturday).')]
    [ValidateSet('1', '2', '4', '8', '16', '32', '64')]
    [System.Int32[]] $WeeklyDaySelection

    [DscProperty()]
    [System.ComponentModel.Description('Select one or more workloads for the maintenance window (1: Updates).')]
    [ValidateSet('1')]
    [System.Int32[]] $WorkloadType

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the policy exists, absent ensures it is removed.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the Intune Admin')]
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

    # Export-only. Not part of the resource schema.
    [System.String] $Filter

    [IntuneMaintenanceWindowsPolicyWindows10] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [IntuneMaintenanceWindowsPolicyWindows10]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Intune Maintenance Windows Policy for Windows10 with Id {$($this.Id)} and DisplayName {$($this.DisplayName)}"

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
                    Write-Verbose -Message "Could not find an Intune Maintenance Windows Policy for Windows10 with Id {$($this.Id)}"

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
                    Write-Verbose -Message "Could not find an Intune Maintenance Windows Policy for Windows10 with Name {$($this.DisplayName)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
                $settings = $getValue.settings
            }

            $resolvedId = $getValue.Id
            Write-Verbose -Message "An Intune Maintenance Windows Policy for Windows10 with Id {$resolvedId} and Name {$($this.DisplayName)} was found"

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

            $result = @{
                Description     = $getValue.Description
                DisplayName     = $getValue.Name
                RoleScopeTagIds = Resolve-M365DSCIntuneRoleScopeTagNames -CurrentValues $getValue.RoleScopeTagIds -DesiredValues $this.RoleScopeTagIds
                Id              = $getValue.Id
                Ensure          = 'Present'
            }
            $result += $policySettings

            $assignmentsValues = Get-M365DSCIntuneExpandedAssignments -Instance $getValue
            if ($null -eq $assignmentsValues)
            {
                $assignmentsValues = Get-MgBetaDeviceManagementConfigurationPolicyAssignment -DeviceManagementConfigurationPolicyId $resolvedId -ErrorAction SilentlyContinue
            }
            $assignmentResult = @()
            if ($null -ne $assignmentsValues -and $assignmentsValues.Count -gt 0)
            {
                $assignmentResult += ConvertFrom-IntunePolicyAssignment -Assignments $assignmentsValues -IncludeDeviceFilter $true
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

        Write-Verbose -Message "Setting configuration of the Intune Maintenance Windows Policy for Windows10 with Name {$($this.DisplayName)}"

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

            $templateReferenceId = '376dba80-ed56-46a7-9975-a655e95ff24c_1'
            $platforms = 'windows10'
            $technologies = 'mdm'

            if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating an Intune Maintenance Windows Policy for Windows10 with Name {$($this.DisplayName)}"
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
                Write-Verbose -Message "Updating the Intune Maintenance Windows Policy for Windows10 with Id {$($currentInstance.Id)}"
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
                Write-Verbose -Message "Removing the Intune Maintenance Windows Policy for Windows10 with Id {$($currentInstance.Id)}"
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
            $policyTemplateID = '376dba80-ed56-46a7-9975-a655e95ff24c_1'
            $baseFilter = "templateReference/templateId eq '$policyTemplateID'"
            $mergedFilter = $baseFilter
            if (-not [System.String]::IsNullOrEmpty($this.Filter))
            {
                $mergedFilter = "($($this.Filter)) and ($baseFilter)"
            }
            [array] $exportedInstances = Get-M365DSCExportCachedConfigurationPolicies `
                -TemplateId $policyTemplateID `
                -Filter $mergedFilter

            $dscContent = [System.Text.StringBuilder]::new()
            $i = 1

            if ($exportedInstances.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }

            foreach ($config in $exportedInstances)
            {
                if ($null -ne $Global:M365DSCExportResourceInstancesCount)
                {
                    $Global:M365DSCExportResourceInstancesCount++
                }

                $displayedKey = $config.Id
                if (-not [System.String]::IsNullOrEmpty($config.Name))
                {
                    $displayedKey = $config.Name
                }
                Write-M365DSCHost -Message "    |---[$i/$($exportedInstances.Count)] $displayedKey" -DeferWrite

                $Params = @{
                    Id          = $config.Id
                    DisplayName = $config.Name
                }

                $this.ExportedInstance = $config
                $Results = $this.GetForExport($Params)

                if ($Results.Assignments)
                {
                    $complexTypeStringResult = Get-M365DSCDRGComplexTypeToString -ComplexObject $Results.Assignments -CIMInstanceName DeviceManagementConfigurationPolicyAssignments
                    if ($complexTypeStringResult)
                    {
                        $Results.Assignments = $complexTypeStringResult
                    }
                    else
                    {
                        $Results.Remove('Assignments') | Out-Null
                    }
                }

                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential `
                    -NoEscape @('Assignments') `
                    -RawResults $this.RawExportResults
                [void]$dscContent.Append($currentDSCBlock)
                Save-M365DSCPartialExport -Content $currentDSCBlock `
                    -FileName $Global:PartialExportFileName

                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
                $i++
            }

            return $dscContent.ToString()
        }
        catch
        {
            Write-M365DSCHost -Message $Global:M365DSCEmojiRedX

            $this.LogError($_, 'Error during Export:')

            throw
        }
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
