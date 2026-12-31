using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class TeamsTranslationRule : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The Identifier of the rule. This parameter is required and later used to assign the rule to the Inbound or Outbound Trunk Normalization policy.')]
    [System.String] $Identity

    [DscProperty()]
    [System.ComponentModel.Description('A friendly description of the normalization rule.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('A regular expression that caller or callee number must match in order for this rule to be applied.')]
    [System.String] $Pattern

    [DscProperty()]
    [System.ComponentModel.Description('The regular expression pattern that will be applied to the number to convert it.')]
    [System.String] $Translation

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

    [TeamsTranslationRule] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [TeamsTranslationRule]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Teams Translation Rule with Identity {$($this.Identity)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Identity -ne $this.Identity)
            {
                $null = $this.Connect('MicrosoftTeams')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $instance = Invoke-M365DSCCommand -ScriptBlock { Get-CsTeamsTranslationRule -Identity $this.Identity -ErrorAction Stop } -SuppressNotFoundError
                if ($null -eq $instance)
                {
                    Write-Verbose -Message "Could not find the Teams Translation Rule with Identity {$($this.Identity)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $instance = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Teams Translation Rule with Identity {$($this.Identity)}"
            $results = @{
                Identity    = $instance.Identity
                Description = $instance.Description
                Pattern     = $instance.Pattern
                Translation = $instance.Translation
                Ensure      = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Teams Translation Rule with Identity {$($this.Identity)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()

        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Teams Translation Rule with Identity {$($this.Identity)}"
            $createParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
            New-CsTeamsTranslationRule @createParameters | Out-Null
        }
        elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Teams Translation Rule with Identity {$($this.Identity)}"
            $updateParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
            Set-CsTeamsTranslationRule @updateParameters | Out-Null
        }
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Teams Translation Rule with Identity {$($this.Identity)}"
            Remove-CsTeamsTranslationRule -Identity $currentInstance.Identity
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
        return Get-CsTeamsTranslationRule -Filter $this.Filter -ErrorAction Stop
    }
}
