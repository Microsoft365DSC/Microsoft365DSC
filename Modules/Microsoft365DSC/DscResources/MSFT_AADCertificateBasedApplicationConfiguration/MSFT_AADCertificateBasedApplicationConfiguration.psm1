using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADCertificateBasedApplicationConfiguration : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Display name for the configuration.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for the configuration.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('Description for the configuration.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('Collection of trusted certificate authorities.')]
    [MSFT_AADCertificateBasedApplicationConfigurationTrustedCertificateAuthority[]] $TrustedCertificateAuthorities

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the instance exists, absent ensures it is removed.')]
    [ValidateSet('Absent', 'Present')]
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

    [AADCertificateBasedApplicationConfiguration] Get()
    {
        $instance = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADCertificateBasedApplicationConfiguration]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Entra ID Certificate Based Application Configuration with DisplayName {$($this.DisplayName)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.DisplayName -ne $this.DisplayName)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                if (-not [System.String]::IsNullOrEmpty($this.Id))
                {
                    $instance = Get-MgBetaDirectoryCertificateAuthorityCertificateBasedApplicationConfiguration `
                        -CertificateBasedApplicationConfigurationId $this.Id `
                        -ErrorAction SilentlyContinue
                }

                if ($null -eq $instance)
                {
                    Write-Verbose -Message "Could not find the Entra ID Certificate Based Application Configuration with Id {$($this.Id)}"
                    $instance = Get-MgBetaDirectoryCertificateAuthorityCertificateBasedApplicationConfiguration -All `
                        -Filter "displayName eq '$($this.DisplayName -replace "'", "''")'" `
                        -ErrorAction SilentlyContinue
                }

                if ($null -eq $instance)
                {
                    Write-Verbose -Message "Could not find the Entra ID Certificate Based Application Configuration with DisplayName {$($this.DisplayName)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $instance = $this.ExportedInstance
            }

            # Get trusted certificate authorities using the dedicated cmdlet
            $trustedCAs = @()
            try
            {
                Write-Verbose -Message "GET: Fetching trusted certificate authorities for $($instance.Id)"
                $certificateAuthorities = Get-MgBetaDirectoryCertificateAuthorityCertificateBasedApplicationConfigurationTrustedCertificateAuthority `
                    -CertificateBasedApplicationConfigurationId $instance.Id

                foreach ($ca in $certificateAuthorities)
                {
                    $certificateValue = $this.ConvertToBase64CertificateValue($ca.Certificate)
                    $trustedCAs += @{
                        Certificate                 = $certificateValue
                        IsRootAuthority             = [System.Boolean]$ca.IsRootAuthority
                    }
                }
            }
            catch
            {
                Write-Verbose -Message "Could not retrieve certificate authorities: $_"
                throw
            }

            Write-Verbose -Message "Found the Entra ID Certificate Based Application Configuration with DisplayName {$($this.DisplayName)}"
            $results = @{
                DisplayName                   = $instance.DisplayName
                Id                            = $instance.Id
                Description                   = $instance.Description
                TrustedCertificateAuthorities = $trustedCAs
                Ensure                        = 'Present'
            }
            Write-Verbose -Message "GET: Returning results => $($results | ConvertTo-Json -Depth 6)"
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

        Write-Verbose -Message "Setting configuration of the Entra ID Certificate Based Application Configuration with DisplayName {$($this.DisplayName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        #TODO: Remove during the next breaking change
        foreach ($propertyName in @('Issuer', 'IssuerSubjectKeyIdentifier'))
        {
            if ($this.TrustedCertificateAuthorities | Where-Object -Property $propertyName)
            {
                Write-Warning -Message "The property '$propertyName' of 'TrustedCertificateAuthorities' is deprecated and will be ignored. It will be removed in a future release."
            }
        }

        Write-Verbose -Message "SET: Resolving current instance state"
        $currentInstance = $this.Get().ToHashtable()
        Write-Verbose -Message "SET: Current instance Ensure = $($currentInstance.Ensure)"

        # CREATE
        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Entra ID Certificate Based Application Configuration with DisplayName {$($this.DisplayName)}"

            $params = @{
                displayName = $this.DisplayName
            }

            if (-not [System.String]::IsNullOrEmpty($this.Description))
            {
                $params.description = $this.Description
            }

            try
            {
                if ($null -ne $this.TrustedCertificateAuthorities)
                {
                    $params.trustedCertificateAuthorities = @()
                    foreach ($ca in $this.TrustedCertificateAuthorities)
                    {
                        $normalizedCertificate = $this.ConvertToBase64CertificateValue($ca.Certificate)
                        $caParams = @{
                            certificate     = $normalizedCertificate
                            isRootAuthority = $ca.IsRootAuthority
                        }

                        $params.trustedCertificateAuthorities += $caParams
                    }
                }
                $newConfig = New-MgBetaDirectoryCertificateAuthorityCertificateBasedApplicationConfiguration -BodyParameter $params
            }
            catch
            {
                Write-Verbose -Message "Error creating certificate configuration: $_"
                throw
            }
        }
        # UPDATE
        elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Entra ID Certificate Based Application Configuration with DisplayName {$($this.DisplayName)}"

            $updateParams = @{
                DisplayName = $this.DisplayName
            }

            if (-not [System.String]::IsNullOrEmpty($this.Description))
            {
                $updateParams.Description = $this.Description
            }

            try
            {
                Update-MgBetaDirectoryCertificateAuthorityCertificateBasedApplicationConfiguration `
                    -CertificateBasedApplicationConfigurationId $currentInstance.Id `
                    -BodyParameter $updateParams

                # Compare and update trusted certificate authorities
                # Note: For simplicity, we'll check if the count differs or if any certificate data changed
                $updateCAs = $false

                if ($null -ne $this.TrustedCertificateAuthorities -and $null -eq $currentInstance.TrustedCertificateAuthorities)
                {
                    $updateCAs = $true
                }
                elseif ($null -ne $this.TrustedCertificateAuthorities -and $null -ne $currentInstance.TrustedCertificateAuthorities)
                {
                    if ($this.TrustedCertificateAuthorities.Count -ne $currentInstance.TrustedCertificateAuthorities.Count)
                    {
                        $updateCAs = $true
                    }
                    else
                    {
                        # Check if any certificate differs
                        for ($i = 0; $i -lt $this.TrustedCertificateAuthorities.Count; $i++)
                        {
                            $desiredCertificate = $this.ConvertToBase64CertificateValue($this.TrustedCertificateAuthorities[$i].Certificate)
                            $currentCertificate = $this.ConvertToBase64CertificateValue($currentInstance.TrustedCertificateAuthorities[$i].Certificate)
                            if ($desiredCertificate -ne $currentCertificate -or
                                $this.TrustedCertificateAuthorities[$i].IsRootAuthority -ne $currentInstance.TrustedCertificateAuthorities[$i].IsRootAuthority)
                            {
                                $updateCAs = $true
                                break
                            }
                        }
                    }
                }

                if ($updateCAs)
                {
                    Write-Verbose -Message "Certificate authorities need to be updated"

                    # Get current certificate authorities to compare
                    $currentCAs = Get-MgBetaDirectoryCertificateAuthorityCertificateBasedApplicationConfigurationTrustedCertificateAuthority `
                        -CertificateBasedApplicationConfigurationId $currentInstance.Id

                    # Graph allows only one root authority and doesn't allow its removal
                    $currentRoot = $currentCAs | Where-Object -Property IsRootAuthority -EQ $true
                    $desiredRoot = $this.TrustedCertificateAuthorities | Where-Object -Property IsRootAuthority -EQ $true
                    $currentRootCertificate = $this.ConvertToBase64CertificateValue($currentRoot.Certificate)
                    $desiredRootCertificate = $this.ConvertToBase64CertificateValue($desiredRoot.Certificate)
                    $replaceRoot = $null -ne $currentRoot -and $null -ne $desiredRoot -and $currentRootCertificate -ne $desiredRootCertificate

                    # Remove certificate authorities that are no longer needed
                    foreach ($currentCA in $currentCAs)
                    {
                        $found = $false
                        $currentCertificate = $this.ConvertToBase64CertificateValue($currentCA.Certificate)

                        if ($null -ne $this.TrustedCertificateAuthorities)
                        {
                            foreach ($desiredCA in $this.TrustedCertificateAuthorities)
                            {
                                $desiredCertificate = $this.ConvertToBase64CertificateValue($desiredCA.Certificate)

                                if ($currentCertificate -eq $desiredCertificate)
                                {
                                    $found = $true
                                    break
                                }
                            }
                        }

                        $isReplacedRoot = $replaceRoot -and $currentCA.IsRootAuthority
                        if (-not $found -and -not $isReplacedRoot)
                        {
                            Write-Verbose -Message "Removing certificate authority: $($currentCA.Issuer)"
                            Remove-MgBetaDirectoryCertificateAuthorityCertificateBasedApplicationConfigurationTrustedCertificateAuthority `
                                -CertificateBasedApplicationConfigurationId $currentInstance.Id `
                                -CertificateAuthorityAsEntityId $currentCA.Id `
                                -ErrorAction Stop
                        }
                    }

                    # The certificates of the other authorities must match the root authority
                    if ($replaceRoot)
                    {
                        Write-Verbose -Message "Replacing root certificate authority: $($currentRoot.Issuer)"
                        $rootParams = @{
                            Certificate     = $desiredRootCertificate
                            IsRootAuthority = $true
                        }

                        $this.InvokeWithRetry({
                                Update-MgBetaDirectoryCertificateAuthorityCertificateBasedApplicationConfigurationTrustedCertificateAuthority `
                                    -CertificateBasedApplicationConfigurationId $currentInstance.Id `
                                    -CertificateAuthorityAsEntityId $currentRoot.Id `
                                    -BodyParameter $rootParams `
                                    -ErrorAction Stop
                            })
                        $currentRoot.Certificate = $desiredRootCertificate
                    }

                    # Add or update certificate authorities
                    if ($null -ne $this.TrustedCertificateAuthorities)
                    {
                        foreach ($desiredCA in $this.TrustedCertificateAuthorities)
                        {
                            $existingCA = $null
                            $desiredCertificate = $this.ConvertToBase64CertificateValue($desiredCA.Certificate)

                            foreach ($currentCA in $currentCAs)
                            {

                                $currentCertificate = $this.ConvertToBase64CertificateValue($currentCA.Certificate)
                                if ($currentCertificate -eq $desiredCertificate)
                                {
                                    $existingCA = $currentCA
                                    break
                                }
                            }

                            if ($null -eq $existingCA)
                            {
                                # Add new certificate authority
                                Write-Verbose -Message "Adding certificate authority: $($desiredCA.Issuer)"
                                $caParams = @{
                                    Certificate     = $desiredCertificate
                                    IsRootAuthority = $desiredCA.IsRootAuthority
                                }

                                $this.InvokeWithRetry({
                                        New-MgBetaDirectoryCertificateAuthorityCertificateBasedApplicationConfigurationTrustedCertificateAuthority `
                                            -CertificateBasedApplicationConfigurationId $currentInstance.Id `
                                            -BodyParameter $caParams `
                                            -ErrorAction Stop
                                    })
                            }
                            else
                            {
                                # Update existing certificate authority if needed
                                $needsUpdate = $false
                                if ($existingCA.IsRootAuthority -ne $desiredCA.IsRootAuthority)
                                {
                                    $needsUpdate = $true
                                }

                                if ($needsUpdate)
                                {
                                    Write-Verbose -Message "Updating certificate authority: $($desiredCA.Issuer)"
                                    $updateCAParams = @{
                                        Certificate     = $desiredCertificate
                                        IsRootAuthority = $desiredCA.IsRootAuthority
                                    }

                                    Update-MgBetaDirectoryCertificateAuthorityCertificateBasedApplicationConfigurationTrustedCertificateAuthority `
                                        -CertificateBasedApplicationConfigurationId $currentInstance.Id `
                                        -CertificateAuthorityAsEntityId $existingCA.Id `
                                        -BodyParameter $updateCAParams
                                }
                            }
                        }
                    }
                }
            }
            catch
            {
                Write-Verbose -Message "Error updating certificate configuration: $_"
                throw
            }
        }
        # REMOVE
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Entra ID Certificate Based Application Configuration with DisplayName {$($this.DisplayName)}"

            try
            {
                Remove-MgBetaDirectoryCertificateAuthorityCertificateBasedApplicationConfiguration `
                    -CertificateBasedApplicationConfigurationId $currentInstance.Id
            }
            catch
            {
                Write-Verbose -Message "Error removing certificate configuration: $_"
                throw
            }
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
        return Get-MgBetaDirectoryCertificateAuthorityCertificateBasedApplicationConfiguration -All -ErrorAction Stop
    }

    [System.Collections.Hashtable] GetCompareParameters()
    {
        return @{
            ExcludedProperties = @('Issuer', 'IssuerSubjectKeyIdentifier')
        }
    }

    # Graph doesn't accept a certificate for some seconds after the other authorities were changed
    hidden [void] InvokeWithRetry([System.Management.Automation.ScriptBlock] $Command)
    {
        $state = @{ Error = $null }
        $isAccepted = Wait-M365DSCCondition -Description "the change of the certificate authorities of {$($this.DisplayName)}" -MaxAttempts 12 -ScriptBlock {
            try
            {
                $null = & $Command
                return $true
            }
            catch
            {
                $state.Error = $_
                return $false
            }
        }
        if (-not $isAccepted)
        {
            throw $state.Error
        }
    }

    # Returns [System.Object] rather than [System.String] on purpose: the trailing branch hands back
    # $CertificateValue unchanged, which may be $null, and a [System.String]-typed method would
    # convert that $null to an empty string.
    hidden [System.Object] ConvertToBase64CertificateValue([System.Object] $CertificateValue)
    {
        if ($CertificateValue -is [System.Security.Cryptography.X509Certificates.X509Certificate2])
        {
            return [System.Convert]::ToBase64String($CertificateValue.RawData)
        }
        elseif ($CertificateValue -is [System.Byte[]])
        {
            return [System.Convert]::ToBase64String($CertificateValue)
        }
        elseif ($null -ne $CertificateValue -and -not ($CertificateValue -is [System.String]))
        {
            return $CertificateValue.ToString()
        }

        return $CertificateValue
    }
}

class MSFT_AADCertificateBasedApplicationConfigurationTrustedCertificateAuthority
{
    [DscProperty()]
    [System.ComponentModel.Description('The certificate data in base64 encoded format.')]
    [System.String] $Certificate

    [DscProperty()]
    [System.ComponentModel.Description('Indicates if the certificate is a root authority.')]
    [System.Nullable[System.Boolean]] $IsRootAuthority

    #TODO: Remove during the next breaking change
    [DscProperty()]
    [System.ComponentModel.Description('The issuer of the certificate. Deprecated, this property has no effect.')]
    [System.String] $Issuer

    #TODO: Remove during the next breaking change
    [DscProperty()]
    [System.ComponentModel.Description('The subject key identifier of the issuer. Deprecated, this property has no effect.')]
    [System.String] $IssuerSubjectKeyIdentifier
}
