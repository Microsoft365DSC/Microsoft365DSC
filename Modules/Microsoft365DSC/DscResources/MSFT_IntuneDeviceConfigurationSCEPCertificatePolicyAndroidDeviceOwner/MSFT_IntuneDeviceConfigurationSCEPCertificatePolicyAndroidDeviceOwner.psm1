using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class IntuneDeviceConfigurationSCEPCertificatePolicyAndroidDeviceOwner : M365DSCIntuneResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('Represents the assignment to the Intune policy.')]
    [MSFT_DeviceManagementConfigurationPolicyAssignments[]] $Assignments

    [DscProperty()]
    [System.ComponentModel.Description('Certificate access type. Possible values are: userApproval, specificApps.')]
    [ValidateSet('userApproval', 'specificApps')]
    [System.String] $CertificateAccessType

    [DscProperty()]
    [System.ComponentModel.Description('Target store certificate. Possible values are: user, machine.')]
    [ValidateSet('user', 'machine')]
    [System.String] $CertificateStore

    [DscProperty()]
    [System.ComponentModel.Description('Scale for the Certificate Validity Period. Possible values are: days, months, years.')]
    [ValidateSet('days', 'months', 'years')]
    [System.String] $CertificateValidityPeriodScale

    [DscProperty()]
    [System.ComponentModel.Description('Value for the Certificate Validity Period.')]
    [System.Nullable[System.Int32]] $CertificateValidityPeriodValue

    [DscProperty()]
    [System.ComponentModel.Description('Custom Subject Alternative Name Settings. This collection can contain a maximum of 500 elements.')]
    [MSFT_MicrosoftGraphcustomSubjectAlternativeName[]] $CustomSubjectAlternativeNames

    [DscProperty()]
    [System.ComponentModel.Description('Admin provided description of the Device Configuration.')]
    [System.String] $Description

    [DscProperty(Key)]
    [System.ComponentModel.Description('Admin provided name of the device configuration.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('Extended Key Usage (EKU) settings. This collection can contain a maximum of 500 elements.')]
    [MSFT_MicrosoftGraphextendedKeyUsage[]] $ExtendedKeyUsages

    [DscProperty()]
    [System.ComponentModel.Description('SCEP Hash Algorithm. Possible values are: sha1, sha2.')]
    [ValidateSet('sha1', 'sha2', 'sha384', 'sha512')]
    [System.String[]] $HashAlgorithm

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for an entity. Read-only.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('SCEP Key Size. Possible values are: size1024, size2048, size4096.')]
    [ValidateSet('size1024', 'size2048', 'size4096', 'size3072')]
    [System.String] $KeySize

    [DscProperty()]
    [System.ComponentModel.Description('SCEP Key Usage. Possible values are: keyEncipherment, digitalSignature.')]
    [ValidateSet('keyEncipherment', 'digitalSignature')]
    [System.String[]] $KeyUsage

    [DscProperty()]
    [System.ComponentModel.Description('Certificate renewal threshold percentage. Valid values 1 to 99')]
    [System.Nullable[System.Int32]] $RenewalThresholdPercentage

    [DscProperty()]
    [System.ComponentModel.Description('List of Scope Tags for this Entity instance.')]
    [System.String[]] $RoleScopeTagIds

    [DscProperty()]
    [System.ComponentModel.Description('Trusted Root Certificate.')]
    [System.String] $RootCertificate

    [DscProperty()]
    [System.ComponentModel.Description('SCEP Server Url(s)')]
    [System.String[]] $ScepServerUrls

    [DscProperty()]
    [System.ComponentModel.Description('Certificate access information. This collection can contain a maximum of 50 elements.')]
    [MSFT_MicrosoftGraphAndroidDeviceOwnerSilentCertificateAccess[]] $SilentCertificateAccessDetails

    [DscProperty()]
    [System.ComponentModel.Description('Custom String that defines the AAD Attribute.')]
    [System.String] $SubjectAlternativeNameFormatString

    [DscProperty()]
    [System.ComponentModel.Description('Certificate Subject Alternative Name Type. Possible values are: none, emailAddress, userPrincipalName, customAzureADAttribute, domainNameService, universalResourceIdentifier.')]
    [ValidateSet('none', 'emailAddress', 'userPrincipalName', 'customAzureADAttribute', 'domainNameService', 'universalResourceIdentifier')]
    [System.String[]] $SubjectAlternativeNameType

    [DscProperty()]
    [System.ComponentModel.Description('Certificate Subject Name Format. Possible values are: commonName, commonNameIncludingEmail, commonNameAsEmail, custom, commonNameAsIMEI, commonNameAsSerialNumber, commonNameAsAadDeviceId, commonNameAsIntuneDeviceId, commonNameAsDurableDeviceId.')]
    [ValidateSet('commonName', 'commonNameIncludingEmail', 'commonNameAsEmail', 'custom', 'commonNameAsIMEI', 'commonNameAsSerialNumber', 'commonNameAsAadDeviceId', 'commonNameAsIntuneDeviceId', 'commonNameAsDurableDeviceId')]
    [System.String] $SubjectNameFormat

    [DscProperty()]
    [System.ComponentModel.Description('Custom format to use with SubjectNameFormat = Custom. Example: CN={{EmailAddress}},E={{EmailAddress}},OU=Enterprise Users,O=Contoso Corporation,L=Redmond,ST=WA,C=US')]
    [System.String] $SubjectNameFormatString

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the policy should exist.')]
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

    [IntuneDeviceConfigurationSCEPCertificatePolicyAndroidDeviceOwner] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [IntuneDeviceConfigurationSCEPCertificatePolicyAndroidDeviceOwner]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Intune Device Configuration SCEP Certificate Policy for Android Device Owner with DisplayName {$($this.DisplayName)}"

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
                    $getValue = Get-MgBetaDeviceManagementDeviceConfiguration -DeviceConfigurationId $this.Id `
                        -ErrorAction SilentlyContinue
                }

                if ($null -eq $getValue -and -not [System.String]::IsNullOrEmpty($this.DisplayName))
                {
                    $getValue = Get-MgBetaDeviceManagementDeviceConfiguration `
                        -Filter "displayName eq '$($this.DisplayName -replace "'", "''")' and isof('microsoft.graph.androidDeviceOwnerScepCertificateProfile')" `
                        -ErrorAction SilentlyContinue | Select-Object -First 1
                }

                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the Intune Device Configuration SCEP Certificate Policy for Android Device Owner with DisplayName {$($this.DisplayName)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Intune Device Configuration SCEP Certificate Policy for Android Device Owner with DisplayName {$($this.DisplayName)}"

            $result = @{
                CertificateAccessType              = $getValue.certificateAccessType
                CertificateStore                   = $getValue.certificateStore
                CertificateValidityPeriodScale     = $getValue.certificateValidityPeriodScale
                CertificateValidityPeriodValue     = $getValue.certificateValidityPeriodValue
                CustomSubjectAlternativeNames      = $this.GetComplexValue($getValue, 'CustomSubjectAlternativeNames')
                Description                        = $getValue.Description
                DisplayName                        = $getValue.DisplayName
                ExtendedKeyUsages                  = $this.GetComplexValue($getValue, 'ExtendedKeyUsages')
                HashAlgorithm                      = Get-M365DSCArrayFromProperty -PropertyValue ($getValue.hashAlgorithm -split ',') -ElementType ([System.String])
                Id                                 = $getValue.Id
                KeySize                            = $getValue.keySize
                KeyUsage                           = Get-M365DSCArrayFromProperty -PropertyValue ($getValue.keyUsage -split ',') -ElementType ([System.String])
                RenewalThresholdPercentage         = $getValue.renewalThresholdPercentage
                RoleScopeTagIds                    = Resolve-M365DSCIntuneRoleScopeTagNames -CurrentValues $getValue.RoleScopeTagIds -DesiredValues $this.RoleScopeTagIds
                RootCertificate                    = Get-M365DSCIntuneCertificateName -PolicyId $getValue.Id -ODataType 'microsoft.graph.androidDeviceOwnerScepCertificateProfile' -Name 'rootCertificate' -DesiredValues $this.RootCertificate
                ScepServerUrls                     = $getValue.scepServerUrls
                SilentCertificateAccessDetails     = $this.GetComplexValue($getValue, 'SilentCertificateAccessDetails')
                SubjectAlternativeNameFormatString = $getValue.subjectAlternativeNameFormatString
                SubjectAlternativeNameType         = Get-M365DSCArrayFromProperty -PropertyValue ($getValue.subjectAlternativeNameType -split ',') -ElementType ([System.String])
                SubjectNameFormat                  = $getValue.subjectNameFormat
                SubjectNameFormatString            = $getValue.subjectNameFormatString
                Ensure                             = 'Present'
            }

            $assignmentResult = Get-M365DSCIntuneAssignments -Instance $getValue -ScriptBlock {
                Get-MgBetaDeviceManagementDeviceConfigurationAssignment -DeviceConfigurationId $getValue.Id -ErrorAction SilentlyContinue
            }
            $result.Add('Assignments', $assignmentResult)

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

        Write-Verbose -Message "Setting configuration of the Intune Device Configuration SCEP Certificate Policy for Android Device Owner with DisplayName {$($this.DisplayName)}"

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
            $boundParameters.Remove('RootCertificate') | Out-Null
            $boundParameters.Remove('Assignments') | Out-Null
            $boundParameters.Add('@odata.type', '#microsoft.graph.androidDeviceOwnerScepCertificateProfile')

            foreach ($flagsProperty in @('hashAlgorithm', 'keyUsage', 'subjectAlternativeNameType'))
            {
                if ($boundParameters.ContainsKey($flagsProperty))
                {
                    $boundParameters[$flagsProperty] = $boundParameters[$flagsProperty] -join ','
                }
            }

            # The service only accepts userApproval together with the list of apps
            if ($this.CertificateAccessType -eq 'userApproval' -and -not $boundParameters.ContainsKey('silentCertificateAccessDetails'))
            {
                $boundParameters.silentCertificateAccessDetails = @()
            }

            $certificateIds = @{}
            if ($this.Ensure -eq 'Present' -and $this.GetBoundParameters().ContainsKey('RootCertificate'))
            {
                $certificateIds['rootCertificate'] = Resolve-M365DSCIntuneCertificateId -Certificate $this.RootCertificate -ODataType '#microsoft.graph.androidDeviceOwnerTrustedRootCertificate'
            }

            if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating the Intune Device Configuration SCEP Certificate Policy for Android Device Owner with DisplayName {$($this.DisplayName)}"

                $createParameters = $boundParameters
                $createParameters += ConvertTo-M365DSCIntuneCertificateBinding -CertificateIds $certificateIds

                $createdInstance = New-MgBetaDeviceManagementDeviceConfiguration -BodyParameter $createParameters

                $assignmentsHash = ConvertTo-IntunePolicyAssignment -IncludeDeviceFilter:$true -Assignments $this.Assignments
                if ($createdInstance.Id)
                {
                    Update-DeviceConfigurationPolicyAssignment `
                        -DeviceConfigurationPolicyId $createdInstance.Id `
                        -Targets $assignmentsHash `
                        -Repository 'deviceManagement/deviceConfigurations'
                }
            }
            elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Updating the Intune Device Configuration SCEP Certificate Policy for Android Device Owner with DisplayName {$($this.DisplayName)}"

                $updateParameters = $boundParameters

                Update-MgBetaDeviceManagementDeviceConfiguration -DeviceConfigurationId $currentInstance.Id -BodyParameter $updateParameters | Out-Null
                Update-M365DSCIntuneCertificateReference -PolicyId $currentInstance.Id `
                    -ODataType 'microsoft.graph.androidDeviceOwnerScepCertificateProfile' `
                    -CertificateIds $certificateIds

                if ($this.GetBoundParameters().ContainsKey('Assignments'))
                {
                    $assignmentsHash = ConvertTo-IntunePolicyAssignment -IncludeDeviceFilter:$true -Assignments $this.Assignments
                    if ($currentInstance.Id)
                    {
                        Update-DeviceConfigurationPolicyAssignment `
                            -DeviceConfigurationPolicyId $currentInstance.Id `
                            -Targets $assignmentsHash `
                            -Repository 'deviceManagement/deviceConfigurations'
                    }
                }
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing the Intune Device Configuration SCEP Certificate Policy for Android Device Owner with DisplayName {$($this.DisplayName)}"

                Remove-MgBetaDeviceManagementDeviceConfiguration -DeviceConfigurationId $currentInstance.Id | Out-Null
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

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-M365DSCExportCachedCollection -Collection 'deviceConfigurations' `
            -ODataType 'microsoft.graph.androidDeviceOwnerScepCertificateProfile' `
            -Filter $this.Filter
    }
}

class MSFT_DeviceManagementConfigurationPolicyAssignments
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The type of the target assignment.')]
    [ValidateSet('#microsoft.graph.cloudPcManagementGroupAssignmentTarget', '#microsoft.graph.groupAssignmentTarget', '#microsoft.graph.allLicensedUsersAssignmentTarget', '#microsoft.graph.allDevicesAssignmentTarget', '#microsoft.graph.exclusionGroupAssignmentTarget', '#microsoft.graph.configurationManagerCollectionAssignmentTarget')]
    [System.String] $dataType

    [DscProperty()]
    [System.ComponentModel.Description('The type of filter of the target assignment i.e. Exclude or Include. Possible values are:none, include, exclude.')]
    [ValidateSet('none', 'include', 'exclude')]
    [System.String] $deviceAndAppManagementAssignmentFilterType

    [DscProperty()]
    [System.ComponentModel.Description('The Id of the filter for the target assignment.')]
    [System.String] $deviceAndAppManagementAssignmentFilterId

    [DscProperty()]
    [System.ComponentModel.Description('The display name of the filter for the target assignment.')]
    [System.String] $deviceAndAppManagementAssignmentFilterDisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The group Id that is the target of the assignment.')]
    [System.String] $groupId

    [DscProperty()]
    [System.ComponentModel.Description('The group Display Name that is the target of the assignment.')]
    [System.String] $groupDisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The collection Id that is the target of the assignment.(ConfigMgr)')]
    [System.String] $collectionId
}

class MSFT_MicrosoftGraphcustomSubjectAlternativeName
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Custom SAN Name')]
    [System.String] $Name

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Custom SAN Type. Possible values are: none, emailAddress, userPrincipalName, customAzureADAttribute, domainNameService, universalResourceIdentifier.')]
    [ValidateSet('none', 'emailAddress', 'userPrincipalName', 'customAzureADAttribute', 'domainNameService', 'universalResourceIdentifier')]
    [System.String] $SanType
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

class MSFT_MicrosoftGraphAndroidDeviceOwnerSilentCertificateAccess
{
    [DscProperty()]
    [System.ComponentModel.Description('Package ID that has the pre-granted access to the certificate.')]
    [System.String] $PackageId
}
