using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADAuthenticationFeatureTogglePolicy : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Only valid value is ''Yes''.')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty()]
    [System.ComponentModel.Description('The tenant-wide Kerberos channel-binding enforcement state. When no tenant override exists, the value is notConfigured. Setting this property to notConfigured resets the override to the Microsoft Entra service baseline.')]
    [ValidateSet('enabled', 'disabled', 'reportOnly', 'notConfigured')]
    [System.String] $KerberosChannelBinding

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

    [AADAuthenticationFeatureTogglePolicy] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADAuthenticationFeatureTogglePolicy]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message 'Getting configuration of the Entra ID Authentication Feature Toggle Policy'

        try
        {
            if (-not $this.ExportedInstance)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $instance = Get-MgBetaPolicyAuthenticationFeatureTogglePolicy -ErrorAction Stop
            }
            else
            {
                $instance = $this.ExportedInstance
            }

            Write-Verbose -Message 'Found the Entra ID Authentication Feature Toggle Policy'

            $results = @{
                IsSingleInstance       = 'Yes'
                KerberosChannelBinding = $instance.KerberosChannelBinding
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

        Write-Verbose -Message 'Setting configuration of the Entra ID Authentication Feature Toggle Policy'

        $null = $this.Connect('MicrosoftGraph')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        if (-not [System.String]::IsNullOrEmpty($this.KerberosChannelBinding))
        {
            Write-Verbose -Message 'Updating the Entra ID Authentication Feature Toggle Policy'
            Update-MgBetaPolicyAuthenticationFeatureTogglePolicy -KerberosChannelBinding $this.KerberosChannelBinding | Out-Null
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.String] GetWorkload()
    {
        return 'MicrosoftGraph'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-MgBetaPolicyAuthenticationFeatureTogglePolicy -ErrorAction Stop
    }
}
