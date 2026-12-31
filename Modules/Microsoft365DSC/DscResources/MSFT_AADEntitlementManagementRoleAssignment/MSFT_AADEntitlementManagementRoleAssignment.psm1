using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADEntitlementManagementRoleAssignment : M365DSCResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('Unique Id of the role assignment.')]
    [System.String] $Id

    [DscProperty(Key)]
    [System.ComponentModel.Description('Identifier of the principal to which the assignment is granted.')]
    [System.String] $Principal

    [DscProperty(Key)]
    [System.ComponentModel.Description('Identifier of the unifiedRoleDefinition the assignment is for.')]
    [System.String] $RoleDefinition

    # TODO: Mark as Key during next breaking change
    [DscProperty()]
    [System.ComponentModel.Description('Identifier of the app specific scope when the assignment scope is app specific. The scope of an assignment determines the set of resources for which the principal has been granted access. App scopes are scopes that are defined and understood by a resource application only. For the entitlement management provider, use this property to specify a catalog, for example /AccessPackageCatalog/beedadfe-01d5-4025-910b-84abb9369997. The display name of the catalog is accepted instead of its identifier.')]
    [System.String] $AppScopeId

    [DscProperty()]
    [System.ComponentModel.Description('Identifier of the directory object representing the scope of the assignment. The scope of an assignment determines the set of resources for which the principal has been granted access. Directory scopes are shared scopes stored in the directory that are understood by multiple applications, unlike app scopes that are defined and understood by a resource application only.')]
    [System.String] $DirectoryScopeId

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

    [AADEntitlementManagementRoleAssignment] Get()
    {
        $principalName = $null
        $nullResult = $null
        $resolvedAppScopeId = ''
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADEntitlementManagementRoleAssignment]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Entra ID Entitlement Management Role Assignment with Principal {$($this.Principal)} and RoleDefinition {$($this.RoleDefinition)}"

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
                $resolvedAppScopeId = $this.ResolveAppScopeId()

                if (-not [System.String]::IsNullOrEmpty($this.Id))
                {
                    $getValue = Get-MgBetaRoleManagementEntitlementManagementRoleAssignment -UnifiedRoleAssignmentId $this.Id `
                        -ExpandProperty 'Principal' `
                        -ErrorAction SilentlyContinue
                }

                if ($null -eq $getValue)
                {
                    if ($null -eq $this.ResourceCache['AllRoleAssignments'])
                    {
                        $this.ResourceCache['AllRoleAssignments'] = Get-MgBetaRoleManagementEntitlementManagementRoleAssignment `
                            -ExpandProperty 'Principal' `
                            -All `
                            -Top 15
                    }
                    if ($null -eq $this.ResourceCache['AllRoleDefinitions'])
                    {
                        [array]$this.ResourceCache['AllRoleDefinitions'] = Get-MgBetaRoleManagementEntitlementManagementRoleDefinition -All -Top 50
                    }

                    Write-Verbose -Message "Getting role assignment for Principal {$($this.Principal)}"
                    $roleInfo = $this.ResourceCache['AllRoleDefinitions'] | Where-Object -Property DisplayName -EQ $this.RoleDefinition
                    $roleAssignments = $this.ResourceCache['AllRoleAssignments'] | Where-Object -Property RoleDefinitionId -EQ $roleInfo.Id
                    $getValue = $roleAssignments | Where-Object -FilterScript {
                        $_.Principal.displayName -eq $this.Principal -or $_.Principal.userPrincipalName -eq $this.Principal -or $_.PrincipalId -eq $this.Principal
                    }

                    # Graph does not expand the principal of a group
                    $groupAssignments = $roleAssignments | Where-Object -FilterScript { $null -eq $_.Principal.'@odata.type' }
                    if ($null -eq $getValue -and $null -ne $groupAssignments)
                    {
                        $groups = Get-MgGroup -Filter "displayName eq '$($this.Principal -replace "'", "''")'" -All
                        $getValue = $groupAssignments | Where-Object -FilterScript { $_.PrincipalId -in $groups.Id }
                    }

                    if (-not [System.String]::IsNullOrEmpty($this.AppScopeId))
                    {
                        $getValue = $getValue | Where-Object -Property AppScopeId -EQ $resolvedAppScopeId
                    }
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            if ($null -eq $getValue)
            {
                Write-Verbose -Message "Could not find the Entra ID Entitlement Management Role Assignment with Principal {$($this.Principal)} and RoleDefinition {$($this.RoleDefinition)}"
                return $this.AsResult($nullResult)
            }

            switch ($getValue.Principal.'@odata.type')
            {
                '#microsoft.graph.user'
                {
                    $principalName = $getValue.Principal.userPrincipalName
                }
                '#microsoft.graph.servicePrincipal'
                {
                    $principalName = $getValue.Principal.displayName
                }
                '#microsoft.graph.group'
                {
                    $principalName = $getValue.Principal.displayName
                }
                $null
                {
                    $principalName = Get-M365DSCGroupDisplayNameById -GroupId $getValue.PrincipalId
                    if ($null -eq $principalName)
                    {
                        $principalName = $getValue.PrincipalId
                    }
                }
            }

            $appScopeIdValue = $getValue.AppScopeId
            if ($getValue.AppScopeId -eq $resolvedAppScopeId)
            {
                $appScopeIdValue = $this.AppScopeId
            }
            elseif ($getValue.AppScopeId -like '/AccessPackageCatalog/*')
            {
                if ($null -eq $this.ResourceCache['AllCatalogs'])
                {
                    [array]$this.ResourceCache['AllCatalogs'] = Get-MgBetaEntitlementManagementAccessPackageCatalog -All
                }

                $catalogId = $getValue.AppScopeId -replace '^/AccessPackageCatalog/'
                $catalog = $this.ResourceCache['AllCatalogs'] | Where-Object -Property Id -EQ $catalogId
                if ($null -ne $catalog)
                {
                    $appScopeIdValue = "/AccessPackageCatalog/$($catalog.DisplayName)"
                }
            }

            Write-Verbose -Message "Found the Entra ID Entitlement Management Role Assignment with Id {$($getValue.id)}, Principal {$($this.Principal)} and RoleDefinition {$($this.RoleDefinition)}"

            $results = @{
                Id               = $getValue.Id
                Principal        = $principalName
                RoleDefinition   = $this.RoleDefinition
                DisplayName      = $getValue.DisplayName
                AppScopeId       = $appScopeIdValue
                DirectoryScopeId = $getValue.DirectoryScopeId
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

        Write-Verbose -Message "Setting configuration of the Entra ID Entitlement Management Role Assignment with Principal {$($this.Principal)} and RoleDefinition {$($this.RoleDefinition)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()
        $setParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

        $batchRequests = @(
            @{
                id     = 'user'
                method = 'GET'
                url    = "/users/$([System.Uri]::EscapeDataString($this.Principal))?`$select=id,userPrincipalName,displayName"
            }
            @{
                id     = 'group'
                method = 'GET'
                url    = "/groups?`$filter=displayName eq '$([System.Uri]::EscapeDataString($this.Principal.Replace("'", "''")))'&`$select=id,displayName"
            }
            @{
                id     = 'servicePrincipal'
                method = 'GET'
                url    = "/servicePrincipals?`$filter=displayName eq '$([System.Uri]::EscapeDataString($this.Principal.Replace("'", "''")))'&`$select=id,displayName"
            }
        )
        $batchResponses = Invoke-M365DSCGraphBatchRequest -Requests $batchRequests -SkipErrorCheck

        $objectId = $null
        foreach ($response in $batchResponses)
        {
            if ($response.body.id)
            {
                # Direct GET response (user)
                $objectId = $response.body.id
                break
            }
            elseif ($response.body.value.Count -gt 0)
            {
                # Filter response (group/servicePrincipal)
                $objectId = $response.body.value[0].id
                break
            }
        }

        if ($null -eq $objectId)
        {
            throw "Principal '$($this.Principal)' not found. Ensure the Principal exists and is correctly specified."
        }
        if ($objectId -is [array] -and $objectId.Count -gt 1)
        {
            throw "Multiple objects found for Principal '$($this.Principal)'. Please specify a unique identifier."
        }

        $setParameters = Rename-M365DSCCimInstanceParameter -Properties $setParameters

        $roleInfo = Get-MgBetaRoleManagementEntitlementManagementRoleDefinition -Filter "DisplayName eq '$($this.RoleDefinition -replace "'", "''")'"
        $setParameters.Add('principalId', $objectId)
        $setParameters.Add('roleDefinitionId', $roleInfo.Id)
        $setParameters.Remove('Principal') | Out-Null
        $setParameters.Remove('RoleDefinition') | Out-Null

        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
        {
            $setParameters.Remove('Id') | Out-Null
            if (-not [System.String]::IsNullOrEmpty($this.AppScopeId))
            {
                $setParameters.appScopeId = $this.ResolveAppScopeId()
                if ([System.String]::IsNullOrEmpty($setParameters.appScopeId))
                {
                    throw "The catalog in AppScopeId '$($this.AppScopeId)' was not found. Ensure the catalog exists and is correctly specified."
                }
            }

            Write-Verbose -Message "Creating the Entra ID Entitlement Management Role Assignment with Principal {$($this.Principal)} and RoleDefinition {$($this.RoleDefinition)}"
            New-MgBetaRoleManagementEntitlementManagementRoleAssignment -BodyParameter $setParameters
        }
        elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Entra ID Entitlement Management Role Assignment with Principal {$($this.Principal)} and RoleDefinition {$($this.RoleDefinition)}"
        }
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Entra ID Entitlement Management Role Assignment with Principal {$($this.Principal)} and RoleDefinition {$($this.RoleDefinition)}"
            Remove-MgBetaRoleManagementEntitlementManagementRoleAssignment -UnifiedRoleAssignmentId $currentInstance.Id
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    [string] Export()
    {
        $principalName = $null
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
            [array]$getValue = Get-MgBetaRoleManagementEntitlementManagementRoleAssignment `
                -All `
                -ExpandProperty 'Principal' `
                -Filter $this.Filter `
                -Top 15 `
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
                if ($null -eq $this.ResourceCache['AllRoleDefinitions'])
                {
                    [array]$this.ResourceCache['AllRoleDefinitions'] = Get-MgBetaRoleManagementEntitlementManagementRoleDefinition -All -Top 50
                }

                Write-M365DSCHost -Message "    |---[$i/$($getValue.Count)] $($config.id)" -DeferWrite
                $roleInfo = $this.ResourceCache['AllRoleDefinitions'] | Where-Object { $_.Id -eq $config.RoleDefinitionId }
                switch ($config.Principal.'@odata.type')
                {
                    '#microsoft.graph.user'
                    {
                        $principalName = $config.Principal.userPrincipalName
                    }
                    '#microsoft.graph.servicePrincipal'
                    {
                        $principalName = $config.Principal.displayName
                    }
                    '#microsoft.graph.group'
                    {
                        $principalName = $config.Principal.displayName
                    }
                    $null
                    {
                        $principalName = Get-M365DSCGroupDisplayNameById -GroupId $config.PrincipalId
                        if ($null -eq $principalName)
                        {
                            $principalName = $config.PrincipalId
                        }
                    }
                }
                $params = @{
                    Id             = $config.Id
                    Principal      = $principalName
                    RoleDefinition = $roleInfo.DisplayName
                }

                $this.ExportedInstance = $config
                $Results = $this.GetForExport($Params)

                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential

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
            }
            else
            {
                $this.LogError($_, 'Error during Export:')

                throw
            }
        }

        # Every code path must return in a method with a declared return type.
        return ''
    }

    # Returns an empty string when the catalog does not exist
    hidden [System.String] ResolveAppScopeId()
    {
        $catalogName = $this.AppScopeId -replace '^/AccessPackageCatalog/'
        if ($catalogName -eq $this.AppScopeId -or [System.Guid]::TryParse($catalogName, [ref][System.Guid]::Empty))
        {
            return $this.AppScopeId
        }

        $catalog = Get-MgBetaEntitlementManagementAccessPackageCatalog -Filter "displayName eq '$($catalogName -replace "'", "''")'"
        if ($null -eq $catalog)
        {
            return ''
        }

        return "/AccessPackageCatalog/$($catalog.Id)"
    }
}
