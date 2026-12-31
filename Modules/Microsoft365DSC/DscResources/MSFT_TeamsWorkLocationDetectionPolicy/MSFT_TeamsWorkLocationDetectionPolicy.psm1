using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class TeamsWorkLocationDetectionPolicy : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Identity of the work location detection policy.')]
    [System.String] $Identity

    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether Microsoft Teams determines a user''s work location based on interaction with organization-managed networks and devices.')]
    [System.Nullable[System.Boolean]] $EnableWorkLocationDetection

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the default user consent behavior when automatic update of location is enabled. Possible values are: Disabled, Enabled')]
    [ValidateSet('Enabled', 'Disabled')]
    [System.String] $UserSettingsDefault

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

    [TeamsWorkLocationDetectionPolicy] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [TeamsWorkLocationDetectionPolicy]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Teams Work Location Detection Policy with Identity {$($this.Identity)}"

        try
        {
            $nullReturn = $this.GetBoundParameters()
            $nullReturn.Ensure = 'Absent'

            if (-not $this.ExportedInstance -or $this.ExportedInstance.Identity.Replace('Tag:', '') -ne $this.Identity)
            {
                $null = $this.Connect('MicrosoftTeams')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $instance = Invoke-M365DSCCommand -ScriptBlock { Get-CsTeamsWorkLocationDetectionPolicy -Identity $this.Identity -ErrorAction Stop } -SuppressNotFoundError
            }
            else
            {
                $instance = $this.ExportedInstance
            }

            if ($null -eq $instance)
            {
                Write-Verbose -Message "Could not find the Teams Work Location Detection Policy with Identity {$($this.Identity)}"
                return $this.AsResult($nullReturn)
            }

            Write-Verbose -Message "Found the Teams Work Location Detection Policy with Identity {$($this.Identity)}"
            $result = @{
                Identity                    = $this.Identity
                EnableWorkLocationDetection = $instance.EnableWorkLocationDetection
                UserSettingsDefault         = $instance.UserSettingsDefault
                Ensure                      = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Teams Work Location Detection Policy with Identity {$($this.Identity)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentValues = $this.Get().ToHashtable()
        $setParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

        if ($this.Ensure -eq 'Present' -and $currentValues.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Teams Work Location Detection Policy with Identity {$($this.Identity)}"
            New-CsTeamsWorkLocationDetectionPolicy @setParameters | Out-Null
        }
        elseif ($this.Ensure -eq 'Present' -and $currentValues.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Teams Work Location Detection Policy with Identity {$($this.Identity)}"
            Set-CsTeamsWorkLocationDetectionPolicy @setParameters | Out-Null
        }
        elseif ($this.Ensure -eq 'Absent' -and $currentValues.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Teams Work Location Detection Policy with Identity {$($this.Identity)}"
            Remove-CsTeamsWorkLocationDetectionPolicy -Identity $this.Identity | Out-Null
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
        return Get-CsTeamsWorkLocationDetectionPolicy -Filter $this.Filter -ErrorAction Stop
    }

    hidden [System.Collections.Hashtable] GetExportKey([System.Object] $Instance)
    {
        return @{
            Identity = $Instance.Identity.Replace('Tag:', '')
        }
    }
}
