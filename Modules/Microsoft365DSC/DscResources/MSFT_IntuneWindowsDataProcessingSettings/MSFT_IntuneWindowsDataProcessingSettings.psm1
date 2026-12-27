using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class IntuneWindowsDataProcessingSettings : M365DSCIntuneResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Only valid value is ''Yes''.')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the tenant has enabled MEM features utilizing Data Processor Service for Windows (DPSW) data. When TRUE, the tenant has enabled MEM features utilizing Data Processor Service for Windows (DPSW) data. When FALSE, the tenant has not enabled MEM features utilizing Data Processor Service for Windows (DPSW) data. Default value is FALSE.')]
    [System.Nullable[System.Boolean]] $AreDataProcessorServiceForWindowsFeaturesEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the tenant has required Windows license. When TRUE, the tenant has the required Windows license. When FALSE, the tenant does not have the required Windows license. Default value is FALSE.')]
    [System.Nullable[System.Boolean]] $HasValidWindowsLicense

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the Intune Admin')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Azure Active Directory application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Azure Active Directory tenant used for authentication.')]
    [System.String] $TenantId

    [DscProperty()]
    [System.ComponentModel.Description('Secret of the Azure Active Directory tenant used for authentication.')]
    [System.Management.Automation.PSCredential] $ApplicationSecret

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

    [System.String] $Filter

    [IntuneWindowsDataProcessingSettings] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [IntuneWindowsDataProcessingSettings]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message 'Getting configuration of the Intune Windows Data Processing Settings'

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            #Ensure the proper dependencies are installed in the current environment.
            Confirm-M365DSCDependencies

            #region Telemetry
            $this.AddTelemetry('Get')
            #endregion

            $settings = Invoke-M365DSCGraphRequest -Method GET -Uri '/beta/deviceManagement/dataProcessorServiceForWindowsFeaturesOnboarding'

            Write-Verbose -Message 'Found the Intune Windows Data Processing Settings'
            $results = @{
                IsSingleInstance                                 = 'Yes'
                AreDataProcessorServiceForWindowsFeaturesEnabled = $settings.areDataProcessorServiceForWindowsFeaturesEnabled
                HasValidWindowsLicense                           = $settings.hasValidWindowsLicense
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

        Write-Verbose -Message 'Setting configuration of the Intune Windows Data Processing Settings'

        $null = $this.Connect('MicrosoftGraph')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
        $boundParameters.Remove('IsSingleInstance') | Out-Null
        $boundParameters.Remove('HasValidWindowsLicense') | Out-Null
        $boundParameters = Rename-M365DSCCimInstanceParameter -Properties $boundParameters

        $boundParameters.Add('@odata.type', '#microsoft.graph.dataProcessorServiceForWindowsFeaturesOnboarding')

        Invoke-M365DSCGraphRequest -Method PATCH -Uri '/beta/deviceManagement/dataProcessorServiceForWindowsFeaturesOnboarding' -Body $boundParameters
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }
}
