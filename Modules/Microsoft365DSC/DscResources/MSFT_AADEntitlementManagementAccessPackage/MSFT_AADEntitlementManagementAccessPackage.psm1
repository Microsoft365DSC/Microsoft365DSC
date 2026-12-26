using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADEntitlementManagementAccessPackage : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The display name of the access package.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The Id of the access package.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('Identifier of the access package catalog referencing this access package.')]
    [System.String] $CatalogId

    [DscProperty()]
    [System.ComponentModel.Description('The description of the access package.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('Whether the access package is hidden from the requestor.')]
    [System.Nullable[System.Boolean]] $IsHidden

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether role scopes are visible.')]
    [System.Nullable[System.Boolean]] $IsRoleScopesVisible

    [DscProperty()]
    [System.ComponentModel.Description('The resources and roles included in the access package.')]
    [MSFT_AccessPackageResourceRoleScope[]] $AccessPackageResourceRoleScopes

    [DscProperty()]
    [System.ComponentModel.Description('The access packages whose assigned users are ineligible to be assigned this access package.')]
    [System.String[]] $IncompatibleAccessPackages

    [DscProperty()]
    [System.ComponentModel.Description('The access packages that are incompatible with this package.')]
    [System.String[]] $AccessPackagesIncompatibleWith

    [DscProperty()]
    [System.ComponentModel.Description('The groups whose members are ineligible to be assigned this access package.')]
    [System.String[]] $IncompatibleGroups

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

    [AADEntitlementManagementAccessPackage] Get()
    {
        $nullResult = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADEntitlementManagementAccessPackage]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Entra ID Entitlement Management Access Package with DisplayName {$($this.DisplayName)}"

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

                if (-not [System.String]::IsNullOrEmpty($this.id))
                {
                    $getValue = Get-MgBetaEntitlementManagementAccessPackage -AccessPackageId $this.id `
                        -ExpandProperty "accessPackageResourceRoleScopes(`$expand=accessPackageResourceRole,accessPackageResourceScope)" `
                        -ErrorAction SilentlyContinue
                }

                if ($null -eq $getValue)
                {
                    if (-not [System.String]::IsNullOrEmpty($this.id))
                    {
                        Write-Verbose -Message "Could not find the Entra ID Entitlement Management Access Package with Id {$($this.id)}"
                    }

                    if (-not [string]::IsNullOrEmpty($this.DisplayName))
                    {
                        $getValue = Get-MgBetaEntitlementManagementAccessPackage `
                            -Filter "DisplayName eq '$($this.DisplayName -replace "'", "''")'" `
                            -ExpandProperty "accessPackageResourceRoleScopes(`$expand=accessPackageResourceRole,accessPackageResourceScope)" `
                            -ErrorAction SilentlyContinue
                    }
                }
            }
            else
            {
                $getValue = Get-MgBetaEntitlementManagementAccessPackage -AccessPackageId $this.Id `
                    -ExpandProperty "accessPackageResourceRoleScopes(`$expand=accessPackageResourceRole,accessPackageResourceScope)" `
                    -ErrorAction SilentlyContinue
            }

            if ($null -eq $getValue)
            {
                Write-Verbose -Message "Could not find the Entra ID Entitlement Management Access Package with DisplayName {$($this.DisplayName)}"
                return $this.AsResult($nullResult)
            }

            Write-Verbose -Message "Found the Entra ID Entitlement Management Access Package with Id {$($getValue.id)} and DisplayName {$($this.DisplayName)}"

            $getAccessPackageResourceRoleScopes = @()
            foreach ($accessPackageResourceRoleScope in $getValue.AccessPackageResourceRoleScopes)
            {
                $originId = Get-M365DSCAccessPackageResourceOriginDisplayName -OriginId $accessPackageResourceRoleScope.AccessPackageResourceScope.OriginId `
                    -OriginSystem $accessPackageResourceRoleScope.AccessPackageResourceScope.OriginSystem
                $getAccessPackageResourceRoleScopes += @{
                    Id                                     = $accessPackageResourceRoleScope.Id
                    AccessPackageResourceOriginId          = $originId
                    AccessPackageResourceRoleDisplayName   = $accessPackageResourceRoleScope.AccessPackageResourceRole.DisplayName
                    AccessPackageResourceScopeOriginSystem = $accessPackageResourceRoleScope.AccessPackageResourceScope.OriginSystem
                }
            }

            $catalog = Get-MgBetaEntitlementManagementAccessPackageCatalog -AccessPackageCatalog $getValue.CatalogId

            $getIncompatibleAccessPackages = @()
            [Array]$query = Get-MgBetaEntitlementManagementAccessPackageIncompatibleAccessPackage -AccessPackageId $getValue.id
            if ($query.Count -gt 0)
            {
                $getIncompatibleAccessPackages += $query.id
            }

            $getAccessPackagesIncompatibleWith = @()
            [Array]$query = Get-MgBetaEntitlementManagementAccessPackageIncompatibleWith -AccessPackageId $getValue.id
            if ($query.Count -gt 0)
            {
                $getAccessPackagesIncompatibleWith += $query.id
            }

            $getIncompatibleGroups = @()
            [Array]$query = Get-MgBetaEntitlementManagementAccessPackageIncompatibleGroup -AccessPackageId $getValue.id
            if ($query.Count -gt 0)
            {
                $getIncompatibleGroups += $query.id
            }

            $results = @{
                Id                              = $getValue.Id
                CatalogId                       = $catalog.DisplayName
                Description                     = $getValue.Description
                DisplayName                     = $getValue.DisplayName
                IsHidden                        = $getValue.IsHidden
                IsRoleScopesVisible             = $getValue.IsRoleScopesVisible
                AccessPackageResourceRoleScopes = $getAccessPackageResourceRoleScopes
                IncompatibleAccessPackages      = $getIncompatibleAccessPackages
                AccessPackagesIncompatibleWith  = $getAccessPackagesIncompatibleWith #read-only
                IncompatibleGroups              = $getIncompatibleGroups
                Ensure                          = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Entra ID Entitlement Management Access Package with DisplayName {$($this.DisplayName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()

        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Entra ID Entitlement Management Access Package with DisplayName {$($this.DisplayName)}"

            #region basic information
            $createParameters = $this.GetPackageParameters()

            $accessPackage = New-MgBetaEntitlementManagementAccessPackage `
                -BodyParameter $createParameters

            #endregion

            #region IncompatibleAccessPackages
            $this.AddIncompatibleAccessPackages($accessPackage.Id, $this.IncompatibleAccessPackages)
            #endregion

            #region IncompatibleGroups
            $this.AddIncompatibleGroups($accessPackage.Id, $this.IncompatibleGroups)
            #endregion

            #region AccessPackageResourceRoleScopes
            foreach ($accessPackageResourceRoleScope in $this.AccessPackageResourceRoleScopes)
            {
                $originId = $this.ResolveOriginId($accessPackageResourceRoleScope)
                $roleName = $accessPackageResourceRoleScope.AccessPackageResourceRoleDisplayName

                Write-Verbose -Message "Adding roleScope {$originId`:$roleName} to access package with Id {$($accessPackage.Id)}"
                $params = $this.GetRoleScopeParameters($createParameters.CatalogId, $originId, $roleName)
                if ($null -ne $params)
                {
                    New-MgBetaEntitlementManagementAccessPackageResourceRoleScope -AccessPackageId $accessPackage.Id -BodyParameter $params
                }
            }
            #endregion

        }
        elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Entra ID Entitlement Management Access Package with Id {$($this.id)} and DisplayName {$($this.DisplayName)}"

            #region basic information
            $updateParameters = $this.GetPackageParameters()

            Update-MgBetaEntitlementManagementAccessPackage -BodyParameter $updateParameters `
                -AccessPackageId $currentInstance.Id
            #endregion

            #region IncompatibleAccessPackages
            [Array]$currentIncompatibleAccessPackages = $currentInstance.IncompatibleAccessPackages
            if ($null -eq $currentIncompatibleAccessPackages)
            {
                $currentIncompatibleAccessPackages = @()
            }
            $desiredIncompatibleAccessPackages = $this.IncompatibleAccessPackages
            if (-not $this.GetBoundParameters().ContainsKey('IncompatibleAccessPackages'))
            {
                $desiredIncompatibleAccessPackages = $currentIncompatibleAccessPackages
            }
            [Array]$compareResult = Compare-Object `
                -ReferenceObject $desiredIncompatibleAccessPackages `
                -DifferenceObject $currentIncompatibleAccessPackages `

            [Array]$toBeAdded = $compareResult | Where-Object -FilterScript { $_.SideIndicator -eq '<=' }

            $this.AddIncompatibleAccessPackages($currentInstance.Id, $toBeAdded.InputObject)

            [Array]$toBeRemoved = $compareResult | Where-Object -FilterScript { $_.SideIndicator -eq '=>' }

            foreach ($incompatibleAccessPackage in $toBeRemoved.InputObject)
            {
                Remove-MgBetaEntitlementManagementAccessPackageIncompatibleAccessPackageByRef `
                    -AccessPackageId $currentInstance.Id `
                    -Id $incompatibleAccessPackage
            }
            #endregion

            #region IncompatibleGroups
            [Array]$currentIncompatibleGroups = $currentInstance.IncompatibleGroups
            if ($null -eq $currentIncompatibleGroups)
            {
                $currentIncompatibleGroups = @()
            }
            $desiredIncompatibleGroups = $this.IncompatibleGroups
            if (-not $this.GetBoundParameters().ContainsKey('IncompatibleGroups'))
            {
                $desiredIncompatibleGroups = $currentIncompatibleGroups
            }
            [Array]$compareResult = Compare-Object `
                -ReferenceObject $desiredIncompatibleGroups `
                -DifferenceObject $currentIncompatibleGroups `

            [Array]$toBeAdded = $compareResult | Where-Object -FilterScript { $_.SideIndicator -eq '<=' }
            $this.AddIncompatibleGroups($currentInstance.Id, $toBeAdded.InputObject)

            [Array]$toBeRemoved = $compareResult | Where-Object -FilterScript { $_.SideIndicator -eq '=>' }
            foreach ($incompatibleGroup in $toBeRemoved.InputObject)
            {
                Remove-MgBetaEntitlementManagementAccessPackageIncompatibleGroupByRef `
                    -AccessPackageId $currentInstance.Id `
                    -Id $incompatibleGroup
            }
            #endregion

            #region AccessPackageResourceRoleScopes
            $currentAccessPackageResourceOriginIds = $currentInstance.AccessPackageResourceRoleScopes.AccessPackageResourceOriginId
            foreach ($accessPackageResourceRoleScope in $this.AccessPackageResourceRoleScopes)
            {
                # Get() reports an AadGroup or AadApplication origin id as the object's display name,
                # so a desired origin id only matches once it is resolved the same way.
                $originKey = Get-M365DSCAccessPackageResourceOriginDisplayName -OriginId $accessPackageResourceRoleScope.AccessPackageResourceOriginId `
                    -OriginSystem $accessPackageResourceRoleScope.AccessPackageResourceScopeOriginSystem

                $originId = $this.ResolveOriginId($accessPackageResourceRoleScope)
                $roleName = $accessPackageResourceRoleScope.AccessPackageResourceRoleDisplayName

                if ($originKey -notin ($currentAccessPackageResourceOriginIds))
                {
                    #region new roleScope
                    Write-Verbose -Message "Adding roleScope {$originId`:$roleName} to access package with Id {$($currentInstance.Id)}"

                    $params = $this.GetRoleScopeParameters($updateParameters.CatalogId, $originId, $roleName)
                    if ($null -ne $params)
                    {
                        New-MgBetaEntitlementManagementAccessPackageResourceRoleScope -AccessPackageId $currentInstance.Id -BodyParameter $params
                    }
                    #endregion
                }
                else
                {
                    $currentRole = $currentInstance.AccessPackageResourceRoleScopes | Where-Object `
                        -FilterScript { $_.AccessPackageResourceOriginId -eq $originKey }
                    if ($accessPackageResourceRoleScope.AccessPackageResourceRoleDisplayName -ne $currentRole.AccessPackageResourceRoleDisplayName )
                    {
                        #region update role
                        Write-Verbose -Message "Updating role {$roleName} from access package rolescope with Id {$($accessPackageResourceRoleScope.id)}"

                        $params = $this.GetRoleScopeParameters($updateParameters.CatalogId, $originId, $roleName)
                        if ($null -ne $params)
                        {
                            Remove-MgBetaEntitlementManagementAccessPackageResourceRoleScope `
                                -AccessPackageId $currentInstance.Id `
                                -AccessPackageResourceRoleScopeId $currentRole.Id

                            New-MgBetaEntitlementManagementAccessPackageResourceRoleScope `
                                -AccessPackageId $currentInstance.Id `
                                -BodyParameter $params

                        }
                        #endregion
                    }
                }
            }

            #region remove roleScope
            $currentAccessPackageResourceOriginIdsToRemove = @()
            if ($this.GetBoundParameters().ContainsKey('AccessPackageResourceRoleScopes'))
            {
                $desiredAccessPackageResourceOriginKeys = @()
                foreach ($desiredRoleScope in $this.AccessPackageResourceRoleScopes)
                {
                    $desiredAccessPackageResourceOriginKeys += Get-M365DSCAccessPackageResourceOriginDisplayName -OriginId $desiredRoleScope.AccessPackageResourceOriginId `
                        -OriginSystem $desiredRoleScope.AccessPackageResourceScopeOriginSystem
                }
                $currentAccessPackageResourceOriginIdsToRemove = $currentAccessPackageResourceOriginIds | Where-Object `
                    -FilterScript { $_ -notin $desiredAccessPackageResourceOriginKeys }
            }
            foreach ($originId in $currentAccessPackageResourceOriginIdsToRemove)
            {

                $currentRoleScope = $currentInstance.AccessPackageResourceRoleScopes | Where-Object `
                    -FilterScript { $_.AccessPackageResourceOriginId -eq $originId }

                Write-Verbose -Message "Removing RoleScope with originId {$originId} from access package {$($currentInstance.Id)}"

                Remove-MgBetaEntitlementManagementAccessPackageResourceRoleScope `
                    -AccessPackageId $currentInstance.Id `
                    -AccessPackageResourceRoleScopeId $currentRoleScope.Id
            }
            #endregion

        }
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Entra ID Entitlement Management Access Package with Id {$($this.id)} and DisplayName {$($this.DisplayName)}"

            #region resource generator code
            Remove-MgBetaEntitlementManagementAccessPackage -AccessPackageId $currentInstance.Id
            #endregion
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    [System.Collections.Hashtable] GetCompareParameters()
    {
        return @{
            PostProcessing = {
                param($DesiredValues, $CurrentValues, $ValuesToCheck, $PostProcessingArgs)
                if ([M365DSCResourceBase]::IsReportContext($PostProcessingArgs) -or
                    $null -eq $DesiredValues.AccessPackageResourceRoleScopes)
                {
                    return [System.Tuple[Hashtable, Hashtable, Hashtable]]::new($DesiredValues, $CurrentValues, $ValuesToCheck)
                }

                $normalizedRoleScopes = @()
                foreach ($roleScope in $DesiredValues.AccessPackageResourceRoleScopes)
                {
                    $normalizedRoleScope = [MSFT_AccessPackageResourceRoleScope]::new()
                    $normalizedRoleScope.Id = $roleScope.Id
                    $normalizedRoleScope.AccessPackageResourceRoleDisplayName = $roleScope.AccessPackageResourceRoleDisplayName
                    $normalizedRoleScope.AccessPackageResourceScopeOriginSystem = $roleScope.AccessPackageResourceScopeOriginSystem
                    $normalizedRoleScope.AccessPackageResourceOriginId = Get-M365DSCAccessPackageResourceOriginDisplayName `
                        -OriginId $roleScope.AccessPackageResourceOriginId `
                        -OriginSystem $roleScope.AccessPackageResourceScopeOriginSystem
                    $normalizedRoleScopes += $normalizedRoleScope
                }
                $DesiredValues.AccessPackageResourceRoleScopes = $normalizedRoleScopes

                return [System.Tuple[Hashtable, Hashtable, Hashtable]]::new($DesiredValues, $CurrentValues, $ValuesToCheck)
            }
        }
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
            [array]$getValue = Get-MgBetaEntitlementManagementAccessPackage `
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
                    Id          = $config.id
                    DisplayName = $config.displayName
                    Ensure      = 'Present'
                }

                $this.ExportedInstance = $config
                $Results = $this.GetForExport($Params)
                $complexProperties = $this.ConvertComplexProperties($Results)

                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential `
                    -NoEscape $complexProperties `
                    -RawResults $this.RawExportResults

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
            if ("$($_.Exception.Message) $($_.ErrorDetails.Message)" -like '*User is not authorized to perform the operation.*')
            {
                Write-M365DSCHost -Message "`r`n    $($Global:M365DSCEmojiYellowCircle) Tenant does not meet license requirement to extract this component or the user has not been granted the proper permissions."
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

    hidden [System.Collections.Hashtable] GetPackageParameters()
    {
        $parameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

        if (-not [System.Guid]::TryParse($parameters.CatalogId, [ref][System.Guid]::Empty))
        {
            $catalogInstance = Get-MgBetaEntitlementManagementAccessPackageCatalog -Filter "DisplayName eq '$($parameters.CatalogId -replace "'", "''")'"
            if ($catalogInstance)
            {
                $parameters.CatalogId = $catalogInstance.Id
            }
        }

        $parameters.Remove('Id')
        $parameters.Remove('AccessPackageResourceRoleScopes')
        $parameters.Remove('IncompatibleAccessPackages')
        $parameters.Remove('AccessPackagesIncompatibleWith')
        $parameters.Remove('IncompatibleGroups')

        return $parameters
    }

    hidden [void] AddIncompatibleAccessPackages([System.String] $AccessPackageId, [System.String[]] $IncompatibleIds)
    {
        foreach ($incompatibleId in $IncompatibleIds)
        {
            $ref = @{
                '@odata.id' = (Get-MSCloudLoginConnectionProfile -Workload MicrosoftGraph).ResourceUrl + "beta/identityGovernance/entitlementManagement/accessPackages/$incompatibleId"
            }

            New-MgBetaEntitlementManagementAccessPackageIncompatibleAccessPackageByRef `
                -AccessPackageId $AccessPackageId `
                -BodyParameter $ref
        }
    }

    hidden [void] AddIncompatibleGroups([System.String] $AccessPackageId, [System.String[]] $GroupIds)
    {
        foreach ($groupId in $GroupIds)
        {
            $ref = @{
                '@odata.id' = (Get-MSCloudLoginConnectionProfile -Workload MicrosoftGraph).ResourceUrl + "beta/groups/$groupId"
            }

            New-MgBetaEntitlementManagementAccessPackageIncompatibleGroupByRef `
                -AccessPackageId $AccessPackageId `
                -BodyParameter $ref
        }
    }

    # Returns the Id of the application or group when the role scope contains its display name.
    hidden [System.String] ResolveOriginId([System.Object] $RoleScope)
    {
        $originId = $RoleScope.AccessPackageResourceOriginId
        $originSystem = $RoleScope.AccessPackageResourceScopeOriginSystem
        if ($originSystem -notin @('AadApplication', 'AadGroup') -or [System.Guid]::TryParse($originId, [ref][System.Guid]::Empty))
        {
            return $originId
        }

        $nameFilter = "DisplayName eq '$($originId -replace "'", "''")'"
        if ($originSystem -eq 'AadApplication')
        {
            $directoryObject = Get-MgServicePrincipal -Filter $nameFilter -All
        }
        else
        {
            $directoryObject = Get-MgGroup -Filter $nameFilter -All
        }
        if ($null -ne $directoryObject)
        {
            return $directoryObject.Id
        }

        return $originId
    }

    # Returns the request body for a role scope, or $null if the catalog does not contain the resource or the role.
    hidden [System.Collections.Hashtable] GetRoleScopeParameters([System.String] $CatalogId, [System.String] $OriginId, [System.String] $RoleName)
    {
        $resourceScope = Get-MgBetaEntitlementManagementAccessPackageCatalogAccessPackageResource `
            -AccessPackageCatalogId $CatalogId `
            -Filter "originId eq '$OriginId'" `
            -ExpandProperty 'accessPackageResourceScopes'

        $resourceRole = Get-MgBetaEntitlementManagementAccessPackageCatalogAccessPackageResourceRole `
            -AccessPackageCatalogId $CatalogId `
            -Filter "(accessPackageResource/Id eq '$($resourceScope.id)' and DisplayName eq '$($RoleName -replace "'", "''")' and originSystem eq '$($resourceScope.originSystem)')" `
            -ExpandProperty 'accessPackageResource'

        if ($null -eq $resourceScope)
        {
            Write-Verbose -Message "The AccessPackageResourceOriginId {$OriginId} could not be found in catalog with id {$CatalogId}"
        }
        if ($null -eq $resourceRole)
        {
            Write-Verbose -Message "The AccessPackageResourceRoleDisplayName {$RoleName} could not be found for resource with originID {$OriginId}"
        }
        if ($null -eq $resourceScope -or $null -eq $resourceRole)
        {
            return $null
        }

        return @{
            accessPackageResourceRole  = @{
                originId              = $resourceRole.OriginId
                description           = $resourceRole.Description
                displayName           = $resourceRole.DisplayName
                id                    = $resourceRole.Id
                originSystem          = $resourceRole.OriginSystem
                accessPackageResource = @{
                    id           = $resourceScope.Id
                    resourceType = $resourceScope.ResourceType
                    originId     = $resourceScope.OriginId
                    originSystem = $resourceRole.OriginSystem
                }
            }
            accessPackageResourceScope = @{
                originId     = $resourceScope.OriginId
                originSystem = $resourceScope.OriginSystem
                id           = $resourceScope.AccessPackageResourceScopes[0].Id
                isRootScope  = $resourceScope.AccessPackageResourceScopes[0].IsRootScope
            }
        }
    }
}

class MSFT_AccessPackageResourceRoleScope
{
    [DscProperty()]
    [System.ComponentModel.Description('The Id of the resource roleScope.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('The origine Id of the resource.')]
    [System.String] $AccessPackageResourceOriginId

    [DscProperty()]
    [System.ComponentModel.Description('The display name of the resource role.')]
    [System.String] $AccessPackageResourceRoleDisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The type of the resource in the origin system.')]
    [System.String] $AccessPackageResourceScopeOriginSystem
}
