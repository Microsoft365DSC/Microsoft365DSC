using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class IntuneCloudCertificationAuthority : M365DSCIntuneResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('The configured cryptography and key size in bits used to generate the certification authority certificate. Cannot be changed after creation.')]
    [ValidateSet('rsa2048', 'rsa3072', 'rsa4096', 'eCP256', 'eCP256k', 'eCP384', 'eCP521')]
    [System.String] $CertificateKeySize

    [DscProperty()]
    [System.ComponentModel.Description('The display name or id of the issuer (parent) certification authority. Required for the type issuingCertificationAuthority. Cannot be changed after creation.')]
    [System.String] $CertificationAuthorityIssuerId

    [DscProperty()]
    [System.ComponentModel.Description('Cloud certification authority current status. After cloud certification authorities are created their status is set to active. Issuing certification authorities can be set to paused to stop issuing certificates.')]
    [ValidateSet('active', 'paused', 'revoked', 'signingPending', 'expired')]
    [System.String] $CertificationAuthorityStatus

    [DscProperty()]
    [System.ComponentModel.Description('Certification authority certificate hashing algorithm. Cannot be changed after creation.')]
    [ValidateSet('sha256', 'sha384', 'sha512')]
    [System.String] $CloudCertificationAuthorityHashingAlgorithm

    [DscProperty()]
    [System.ComponentModel.Description('The certification authority type. rootCertificationAuthority value indicates root certification authorities that be used to create issuing certification authorities. issuingCertificationAuthority value indicates that a certification authority can be used to issue leaf certificates. Cannot be changed after creation.')]
    [ValidateSet('rootCertificationAuthority', 'issuingCertificationAuthority', 'issuingCertificationAuthorityWithExternalRoot')]
    [System.String] $CloudCertificationAuthorityType

    [DscProperty()]
    [System.ComponentModel.Description('The common name of the certificate subject name, which must be unique. This property is a relative distinguished name used to compose the certificate subject name. Cannot be changed after creation.')]
    [System.String] $CommonName

    [DscProperty()]
    [System.ComponentModel.Description('The country name that is used to compose the subject name of a certification authority certificate. Example: US. Cannot be changed after creation.')]
    [System.String] $CountryName

    [DscProperty()]
    [System.ComponentModel.Description('The certification authority description displayed in the Intune admin console.')]
    [System.String] $Description

    [DscProperty(Key)]
    [System.ComponentModel.Description('The certification authority display name the Intune admin console.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The certificate extended key usages, which specify the usage capabilities of the certificate. Cannot be changed after creation.')]
    [MSFT_MicrosoftGraphextendedKeyUsage[]] $ExtendedKeyUsages

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for an entity. Read-only.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('The locality (town, city, etc.) name that is used to compose the subject name of a certification authority certificate. Example: Redmond. Cannot be changed after creation.')]
    [System.String] $LocalityName

    [DscProperty()]
    [System.ComponentModel.Description('The organization name that is used as a distinguished name in the subject name of a certification authority certificate. Example: Microsoft. Cannot be changed after creation.')]
    [System.String] $OrganizationName

    [DscProperty()]
    [System.ComponentModel.Description('The organization unit name that is used as a distinguished name in the subject name of a certification authority certificate. Example: Security. Cannot be changed after creation.')]
    [System.String] $OrganizationUnit

    [DscProperty()]
    [System.ComponentModel.Description('List of Scope Tags for this entity instance. Scope tags limit access to an entity instance.')]
    [System.String[]] $RoleScopeTagIds

    [DscProperty()]
    [System.ComponentModel.Description('The state or province name that is used to compose the subject name of a certification authority certificate. Example: Washington. Cannot be changed after creation.')]
    [System.String] $StateName

    [DscProperty()]
    [System.ComponentModel.Description('The certification authority validity period in years configured by admins. Cannot be changed after creation.')]
    [System.Nullable[System.Int32]] $ValidityPeriodInYears

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the authority should exist.')]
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

    [IntuneCloudCertificationAuthority] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [IntuneCloudCertificationAuthority]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Intune Cloud Certification Authority with Id {$($this.Id)} and DisplayName {$($this.DisplayName)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Id -ne $this.Id)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                # The service answers with error 500 when the id does not exist.
                $authorities = Get-MgBetaDeviceManagementCloudCertificationAuthority -All -ErrorAction Stop
                $getValue = $authorities | Where-Object -Property Id -EQ $this.Id
                if ($null -eq $getValue)
                {
                    $getValue = $authorities | Where-Object -Property DisplayName -EQ $this.DisplayName | Select-Object -First 1
                }

                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the Intune Cloud Certification Authority with Id {$($this.Id)} and DisplayName {$($this.DisplayName)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Intune Cloud Certification Authority with Id {$($this.Id)} and DisplayName {$($this.DisplayName)}"

            $issuer = $null
            if ($getValue.CloudCertificationAuthorityType -eq 'issuingCertificationAuthority')
            {
                $issuer = $getValue.CertificationAuthorityIssuerId
                if ($issuer -ne $this.CertificationAuthorityIssuerId)
                {
                    $issuer = (Get-MgBetaDeviceManagementCloudCertificationAuthority -CloudCertificationAuthorityId $issuer -ErrorAction Stop).DisplayName
                }
            }

            $result = @{
                CertificateKeySize                          = $getValue.CertificateKeySize
                CertificationAuthorityIssuerId              = $issuer
                CertificationAuthorityStatus                = $getValue.CertificationAuthorityStatus
                CloudCertificationAuthorityHashingAlgorithm = $getValue.CloudCertificationAuthorityHashingAlgorithm
                CloudCertificationAuthorityType             = $getValue.CloudCertificationAuthorityType
                CommonName                                  = $getValue.CommonName
                CountryName                                 = $getValue.CountryName
                Description                                 = $getValue.Description
                DisplayName                                 = $getValue.DisplayName
                ExtendedKeyUsages                           = $this.GetComplexValue($getValue, 'ExtendedKeyUsages')
                Id                                          = $getValue.Id
                LocalityName                                = $getValue.LocalityName
                OrganizationName                            = $getValue.OrganizationName
                OrganizationUnit                            = $getValue.OrganizationUnit
                RoleScopeTagIds                             = Resolve-M365DSCIntuneRoleScopeTagNames -CurrentValues $getValue.RoleScopeTagIds -DesiredValues $this.RoleScopeTagIds
                StateName                                   = $getValue.StateName
                ValidityPeriodInYears                       = $getValue.ValidityPeriodInYears
                Ensure                                      = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Intune Cloud Certification Authority with Id {$($this.Id)} and DisplayName {$($this.DisplayName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            $currentInstance = $this.Get().ToHashtable()

            $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

            if ($boundParameters.ContainsKey('RoleScopeTagIds'))
            {
                $boundParameters.RoleScopeTagIds = Resolve-M365DSCIntuneRoleScopeTagIds -RoleScopeTagIds $this.RoleScopeTagIds
            }

            $boundParameters = Rename-M365DSCCimInstanceParameter -Properties $boundParameters
            $boundParameters.Remove('Id') | Out-Null
            $boundParameters.Remove('CertificationAuthorityStatus') | Out-Null

            if ($this.Ensure -eq 'Present')
            {
                if ($currentInstance.Ensure -eq 'Absent')
                {
                    Write-Verbose -Message "Creating the Intune Cloud Certification Authority with DisplayName {$($this.DisplayName)}"
                    if ($this.CloudCertificationAuthorityType -eq 'issuingCertificationAuthorityWithExternalRoot')
                    {
                        throw "The Intune Cloud Certification Authority {$($this.DisplayName)} has an external root. Create it in the Intune admin center."
                    }
                    if (-not [System.String]::IsNullOrEmpty($this.CertificationAuthorityIssuerId))
                    {
                        $boundParameters.CertificationAuthorityIssuerId = $this.GetIssuerId()
                    }
                    $authority = New-MgBetaDeviceManagementCloudCertificationAuthority -BodyParameter $boundParameters
                }
                else
                {
                    Write-Verbose -Message "Updating the Intune Cloud Certification Authority with Id {$($currentInstance.Id)}"
                    $updateParameters = @{}
                    foreach ($propertyName in $boundParameters.Keys)
                    {
                        if ($propertyName -in @('Description', 'DisplayName', 'RoleScopeTagIds'))
                        {
                            $updateParameters.Add($propertyName, $boundParameters.$propertyName)
                            continue
                        }

                        $currentValue = $currentInstance.$propertyName
                        $desiredValue = $boundParameters.$propertyName
                        if ($propertyName -eq 'ExtendedKeyUsages')
                        {
                            $currentValue = ($currentValue.ObjectIdentifier | Sort-Object) -join ','
                            $desiredValue = ($desiredValue.ObjectIdentifier | Sort-Object) -join ','
                        }
                        if ($desiredValue -ne $currentValue)
                        {
                            throw "The $propertyName of the Intune Cloud Certification Authority {$($this.DisplayName)} cannot be changed after creation."
                        }
                    }
                    $authority = Update-MgBetaDeviceManagementCloudCertificationAuthority -CloudCertificationAuthorityId $currentInstance.Id -BodyParameter $updateParameters
                }

                if (-not [System.String]::IsNullOrEmpty($this.CertificationAuthorityStatus) -and $this.CertificationAuthorityStatus -ne $authority.CertificationAuthorityStatus)
                {
                    Write-Verbose -Message "Changing the status of the Intune Cloud Certification Authority with Id {$($authority.Id)} to {$($this.CertificationAuthorityStatus)}"
                    $statusParameters = @{
                        certificationAuthorityStatus  = $this.CertificationAuthorityStatus
                        certificationAuthorityVersion = $authority.VersionNumber
                    }
                    Invoke-MgBetaChangeDeviceManagementCloudCertificationAuthorityStatus -CloudCertificationAuthorityId $authority.Id -BodyParameter $statusParameters | Out-Null
                }
            }
            elseif ($currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing the Intune Cloud Certification Authority with Id {$($currentInstance.Id)}"

                # The service deletes an issuing authority only after it was paused and revoked.
                if ($currentInstance.CloudCertificationAuthorityType -ne 'rootCertificationAuthority' -and $currentInstance.CertificationAuthorityStatus -in @('active', 'paused'))
                {
                    $authority = Get-MgBetaDeviceManagementCloudCertificationAuthority -CloudCertificationAuthorityId $currentInstance.Id -ErrorAction Stop
                    if ($authority.CertificationAuthorityStatus -eq 'active')
                    {
                        $statusParameters = @{
                            certificationAuthorityStatus  = 'paused'
                            certificationAuthorityVersion = $authority.VersionNumber
                        }
                        Invoke-MgBetaChangeDeviceManagementCloudCertificationAuthorityStatus -CloudCertificationAuthorityId $currentInstance.Id -BodyParameter $statusParameters | Out-Null
                    }
                    Revoke-MgBetaDeviceManagementCloudCertificationAuthorityCertificate -CloudCertificationAuthorityId $currentInstance.Id -BodyParameter @{ certificationAuthorityVersion = $authority.VersionNumber } | Out-Null
                }
                Remove-MgBetaDeviceManagementCloudCertificationAuthority -CloudCertificationAuthorityId $currentInstance.Id | Out-Null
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

    hidden [System.String] GetIssuerId()
    {
        $authorities = Get-MgBetaDeviceManagementCloudCertificationAuthority -All -ErrorAction Stop
        $issuer = $authorities | Where-Object -FilterScript { $this.CertificationAuthorityIssuerId -in @($_.Id, $_.DisplayName) } | Select-Object -First 1
        if ($null -eq $issuer)
        {
            throw "The issuer {$($this.CertificationAuthorityIssuerId)} of the Intune Cloud Certification Authority {$($this.DisplayName)} was not found."
        }

        return $issuer.Id
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-MgBetaDeviceManagementCloudCertificationAuthority -All -Filter $this.Filter -ErrorAction Stop
    }
}

class MSFT_MicrosoftGraphextendedKeyUsage
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Extended Key Usage Name')]
    [System.String] $Name

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Extended Key Usage Object Identifier')]
    [System.String] $ObjectIdentifier
}
