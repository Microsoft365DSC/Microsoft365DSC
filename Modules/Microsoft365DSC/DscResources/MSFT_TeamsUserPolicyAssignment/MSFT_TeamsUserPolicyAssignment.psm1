using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class TeamsUserPolicyAssignment : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('User Principal Name of the user representing the policy assignments.')]
    [System.String] $User

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Calling Line Policy.')]
    [System.String] $CallingLineIdentity

    [DscProperty()]
    [System.ComponentModel.Description('Name of the External Access Policy.')]
    [System.String] $ExternalAccessPolicy

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Online Voicemail Policy.')]
    [System.String] $OnlineVoicemailPolicy

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Online VOice Routing Policy.')]
    [System.String] $OnlineVoiceRoutingPolicy

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Teams App Permission Policy.')]
    [System.String] $TeamsAppPermissionPolicy

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Teams App Setup Policy.')]
    [System.String] $TeamsAppSetupPolicy

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Teams Audio Conferencing Policy.')]
    [System.String] $TeamsAudioConferencingPolicy

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Teams Call Hold Policy.')]
    [System.String] $TeamsCallHoldPolicy

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Teams Calling Policy.')]
    [System.String] $TeamsCallingPolicy

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Teams Call Park Policy.')]
    [System.String] $TeamsCallParkPolicy

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Teams Channel Policy.')]
    [System.String] $TeamsChannelsPolicy

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Teams Emergency Calling Policy.')]
    [System.String] $TeamsEmergencyCallingPolicy

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Teams Emergency Call Routing Policy.')]
    [System.String] $TeamsEmergencyCallRoutingPolicy

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Teams Enhanced Encryption Policy.')]
    [System.String] $TeamsEnhancedEncryptionPolicy

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Teams Events Policy.')]
    [System.String] $TeamsEventsPolicy

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Teams Meeting Broadcast Policy.')]
    [System.String] $TeamsMeetingBroadcastPolicy

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Teams Meeting Policy.')]
    [System.String] $TeamsMeetingPolicy

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Teams Messaging Policy.')]
    [System.String] $TeamsMessagingPolicy

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Teams Mobility Policy.')]
    [System.String] $TeamsMobilityPolicy

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Teams Personal Attendant Policy.')]
    [System.String] $TeamsPersonalAttendantPolicy

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Teams Update Management Policy.')]
    [System.String] $TeamsUpdateManagementPolicy

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Teams Upgrade Policy.')]
    [System.String] $TeamsUpgradePolicy

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Tenant Dial Plan Policy.')]
    [System.String] $TenantDialPlan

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

    [TeamsUserPolicyAssignment] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [TeamsUserPolicyAssignment]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Teams User Policy Assignment with User {$($this.User)}"

        try
        {
            if (-not $this.ResourceCache['exportMode'])
            {
                $null = $this.Connect('MicrosoftTeams')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')
            }

            $assignment = $null
            $allAssignments = $this.ResourceCache['PolicyAssignments']
            if ($null -ne $allAssignments -and $allAssignments.ContainsKey($this.User))
            {
                $assignment = $allAssignments[$this.User]
            }
            else
            {
                try
                {
                    $assignment = Invoke-M365DSCCommand -ScriptBlock { Get-CsUserPolicyAssignment -Identity $this.User -ErrorAction Stop }
                }
                catch
                {
                    if (-not (Test-M365DSCNotFoundError -ErrorRecord $_))
                    {
                        throw
                    }

                    Write-Verbose -Message "Could not find the Teams User Policy Assignment with User {$($this.User)}"
                    return $this.AsResult($null)
                }
            }

            if ($assignment.Count -eq 0 -and $this.ResourceCache['exportMode'])
            {
                Write-Verbose -Message "User {$($this.User)} has no Teams User Policy Assignment to export"
                return $this.AsResult($null)
            }

            Write-Verbose -Message "Found the Teams User Policy Assignment with User {$($this.User)}"
            $result = @{
                User = $this.User
            }
            foreach ($policyType in $this.GetPolicyTypes().Keys)
            {
                $assignedPolicyName = ($assignment | Where-Object -Property PolicyType -EQ $policyType).PolicyName
                if ([System.String]::IsNullOrEmpty($assignedPolicyName))
                {
                    $assignedPolicyName = 'Global'
                }
                $result.Add($policyType, $assignedPolicyName)
            }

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

        Write-Verbose -Message "Setting configuration of the Teams User Policy Assignment with User {$($this.User)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()
        try
        {
            foreach ($policyType in $this.GetPolicyTypes().GetEnumerator())
            {
                $policyName = $this.($policyType.Key)
                if ($null -eq $policyName -or $policyName -eq $currentInstance.($policyType.Key))
                {
                    continue
                }

                $command, $policyDescription = $policyType.Value
                Write-Verbose -Message "Assigning the $policyDescription {$policyName} to user {$($this.User)}"
                if ($policyName -eq 'Global')
                {
                    $policyName = $null
                }
                & $command -Identity $this.User -PolicyName $policyName | Out-Null
            }
        }
        catch
        {
            Write-Verbose -Message "Error: $($_.Exception.Message)"
            $this.LogError($_, "Error while setting Policy Assignment for User {$($this.User)}")
            throw $_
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

        $ConnectionMode = $this.Connect('MicrosoftTeams')
        $ConnectionMode = $this.Connect('MicrosoftGraph')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        try
        {
            $filterSplat = @{}
            if (-not [System.String]::IsNullOrEmpty($this.Filter))
            {
                $filterSplat.Add('Filter', $this.Filter)
            }
            [array]$users = Get-MgUser -All @filterSplat
            if ($users.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }
            $dscContent = [System.Text.StringBuilder]::new()
            $j = 1
            $totalCount = $users.Length
            $this.ResourceCache['exportMode'] = $true
            $this.ResourceCache['PolicyAssignments'] = $this.GetAllPolicyAssignments()
            foreach ($user in $users)
            {
                if ($null -eq $totalCount)
                {
                    $totalCount = 1
                }
                Write-M365DSCHost -Message "    |---[$j/$totalCount] Policy Assignment(s) for user {$($user.UserPrincipalName)}" -DeferWrite
                $getParams = @{
                    User = $user.UserPrincipalName
                }
                $results = $this.GetForExport($getParams)

                if ($null -ne $results -and -not [System.String]::IsNullOrEmpty($results.User))
                {
                    $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                        -ConnectionMode $ConnectionMode `
                        -ModulePath $this.GetModulePath() `
                        -Results $Results `
                        -Credential $this.Credential `
                        -RawResults $this.RawExportResults
                    [void]$dscContent.Append($currentDSCBlock)
                    Save-M365DSCPartialExport -Content $currentDSCBlock `
                        -FileName $Global:PartialExportFileName
                }
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite

                $j++
            }
            return $dscContent.ToString()
        }
        catch
        {
            $this.LogError($_, 'Error during Export:')

            throw
        }
    }

    # Returns the policy assignments of all users by user principal name.
    # Leaves out users with an unknown policy type and returns an empty dictionary when the list is not available.
    hidden [System.Collections.Generic.Dictionary[System.String, System.Object[]]] GetAllPolicyAssignments()
    {
        $allAssignments = [System.Collections.Generic.Dictionary[System.String, System.Object[]]]::new([System.StringComparer]::OrdinalIgnoreCase)
        $grantedPermissions = (Get-MgContext).Scopes
        if ($grantedPermissions.Count -gt 0 -and 'TeamsUserConfiguration.Read.All' -notin $grantedPermissions)
        {
            Write-Verbose -Message 'The permission {TeamsUserConfiguration.Read.All} is not granted. Reading the policy assignments for each user.'
            return $allAssignments
        }

        $userConfigurations = @()
        try
        {
            $userConfigurations = Get-M365DSCRawGraphCollection -Uri '/v1.0/admin/teams/userConfigurations' `
                -Property @('userPrincipalName', 'effectivePolicyAssignments')
        }
        catch
        {
            Write-Verbose -Message "Could not read the policy assignments of all users, reading them for each user instead: $($_.Exception.Message)"
        }

        $knownPolicyTypes = @($this.GetPolicyTypes().Keys)
        foreach ($userConfiguration in $userConfigurations)
        {
            $assignments = @()
            foreach ($effectiveAssignment in $userConfiguration.effectivePolicyAssignments)
            {
                $assignments += [PSCustomObject]@{
                    PolicyType = $effectiveAssignment.policyType
                    PolicyName = $effectiveAssignment.policyAssignment.displayName
                }
            }

            $unknownAssignments = @($assignments | Where-Object -Property PolicyType -NotIn -Value $knownPolicyTypes)
            $hasUserName = -not [System.String]::IsNullOrEmpty($userConfiguration.userPrincipalName)
            if ($hasUserName -and $unknownAssignments.Count -eq 0)
            {
                $allAssignments[$userConfiguration.userPrincipalName] = $assignments
            }
        }

        return $allAssignments
    }

    # Returns the policy types in the order of assignment, each with its cmdlet and the name for the verbose output.
    hidden [System.Collections.Specialized.OrderedDictionary] GetPolicyTypes()
    {
        return [ordered]@{
            CallingLineIdentity             = @('Grant-CsCallingLineIdentity', 'Call Line Identity Policy')
            ExternalAccessPolicy            = @('Grant-CsExternalAccessPolicy', 'External Access Policy')
            OnlineVoicemailPolicy           = @('Grant-CsOnlineVoicemailPolicy', 'Online Voicemail Policy')
            OnlineVoiceRoutingPolicy        = @('Grant-CsOnlineVoiceRoutingPolicy', 'Online Voice Routing Policy')
            TeamsAppPermissionPolicy        = @('Grant-CsTeamsAppPermissionPolicy', 'Apps Permission Policy')
            TeamsAppSetupPolicy             = @('Grant-CsTeamsAppSetupPolicy', 'Apps Setup Policy')
            TeamsAudioConferencingPolicy    = @('Grant-CsTeamsAudioConferencingPolicy', 'Audio Conferencing Policy')
            TeamsCallHoldPolicy             = @('Grant-CsTeamsCallHoldPolicy', 'Call Hold Policy')
            TeamsCallingPolicy              = @('Grant-CsTeamsCallingPolicy', 'Calling Policy')
            TeamsCallParkPolicy             = @('Grant-CsTeamsCallParkPolicy', 'Call Park Policy')
            TeamsChannelsPolicy             = @('Grant-CsTeamsChannelsPolicy', 'Channels Policy')
            TeamsEmergencyCallingPolicy     = @('Grant-CsTeamsEmergencyCallingPolicy', 'Emergency Calling Policy')
            TeamsEmergencyCallRoutingPolicy = @('Grant-CsTeamsEmergencyCallRoutingPolicy', 'Emergency Call Routing Policy')
            TeamsEnhancedEncryptionPolicy   = @('Grant-CsTeamsEnhancedEncryptionPolicy', 'Enhanced Encryption Policy')
            TeamsEventsPolicy               = @('Grant-CsTeamsEventsPolicy', 'Events Policy')
            TeamsMeetingBroadcastPolicy     = @('Grant-CsTeamsMeetingBroadcastPolicy', 'Meeting Broadcast Policy')
            TeamsMeetingPolicy              = @('Grant-CsTeamsMeetingPolicy', 'Meeting Policy')
            TeamsMessagingPolicy            = @('Grant-CsTeamsMessagingPolicy', 'Messaging Policy')
            TeamsMobilityPolicy             = @('Grant-CsTeamsMobilityPolicy', 'Mobility Policy')
            TeamsPersonalAttendantPolicy    = @('Grant-CsTeamsPersonalAttendantPolicy', 'Personal Attendant Policy')
            TeamsUpdateManagementPolicy     = @('Grant-CsTeamsUpdateManagementPolicy', 'Update Management Policy')
            TeamsUpgradePolicy              = @('Grant-CsTeamsUpgradePolicy', 'Upgrade Policy')
            TenantDialPlan                  = @('Grant-CsTenantDialPlan', 'Tenant Dial Plan')
        }
    }
}
