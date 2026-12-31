using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class EXOPolicyTipConfig : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The Name parameter specifies the custom Policy Tip you want to modify.')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('The Value parameter specifies the text that''s displayed by the Policy Tip.')]
    [System.String] $Value

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the Policy Tip Config should exist or not.')]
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

    [EXOPolicyTipConfig] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [EXOPolicyTipConfig]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Exchange Online Policy Tip Config with Name {$($this.Name)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Name -ne $this.Name)
            {
                $null = $this.Connect('ExchangeOnline')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullReturn = $this.GetBoundParameters()
                $nullReturn.Ensure = 'Absent'

                $PolicyTipConfig = Invoke-M365DSCCommand -ScriptBlock { Get-PolicyTipConfig -Identity $this.Name -ErrorAction Stop } -SuppressNotFoundError
                if ($null -eq $PolicyTipConfig)
                {
                    Write-Verbose -Message "Could not find the Exchange Online Policy Tip Config with Name {$($this.Name)}"
                    return $this.AsResult($nullReturn)
                }
            }
            else
            {
                $PolicyTipConfig = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Exchange Online Policy Tip Config with Name {$($this.Name)}"

            $result = @{
                Name   = $PolicyTipConfig.Name
                Value  = $PolicyTipConfig.Value
                Ensure = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Exchange Online Policy Tip Config with Name {$($this.Name)}"

        $currentPolicyTipConfig = $this.Get().ToHashtable()

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $null = $this.Connect('ExchangeOnline')

        $NewPolicyTipConfigParams = @{
            Name    = $this.Name
            Value   = $this.Value
            Confirm = $false
        }

        $SetPolicyTipConfigParams = @{
            Identity = $this.Name
            Value    = $this.Value
            Confirm  = $false
        }

        # CASE: Policy Tip Config doesn't exist but should;
        if ($this.Ensure -eq 'Present' -and $currentPolicyTipConfig.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Exchange Online Policy Tip Config with Name {$($this.Name)}"
            # Create Policy Tip Config
            New-PolicyTipConfig @NewPolicyTipConfigParams

        }
        # CASE: Policy Tip Config exists but it shouldn't;
        elseif ($this.Ensure -eq 'Absent' -and $currentPolicyTipConfig.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Exchange Online Policy Tip Config with Name {$($this.Name)}"
            Remove-PolicyTipConfig -Identity $this.Name -Confirm:$false
        }
        # CASE: Policy Tip Config exists and it should, but has different values than the desired ones
        elseif ($this.Ensure -eq 'Present' -and $currentPolicyTipConfig.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Exchange Online Policy Tip Config with Name {$($this.Name)}"
            Write-Verbose -Message "Setting Policy Tip Config $($this.Name) with values: $(Convert-M365DscHashtableToString -Hashtable $SetPolicyTipConfigParams)"
            Set-PolicyTipConfig @SetPolicyTipConfigParams
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.String] GetWorkload()
    {
        return 'ExchangeOnline'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        if ($this.SkipMissingCommand('Get-PolicyTipConfig', 'The current tenant is not registered for Policy Tip Configurations.'))
        {
            return @()
        }

        return Get-PolicyTipConfig
    }
}
