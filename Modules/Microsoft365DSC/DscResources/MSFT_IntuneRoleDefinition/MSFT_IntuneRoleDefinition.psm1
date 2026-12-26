using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class IntuneRoleDefinition : M365DSCIntuneResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for an entity. Read-only.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('Description of the Role definition.')]
    [System.String] $Description

    [DscProperty(Key)]
    [System.ComponentModel.Description('Display Name of the Role definition.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('Type of Role. Set to True if it is built-in, or set to False if it is a custom role definition.')]
    [System.Nullable[System.Boolean]] $IsBuiltIn

    [DscProperty()]
    [System.ComponentModel.Description('List of allowed resource actions')]
    [System.String[]] $AllowedResourceActions

    [DscProperty()]
    [System.ComponentModel.Description('List of not allowed resource actions')]
    [System.String[]] $NotAllowedResourceActions

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Scope Tags to assign')]
    [System.String[]] $RoleScopeTagIds

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the Role exists, absent ensures it is removed.')]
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

    [IntuneRoleDefinition] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [IntuneRoleDefinition]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Intune Role Definition with DisplayName {$($this.DisplayName)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.DisplayName -ne $this.DisplayName)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $getValue = $null
                if ($this.Id -match '^[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}$')
                {
                    $getValue = Get-MgBetaDeviceManagementRoleDefinition -RoleDefinitionId $this.Id -ErrorAction SilentlyContinue
                    if ($null -ne $getValue)
                    {
                        Write-Verbose -Message "Found an Intune Role Definition with Id {$($this.Id)}"
                    }
                }

                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the Intune Role Definition with Id {$($this.Id)}"
                    $displayNameFilter = "DisplayName eq '$($this.DisplayName -replace "'", "''")'"
                    $getValue = Get-MgBetaDeviceManagementRoleDefinition -All -Filter $displayNameFilter -ErrorAction SilentlyContinue
                    if ($null -ne $getValue)
                    {
                        Write-Verbose -Message "Found an Intune Role Definition with displayname {$($this.DisplayName)}"
                    }
                    else
                    {
                        Write-Verbose -Message "Could not find the Intune Role Definition with DisplayName {$($this.DisplayName)}"
                        return $this.AsResult($nullResult)
                    }
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Intune Role Definition with DisplayName {$($this.DisplayName)}"
            $results = @{
                Id              = $getValue.Id
                Description     = $getValue.Description
                DisplayName     = $getValue.DisplayName
                IsBuiltIn       = $getValue.IsBuiltIn
                Ensure          = 'Present'
                RoleScopeTagIds = Resolve-M365DSCIntuneRoleScopeTagNames -CurrentValues $getValue.RoleScopeTagIds -DesiredValues $this.RoleScopeTagIds
            }
            if ($getValue.RolePermissions)
            {
                $results.Add('AllowedResourceActions', $getValue.RolePermissions.ResourceActions.AllowedResourceActions)
                $results.Add('NotAllowedResourceActions', $getValue.RolePermissions.ResourceActions.NotAllowedResourceActions)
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

        Write-Verbose -Message "Setting configuration of the Intune Role Definition with DisplayName {$($this.DisplayName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()

        $resolvedRoleScopeTagIds = $this.RoleScopeTagIds
        if ($null -ne $resolvedRoleScopeTagIds)
        {
            $resolvedRoleScopeTagIds = Resolve-M365DSCIntuneRoleScopeTagIds -RoleScopeTagIds $resolvedRoleScopeTagIds
        }

        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Intune Role Definition with DisplayName {$($this.DisplayName)}"
            $null = New-MgBetaDeviceManagementRoleDefinition -BodyParameter $this.GetRoleDefinition($resolvedRoleScopeTagIds)
        }
        elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Intune Role Definition with DisplayName {$($this.DisplayName)}"
            Update-MgBetaDeviceManagementRoleDefinition -BodyParameter $this.GetRoleDefinition($resolvedRoleScopeTagIds) `
                -RoleDefinitionId $currentInstance.Id

        }
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Intune Role Definition with DisplayName {$($this.DisplayName)}"
            Remove-MgBetaDeviceManagementRoleDefinition -RoleDefinitionId $currentInstance.Id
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
            $baseFilter = "isof('microsoft.graph.deviceAndAppManagementRoleDefinition')"
            $mergedFilter = $baseFilter
            if (-not [System.String]::IsNullOrEmpty($this.Filter))
            {
                $mergedFilter = "($baseFilter) and ($($this.Filter))"
            }
            [array]$getValue = Get-MgBetaDeviceManagementRoleDefinition -Filter $mergedFilter -All -ErrorAction Stop

            if (-not $getValue)
            {
                [array]$getValue = Get-MgBetaDeviceManagementRoleDefinition -All -ErrorAction Stop
            }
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
                    Id          = $config.Id
                    DisplayName = $config.displayName
                    Ensure      = 'Present'
                }

                $this.ExportedInstance = $config
                $Results = $this.GetForExport($Params)

                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential `
                    -RawResults $this.RawExportResults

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
            if (-not $this.SkipFailedExport($_))
            {
                throw
            }
        }

        # Every code path must return in a method with a declared return type.
        return ''
    }

    hidden [System.Collections.Hashtable] GetRoleDefinition([System.String[]] $ResolvedScopeTagIds)
    {
        $resourceAction = @{
            '@odata.type' = 'microsoft.graph.resourceAction'
        }
        foreach ($actionType in @('allowedResourceActions', 'notAllowedResourceActions'))
        {
            if ($this.GetBoundParameters().ContainsKey($actionType))
            {
                $resourceAction.Add($actionType, $this.$actionType)
            }
        }

        $roleDefinition = @{
            '@odata.type'   = '#microsoft.graph.roleDefinition'
            displayName     = $this.DisplayName
            description     = $this.Description
            rolePermissions = @(
                @{
                    '@odata.type'   = 'microsoft.graph.rolePermission'
                    resourceActions = @($resourceAction)
                }
            )
        }

        $existingScopeTagIds = @()
        foreach ($roleScopeTagId in $ResolvedScopeTagIds)
        {
            $scopeTag = Get-MgBetaDeviceManagementRoleScopeTag -RoleScopeTagId $roleScopeTagId -ErrorAction SilentlyContinue
            if ($null -ne $scopeTag)
            {
                $existingScopeTagIds += $scopeTag.Id
            }
        }
        if ($existingScopeTagIds.Count -gt 0)
        {
            $roleDefinition.Add('roleScopeTagIds', $existingScopeTagIds)
        }

        return $roleDefinition
    }
}
