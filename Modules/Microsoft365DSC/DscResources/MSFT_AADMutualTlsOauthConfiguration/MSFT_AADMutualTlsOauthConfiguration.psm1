using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADMutualTlsOauthConfiguration : M365DSCResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('Multi-value property that represents a list of trusted certificate authorities.')]
    [MSFT_MicrosoftGraphCertificateAuthority2[]] $CertificateAuthorities

    [DscProperty(Key)]
    [System.ComponentModel.Description('Friendly name. Supports $filter (eq, in).')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for an entity. Read-only.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the field in the certificate that contains the subject ID. The possible values are: tls_client_auth_subject_dn, tls_client_auth_san_dns, tls_client_auth_san_uri, tls_client_auth_san_ip, tls_client_auth_san_email, unknownFutureValue. It cannot be changed after the configuration is created.')]
    [ValidateSet('tls_client_auth_subject_dn', 'tls_client_auth_san_dns', 'tls_client_auth_san_uri', 'tls_client_auth_san_ip', 'tls_client_auth_san_email', 'unknownFutureValue')]
    [System.String] $TlsClientAuthParameter

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the configuration should exist.')]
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

    [AADMutualTlsOauthConfiguration] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADMutualTlsOauthConfiguration]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Entra ID Mutual Tls Oauth Configuration with Id {$($this.Id)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Id -ne $this.Id)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $getValue = $null
                if (-not [System.String]::IsNullOrEmpty($this.Id))
                {
                    $getValue = Get-MgBetaDirectoryCertificateAuthorityMutualTlOauthConfiguration -MutualTlsOauthConfigurationId $this.Id `
                        -ErrorAction SilentlyContinue
                }

                if ($null -eq $getValue -and -not [System.String]::IsNullOrEmpty($this.DisplayName))
                {
                    $getValue = Get-MgBetaDirectoryCertificateAuthorityMutualTlOauthConfiguration `
                        -Filter "displayName eq '$($this.DisplayName -replace "'", "''")'" `
                        -ErrorAction SilentlyContinue | Select-Object -First 1
                }

                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the Entra ID Mutual Tls Oauth Configuration with Id {$($this.Id)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Entra ID Mutual Tls Oauth Configuration with Id {$($this.Id)}"

            $result = @{
                CertificateAuthorities = $this.GetComplexValue($getValue, 'CertificateAuthorities')
                DisplayName            = $getValue.DisplayName
                Id                     = $getValue.Id
                TlsClientAuthParameter = $getValue.TlsClientAuthParameter
                Ensure                 = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Entra ID Mutual Tls Oauth Configuration with Id {$($this.Id)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            $currentInstance = $this.Get().ToHashtable()

            $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

            $boundParameters = Rename-M365DSCCimInstanceParameter -Properties $boundParameters
            $boundParameters.Remove('Id') | Out-Null

            if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating the Entra ID Mutual Tls Oauth Configuration with Id {$($this.Id)}"

                $createParameters = $boundParameters

                New-MgBetaDirectoryCertificateAuthorityMutualTlOauthConfiguration -BodyParameter $createParameters | Out-Null
            }
            elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Updating the Entra ID Mutual Tls Oauth Configuration with Id {$($this.Id)}"

                $updateParameters = $boundParameters
                $isSpecified = $updateParameters.ContainsKey('TlsClientAuthParameter')
                if ($isSpecified -and $this.TlsClientAuthParameter -ne $currentInstance.TlsClientAuthParameter)
                {
                    throw "The TlsClientAuthParameter of the Entra ID Mutual Tls Oauth Configuration {$($this.DisplayName)} cannot be changed after creation."
                }
                $updateParameters.Remove('TlsClientAuthParameter') | Out-Null

                Update-MgBetaDirectoryCertificateAuthorityMutualTlOauthConfiguration -MutualTlsOauthConfigurationId $currentInstance.Id -BodyParameter $updateParameters | Out-Null
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing the Entra ID Mutual Tls Oauth Configuration with Id {$($this.Id)}"

                Remove-MgBetaDirectoryCertificateAuthorityMutualTlOauthConfiguration -MutualTlsOauthConfigurationId $currentInstance.Id | Out-Null
            }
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
        return Get-MgBetaDirectoryCertificateAuthorityMutualTlOauthConfiguration -All -Filter $this.Filter -ErrorAction Stop
    }

    hidden [System.Collections.Hashtable] GetExportKey([System.Object] $Instance)
    {
        return @{
            Id          = $Instance.Id
            DisplayName = $Instance.DisplayName
        }
    }
}

class MSFT_MicrosoftGraphCertificateAuthority2
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Required. The base64 encoded string representing the public certificate.')]
    [System.String] $Certificate

    [DscProperty()]
    [System.ComponentModel.Description('The URL of the certificate revocation list.')]
    [System.String] $CertificateRevocationListUrl

    [DscProperty()]
    [System.ComponentModel.Description('The URL contains the list of all revoked certificates since the last time a full certificate revocaton list was created.')]
    [System.String] $DeltaCertificateRevocationListUrl

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Required. true if the trusted certificate is a root authority, false if the trusted certificate is an intermediate authority.')]
    [System.Nullable[System.Boolean]] $IsRootAuthority
}
