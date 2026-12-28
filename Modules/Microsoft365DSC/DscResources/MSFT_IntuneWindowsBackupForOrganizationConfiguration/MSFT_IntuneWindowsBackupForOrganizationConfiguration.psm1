using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class IntuneWindowsBackupForOrganizationConfiguration : M365DSCIntuneResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Only valid value is ''Yes''.')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the configuration state of the Windows Restore setting. Possible values are ''notConfigured'', ''enabled'', and ''disabled''. Default is: notConfigured. This is a tenant level default setting that is not targetable. This property''s value is applied during Enrollment. Possible values are: notConfigured, enabled, disabled.')]
    [ValidateSet('notConfigured', 'enabled', 'disabled')]
    [System.String] $State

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

    [IntuneWindowsBackupForOrganizationConfiguration] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [IntuneWindowsBackupForOrganizationConfiguration]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message 'Getting configuration of the Intune Windows Backup for Organization Configuration'

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            #Ensure the proper dependencies are installed in the current environment.
            Confirm-M365DSCDependencies

            #region Telemetry
            $this.AddTelemetry('Get')
            #endregion

            $getValue = Get-MgBetaDeviceManagementDeviceEnrollmentConfiguration -All `
                -Filter "deviceEnrollmentConfigurationType eq 'WindowsRestore'" `
                -ErrorAction SilentlyContinue
            #endregion
            if ($null -eq $getValue)
            {
                throw 'Could not find the Intune Windows Backup For Organization Configuration.'
            }
            $this.ResourceCache['IntuneWindowsBackupForOrganizationConfigurationId'] = $getValue.Id
            Write-Verbose -Message 'Found the Intune Windows Backup for Organization Configuration'

            $results = @{
                #region resource generator code
                State            = $getValue.state
                IsSingleInstance = 'Yes'
                #endregion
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

        $null = $this.Connect('MicrosoftGraph')

        Write-Verbose -Message 'Setting configuration of the Intune Windows Backup for Organization Configuration'

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $null = $this.Get()

        #region resource generator code
        $null = Update-MgBetaDeviceManagementDeviceEnrollmentConfiguration `
            -DeviceEnrollmentConfigurationId $this.ResourceCache['IntuneWindowsBackupForOrganizationConfigurationId'] `
            -BodyParameter @{
                '@odata.type' = '#microsoft.graph.windowsRestoreDeviceEnrollmentConfiguration'
                state         = $this.State
            } `
            -ErrorAction Stop
        #endregion
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-M365DSCExportCachedCollection -Collection 'deviceEnrollmentConfigurations' `
            -ODataType 'microsoft.graph.windowsRestoreDeviceEnrollmentConfiguration'
    }

    hidden [System.Collections.Hashtable] GetExportKey([System.Object] $Instance)
    {
        return @{
            IsSingleInstance = 'Yes'
        }
    }
}
