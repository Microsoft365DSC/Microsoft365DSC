using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADGroupAssignmentSchedule : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The user principal name of the user, or the display name of the group or service principal, whose membership or ownership assignment is granted through PIM for Groups.')]
    [System.String] $Principal

    [DscProperty(Key)]
    [System.ComponentModel.Description('The identifier of the membership or ownership assignment to the group that is governed by PIM. Required. The possible values are: owner, member. Supports $filter (eq).')]
    [ValidateSet('owner', 'member')]
    [System.String] $AccessId

    [DscProperty(Key)]
    [System.ComponentModel.Description('The display name of the group representing the scope of the membership or ownership assignment through PIM for Groups.')]
    [System.String] $GroupDisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The type of the principal. The possible values are: user, group, servicePrincipal.')]
    [ValidateSet('user', 'group', 'servicePrincipal')]
    [System.String] $PrincipalType

    [DscProperty()]
    [System.ComponentModel.Description('Represents the period of the access assignment or eligibility. The scheduleInfo can represent a single occurrence or multiple recurring instances. Required.')]
    [MSFT_MicrosoftGraphRequestSchedule1] $ScheduleInfo

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the schedule should exist.')]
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

    [AADGroupAssignmentSchedule] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADGroupAssignmentSchedule]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Entra ID Group Assignment Schedule with Principal {$($this.Principal)}, AccessId {$($this.AccessId)} and GroupDisplayName {$($this.GroupDisplayName)}"

        try
        {
            $exportKey = @{}
            if ($this.ExportedInstance)
            {
                $exportKey = $this.GetExportKey($this.ExportedInstance)
            }

            if ($exportKey.Principal -ne $this.Principal -or $exportKey.AccessId -ne $this.AccessId -or $exportKey.GroupDisplayName -ne $this.GroupDisplayName)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $principalTypes = @('User', 'Group', 'ServicePrincipal')
                if (-not [System.String]::IsNullOrEmpty($this.PrincipalType))
                {
                    $principalTypes = @($this.PrincipalType)
                }
                $groupId = Get-M365DSCGroupIdByDisplayName -GroupDisplayName $this.GroupDisplayName
                $principalId = (Get-M365DSCPrincipalByName -Name $this.Principal -Type $principalTypes).Id

                $schedules = @()
                if (-not [System.String]::IsNullOrEmpty($groupId) -and -not [System.String]::IsNullOrEmpty($principalId))
                {
                    # Graph does not return an active assignment of a group when the filter contains the principal.
                    $schedules = Get-MgBetaIdentityGovernancePrivilegedAccessGroupAssignmentSchedule -All `
                        -Filter "groupId eq '$groupId' and createdUsing ne null" `
                        -ExpandProperty 'principal' `
                        -ErrorAction Stop |
                        Where-Object -FilterScript { $_.principalId -eq $principalId -and $_.accessId -eq $this.AccessId -and $_.assignmentType -eq 'assigned' } |
                        Sort-Object -Property { $_.scheduleInfo.startDateTime }
                }
                $getValue = $schedules | Select-Object -First 1

                $this.ResourceCache['GroupId'] = $groupId
                $this.ResourceCache['PrincipalId'] = $principalId
                $this.ResourceCache['PendingSchedules'] = @($schedules | Where-Object -Property status -EQ 'Granted')
                $this.ResourceCache['IsPending'] = $getValue.status -eq 'Granted'

                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the Entra ID Group Assignment Schedule with Principal {$($this.Principal)}, AccessId {$($this.AccessId)} and GroupDisplayName {$($this.GroupDisplayName)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Entra ID Group Assignment Schedule with Principal {$($this.Principal)}, AccessId {$($this.AccessId)} and GroupDisplayName {$($this.GroupDisplayName)}"

            $complexScheduleInfo = $this.GetComplexValue($getValue, 'ScheduleInfo')
            $complexScheduleInfo.StartDateTime = [M365DSCResourceBase]::FormatDateTime($complexScheduleInfo.StartDateTime)
            if ($null -ne $complexScheduleInfo.Expiration.EndDateTime)
            {
                $complexScheduleInfo.Expiration.EndDateTime = [M365DSCResourceBase]::FormatDateTime($complexScheduleInfo.Expiration.EndDateTime)
            }

            $result = @{
                Principal        = $this.Principal
                AccessId         = $getValue.accessId
                GroupDisplayName = $this.GroupDisplayName
                PrincipalType    = $getValue.principal.'@odata.type'.Split('.')[-1]
                ScheduleInfo     = $complexScheduleInfo
                Ensure           = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Entra ID Group Assignment Schedule with Principal {$($this.Principal)}, AccessId {$($this.AccessId)} and GroupDisplayName {$($this.GroupDisplayName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            $currentInstance = $this.Get().ToHashtable()

            if ($this.TestEndedSchedule($currentInstance))
            {
                return
            }

            $requestParameters = @{
                accessId      = $this.AccessId
                groupId       = $this.ResourceCache['GroupId']
                principalId   = $this.ResourceCache['PrincipalId']
                justification = 'Request by Microsoft365DSC'
            }

            if ($this.Ensure -eq 'Present')
            {
                if ([System.String]::IsNullOrEmpty($requestParameters.groupId))
                {
                    throw "Could not resolve the group {$($this.GroupDisplayName)}."
                }
                if ([System.String]::IsNullOrEmpty($requestParameters.principalId))
                {
                    throw "Could not resolve the principal {$($this.Principal)}."
                }

                $boundParameters = Rename-M365DSCCimInstanceParameter -Properties $this.GetBoundParameters()
                $requestParameters.scheduleInfo = $boundParameters.scheduleInfo
                if ($this.ResourceCache['IsPending'] -and [System.String]::IsNullOrEmpty($this.ScheduleInfo.StartDateTime))
                {
                    $requestParameters.scheduleInfo.startDateTime = $currentInstance.ScheduleInfo.StartDateTime
                }
            }

            # The service doesn't allow a new request for a user while a schedule that starts in the future exists.
            foreach ($pendingSchedule in $this.ResourceCache['PendingSchedules'])
            {
                Write-Verbose -Message "Canceling the pending request of the Entra ID Group Assignment Schedule with Principal {$($this.Principal)}, AccessId {$($this.AccessId)} and GroupDisplayName {$($this.GroupDisplayName)}"

                Stop-MgBetaIdentityGovernancePrivilegedAccessGroupAssignmentScheduleRequest -PrivilegedAccessGroupAssignmentScheduleRequestId $pendingSchedule.createdUsing | Out-Null
            }

            if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
            {
                if ([M365DSCResourceBase]::TestDurationWithoutStart($this.ScheduleInfo))
                {
                    Write-Warning -Message "The group assignment schedule for principal {$($this.Principal)} in group {$($this.GroupDisplayName)} has a duration without a start date. It is created again each time it ends and the tenant no longer lists it. Set ScheduleInfo.StartDateTime to keep it ended."
                }

                Write-Verbose -Message "Creating the Entra ID Group Assignment Schedule with Principal {$($this.Principal)}, AccessId {$($this.AccessId)} and GroupDisplayName {$($this.GroupDisplayName)}"

                $requestParameters.action = 'adminAssign'
                New-MgBetaIdentityGovernancePrivilegedAccessGroupAssignmentScheduleRequest -BodyParameter $requestParameters | Out-Null
            }
            elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Updating the Entra ID Group Assignment Schedule with Principal {$($this.Principal)}, AccessId {$($this.AccessId)} and GroupDisplayName {$($this.GroupDisplayName)}"

                $requestParameters.action = 'adminUpdate'
                if ($this.ResourceCache['IsPending'])
                {
                    $requestParameters.action = 'adminAssign'
                }

                try
                {
                    New-MgBetaIdentityGovernancePrivilegedAccessGroupAssignmentScheduleRequest -BodyParameter $requestParameters | Out-Null
                }
                catch
                {
                    if ($this.ResourceCache['PendingSchedules'].Count -eq 0)
                    {
                        throw
                    }
                    throw "The planned assignment of the principal {$($this.Principal)} in the group {$($this.GroupDisplayName)} was canceled, but the new request failed: $($_.Exception.Message)"
                }
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present' -and -not $this.ResourceCache['IsPending'])
            {
                Write-Verbose -Message "Removing the Entra ID Group Assignment Schedule with Principal {$($this.Principal)}, AccessId {$($this.AccessId)} and GroupDisplayName {$($this.GroupDisplayName)}"

                $requestParameters.action = 'adminRemove'
                New-MgBetaIdentityGovernancePrivilegedAccessGroupAssignmentScheduleRequest -BodyParameter $requestParameters | Out-Null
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
        if ($this.TestEndedSchedule())
        {
            return $true
        }

        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.String] GetWorkload()
    {
        return 'MicrosoftGraph'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        $batchRequests = @()
        foreach ($group in (Get-M365DSCExportCachedCollection -Collection 'pimGroups'))
        {
            $groupFilter = $this.GetMergedFilter("groupId eq '$($group.Id)' and createdUsing ne null")
            $batchRequests += @{
                id     = $group.Id
                method = 'GET'
                url    = "/identityGovernance/privilegedAccess/group/assignmentSchedules?`$expand=principal,group&`$filter=$groupFilter"
            }
        }

        $schedules = (Invoke-M365DSCGraphBatchRequest -Requests $batchRequests).body.value |
            Where-Object -FilterScript { $_.assignmentType -eq 'assigned' -and $null -ne $_.principal } |
            Sort-Object -Property { $_.scheduleInfo.startDateTime }

        return @(($schedules | Group-Object -Property { "$($_.groupId)_$($_.accessId)_$($_.principalId)" }) | ForEach-Object -Process { $_.Group[0] })
    }

    hidden [System.Collections.Hashtable] GetExportKey([System.Object] $Instance)
    {
        $principalName = $Instance.principal.displayName
        if ($Instance.principal.'@odata.type' -eq '#microsoft.graph.user')
        {
            $principalName = $Instance.principal.userPrincipalName
        }

        return @{
            Principal        = $principalName
            AccessId         = $Instance.accessId
            GroupDisplayName = $Instance.group.displayName
        }
    }

    [System.Collections.Hashtable] GetCompareParameters()
    {
        return @{
            CompareRules = @(
                @{ Type = 'IgnoreWhenPast'; Path = 'ScheduleInfo.StartDateTime' }
                @{ Type = 'SameInstant'; Path = 'ScheduleInfo.StartDateTime' }
                @{ Type = 'SameInstant'; Path = 'ScheduleInfo.Expiration.EndDateTime' }
                @{ Type = 'DurationMatchesEnd'; Expiration = 'ScheduleInfo.Expiration'; Start = 'ScheduleInfo.StartDateTime' }
                @{ Type = 'IgnoreWhenOnlyCurrent'; When = @{ Property = 'ScheduleInfo.Expiration.Type'; In = @('afterDateTime', 'afterDuration') } }
                @{ Type = 'IgnoreEndedWhenOnlyDesired'; Expiration = 'ScheduleInfo.Expiration'; Start = 'ScheduleInfo.StartDateTime' }
            )
        }
    }
}

class MSFT_MicrosoftGraphExpirationPattern
{
    [DscProperty()]
    [System.ComponentModel.Description('The requestor''s desired duration of access represented in ISO 8601 format for durations. For example, PT3H refers to three hours.  If specified in a request, endDateTime should not be present and the type property should be set to afterDuration.')]
    [System.String] $Duration

    [DscProperty()]
    [System.ComponentModel.Description('Timestamp of date and time information using ISO 8601 format and is always in UTC time. For example, midnight UTC on Jan 1, 2014 is 2014-01-01T00:00:00Z.')]
    [System.String] $EndDateTime

    [DscProperty()]
    [System.ComponentModel.Description('The requestor''s desired expiration pattern type. The possible values are: notSpecified, noExpiration, afterDateTime, afterDuration.')]
    [ValidateSet('notSpecified', 'noExpiration', 'afterDateTime', 'afterDuration')]
    [System.String] $Type
}

class MSFT_MicrosoftGraphRequestSchedule1
{
    [DscProperty()]
    [System.ComponentModel.Description('In entitlement management, when the access should expire.')]
    [MSFT_MicrosoftGraphExpirationPattern] $Expiration

    [DscProperty()]
    [System.ComponentModel.Description('The Timestamp type represents date and time information using ISO 8601 format and is always in UTC time. For example, midnight UTC on Jan 1, 2014 is 2014-01-01T00:00:00Z. In PIM, when the eligible or active assignment becomes active.')]
    [System.String] $StartDateTime
}
