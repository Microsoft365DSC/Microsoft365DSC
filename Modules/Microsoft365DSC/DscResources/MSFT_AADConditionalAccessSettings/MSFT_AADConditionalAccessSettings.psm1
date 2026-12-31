using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADConditionalAccessSettings : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Only valid value is ''Yes''.')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty()]
    [System.ComponentModel.Description('The tenant-wide exclusions configuration.')]
    [MSFT_MicrosoftGraphConditionalAccessExclusions] $Exclusions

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

    [AADConditionalAccessSettings] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADConditionalAccessSettings]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message 'Getting configuration of the Entra ID Conditional Access Settings'

        try
        {
            if (-not $this.ExportedInstance)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $getValue = Get-MgBetaIdentityConditionalAccessSetting -ErrorAction Stop
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            Write-Verbose -Message 'Found the Entra ID Conditional Access Settings'

            $result = @{
                IsSingleInstance = 'Yes'
                Exclusions       = $this.GetComplexValue($getValue, 'Exclusions')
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

        Write-Verbose -Message 'Setting configuration of the Entra ID Conditional Access Settings'

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            $updateParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
            $updateParameters = Rename-M365DSCCimInstanceParameter -Properties $updateParameters
            $updateParameters.Remove('IsSingleInstance') | Out-Null

            Write-Verbose -Message 'Updating the Entra ID Conditional Access Settings'

            Update-MgBetaIdentityConditionalAccessSetting -BodyParameter $updateParameters | Out-Null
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

    hidden [System.String] GetWorkload()
    {
        return 'MicrosoftGraph'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-MgBetaIdentityConditionalAccessSetting -ErrorAction Stop
    }
}

class MSFT_MicrosoftGraphUserActionExclusion
{
    [DscProperty()]
    [System.ComponentModel.Description('The exclusion state.')]
    [ValidateSet('enabled', 'disabled', 'enabledForReportingButNotEnforced')]
    [System.String] $State

    [DscProperty()]
    [System.ComponentModel.Description('The user action identifier, for example, accountrecovery.')]
    [System.String] $UserAction
}

class MSFT_MicrosoftGraphAllResourcesExclusions
{
    [DscProperty()]
    [System.ComponentModel.Description('The user-action exclusions and their states. Supply the complete desired collection when updating it. Not nullable.')]
    [MSFT_MicrosoftGraphUserActionExclusion[]] $UserActionExclusions
}

class MSFT_MicrosoftGraphConditionalAccessExclusions
{
    [DscProperty()]
    [System.ComponentModel.Description('The exclusions for Conditional Access policies that target all resources.')]
    [MSFT_MicrosoftGraphAllResourcesExclusions] $AllResourcesExclusions
}
