using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADPublicKeyInfrastructureCertificateBasedAuthConfiguration : M365DSCResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('The collection of certificate authorities contained in this public key infrastructure resource.')]
    [MSFT_MicrosoftGraphCertificateAuthorityDetail[]] $CertificateAuthorities

    [DscProperty(Key)]
    [System.ComponentModel.Description('The name of the object. Maximum length is 256 characters.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for an entity. Read-only.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the configuration should exist.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('Credentials for the Microsoft Graph delegated permissions.')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID tenant used for authentication.')]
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

    [AADPublicKeyInfrastructureCertificateBasedAuthConfiguration] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADPublicKeyInfrastructureCertificateBasedAuthConfiguration]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of Entra ID Public Key Infrastructure Certificate Based Auth Configuration {$($this.DisplayName)}"

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            Confirm-M365DSCDependencies

            $this.AddTelemetry('Get')

            $nullResult = $this.GetBoundParameters()
            $nullResult.Ensure = 'Absent'

            if (-not $this.ExportedInstance -or $this.ExportedInstance.Id -ne $this.Id)
            {
                $getValue = $null
                if (-not [System.String]::IsNullOrEmpty($this.Id))
                {
                    $getValue = Get-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfiguration -CertificateBasedAuthPkiId $this.Id `
                        -ErrorAction SilentlyContinue
                }

                if ($null -eq $getValue -and -not [System.String]::IsNullOrEmpty($this.DisplayName))
                {
                    $getValue = Get-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfiguration `
                        -Filter "displayName eq '$($this.DisplayName -replace "'", "''")'" `
                        -ErrorAction SilentlyContinue | Select-Object -First 1
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            if ($null -eq $getValue)
            {
                Write-Verbose -Message "No Entra ID Public Key Infrastructure Certificate Based Auth Configuration with DisplayName {$($this.DisplayName)} was found"
                return $this.AsResult($nullResult)
            }

            Write-Verbose -Message "Found Entra ID Public Key Infrastructure Certificate Based Auth Configuration with DisplayName {$($this.DisplayName)}"

            $getCertificateAuthorities = Get-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfigurationCertificateAuthority `
                -CertificateBasedAuthPkiId $getValue.Id `
                -All `
                -ErrorAction Stop

            $complexCertificateAuthorities = @()
            foreach ($currentCertificateAuthorities in $getCertificateAuthorities)
            {
                $myCertificateAuthorities = [ordered]@{}
                $myCertificateAuthorities.Add('Certificate', $currentCertificateAuthorities.certificate)
                $myCertificateAuthorities.Add('CertificateAuthorityType', $currentCertificateAuthorities.certificateAuthorityType)
                $myCertificateAuthorities.Add('CertificateRevocationListUrl', $currentCertificateAuthorities.certificateRevocationListUrl)
                $myCertificateAuthorities.Add('DeltaCertificateRevocationListUrl', $currentCertificateAuthorities.deltaCertificateRevocationListUrl)
                $myCertificateAuthorities.Add('IsIssuerHintEnabled', $currentCertificateAuthorities.isIssuerHintEnabled)
                if ($myCertificateAuthorities.values.Where({ $null -ne $_ }).Count -gt 0)
                {
                    $complexCertificateAuthorities += $myCertificateAuthorities
                }
            }

            $result = @{
                CertificateAuthorities = [Array]$complexCertificateAuthorities
                DisplayName            = $getValue.DisplayName
                Id                     = $getValue.Id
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

        Write-Verbose -Message "Setting configuration of Entra ID Public Key Infrastructure Certificate Based Auth Configuration {$($this.DisplayName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            $currentInstance = $this.Get().ToHashtable()

            if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating new Entra ID Public Key Infrastructure Certificate Based Auth Configuration {$($this.DisplayName)}"

                $createParameters = @{
                    displayName = $this.DisplayName
                }

                $newInstance = New-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfiguration -BodyParameter $createParameters

                foreach ($certificateAuthority in $this.CertificateAuthorities)
                {
                    $certificateAuthorityBody = Rename-M365DSCCimInstanceParameter -Properties $certificateAuthority
                    Invoke-M365DSCCommand -ScriptBlock {
                        New-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfigurationCertificateAuthority -CertificateBasedAuthPkiId $newInstance.id `
                            -BodyParameter $certificateAuthorityBody `
                            -ErrorAction Stop
                    } -RetryOnNotFoundError -MaxRetries 5 | Out-Null
                }
            }
            elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Updating Entra ID Public Key Infrastructure Certificate Based Auth Configuration {$($this.DisplayName)}"

                if ($currentInstance.DisplayName -cne $this.DisplayName)
                {
                    $updateParameters = @{
                        displayName = $this.DisplayName
                    }

                    Update-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfiguration -CertificateBasedAuthPkiId $currentInstance.Id -BodyParameter $updateParameters | Out-Null
                }

                if ($null -ne $this.CertificateAuthorities)
                {
                    $currentCertificateAuthorities = Get-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfigurationCertificateAuthority `
                        -CertificateBasedAuthPkiId $currentInstance.Id `
                        -All `
                        -ErrorAction Stop

                    $desiredThumbprints = @()
                    foreach ($certificateAuthority in $this.CertificateAuthorities)
                    {
                        $certificateAuthorityBody = Rename-M365DSCCimInstanceParameter -Properties $certificateAuthority
                        $thumbprint = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new([System.Convert]::FromBase64String($certificateAuthority.Certificate)).Thumbprint
                        $desiredThumbprints += $thumbprint

                        $existingCertificateAuthority = $currentCertificateAuthorities | Where-Object -Property thumbprint -EQ $thumbprint
                        if ($null -eq $existingCertificateAuthority)
                        {
                            Write-Verbose -Message "Adding certificate authority with thumbprint {$thumbprint}"
                            Invoke-M365DSCCommand -ScriptBlock {
                                New-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfigurationCertificateAuthority -CertificateBasedAuthPkiId $currentInstance.Id `
                                    -BodyParameter $certificateAuthorityBody `
                                    -ErrorAction Stop
                            } -RetryOnNotFoundError -MaxRetries 5 | Out-Null
                        }
                        else
                        {
                            Write-Verbose -Message "Updating certificate authority with thumbprint {$thumbprint}"
                            Invoke-M365DSCCommand -ScriptBlock {
                                Update-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfigurationCertificateAuthority -CertificateBasedAuthPkiId $currentInstance.Id `
                                    -CertificateAuthorityDetailId $existingCertificateAuthority.id `
                                    -BodyParameter $certificateAuthorityBody `
                                    -ErrorAction Stop
                            } -RetryOnNotFoundError -MaxRetries 5 | Out-Null
                        }
                    }

                    foreach ($currentCertificateAuthority in $currentCertificateAuthorities)
                    {
                        if ($currentCertificateAuthority.thumbprint -notin $desiredThumbprints)
                        {
                            Write-Verbose -Message "Removing certificate authority with thumbprint {$($currentCertificateAuthority.thumbprint)}"
                            Invoke-M365DSCCommand -ScriptBlock {
                                Remove-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfigurationCertificateAuthority -CertificateBasedAuthPkiId $currentInstance.Id `
                                    -CertificateAuthorityDetailId $currentCertificateAuthority.id `
                                    -ErrorAction Stop
                            } -RetryOnNotFoundError -MaxRetries 5 | Out-Null
                        }
                    }
                }
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing Entra ID Public Key Infrastructure Certificate Based Auth Configuration {$($this.DisplayName)}"

                $currentCertificateAuthorities = Get-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfigurationCertificateAuthority `
                    -CertificateBasedAuthPkiId $currentInstance.Id `
                    -All `
                    -ErrorAction Stop
                foreach ($currentCertificateAuthority in $currentCertificateAuthorities)
                {
                    Invoke-M365DSCCommand -ScriptBlock {
                        Remove-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfigurationCertificateAuthority -CertificateBasedAuthPkiId $currentInstance.Id `
                            -CertificateAuthorityDetailId $currentCertificateAuthority.id `
                            -ErrorAction Stop
                    } -RetryOnNotFoundError -MaxRetries 5 | Out-Null
                }

                if ($currentCertificateAuthorities.Count -gt 0)
                {
                    $null = Wait-M365DSCCondition -Description "removal of the certificate authorities of {$($this.DisplayName)}" -ConsecutiveCount 2 -ScriptBlock {
                        $null -eq (Get-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfigurationCertificateAuthority -CertificateBasedAuthPkiId $currentInstance.Id -All -ErrorAction Stop)
                    }
                }

                Invoke-M365DSCCommand -ScriptBlock {
                    Remove-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfiguration -CertificateBasedAuthPkiId $currentInstance.Id -ErrorAction Stop
                } | Out-Null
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

    [string] Export()
    {
        if ($this.RequiresPowerShellCore())
        {
            return [string] $this.InvokeInPowerShellCore('Export')
        }

        $ConnectionMode = $this.Connect('MicrosoftGraph')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        try
        {
            [array] $exportedInstances = Get-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfiguration -All -Filter $this.Filter `
                -ErrorAction Stop

            $dscContent = [System.Text.StringBuilder]::new()
            $i = 1

            if ($exportedInstances.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }

            foreach ($exportedInstance in $exportedInstances)
            {
                if ($null -ne $Global:M365DSCExportResourceInstancesCount)
                {
                    $Global:M365DSCExportResourceInstancesCount++
                }

                Write-M365DSCHost -Message "    |---[$i/$($exportedInstances.Count)] $($exportedInstance.DisplayName)" -DeferWrite

                $Params = @{
                    Id          = $exportedInstance.Id
                    DisplayName = $exportedInstance.DisplayName
                }

                $this.ExportedInstance = $exportedInstance
                $Results = $this.GetForExport($Params)

                if ($null -ne $Results.CertificateAuthorities)
                {
                    $complexTypeStringResult = Get-M365DSCDRGComplexTypeToString `
                        -ComplexObject $Results.CertificateAuthorities `
                        -CIMInstanceName 'MSFT_MicrosoftGraphCertificateAuthorityDetail'
                    if (-not [System.String]::IsNullOrWhiteSpace($complexTypeStringResult))
                    {
                        $Results.CertificateAuthorities = $complexTypeStringResult
                    }
                    else
                    {
                        $Results.Remove('CertificateAuthorities') | Out-Null
                    }
                }
                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential `
                    -NoEscape @('CertificateAuthorities')
                [void]$dscContent.Append($currentDSCBlock)
                Save-M365DSCPartialExport -Content $currentDSCBlock `
                    -FileName $Global:PartialExportFileName

                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
                $i++
            }

            return $dscContent.ToString()
        }
        catch
        {
            Write-M365DSCHost -Message $Global:M365DSCEmojiRedX

            $this.LogError($_, 'Error during Export:')

            throw
        }
    }
}

class MSFT_MicrosoftGraphCertificateAuthorityDetail
{
    [DscProperty()]
    [System.ComponentModel.Description('The public key of the certificate authority.')]
    [System.String] $Certificate

    [DscProperty()]
    [System.ComponentModel.Description('The type of certificate authority. The possible values are: root, intermediate, unknownFutureValue. Supports $filter (eq).')]
    [ValidateSet('root', 'intermediate', 'unknownFutureValue')]
    [System.String] $CertificateAuthorityType

    [DscProperty()]
    [System.ComponentModel.Description('The URL to check if the certificate is revoked.')]
    [System.String] $CertificateRevocationListUrl

    [DscProperty()]
    [System.ComponentModel.Description('The URL to check to find out whether the certificate is revoked.')]
    [System.String] $DeltaCertificateRevocationListUrl

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the certificate picker presents the certificate authority to the user to use for authentication. Default value is false. Optional.')]
    [System.Nullable[System.Boolean]] $IsIssuerHintEnabled
}
