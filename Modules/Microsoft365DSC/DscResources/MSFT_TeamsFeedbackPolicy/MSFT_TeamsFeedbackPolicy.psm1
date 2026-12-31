using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class TeamsFeedbackPolicy : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Specify the name of the Teams Feedback Policy.')]
    [System.String] $Identity

    [DscProperty()]
    [System.ComponentModel.Description('Specifies if users are allowed to give feedback.')]
    [System.String] $UserInitiatedMode

    [DscProperty()]
    [System.ComponentModel.Description('Specifies if users are allowed to receive the survey.')]
    [ValidateSet('Enabled', 'Disabled', 'EnabledUserOverride')]
    [System.String] $ReceiveSurveysMode

    [DscProperty()]
    [System.ComponentModel.Description('Specifies if Screenshot Collection is enabled or not.')]
    [System.Nullable[System.Boolean]] $AllowScreenshotCollection

    [DscProperty()]
    [System.ComponentModel.Description('Specifies if Email Collection is enabled or not.')]
    [System.Nullable[System.Boolean]] $AllowEmailCollection

    [DscProperty()]
    [System.ComponentModel.Description('Specifies if Log Collection is enabled or not.')]
    [System.Nullable[System.Boolean]] $AllowLogCollection

    [DscProperty()]
    [System.ComponentModel.Description('Specifies if users are allowed to provide feature suggestions')]
    [System.Nullable[System.Boolean]] $EnableFeatureSuggestions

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

    [TeamsFeedbackPolicy] Get()
    {
        $nullResult = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [TeamsFeedbackPolicy]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Teams Feedback Policy with Identity {$($this.Identity)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Identity -ne $this.Identity)
            {
                $null = $this.Connect('MicrosoftTeams')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $instance = Invoke-M365DSCCommand -ScriptBlock { Get-CsTeamsFeedbackPolicy -Identity $this.Identity -ErrorAction Stop } -SuppressNotFoundError
            }
            else
            {
                $instance = $this.ExportedInstance
            }

            if ($null -eq $instance)
            {
                Write-Verbose -Message "Could not find the Teams Feedback Policy with Identity {$($this.Identity)}"
                return $this.AsResult($nullResult)
            }

            Write-Verbose -Message "Found the Teams Feedback Policy with Identity {$($this.Identity)}"
            $results = @{
                UserInitiatedMode         = $instance.UserInitiatedMode
                ReceiveSurveysMode        = $instance.ReceiveSurveysMode
                AllowScreenshotCollection = $instance.AllowScreenshotCollection
                AllowEmailCollection      = $instance.AllowEmailCollection
                AllowLogCollection        = $instance.AllowLogCollection
                EnableFeatureSuggestions  = $instance.EnableFeatureSuggestions
                Identity                  = $instance.Identity
                Ensure                    = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Teams Feedback Policy with Identity {$($this.Identity)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()

        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
        {
            $createParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
            Write-Verbose -Message "Creating the Teams Feedback Policy with Identity {$($this.Identity)}"
            New-CsTeamsFeedbackPolicy @createParameters | Out-Null
        }
        elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Teams Feedback Policy with Identity {$($this.Identity)}"
            $updateParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
            Set-CsTeamsFeedbackPolicy @updateParameters | Out-Null
        }
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Teams Feedback Policy with Identity {$($this.Identity)}"
            Remove-CsTeamsFeedbackPolicy -Identity $currentInstance.Identity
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
        return Get-CsTeamsFeedbackPolicy -Filter $this.Filter -ErrorAction Stop
    }
}
