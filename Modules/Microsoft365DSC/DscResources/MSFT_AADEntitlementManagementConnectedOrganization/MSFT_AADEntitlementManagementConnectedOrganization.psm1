using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADEntitlementManagementConnectedOrganization : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The display name of the connected organization.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The Id of the Connected organization object.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('The description of the connected organization.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('The identity sources in this connected organization.')]
    [MSFT_AADEntitlementManagementConnectedOrganizationIdentitySource[]] $IdentitySources

    [DscProperty()]
    [System.ComponentModel.Description('The state of a connected organization defines whether assignment policies with requestor scope type AllConfiguredConnectedOrganizationSubjects are applicable or not.')]
    [ValidateSet('configured', 'proposed', 'unknownFutureValue')]
    [System.String] $State

    [DscProperty()]
    [System.ComponentModel.Description('Collection of objectID of external sponsors. the sponsor can be a user or a group.')]
    [System.String[]] $ExternalSponsors

    [DscProperty()]
    [System.ComponentModel.Description('Collection of objectID of internal sponsors. the sponsor can be a user or a group.')]
    [System.String[]] $InternalSponsors

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the policy exists, absent ensures it is removed.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the Intune Admin')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Azure Active Directory application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Azure Active Directory tenant used for authentication.')]
    [System.String] $TenantId

    [DscProperty()]
    [System.ComponentModel.Description('Secret of the Azure Active Directory tenant used for authentication.')]
    [System.Management.Automation.PSCredential] $ApplicationSecret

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

    [System.String] $Filter

    [AADEntitlementManagementConnectedOrganization] Get()
    {
        $nullResult = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADEntitlementManagementConnectedOrganization]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Entra ID Entitlement Management Connected Organization with DisplayName {$($this.DisplayName)}"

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
                    $getValue = Get-MgBetaEntitlementManagementConnectedOrganization -ConnectedOrganizationId $this.Id `
                        -ErrorAction SilentlyContinue
                }

                if ($null -eq $getValue)
                {
                    if (-not [System.String]::IsNullOrEmpty($this.Id))
                    {
                        Write-Verbose -Message "Could not find the Entra ID Entitlement Management Connected Organization with Id {$($this.Id)}"
                    }

                    if (-not [string]::IsNullOrEmpty($this.DisplayName))
                    {
                        $getValue = Get-MgBetaEntitlementManagementConnectedOrganization `
                            -Filter "DisplayName eq '$($this.DisplayName -replace "'", "''")'" `
                            -ErrorAction SilentlyContinue
                    }
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            if ($null -eq $getValue)
            {
                Write-Verbose -Message "Could not find the Entra ID Entitlement Management Connected Organization with DisplayName {$($this.DisplayName)}"
                return $this.AsResult($nullResult)
            }

            Write-Verbose -Message "Found the Entra ID Entitlement Management Connected Organization with Id {$($getValue.id)} and DisplayName {$($this.DisplayName)}"
            [Array]$getExternalSponsors = Get-MgBetaEntitlementManagementConnectedOrganizationExternalSponsor -ConnectedOrganizationId $getValue.id
            $ExternalSponsorsValues = $this.GetSponsorNames($getExternalSponsors)
            [Array]$getInternalSponsors = Get-MgBetaEntitlementManagementConnectedOrganizationInternalSponsor -ConnectedOrganizationId $getValue.id
            $InternalSponsorsValues = $this.GetSponsorNames($getInternalSponsors)

            $getIdentitySources = $null
            if ($null -ne $getValue.IdentitySources)
            {
                $sources = @()
                foreach ($source in $getValue.IdentitySources)
                {
                    $formattedSource = @{
                        odataType = $source.'@odata.type'
                    }

                    if (-not [String]::IsNullOrEmpty($source.displayName))
                    {
                        $formattedSource.Add('DisplayName', $source.displayName)
                    }

                    if (-not [String]::IsNullOrEmpty($source.tenantId))
                    {
                        $formattedSource.Add('ExternalTenantId', $source.tenantId)
                    }

                    if (-not [String]::IsNullOrEmpty($source.cloudInstance))
                    {
                        $formattedSource.Add('CloudInstance', $source.cloudInstance)
                    }

                    if (-not [String]::IsNullOrEmpty($source.domainName))
                    {
                        $formattedSource.Add('DomainName', $source.domainName)
                    }

                    if (-not [String]::IsNullOrEmpty($source.issuerUri))
                    {
                        $formattedSource.Add('IssuerUri', $source.issuerUri)
                    }
                    $sources += $formattedSource
                }
                $getIdentitySources = $sources
            }

            $results = @{
                Id               = $getValue.id
                Description      = $getValue.description
                DisplayName      = $getValue.displayName
                ExternalSponsors = $ExternalSponsorsValues
                IdentitySources  = $getIdentitySources
                InternalSponsors = $InternalSponsorsValues
                State            = $getValue.state
                Ensure           = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Entra ID Entitlement Management Connected Organization with DisplayName {$($this.DisplayName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()

        $keyToRename = @{
            'odataType'        = '@odata.type'
            'ExternalTenantId' = 'tenantId'
        }

        $ExternalSponsorsValues = @()
        $InternalSponsorsValues = @()
        if ($this.Ensure -eq 'Present')
        {
            $ExternalSponsorsValues = $this.ResolveSponsorIds($this.ExternalSponsors, 'External')
            $InternalSponsorsValues = $this.ResolveSponsorIds($this.InternalSponsors, 'Internal')
        }

        $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
        $boundParameters = Rename-M365DSCCimInstanceParameter -Properties $boundParameters -KeyMapping $keyToRename

        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Entra ID Entitlement Management Connected Organization with DisplayName {$($this.DisplayName)}"

            $createParameters = $boundParameters
            $createParameters.Remove('Id') | Out-Null
            $createParameters.Remove('ExternalSponsors') | Out-Null
            $createParameters.Remove('InternalSponsors') | Out-Null

            Write-Verbose -Message "Create Parameters: $(Convert-M365DscHashtableToString -Hashtable $createParameters)"
            $newConnectedOrganization = New-MgBetaEntitlementManagementConnectedOrganization -BodyParameter $createParameters

            $this.AddSponsors($newConnectedOrganization.id, $ExternalSponsorsValues, 'New-MgBetaEntitlementManagementConnectedOrganizationExternalSponsorByRef')
            $this.AddSponsors($newConnectedOrganization.id, $InternalSponsorsValues, 'New-MgBetaEntitlementManagementConnectedOrganizationInternalSponsorByRef')
        }
        elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Entra ID Entitlement Management Connected Organization with DisplayName {$($this.DisplayName)}"

            $updateParameters = $boundParameters
            $updateParameters.Remove('Id') | Out-Null
            $updateParameters.Remove('ExternalSponsors') | Out-Null
            $updateParameters.Remove('InternalSponsors') | Out-Null

            Update-MgBetaEntitlementManagementConnectedOrganization -BodyParameter $updateParameters `
                -ConnectedOrganizationId $currentInstance.Id

            $sponsorsDifferences = $this.CompareSponsors($ExternalSponsorsValues, $currentInstance.ExternalSponsors)
            $sponsorsToAdd = ($sponsorsDifferences | Where-Object -Property SideIndicator -EQ '<=').InputObject
            $sponsorsToRemove = ($sponsorsDifferences | Where-Object -Property SideIndicator -EQ '=>').InputObject
            $this.AddSponsors($currentInstance.Id, $sponsorsToAdd, 'New-MgBetaEntitlementManagementConnectedOrganizationExternalSponsorByRef')
            foreach ($sponsor in $sponsorsToRemove)
            {
                Remove-MgBetaEntitlementManagementConnectedOrganizationExternalSponsorDirectoryObjectByRef `
                    -ConnectedOrganizationId $currentInstance.Id `
                    -DirectoryObjectId $sponsor
            }

            $sponsorsDifferences = $this.CompareSponsors($InternalSponsorsValues, $currentInstance.InternalSponsors)
            $sponsorsToAdd = ($sponsorsDifferences | Where-Object -Property SideIndicator -EQ '<=').InputObject
            $sponsorsToRemove = ($sponsorsDifferences | Where-Object -Property SideIndicator -EQ '=>').InputObject
            $this.AddSponsors($currentInstance.Id, $sponsorsToAdd, 'New-MgBetaEntitlementManagementConnectedOrganizationInternalSponsorByRef')
            foreach ($sponsor in $sponsorsToRemove)
            {
                Remove-MgBetaEntitlementManagementConnectedOrganizationInternalSponsorDirectoryObjectByRef `
                    -ConnectedOrganizationId $currentInstance.Id `
                    -DirectoryObjectId $sponsor
            }
        }
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Entra ID Entitlement Management Connected Organization with DisplayName {$($this.DisplayName)}"
            Remove-MgBetaEntitlementManagementConnectedOrganization -ConnectedOrganizationId $currentInstance.Id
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

            #region resource generator code
            [array]$getValue = Get-MgBetaEntitlementManagementConnectedOrganization `
                -All `
                -Filter $this.Filter `
                -ErrorAction Stop
            #endregion

            $i = 1
            $dscContent = [System.Text.StringBuilder]::new()
            if ($getValue.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }
            foreach ($config in $getValue)
            {
                if ($null -ne $Global:M365DSCExportResourceInstancesCount)
                {
                    $Global:M365DSCExportResourceInstancesCount++
                }

                Write-M365DSCHost -Message "    |---[$i/$($getValue.Count)] $($config.displayName)" -DeferWrite
                $params = @{
                    id          = $config.id
                    DisplayName = $config.displayName
                    Ensure      = 'Present'
                }

                $this.ExportedInstance = $config
                $Results = $this.GetForExport($Params)

                $complexProperties = $this.ConvertComplexProperties($Results, $true)

                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential `
                    -NoEscape $complexProperties

                [void]$dscContent.Append($currentDSCBlock)
                Save-M365DSCPartialExport -Content $currentDSCBlock `
                    -FileName $Global:PartialExportFileName
                $i++
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            return $dscContent.ToString()
        }
        catch
        {
            if ("$($_.Exception.Message) $($_.ErrorDetails.Message)" -like '*User is not authorized to perform the operation.*')
            {
                Write-M365DSCHost -Message "`r`n    $($Global:M365DSCEmojiYellowCircle) Tenant does not meet license requirement to extract this component."
                $this.SkipExport($_)
                return ''
            }
            else
            {
                $this.LogError($_, 'Error during Export:')

                throw
            }
        }
    }

    hidden [System.String] ResolveSponsorId([System.String] $Sponsor)
    {
        $user = Get-MgUser -UserId $Sponsor -ErrorAction SilentlyContinue
        if ($null -ne $user)
        {
            return $user.Id
        }

        $group = Get-MgGroup -Filter "displayName eq '$($Sponsor -replace "'", "''")'" -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($null -ne $group)
        {
            return $group.Id
        }

        return $null
    }

    hidden [System.String[]] GetSponsorNames([System.Object[]] $Sponsors)
    {
        $names = @()
        foreach ($sponsor in $Sponsors)
        {
            if ($sponsor.'@odata.type' -eq '#microsoft.graph.user')
            {
                $names += $sponsor.userPrincipalName
            }
            elseif ($sponsor.'@odata.type' -eq '#microsoft.graph.group')
            {
                $names += $sponsor.displayName
            }
        }

        return $names
    }

    hidden [System.String[]] ResolveSponsorIds([System.String[]] $Sponsors, [System.String] $Description)
    {
        $sponsorIds = @()
        foreach ($sponsor in $Sponsors)
        {
            if ([System.Guid]::TryParse($sponsor, [ref][System.Guid]::Empty))
            {
                $sponsorIds += $sponsor
                continue
            }

            try
            {
                $directoryObject = Get-MgUser -UserId $sponsor -ErrorAction SilentlyContinue
                if ($null -eq $directoryObject)
                {
                    $directoryObject = Get-MgGroup -Filter "displayName eq '$($sponsor -replace "'", "''")'" -ErrorAction SilentlyContinue
                }
            }
            catch
            {
                $directoryObject = $null
            }

            if ($null -eq $directoryObject)
            {
                Write-Verbose -Message "Could not find $Description Sponsor {$sponsor}"
                continue
            }
            $sponsorIds += $directoryObject.Id
        }

        return $sponsorIds
    }

    hidden [void] AddSponsors([System.String] $OrganizationId, [System.String[]] $SponsorIds, [System.String] $Command)
    {
        foreach ($sponsorId in $SponsorIds)
        {
            $directoryObjectRef = @{
                '@odata.id' = (Get-MSCloudLoginConnectionProfile -Workload MicrosoftGraph).ResourceUrl + "beta/directoryObjects/$sponsorId"
            }

            & $Command -ConnectedOrganizationId $OrganizationId -BodyParameter $directoryObjectRef
        }
    }

    hidden [System.Object[]] CompareSponsors([System.String[]] $DesiredIds, [System.String[]] $CurrentSponsors)
    {
        $currentIds = @()
        foreach ($sponsor in $CurrentSponsors)
        {
            $sponsorId = $this.ResolveSponsorId($sponsor)
            if ($sponsorId)
            {
                $currentIds += $sponsorId
            }
        }

        return Compare-Object -ReferenceObject @($DesiredIds | Select-Object) -DifferenceObject $currentIds
    }
}

class MSFT_AADEntitlementManagementConnectedOrganizationIdentitySource
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Type of the identity source.')]
    [ValidateSet('#microsoft.graph.azureActiveDirectoryTenant', '#microsoft.graph.crossCloudAzureActiveDirectoryTenant', '#microsoft.graph.domainIdentitySource', '#microsoft.graph.externalDomainFederation')]
    [System.String] $odataType

    [DscProperty()]
    [System.ComponentModel.Description('The name of the Azure Active Directory tenant.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The ID of the Azure Active Directory tenant.')]
    [System.String] $ExternalTenantId

    [DscProperty()]
    [System.ComponentModel.Description('The ID of the cloud where the tenant is located, one of microsoftonline.com, microsoftonline.us or partner.microsoftonline.cn.')]
    [System.String] $CloudInstance

    [DscProperty()]
    [System.ComponentModel.Description('The domain name.')]
    [System.String] $DomainName

    [DscProperty()]
    [System.ComponentModel.Description('The issuerURI of the incoming federation.')]
    [System.String] $IssuerUri
}
