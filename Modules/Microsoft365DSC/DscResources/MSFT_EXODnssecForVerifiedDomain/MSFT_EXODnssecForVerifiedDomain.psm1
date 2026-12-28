using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class EXODnssecForVerifiedDomain : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('DomainName parameter specifies the accepted domain in the Exchange Online organization where you want to view information about DNSSEC')]
    [System.String] $DomainName

    [DscProperty()]
    [System.ComponentModel.Description('Status of the DnsSec for the given Domain Name.')]
    [ValidateSet('Enabled', 'Disabled', 'Unknown')]
    [System.String] $DnssecFeatureStatus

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

    [System.Management.Automation.PSCredential] $ApplicationSecret

    [EXODnssecForVerifiedDomain] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [EXODnssecForVerifiedDomain]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Exchange Online DNSSEC for Verified Domain with DomainName {$($this.DomainName)}"

        try
        {
            $null = $this.Connect('ExchangeOnline')

            #Ensure the proper dependencies are installed in the current environment.
            Confirm-M365DSCDependencies

            #region Telemetry
            $this.AddTelemetry('Get')
            #endregion

            $nullResult = @{
                DomainName          = $this.DomainName
                DnssecFeatureStatus = 'Unknown'
            }

            $instance = Invoke-M365DSCCommand -ScriptBlock { Get-DnssecStatusForVerifiedDomain -DomainName $this.DomainName } -SuppressNotFoundError
            if ('Unknown' -eq $instance.DnssecFeatureStatus.ToString())
            {
                return $this.AsResult($nullResult)
            }

            Write-Verbose -Message "Found the Exchange Online DNSSEC for Verified Domain with DomainName {$($this.DomainName)}"
            $results = @{
                DomainName          = $this.DomainName
                DnssecFeatureStatus = $instance.DnssecFeatureStatus.ToString()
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

        Write-Verbose -Message "Setting configuration of the Exchange Online DNSSEC for Verified Domain with DomainName {$($this.DomainName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()
        $setParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

        # Enable
        if ($this.DnssecFeatureStatus -eq 'Enabled' -and $currentInstance.DnssecFeatureStatus -eq 'Disabled')
        {
            Enable-DnssecForVerifiedDomain -DomainName $setParameters.DomainName
        }
        # Disable
        elseif ($this.DnssecFeatureStatus -eq 'Disabled' -and $currentInstance.DnssecFeatureStatus -eq 'Enabled')
        {
            Disable-DnssecForVerifiedDomain -DomainName $setParameters.DomainName -Confirm:$false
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
        return Get-AcceptedDomain -ResultSize Unlimited -ErrorAction Stop
    }
}
