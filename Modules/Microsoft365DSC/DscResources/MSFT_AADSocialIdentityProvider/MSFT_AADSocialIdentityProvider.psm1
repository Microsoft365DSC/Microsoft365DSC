using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADSocialIdentityProvider : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The client identifier for the application obtained when registering the application with the identity provider.')]
    [System.String] $ClientId

    [DscProperty()]
    [System.ComponentModel.Description('The client secret for the application that is obtained when the application is registered with the identity provider. This is write-only. A read operation returns ****.')]
    [System.String] $ClientSecret

    [DscProperty()]
    [System.ComponentModel.Description('The display name of the identity provider.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('For a B2B scenario, possible values: Google, Facebook. For a B2C scenario, possible values: Microsoft, Google, Amazon, LinkedIn, Facebook, GitHub, Twitter, Weibo, QQ, WeChat.')]
    [ValidateSet('AADSignup', 'EmailOTP', 'Microsoft', 'MicrosoftAccount', 'Google', 'Amazon', 'LinkedIn', 'Facebook', 'GitHub', 'Twitter', 'Weibo', 'QQ', 'WeChat')]
    [System.String] $IdentityProviderType

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the policy exists, absent ensures it is removed.')]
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

    [AADSocialIdentityProvider] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADSocialIdentityProvider]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Entra ID Social Identity Provider with Id {$($this.ClientId)} and ClientId {$($this.ClientId)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Id -ne $this.ClientId)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $getValue = Get-MgBetaIdentityProvider -Filter "Id eq '$($this.ClientId)' and isof('microsoft.graph.socialIdentityProvider')" -NoPageSize -ErrorAction SilentlyContinue
                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the Entra ID Social Identity Provider with Id {$($this.ClientId)} and ClientId {$($this.ClientId)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Entra ID Social Identity Provider with ClientId {$($this.ClientId)}"

            $ClientSecretValue = $null
            if ($getValue.clientSecret)
            {
                $ClientSecretValue = $getValue.clientSecret
            }
            $results = @{
                ClientId             = $getValue.Id
                ClientSecret         = $ClientSecretValue
                DisplayName          = $getValue.DisplayName
                IdentityProviderType = $getValue.identityProviderType
                Ensure               = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Entra ID Social Identity Provider with ClientId {$($this.ClientId)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()
        $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

        $boundParameters.Add('@odata.type', 'microsoft.graph.socialIdentityProvider')
        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Entra ID Social Identity Provider with ClientId {$($this.ClientId)}"
            $createParameters = $boundParameters
            New-MgBetaIdentityProvider -BodyParameter $createParameters | Out-Null
        }
        elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            $updateParameters = $boundParameters
            $updateParameters.Remove('IdentityProviderType') | Out-Null
            Write-Verbose -Message "Updating the Entra ID Social Identity Provider with Id {$($this.ClientId)} and ClientId {$($this.ClientId)}"
            Update-MgBetaIdentityProvider -IdentityProviderBaseId $this.ClientId -BodyParameter $updateParameters | Out-Null
        }
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Entra ID Social Identity Provider with Id {$($this.ClientId)} and ClientId {$($this.ClientId)}"
            Remove-MgBetaIdentityProvider -IdentityProviderBaseId $this.ClientId | Out-Null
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
        return Get-MgBetaIdentityProvider `
            -All `
            -Filter $this.GetMergedFilter("isof('microsoft.graph.socialIdentityProvider')") `
            -NoPageSize `
            -ErrorAction Stop
    }

    hidden [System.Collections.Hashtable] GetExportKey([System.Object] $Instance)
    {
        return @{
            ClientId = $Instance.Id
        }
    }

    [System.Collections.Hashtable] GetCompareParameters()
    {
        return @{
            ExcludedProperties = @('ClientSecret')
        }
    }
}
