using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADRoleManagementAlertConfiguration : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The name of the alert, which is the last part of the identifier of its alert definition.')]
    [ValidateSet('InvalidLicenseAlert', 'NoMfaOnRoleActivationAlert', 'RedundantAssignmentAlert', 'RolesAssignedOutsidePimAlert', 'SequentialActivationRenewalsAlert', 'StaleSignInAlert', 'TooManyGlobalAdminsAssignedToTenantAlert')]
    [System.String] $AlertName

    [DscProperty()]
    [System.ComponentModel.Description('true if the alert is enabled. Setting it to false disables PIM scanning the tenant to identify instances that trigger the alert.')]
    [System.Nullable[System.Boolean]] $IsEnabled

    [DscProperty()]
    [System.ComponentModel.Description('The number of days to look back on from current timestamp. Can be updated for RedundantAssignmentAlert and StaleSignInAlert. The value is an ISO 8601 duration, for example P30D.')]
    [System.String] $Duration

    [DscProperty()]
    [System.ComponentModel.Description('The threshold for the number of accounts assigned the Global Administrator role in the tenant. Triggers an alert if the number of global administrators in the tenant reaches or crosses this threshold value. Can be updated for TooManyGlobalAdminsAssignedToTenantAlert.')]
    [System.Nullable[System.Int32]] $GlobalAdminCountThreshold

    [DscProperty()]
    [System.ComponentModel.Description('Threshold of the percentage of global administrators out of all the role assignments in the tenant. Triggers an alert if the percentage in the tenant reaches or crosses this threshold value. Can be updated for TooManyGlobalAdminsAssignedToTenantAlert.')]
    [System.Nullable[System.Int32]] $PercentageOfGlobalAdminsOutOfRolesThreshold

    [DscProperty()]
    [System.ComponentModel.Description('The minimum number of activations within the TimeIntervalBetweenActivations period to trigger an alert. Can be updated for SequentialActivationRenewalsAlert.')]
    [System.Nullable[System.Int32]] $SequentialActivationCounterThreshold

    [DscProperty()]
    [System.ComponentModel.Description('Time interval between activations to trigger an alert. Can be updated for SequentialActivationRenewalsAlert. The value is an ISO 8601 duration, for example PT10S.')]
    [System.String] $TimeIntervalBetweenActivations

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

    [System.String] $Filter

    [AADRoleManagementAlertConfiguration] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADRoleManagementAlertConfiguration]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Entra ID Role Management Alert Configuration with AlertName {$($this.AlertName)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Id -notlike "*_$($this.AlertName)")
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $getValue = $this.GetAlertConfiguration()
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            if ($null -eq $getValue)
            {
                Write-Verbose -Message "Could not find the Entra ID Role Management Alert Configuration with AlertName {$($this.AlertName)}"
                $nullResult = @{
                    AlertName = $this.AlertName
                }
                return $this.AsResult($nullResult)
            }

            Write-Verbose -Message "Found the Entra ID Role Management Alert Configuration with AlertName {$($this.AlertName)}"

            $result = @{
                AlertName                                   = $this.AlertName
                IsEnabled                                   = $getValue.isEnabled
                Duration                                    = $getValue.duration
                GlobalAdminCountThreshold                   = $getValue.globalAdminCountThreshold
                PercentageOfGlobalAdminsOutOfRolesThreshold = $getValue.percentageOfGlobalAdminsOutOfRolesThreshold
                SequentialActivationCounterThreshold        = $getValue.sequentialActivationCounterThreshold
                TimeIntervalBetweenActivations              = $getValue.timeIntervalBetweenActivations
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

        Write-Verbose -Message "Setting configuration of the Entra ID Role Management Alert Configuration with AlertName {$($this.AlertName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            $alertConfiguration = $this.GetAlertConfiguration()
            if ($null -eq $alertConfiguration)
            {
                throw "The alert {$($this.AlertName)} does not exist in the tenant."
            }

            $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
            $boundParameters.Remove('AlertName') | Out-Null
            $boundParameters = Rename-M365DSCCimInstanceParameter -Properties $boundParameters
            $boundParameters.Add('@odata.type', $alertConfiguration.'@odata.type')

            Write-Verbose -Message "Updating Entra ID Role Management Alert Configuration {$($this.AlertName)}"

            Update-MgBetaIdentityGovernanceRoleManagementAlertConfiguration -UnifiedRoleManagementAlertConfigurationId $alertConfiguration.Id -BodyParameter $boundParameters | Out-Null
        }
        catch
        {
            $this.LogError($_, 'Error updating data:')

            throw
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    [System.Collections.Hashtable] GetCompareParameters()
    {
        return @{
            CompareRules = @(
                @{ Type = 'Normalize'; Paths = @('Duration', 'TimeIntervalBetweenActivations'); Using = 'FormatDuration' }
            )
        }
    }

    hidden [System.String] GetWorkload()
    {
        return 'MicrosoftGraph'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-MgBetaIdentityGovernanceRoleManagementAlertConfiguration `
            -Filter $this.GetMergedFilter("scopeId eq '/' and scopeType eq 'DirectoryRole'") `
            -All `
            -ErrorAction Stop
    }

    hidden [System.Collections.Hashtable] GetExportKey([System.Object] $Instance)
    {
        return @{
            AlertName = $Instance.Id.Split('_')[-1]
        }
    }

    hidden [System.Object] GetAlertConfiguration()
    {
        $alertConfigurations = Get-MgBetaIdentityGovernanceRoleManagementAlertConfiguration -Filter "scopeId eq '/' and scopeType eq 'DirectoryRole'" -All -ErrorAction Stop
        return $alertConfigurations | Where-Object -Property Id -Like "*_$($this.AlertName)"
    }
}
