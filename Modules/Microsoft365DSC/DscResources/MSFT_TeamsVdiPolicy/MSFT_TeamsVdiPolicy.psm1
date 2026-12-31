using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class TeamsVdiPolicy : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Unique identity of the VDI Policy.')]
    [System.String] $Identity

    [DscProperty()]
    [System.ComponentModel.Description('Disables Audio and Video in Calls and Meeting.')]
    [System.Nullable[System.Boolean]] $DisableAudioVideoInCallsAndMeetings

    [DscProperty()]
    [System.ComponentModel.Description('Disables Calls and Meetings.')]
    [System.Nullable[System.Boolean]] $DisableCallsAndMeetings

    [DscProperty()]
    [System.ComponentModel.Description('Determines whether a user can be VDI 2.0 optimized.')]
    [System.String] $VDI2Optimization

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the instance exists, absent ensures it is removed.')]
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

    [System.String] $Filter = '*'

    [System.Management.Automation.PSCredential] $ApplicationSecret

    [TeamsVdiPolicy] Get()
    {
        $nullResult = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [TeamsVdiPolicy]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Teams VDI Policy with Identity {$($this.Identity)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Identity -ne $this.Identity)
            {
                $null = $this.Connect('MicrosoftTeams')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $instance = Invoke-M365DSCCommand -ScriptBlock { Get-CsTeamsVdiPolicy -Identity $this.Identity -ErrorAction Stop } -SuppressNotFoundError
            }
            else
            {
                $instance = $this.ExportedInstance
            }

            if ($null -eq $instance)
            {
                Write-Verbose -Message "Could not find the Teams VDI Policy with Identity {$($this.Identity)}"
                return $this.AsResult($nullResult)
            }

            Write-Verbose -Message "Found the Teams VDI Policy with Identity {$($this.Identity)}"
            $results = @{
                Identity                            = $instance.Identity
                DisableAudioVideoInCallsAndMeetings = $instance.DisableAudioVideoInCallsAndMeetings
                DisableCallsAndMeetings             = $instance.DisableCallsAndMeetings
                VDI2Optimization                    = $instance.VDI2Optimization
                Ensure                              = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Teams VDI Policy with Identity {$($this.Identity)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()

        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Teams VDI Policy with Identity {$($this.Identity)}"
            $createParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
            New-CsTeamsVdiPolicy @createParameters | Out-Null
        }
        elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Teams VDI Policy with Identity {$($this.Identity)}"
            $updateParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
            Set-CsTeamsVdiPolicy @updateParameters | Out-Null
        }
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Teams VDI Policy with Identity {$($this.Identity)}"
            Remove-CsTeamsVdiPolicy -Identity $currentInstance.Identity
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.String] GetWorkload()
    {
        return 'MicrosoftTeams'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-CsTeamsVdiPolicy -Filter $this.Filter -ErrorAction Stop
    }
}
