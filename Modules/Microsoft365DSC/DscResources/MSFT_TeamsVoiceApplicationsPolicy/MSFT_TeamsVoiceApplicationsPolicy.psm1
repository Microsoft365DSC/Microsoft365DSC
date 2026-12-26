using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class TeamsVoiceApplicationsPolicy : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Identity of the voice applications policy.')]
    [System.String] $Identity

    [DscProperty()]
    [System.ComponentModel.Description('Enables administrators to provide explanatory text about the policy. For example, the Description might indicate the users the policy should be assigned to.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('When set to True, users affected by the policy are allowed to change the auto attendant''s business hours greeting.')]
    [System.Nullable[System.Boolean]] $AllowAutoAttendantBusinessHoursGreetingChange

    [DscProperty()]
    [System.ComponentModel.Description('When set to True, users affected by the policy are allowed to change the auto attendant''s after-hours greeting.')]
    [System.Nullable[System.Boolean]] $AllowAutoAttendantAfterHoursGreetingChange

    [DscProperty()]
    [System.ComponentModel.Description('When set to True, users affected by the policy are allowed to change the auto attendant''s holiday greeting.')]
    [System.Nullable[System.Boolean]] $AllowAutoAttendantHolidayGreetingChange

    [DscProperty()]
    [System.ComponentModel.Description('When set to True, users affected by the policy are allowed to change the auto attendant''s business hours schedule.')]
    [System.Nullable[System.Boolean]] $AllowAutoAttendantBusinessHoursChange

    [DscProperty()]
    [System.ComponentModel.Description('When set to True, users affected by the policy are allowed to change the auto attendant''s time zone. This feature is not currently available to authorized users.')]
    [System.Nullable[System.Boolean]] $AllowAutoAttendantTimeZoneChange

    [DscProperty()]
    [System.ComponentModel.Description('When set to True, users affected by the policy are allowed to change the auto attendant''s language. This feature is not currently available to authorized users.')]
    [System.Nullable[System.Boolean]] $AllowAutoAttendantLanguageChange

    [DscProperty()]
    [System.ComponentModel.Description('When set to True, users affected by the policy are allowed to change the auto attendant''s holiday schedules.')]
    [System.Nullable[System.Boolean]] $AllowAutoAttendantHolidaysChange

    [DscProperty()]
    [System.ComponentModel.Description('When set to True, users affected by the policy are allowed to change the auto attendant''s business hours call flow.')]
    [System.Nullable[System.Boolean]] $AllowAutoAttendantBusinessHoursRoutingChange

    [DscProperty()]
    [System.ComponentModel.Description('When set to True, users affected by the policy are allowed to change the auto attendant''s after-hours call flow.')]
    [System.Nullable[System.Boolean]] $AllowAutoAttendantAfterHoursRoutingChange

    [DscProperty()]
    [System.ComponentModel.Description('When set to True, users affected by the policy are allowed to change the auto attendant''s holiday call flows.')]
    [System.Nullable[System.Boolean]] $AllowAutoAttendantHolidayRoutingChange

    [DscProperty()]
    [System.ComponentModel.Description('When set to True, users affected by the policy are allowed to change the call queue''s welcome greeting.')]
    [System.Nullable[System.Boolean]] $AllowCallQueueWelcomeGreetingChange

    [DscProperty()]
    [System.ComponentModel.Description('When set to True, users affected by the policy are allowed to change the call queue''s music on hold.')]
    [System.Nullable[System.Boolean]] $AllowCallQueueMusicOnHoldChange

    [DscProperty()]
    [System.ComponentModel.Description('When set to True, users affected by the policy are allowed to change the call queue''s overflow shared voicemail greeting.')]
    [System.Nullable[System.Boolean]] $AllowCallQueueOverflowSharedVoicemailGreetingChange

    [DscProperty()]
    [System.ComponentModel.Description('When set to True, users affected by the policy are allowed to change the call queue''s timeout shared voicemail greeting.')]
    [System.Nullable[System.Boolean]] $AllowCallQueueTimeoutSharedVoicemailGreetingChange

    [DscProperty()]
    [System.ComponentModel.Description('When set to True, users affected by the policy are allowed to change the call queue opt-out setting that allows agents to opt out of receiving calls.')]
    [System.Nullable[System.Boolean]] $AllowCallQueueOptOutChange

    [DscProperty()]
    [System.ComponentModel.Description('When set to True, users affected by the policy are allowed to change an agent''s opt-in status in the call queue.')]
    [System.Nullable[System.Boolean]] $AllowCallQueueAgentOptChange

    [DscProperty()]
    [System.ComponentModel.Description('When set to True, users affected by the policy are allowed to change the call queue''s users.')]
    [System.Nullable[System.Boolean]] $AllowCallQueueMembershipChange

    [DscProperty()]
    [System.ComponentModel.Description('When set to True, users affected by the policy are allowed to change the call queue''s routing method.')]
    [System.Nullable[System.Boolean]] $AllowCallQueueRoutingMethodChange

    [DscProperty()]
    [System.ComponentModel.Description('When set to True, users affected by the policy are allowed to change the call queue''s presence-based routing option.')]
    [System.Nullable[System.Boolean]] $AllowCallQueuePresenceBasedRoutingChange

    [DscProperty()]
    [System.ComponentModel.Description('When set to True, users affected by the policy are allowed to change the call queue''s language. This feature is not currently available to authorized users.')]
    [System.Nullable[System.Boolean]] $AllowCallQueueLanguageChange

    [DscProperty()]
    [System.ComponentModel.Description('When set to True, users affected by the policy are allowed to change the call queue''s overflow handling properties.')]
    [System.Nullable[System.Boolean]] $AllowCallQueueOverflowRoutingChange

    [DscProperty()]
    [System.ComponentModel.Description('When set to True, users affected by the policy are allowed to change the call queue''s timeout handling properties.')]
    [System.Nullable[System.Boolean]] $AllowCallQueueTimeoutRoutingChange

    [DscProperty()]
    [System.ComponentModel.Description('When set to True, users affected by the policy are allowed to change the call queue''s no-agent handling properties.')]
    [System.Nullable[System.Boolean]] $AllowCallQueueNoAgentsRoutingChange

    [DscProperty()]
    [System.ComponentModel.Description('When set to True, users affected by the policy are allowed to change the call queue''s conference mode.')]
    [System.Nullable[System.Boolean]] $AllowCallQueueConferenceModeChange

    [DscProperty()]
    [System.ComponentModel.Description('When set to True, users affected by the policy are allowed to change the call queue''s no agent shared voicemail greeting. This option is not currently available in the Queues app.')]
    [System.Nullable[System.Boolean]] $AllowCallQueueNoAgentSharedVoicemailGreetingChange

    [DscProperty()]
    [System.ComponentModel.Description('Determines whether users affected by the policy can monitor call sessions, and whether they can whisper to an agent, join the session or take over the call. Possible values are: Disabled, Monitor, Whisper, Barge, Takeover')]
    [ValidateSet('Disabled', 'Monitor', 'Whisper', 'Barge', 'Takeover')]
    [System.String] $CallQueueAgentMonitorMode

    [DscProperty()]
    [System.ComponentModel.Description('Determines whether users affected by the policy are allowed to monitor agents during call sessions. Possible values are: Disabled, Agent')]
    [ValidateSet('Disabled', 'Agent')]
    [System.String] $CallQueueAgentMonitorNotificationMode

    [DscProperty()]
    [System.ComponentModel.Description('Determines whether users affected by the policy receive real-time metrics for auto attendants. Possible values are: Disabled, AuthorizedOnly, All. The All option is no longer supported.')]
    [ValidateSet('Disabled', 'AuthorizedOnly', 'All')]
    [System.String] $RealTimeAutoAttendantMetricsPermission

    [DscProperty()]
    [System.ComponentModel.Description('Determines whether users affected by the policy receive real-time metrics for call queues. Possible values are: Disabled, AuthorizedOnly, All. The All option is no longer supported.')]
    [ValidateSet('Disabled', 'AuthorizedOnly', 'All')]
    [System.String] $RealTimeCallQueueMetricsPermission

    [DscProperty()]
    [System.ComponentModel.Description('Determines whether users affected by the policy receive real-time metrics for agents. Possible values are: Disabled, AuthorizedOnly, All. The All option is no longer supported.')]
    [ValidateSet('Disabled', 'AuthorizedOnly', 'All')]
    [System.String] $RealTimeAgentMetricsPermission

    [DscProperty()]
    [System.ComponentModel.Description('Determines whether users affected by the policy receive historical metrics for auto attendants. Possible values are: Disabled, AuthorizedOnly, All')]
    [ValidateSet('Disabled', 'AuthorizedOnly', 'All')]
    [System.String] $HistoricalAutoAttendantMetricsPermission

    [DscProperty()]
    [System.ComponentModel.Description('Determines whether users affected by the policy receive historical metrics for call queues. Possible values are: Disabled, AuthorizedOnly, All')]
    [ValidateSet('Disabled', 'AuthorizedOnly', 'All')]
    [System.String] $HistoricalCallQueueMetricsPermission

    [DscProperty()]
    [System.ComponentModel.Description('Determines whether users affected by the policy receive historical metrics for agents. Possible values are: Disabled, AuthorizedOnly, All')]
    [ValidateSet('Disabled', 'AuthorizedOnly', 'All')]
    [System.String] $HistoricalAgentMetricsPermission

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the instance exists, absent ensures it is removed.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the Teams Admin')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Azure Active Directory application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Azure Active Directory tenant used for authentication. Format contoso.onmicrosoft.com')]
    [System.String] $TenantId

    [DscProperty()]
    [System.ComponentModel.Description('Thumbprint of the Azure Active Directory application''s authentication certificate to use for authentication.')]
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

    [System.String] $Filter = '*'

    [TeamsVoiceApplicationsPolicy] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [TeamsVoiceApplicationsPolicy]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Teams Voice Applications Policy with Identity {$($this.Identity)}"

        try
        {
            $nullReturn = $this.GetBoundParameters()
            $nullReturn.Ensure = 'Absent'

            if (-not $this.ExportedInstance -or $this.ExportedInstance.Identity.Replace('Tag:', '') -ne $this.Identity)
            {
                $null = $this.Connect('MicrosoftTeams')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $instance = Get-CsTeamsVoiceApplicationsPolicy -Identity $this.Identity `
                    -ErrorAction 'SilentlyContinue'
            }
            else
            {
                $instance = $this.ExportedInstance
            }

            if ($null -eq $instance)
            {
                Write-Verbose -Message "Could not find the Teams Voice Applications Policy with Identity {$($this.Identity)}"
                return $this.AsResult($nullReturn)
            }

            Write-Verbose -Message "Found the Teams Voice Applications Policy with Identity {$($this.Identity)}"
            $result = @{
                Identity                                            = $this.Identity
                Description                                         = $instance.Description
                AllowAutoAttendantBusinessHoursGreetingChange       = $instance.AllowAutoAttendantBusinessHoursGreetingChange
                AllowAutoAttendantAfterHoursGreetingChange          = $instance.AllowAutoAttendantAfterHoursGreetingChange
                AllowAutoAttendantHolidayGreetingChange             = $instance.AllowAutoAttendantHolidayGreetingChange
                AllowAutoAttendantBusinessHoursChange               = $instance.AllowAutoAttendantBusinessHoursChange
                AllowAutoAttendantTimeZoneChange                    = $instance.AllowAutoAttendantTimeZoneChange
                AllowAutoAttendantLanguageChange                    = $instance.AllowAutoAttendantLanguageChange
                AllowAutoAttendantHolidaysChange                    = $instance.AllowAutoAttendantHolidaysChange
                AllowAutoAttendantBusinessHoursRoutingChange        = $instance.AllowAutoAttendantBusinessHoursRoutingChange
                AllowAutoAttendantAfterHoursRoutingChange           = $instance.AllowAutoAttendantAfterHoursRoutingChange
                AllowAutoAttendantHolidayRoutingChange              = $instance.AllowAutoAttendantHolidayRoutingChange
                AllowCallQueueWelcomeGreetingChange                 = $instance.AllowCallQueueWelcomeGreetingChange
                AllowCallQueueMusicOnHoldChange                     = $instance.AllowCallQueueMusicOnHoldChange
                AllowCallQueueOverflowSharedVoicemailGreetingChange = $instance.AllowCallQueueOverflowSharedVoicemailGreetingChange
                AllowCallQueueTimeoutSharedVoicemailGreetingChange  = $instance.AllowCallQueueTimeoutSharedVoicemailGreetingChange
                AllowCallQueueOptOutChange                          = $instance.AllowCallQueueOptOutChange
                AllowCallQueueAgentOptChange                        = $instance.AllowCallQueueAgentOptChange
                AllowCallQueueMembershipChange                      = $instance.AllowCallQueueMembershipChange
                AllowCallQueueRoutingMethodChange                   = $instance.AllowCallQueueRoutingMethodChange
                AllowCallQueuePresenceBasedRoutingChange            = $instance.AllowCallQueuePresenceBasedRoutingChange
                AllowCallQueueLanguageChange                        = $instance.AllowCallQueueLanguageChange
                AllowCallQueueOverflowRoutingChange                 = $instance.AllowCallQueueOverflowRoutingChange
                AllowCallQueueTimeoutRoutingChange                  = $instance.AllowCallQueueTimeoutRoutingChange
                AllowCallQueueNoAgentsRoutingChange                 = $instance.AllowCallQueueNoAgentsRoutingChange
                AllowCallQueueConferenceModeChange                  = $instance.AllowCallQueueConferenceModeChange
                AllowCallQueueNoAgentSharedVoicemailGreetingChange  = $instance.AllowCallQueueNoAgentSharedVoicemailGreetingChange
                CallQueueAgentMonitorMode                           = $instance.CallQueueAgentMonitorMode
                CallQueueAgentMonitorNotificationMode               = $instance.CallQueueAgentMonitorNotificationMode
                RealTimeAutoAttendantMetricsPermission              = $instance.RealTimeAutoAttendantMetricsPermission
                RealTimeCallQueueMetricsPermission                  = $instance.RealTimeCallQueueMetricsPermission
                RealTimeAgentMetricsPermission                      = $instance.RealTimeAgentMetricsPermission
                HistoricalAutoAttendantMetricsPermission            = $instance.HistoricalAutoAttendantMetricsPermission
                HistoricalCallQueueMetricsPermission                = $instance.HistoricalCallQueueMetricsPermission
                HistoricalAgentMetricsPermission                    = $instance.HistoricalAgentMetricsPermission
                Ensure                                              = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Teams Voice Applications Policy with Identity {$($this.Identity)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentValues = $this.Get().ToHashtable()
        $setParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

        if ($this.Ensure -eq 'Present' -and $currentValues.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Teams Voice Applications Policy with Identity {$($this.Identity)}"
            New-CsTeamsVoiceApplicationsPolicy @setParameters | Out-Null
        }
        elseif ($this.Ensure -eq 'Present' -and $currentValues.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Teams Voice Applications Policy with Identity {$($this.Identity)}"
            Set-CsTeamsVoiceApplicationsPolicy @setParameters | Out-Null
        }
        elseif ($this.Ensure -eq 'Absent' -and $currentValues.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Teams Voice Applications Policy with Identity {$($this.Identity)}"
            Remove-CsTeamsVoiceApplicationsPolicy -Identity $this.Identity | Out-Null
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

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        try
        {
            [array] $instances = Get-CsTeamsVoiceApplicationsPolicy -Filter $this.Filter -ErrorAction Stop

            $i = 1
            $dscContent = [System.Text.StringBuilder]::new()
            if ($instances.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }

            foreach ($instance in $instances)
            {
                if ($null -ne $Global:M365DSCExportResourceInstancesCount)
                {
                    $Global:M365DSCExportResourceInstancesCount++
                }

                Write-M365DSCHost -Message "    |---[$i/$($instances.Count)] $($instance.Identity)" -DeferWrite

                $params = @{
                    Identity = $instance.Identity.Replace('Tag:', '')
                }

                $this.ExportedInstance = $instance
                $Results = $this.GetForExport($params)
                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential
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
            $this.LogError($_, 'Error during Export:')

            throw
        }
    }
}
