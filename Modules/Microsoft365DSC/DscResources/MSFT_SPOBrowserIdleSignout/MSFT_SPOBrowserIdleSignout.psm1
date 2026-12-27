using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class SPOBrowserIdleSignout : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Specifies the resource is a single instance, the value must be ''Yes''')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty()]
    [System.ComponentModel.Description('Enables the browser idle sign-out policy')]
    [System.Nullable[System.Boolean]] $Enabled

    [DscProperty()]
    [System.ComponentModel.Description('Specifies a time interval of inactivity before the user gets signed out')]
    [ValidatePattern('^([0-9]{0,7}\.?[0-2][0-9]:[0-5][0-9]:[0-5][0-9])$')]
    [System.String] $SignOutAfter

    [DscProperty()]
    [System.ComponentModel.Description('Specifies a time interval of inactivity before the user gets a warning about being signed out')]
    [ValidatePattern('^([0-9]{0,7}\.?[0-2][0-9]:[0-5][0-9]:[0-5][0-9])$')]
    [System.String] $WarnAfter

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the SharePoint Admin')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Azure Active Directory application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Secret of the Azure Active Directory application to authenticate with.')]
    [System.Management.Automation.PSCredential] $ApplicationSecret

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Azure Active Directory tenant used for authentication. Format contoso.onmicrosoft.com')]
    [System.String] $TenantId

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

    [SPOBrowserIdleSignout] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [SPOBrowserIdleSignout]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message 'Getting configuration of the SharePoint Online Browser Idle Signout'

        try
        {
            if ($null -eq $this.ExportedInstance)
            {
                $null = $this.Connect('PnP')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $BrowserIdleSignout = Get-PnPBrowserIdleSignout -ErrorAction Stop
            }
            else
            {
                $BrowserIdleSignout = $this.ExportedInstance
            }

            Write-Verbose -Message 'Found the SharePoint Online Browser Idle Signout'
            $result = @{
                IsSingleInstance = 'Yes'
                Enabled          = $BrowserIdleSignout.Enabled
                SignOutAfter     = $BrowserIdleSignout.SignOutAfter.ToString()
                WarnAfter        = $BrowserIdleSignout.WarnAfter.ToString()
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

        Write-Verbose -Message 'Setting configuration of the SharePoint Online Browser Idle Signout'

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $null = $this.Connect('PnP')

        $CurrentParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
        $CurrentParameters.Remove('IsSingleInstance') | Out-Null

        Set-PnPBrowserIdleSignout @CurrentParameters | Out-Null
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.String] GetWorkload()
    {
        return 'PNP'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-PnPBrowserIdleSignout -ErrorAction Stop
    }

    [System.Collections.Hashtable] GetCompareParameters()
    {
        return @{
            CompareRules = @(
                @{ Type = 'Tolerance'; Properties = @('SignOutAfter', 'WarnAfter'); Within = '00:00:30' }
            )
        }
    }
}
