using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class O365AdminAuditLogConfig : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Specifies the resource is a single instance, the value must be ''Yes''')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Determins if Unified Audit Log Ingestion is enabled')]
    [ValidateSet('Enabled', 'Disabled')]
    [System.String] $UnifiedAuditLogIngestionEnabled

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

    [O365AdminAuditLogConfig] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [O365AdminAuditLogConfig]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message 'Getting configuration of the Microsoft 365 Admin Audit Log Config'

        try
        {
            $null = $this.Connect('ExchangeOnline')

            #Ensure the proper dependencies are installed in the current environment.
            Confirm-M365DSCDependencies

            #region Telemetry
            $this.AddTelemetry('Get')
            #endregion

            $nullReturn = @{
                IsSingleInstance = $this.IsSingleInstance
            }

            $GetResults = Get-AdminAuditLogConfig -ErrorAction Stop
            if (-not $GetResults)
            {
                Write-Warning -Message 'Unable to determine Unified Audit Log Ingestion State.'
                return $this.AsResult($nullReturn)
            }
            else
            {
                if ($GetResults.UnifiedAuditLogIngestionEnabled)
                {
                    $UnifiedAuditLogIngestionEnabledReturnValue = 'Enabled'
                }
                else
                {
                    $UnifiedAuditLogIngestionEnabledReturnValue = 'Disabled'
                }

                Write-Verbose -Message 'Found the Microsoft 365 Admin Audit Log Config'
                $Result = @{
                    IsSingleInstance                = $this.IsSingleInstance
                    UnifiedAuditLogIngestionEnabled = $UnifiedAuditLogIngestionEnabledReturnValue
                }
                return $this.AsResult($Result)
            }
        }
        catch
        {
            $this.LogError($_, 'Error retrieving data:')

            throw
        }
    }

    [void] Set()
    {
        $ErrorActionPreference = $null
        if ($this.RequiresPowerShellCore())
        {
            $null = $this.InvokeInPowerShellCore('Set')
            return
        }

        Write-Verbose -Message 'Setting configuration of the Microsoft 365 Admin Audit Log Config'

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $null = $this.Connect('ExchangeOnline')

        $OldErrorActionPreference = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        if ($this.UnifiedAuditLogIngestionEnabled -eq 'Enabled')
        {
            try
            {
                Set-AdminAuditLogConfig -UnifiedAuditLogIngestionEnabled $true
            }
            catch
            {
                $Message = "Couldn't set the Audit Log Ingestion. Please run Enable-OrganizationCustomization first."
                $this.LogError($_, $Message)

                throw $Message
            }
        }
        else
        {
            try
            {
                Set-AdminAuditLogConfig -UnifiedAuditLogIngestionEnabled $false
            }
            catch
            {
                $Message = "Couldn't set the Audit Log Ingestion. Please run Enable-OrganizationCustomization first."
                $this.LogError($_, $Message)

                throw $Message
            }
        }
        $ErrorActionPreference = $OldErrorActionPreference
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.String] GetWorkload()
    {
        return 'ExchangeOnline'
    }
}
