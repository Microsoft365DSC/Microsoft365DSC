using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADNetworkAccessSettingCustomBlockPage : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Only valid value is ''Yes''.')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty()]
    [System.ComponentModel.Description('When state is enabled, the custom block page is shown to end users who are blocked from accessing a resource on the web. The possible values are: enabled, disabled.')]
    [ValidateSet('enabled', 'disabled')]
    [System.String] $State

    [DscProperty()]
    [System.ComponentModel.Description('The current configuration of the customized message. The body can be input in limited markdown language, supporting links via the format: [link](https://example.com). Required when State is set to enabled.')]
    [MSFT_MicrosoftGraphNetworkAccessMarkdownBlockMessageConfiguration] $Configuration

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

    [AADNetworkAccessSettingCustomBlockPage] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADNetworkAccessSettingCustomBlockPage]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message 'Getting configuration of the Entra ID Network Access Setting Custom Block Page'

        try
        {
            if (-not $this.ExportedInstance)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $instance = Get-MgBetaNetworkAccessSettingCustomBlockPage -ErrorAction Stop
            }
            else
            {
                $instance = $this.ExportedInstance
            }

            Write-Verbose -Message 'Found the Entra ID Network Access Setting Custom Block Page'

            $results = @{
                IsSingleInstance = 'Yes'
                State            = $instance.State
            }

            if (-not [System.String]::IsNullOrEmpty($instance.Configuration.Body))
            {
                $results.Add('Configuration', @{
                        Body = $instance.Configuration.Body
                    })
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

        Write-Verbose -Message 'Setting configuration of the Entra ID Network Access Setting Custom Block Page'

        $null = $this.Connect('MicrosoftGraph')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $updateParameters = @{}
        if (-not [System.String]::IsNullOrEmpty($this.State))
        {
            $updateParameters.Add('state', $this.State)
        }
        if ($null -ne $this.Configuration)
        {
            $updateParameters.Add('configuration', @{
                    '@odata.type' = '#microsoft.graph.networkaccess.markdownBlockMessageConfiguration'
                    body          = $this.Configuration.Body
                })
        }

        Write-Verbose -Message 'Updating the Entra ID Network Access Setting Custom Block Page'
        Update-MgBetaNetworkAccessSettingCustomBlockPage -BodyParameter $updateParameters | Out-Null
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
        return Get-MgBetaNetworkAccessSettingCustomBlockPage -ErrorAction Stop
    }
}

class MSFT_MicrosoftGraphNetworkAccessMarkdownBlockMessageConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Body field of HTML error generated by the Global Secure Access service. Can be programmed in limited Markdown language, with a limit of 1024 characters.')]
    [System.String] $Body
}
