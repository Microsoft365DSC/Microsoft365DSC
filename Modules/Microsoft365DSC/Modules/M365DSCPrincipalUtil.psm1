# Per-runspace cache of resolved directory names during an export, keyed by '<types>:<id>'
$Script:M365DSCDirectoryNameCache = [System.Collections.Hashtable]::new([System.StringComparer]::OrdinalIgnoreCase)

<#
.SYNOPSIS
    Resolves an access package resource origin id to the display name of the object behind it.

.DESCRIPTION
    Entitlement management stores the origin id of an AadGroup or AadApplication resource as the object's
    GUID, but the resources report and accept an object's display name as well. This function turns a GUID
    into that display name for the origin systems that have one. An origin id that is not a GUID, an origin
    system without a directory object, and a GUID with no resolved object are returned unchanged.

.PARAMETER OriginId
    Specifies the origin id to resolve.

.PARAMETER OriginSystem
    Specifies the origin system the resource belongs to, such as AadGroup or AadApplication.

.OUTPUTS
    System.String
#>
function Get-M365DSCAccessPackageResourceOriginDisplayName
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $OriginId,

        [Parameter()]
        [System.String]
        $OriginSystem
    )

    if (-not [System.Guid]::TryParse($OriginId, [ref][System.Guid]::Empty))
    {
        return $OriginId
    }

    $displayName = $null
    switch ($OriginSystem)
    {
        'AadApplication'
        {
            $displayName = Get-M365DSCPrincipalNameById -PrincipalId $OriginId -Type 'ServicePrincipal'
        }
        'AadGroup'
        {
            $displayName = Get-M365DSCGroupDisplayNameById -GroupId $OriginId
        }
    }

    if ([System.String]::IsNullOrEmpty($displayName))
    {
        Write-Verbose -Message "The origin id {$OriginId} of origin system {$OriginSystem} could not be resolved to a display name. Returning the id instead."
        return $OriginId
    }

    return $displayName
}

<#
.SYNOPSIS
    Clears the cached group display names, user principal names and service principal display names.

.DESCRIPTION
    Removes the names cached by Get-M365DSCGroupDisplayNameById, Get-M365DSCUserPrincipalNameById and
    Get-M365DSCPrincipalNameById, and the application names of Get-M365DSCApplicationNameByAppId. The next lookup reads them from Microsoft Graph again.

.FUNCTIONALITY
    Internal
#>
function Clear-M365DSCDirectoryNameCache
{
    [CmdletBinding()]
    param ()

    $Script:M365DSCDirectoryNameCache.Clear()
}

<#
.SYNOPSIS
    Resolves a group display name from its group id.

.DESCRIPTION
    Queries Microsoft Graph for a group by id and returns its display name.
    Writes a warning and returns $null when the group does not exist.
    During an export, names are cached until Clear-M365DSCDirectoryNameCache is called.

.PARAMETER GroupId
    Specifies the group id to resolve.

.OUTPUTS
    System.String
#>
function Get-M365DSCGroupDisplayNameById
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $GroupId
    )

    return Get-M365DSCPrincipalNameById -PrincipalId $GroupId -Type 'Group'
}

<#
.SYNOPSIS
    Resolves a group id from its display name.

.DESCRIPTION
    Queries Microsoft Graph for a group by display name and returns its id.
    Writes a warning and returns $null when no group or several groups have the display name.

.PARAMETER GroupDisplayName
    Specifies the group display name to resolve.

.OUTPUTS
    System.String
#>
function Get-M365DSCGroupIdByDisplayName
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $GroupDisplayName
    )

    $escapedName = $GroupDisplayName -replace "'", "''"
    $group = @(Get-MgGroup -Filter "displayName eq '$escapedName'" -Property Id -ErrorAction Stop)
    if ($group.Count -eq 0)
    {
        Write-Warning -Message "Could not find a group with display name {$GroupDisplayName}."
        return $null
    }
    if ($group.Count -gt 1)
    {
        Write-Warning -Message "Found $($group.Count) groups with display name {$GroupDisplayName}. Skipping group ID resolution for this ambiguous display name."
        return $null
    }
    return $group[0].Id
}

<#
.SYNOPSIS
    Resolves a user principal name from user id.

.DESCRIPTION
    Queries Microsoft Graph for a user by id and returns UserPrincipalName.
    Writes a warning and returns $null when the user does not exist.
    During an export, names are cached until Clear-M365DSCDirectoryNameCache is called.

.PARAMETER UserId
    Specifies the user id to resolve.

.OUTPUTS
    System.String
#>
function Get-M365DSCUserPrincipalNameById
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $UserId
    )

    return Get-M365DSCPrincipalNameById -PrincipalId $UserId -Type 'User'
}

<#
.SYNOPSIS
    Resolves the name of a user, group, service principal or administrative unit from its id.

.DESCRIPTION
    Returns the user principal name of a user, or the display name of any other object.
    Writes a warning and returns $null when no object of the given types has the id.
    During an export, names are cached until Clear-M365DSCDirectoryNameCache is called.

.PARAMETER PrincipalId
    Specifies the id to resolve.

.PARAMETER Type
    Specifies the types to try, in this order.

.OUTPUTS
    System.String

.EXAMPLE
    PS> Get-M365DSCPrincipalNameById -PrincipalId $approver.id

.FUNCTIONALITY
    Internal
#>
function Get-M365DSCPrincipalNameById
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $PrincipalId,

        [Parameter()]
        [ValidateSet('User', 'Group', 'ServicePrincipal', 'AdministrativeUnit')]
        [System.String[]]
        $Type = @('User', 'Group')
    )

    $cacheKey = "$($Type -join ','):$PrincipalId"
    $useCache = $Global:M365DSCExportInProgress -eq $true
    if ($useCache -and $Script:M365DSCDirectoryNameCache.ContainsKey($cacheKey))
    {
        return $Script:M365DSCDirectoryNameCache[$cacheKey]
    }

    $name = $null
    foreach ($currentType in $Type)
    {
        if ($currentType -eq 'User')
        {
            $user = Invoke-M365DSCCommand -ScriptBlock { Get-MgUser -UserId $PrincipalId -Property UserPrincipalName -ErrorAction Stop } -SuppressNotFoundError
            $name = $user.UserPrincipalName
        }
        elseif ($currentType -eq 'Group')
        {
            $group = Invoke-M365DSCCommand -ScriptBlock { Get-MgGroup -GroupId $PrincipalId -Property DisplayName -ErrorAction Stop } -SuppressNotFoundError
            $name = $group.DisplayName
        }
        elseif ($currentType -eq 'AdministrativeUnit')
        {
            $administrativeUnit = Invoke-M365DSCCommand -ScriptBlock { Get-MgDirectoryAdministrativeUnit -AdministrativeUnitId $PrincipalId -Property DisplayName -ErrorAction Stop } -SuppressNotFoundError
            $name = $administrativeUnit.DisplayName
        }
        else
        {
            $servicePrincipal = Invoke-M365DSCCommand -ScriptBlock { Get-MgServicePrincipal -ServicePrincipalId $PrincipalId -Property DisplayName -ErrorAction Stop } -SuppressNotFoundError
            $name = $servicePrincipal.DisplayName
        }

        if (-not [System.String]::IsNullOrEmpty($name))
        {
            break
        }
    }

    if ([System.String]::IsNullOrEmpty($name))
    {
        Write-Warning -Message "Could not find a $($Type -join ' or ') with id {$PrincipalId}."
        $name = $null
    }
    if ($useCache)
    {
        $Script:M365DSCDirectoryNameCache[$cacheKey] = $name
    }
    return $name
}

<#
.SYNOPSIS
    Finds a user, group, service principal, agent identity or administrative unit by its name.

.DESCRIPTION
    Users are found by their user principal name, all other objects by their display name.
    The first type with a match wins. Writes a warning and returns $null when nothing or several objects
    of one type have the name.

.PARAMETER Name
    Specifies the name to find.

.PARAMETER Type
    Specifies the types to try, in this order.

.OUTPUTS
    System.Collections.Hashtable with the keys Id, Name and Type.

.EXAMPLE
    PS> Get-M365DSCPrincipalByName -Name 'Finance Team' -Type @('Group', 'User')

.FUNCTIONALITY
    Internal
#>
function Get-M365DSCPrincipalByName
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $Name,

        [Parameter()]
        [ValidateSet('User', 'Group', 'ServicePrincipal', 'AgentIdentity', 'AdministrativeUnit')]
        [System.String[]]
        $Type = @('User', 'Group')
    )

    $escapedName = $Name -replace "'", "''"
    foreach ($currentType in $Type)
    {
        if ($currentType -eq 'User')
        {
            $principals = @(Get-MgUser -Filter "userPrincipalName eq '$escapedName'" -Property 'id,userPrincipalName' -ErrorAction Stop)
        }
        elseif ($currentType -eq 'Group')
        {
            $principals = @(Get-MgGroup -Filter "displayName eq '$escapedName'" -Property 'id,displayName' -ErrorAction Stop)
        }
        elseif ($currentType -eq 'AdministrativeUnit')
        {
            $principals = @(Get-MgDirectoryAdministrativeUnit -Filter "displayName eq '$escapedName'" -Property 'id,displayName' -ErrorAction Stop)
        }
        elseif ($currentType -eq 'AgentIdentity')
        {
            # The principal of an agent's blueprint is a service principal too, and can have the same name as the agent.
            $principals = @(Get-MgServicePrincipal -Filter "displayName eq '$escapedName'" -Property 'id,displayName,servicePrincipalType' -ErrorAction Stop |
                    Where-Object -FilterScript { $_.ServicePrincipalType -eq 'ServiceIdentity' })
        }
        else
        {
            $principals = @(Get-MgServicePrincipal -Filter "displayName eq '$escapedName'" -Property 'id,displayName' -ErrorAction Stop)
        }

        if ($principals.Count -gt 1)
        {
            Write-Warning -Message "Found $($principals.Count) objects of type $currentType with name {$Name}. Skipping this ambiguous name."
            return $null
        }
        if ($principals.Count -eq 1)
        {
            $principalName = $principals[0].DisplayName
            if ($currentType -eq 'User')
            {
                $principalName = $principals[0].UserPrincipalName
            }
            return @{
                Id   = $principals[0].Id
                Name = $principalName
                Type = $currentType
            }
        }
    }

    Write-Warning -Message "Could not find a $($Type -join ' or ') with name {$Name}."
    return $null
}

<#
.SYNOPSIS
    Returns the display names of administrative units.

.DESCRIPTION
    An id stays as it is when the configuration specifies the id, or when its name cannot be read.

.PARAMETER CurrentValues
    Specifies the ids of the administrative units.

.PARAMETER DesiredValues
    Specifies the names or ids in the configuration.

.OUTPUTS
    System.String[]

.EXAMPLE
    PS> Resolve-M365DSCAdministrativeUnitName -CurrentValues $policy.PolicyRBACScopes -DesiredValues $this.PolicyRBACScopes

.FUNCTIONALITY
    Internal
#>
function Resolve-M365DSCAdministrativeUnitName
{
    [CmdletBinding()]
    [OutputType([System.String[]])]
    param
    (
        [Parameter()]
        [System.String[]]
        $CurrentValues,

        [Parameter()]
        [System.String[]]
        $DesiredValues
    )

    $unitNames = @()
    foreach ($unitId in $CurrentValues)
    {
        $unitName = $unitId
        if ($unitId -notin $DesiredValues)
        {
            try
            {
                $displayName = Get-M365DSCPrincipalNameById -PrincipalId $unitId -Type 'AdministrativeUnit'
                if (-not [System.String]::IsNullOrEmpty($displayName))
                {
                    $unitName = $displayName
                }
            }
            catch
            {
                Write-Warning -Message "Could not read the name of the administrative unit with id {$unitId}: $($_.Exception.Message)"
            }
        }
        $unitNames += $unitName
    }

    return , $unitNames
}

<#
.SYNOPSIS
    Returns the ids of administrative units.

.DESCRIPTION
    Accepts display names and ids. Throws when no administrative unit or several of them have the name.

.PARAMETER Values
    Specifies the names or ids in the configuration.

.OUTPUTS
    System.String[]

.EXAMPLE
    PS> Resolve-M365DSCAdministrativeUnitId -Values $this.PolicyRBACScopes

.FUNCTIONALITY
    Internal
#>
function Resolve-M365DSCAdministrativeUnitId
{
    [CmdletBinding()]
    [OutputType([System.String[]])]
    param
    (
        [Parameter()]
        [System.String[]]
        $Values
    )

    $unitIds = @()
    foreach ($nameOrId in $Values)
    {
        if ([System.Guid]::TryParse($nameOrId, [ref] [System.Guid]::Empty))
        {
            $unitIds += $nameOrId
            continue
        }

        $administrativeUnit = Get-M365DSCPrincipalByName -Name $nameOrId -Type 'AdministrativeUnit'
        if ($null -eq $administrativeUnit)
        {
            throw "Could not resolve the administrative unit {$nameOrId}. Specify an existing unique display name or the id."
        }
        $unitIds += $administrativeUnit.Id
    }

    return , $unitIds
}

<#
.SYNOPSIS
    Converts the restrictions of an app management policy from Microsoft Graph to the values of the resource.

.DESCRIPTION
    Replaces the ids of trusted certificate authorities with their display names.
    An id stays as it is when the configuration specifies the id, or when it has no unique name.

.PARAMETER Restrictions
    Specifies the restrictions returned by Microsoft Graph.

.PARAMETER DesiredRestrictions
    Specifies the restrictions in the configuration.

.OUTPUTS
    System.Collections.Hashtable

.EXAMPLE
    PS> ConvertFrom-M365DSCAppManagementRestriction -Restrictions $policy.Restrictions -DesiredRestrictions $this.Restrictions

.FUNCTIONALITY
    Internal
#>
function ConvertFrom-M365DSCAppManagementRestriction
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $Restrictions,

        [Parameter()]
        [System.Object]
        $DesiredRestrictions
    )

    $desiredValues = $DesiredRestrictions.KeyCredentials.CertificateBasedApplicationConfigurationIds
    foreach ($keyCredential in $Restrictions.KeyCredentials)
    {
        $configurationIds = $keyCredential.CertificateBasedApplicationConfigurationIds
        if ($configurationIds.Count -eq 0)
        {
            $keyCredential.Remove('CertificateBasedApplicationConfigurationIds')
            continue
        }

        $unresolvedIds = $configurationIds | Where-Object -FilterScript { $_ -notin $desiredValues }
        if ($unresolvedIds.Count -eq 0)
        {
            continue
        }

        $configurations = @()
        try
        {
            $configurations = Get-MgBetaDirectoryCertificateAuthorityCertificateBasedApplicationConfiguration -All -ErrorAction Stop
        }
        catch
        {
            Write-Warning -Message "Could not read the names of the trusted certificate authorities: $($_.Exception.Message)"
        }

        $configurationNames = @()
        foreach ($configurationId in $configurationIds)
        {
            $displayName = ($configurations | Where-Object -Property Id -EQ $configurationId).DisplayName
            $sameNames = @($configurations | Where-Object -Property DisplayName -EQ $displayName)
            if ($configurationId -notin $unresolvedIds -or $sameNames.Count -ne 1)
            {
                $configurationNames += $configurationId
            }
            else
            {
                $configurationNames += $displayName
            }
        }
        $keyCredential.CertificateBasedApplicationConfigurationIds = $configurationNames
    }

    return $Restrictions
}

<#
.SYNOPSIS
    Converts the restrictions of an app management policy in the configuration to the body of a Microsoft Graph request.

.DESCRIPTION
    Only contains the specified restrictions. Values of a credential restriction that are not specified keep their current value.
    Throws when no trusted certificate authority or several of them have the specified name.

.PARAMETER Restrictions
    Specifies the restrictions in the configuration.

.PARAMETER CurrentRestrictions
    Specifies the current restrictions of the policy.

.OUTPUTS
    System.Collections.Hashtable

.EXAMPLE
    PS> ConvertTo-M365DSCAppManagementRestriction -Restrictions $this.Restrictions -CurrentRestrictions $currentInstance.Restrictions

.FUNCTIONALITY
    Internal
#>
function ConvertTo-M365DSCAppManagementRestriction
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Object]
        $Restrictions,

        [Parameter()]
        [System.Object]
        $CurrentRestrictions
    )

    $result = Rename-M365DSCCimInstanceParameter -Properties $Restrictions
    $currentValues = @{}
    if ($null -ne $CurrentRestrictions)
    {
        $currentValues = Rename-M365DSCCimInstanceParameter -Properties $CurrentRestrictions
    }

    # Graph merges nested objects but replaces the whole list of credential restrictions.
    foreach ($credentialType in @('keyCredentials', 'passwordCredentials'))
    {
        foreach ($credential in $result.$credentialType)
        {
            $currentCredential = $currentValues.$credentialType | Where-Object -Property restrictionType -EQ $credential.restrictionType
            foreach ($name in $currentCredential.Keys)
            {
                if (-not $credential.ContainsKey($name))
                {
                    $credential.$name = $currentCredential.$name
                }
            }
        }
    }

    foreach ($keyCredential in $result.keyCredentials)
    {
        if ($keyCredential.certificateBasedApplicationConfigurationIds.Count -eq 0)
        {
            continue
        }

        $configurationIds = @()
        foreach ($nameOrId in $keyCredential.certificateBasedApplicationConfigurationIds)
        {
            if ([System.Guid]::TryParse($nameOrId, [ref] [System.Guid]::Empty))
            {
                $configurationIds += $nameOrId
                continue
            }

            $search = @{ Configurations = @() }
            $null = Wait-M365DSCCondition -Description "the certificate based application configuration {$nameOrId}" -ScriptBlock {
                $search.Configurations = @(Get-MgBetaDirectoryCertificateAuthorityCertificateBasedApplicationConfiguration -All `
                        -Filter "displayName eq '$($nameOrId -replace "'", "''")'" `
                        -ErrorAction Stop)
                return $search.Configurations.Count -gt 0
            }
            if ($search.Configurations.Count -ne 1)
            {
                throw "Found $($search.Configurations.Count) certificate based application configurations with DisplayName {$nameOrId}. Specify an existing unique display name or the id."
            }
            $configurationIds += $search.Configurations[0].Id
        }
        $keyCredential.certificateBasedApplicationConfigurationIds = $configurationIds
    }

    return $result
}

<#
.SYNOPSIS
    Sets the administrative units of a user or group.

.DESCRIPTION
    Adds and removes the object until it is only a member of the specified administrative units.
    Administrative units with dynamic membership are not changed.
    Throws when a specified administrative unit does not exist or has dynamic membership.

.PARAMETER MemberId
    Specifies the id of the user or group.

.PARAMETER MemberType
    Specifies if the object is a user or a group.

.PARAMETER Values
    Specifies the names or ids of the administrative units in the configuration.

.EXAMPLE
    PS> Update-M365DSCAdministrativeUnitMembership -MemberId $group.Id -MemberType 'Group' -Values $this.AdministrativeUnits

.FUNCTIONALITY
    Internal
#>
function Update-M365DSCAdministrativeUnitMembership
{
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $MemberId,

        [Parameter(Mandatory = $true)]
        [ValidateSet('User', 'Group')]
        [System.String]
        $MemberType,

        [Parameter()]
        [System.String[]]
        $Values
    )

    $desiredUnitIds = Resolve-M365DSCAdministrativeUnitId -Values $Values
    $memberOf = Invoke-M365DSCCommand -ScriptBlock {
        Invoke-M365DSCGraphRequest -Method GET -Uri "/v1.0/$($MemberType.ToLower())s/$MemberId/memberOf" -All
    } -RetryOnNotFoundError
    $assignedUnits = $memberOf.value | Where-Object -FilterScript { $_.'@odata.type' -eq '#microsoft.graph.administrativeUnit' -and $_.membershipType -ne 'Dynamic' }

    $newUnitIds = $desiredUnitIds | Where-Object -FilterScript { $_ -notin $assignedUnits.id }
    foreach ($unitId in $newUnitIds)
    {
        $administrativeUnit = Get-MgDirectoryAdministrativeUnit -AdministrativeUnitId $unitId -ErrorAction Stop
        if ($administrativeUnit.MembershipType -eq 'Dynamic')
        {
            throw "Cannot add an object to the administrative unit {$($administrativeUnit.DisplayName)} because it has dynamic membership."
        }

        Write-Verbose -Message "Adding the $MemberType with id {$MemberId} to the administrative unit {$($administrativeUnit.DisplayName)}"
        $memberReference = @{
            '@odata.id' = (Get-MSCloudLoginConnectionProfile -Workload MicrosoftGraph).ResourceUrl + "v1.0/directoryObjects/$MemberId"
        }
        Invoke-M365DSCCommand -ScriptBlock {
            New-MgDirectoryAdministrativeUnitMemberByRef -AdministrativeUnitId $unitId -BodyParameter $memberReference -ErrorAction Stop
        } -RetryOnNotFoundError | Out-Null
    }

    $oldUnits = $assignedUnits | Where-Object -FilterScript { $_.id -notin $desiredUnitIds }
    foreach ($unit in $oldUnits)
    {
        Write-Verbose -Message "Removing the $MemberType with id {$MemberId} from the administrative unit {$($unit.displayName)}"
        Remove-MgDirectoryAdministrativeUnitMemberDirectoryObjectByRef -AdministrativeUnitId $unit.id -DirectoryObjectId $MemberId -ErrorAction Stop | Out-Null
    }
}

<#
.SYNOPSIS
    Resolves a user id from user principal name.

.DESCRIPTION
    Queries Microsoft Graph for a user by principal name and returns the user id.
    Writes a warning and returns $null when the user does not exist.

.PARAMETER UserPrincipalName
    Specifies the user principal name to resolve.

.OUTPUTS
    System.String
#>
function Get-M365DSCUserIdByPrincipalName
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $UserPrincipalName
    )

    $user = Invoke-M365DSCCommand -ScriptBlock { Get-MgUser -UserId $UserPrincipalName -Property Id -ErrorAction Stop } -SuppressNotFoundError
    if ($null -eq $user)
    {
        Write-Warning -Message "Could not find a user with principal name {$UserPrincipalName}."
        return $null
    }
    return $user.Id
}

<#
.SYNOPSIS
    Returns the targets of an authentication method policy with the display names of their groups.

.DESCRIPTION
    Converts the include or exclude targets of a policy. A target whose group does not exist is skipped.

.PARAMETER Targets
    Specifies the targets returned by Microsoft Graph.

.PARAMETER AdditionalProperties
    Specifies the properties to return in addition to the id and the type of the target.

.OUTPUTS
    System.Object[]

.EXAMPLE
    PS> Get-M365DSCAuthenticationTargets -Targets $policy.includeTargets

.FUNCTIONALITY
    Internal
#>
function Get-M365DSCAuthenticationTargets
{
    [CmdletBinding()]
    [OutputType([System.Object[]])]
    param
    (
        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [AllowNull()]
        [System.Object[]]
        $Targets,

        [Parameter()]
        [System.String[]]
        $AdditionalProperties = @()
    )

    $results = @()
    foreach ($target in $Targets)
    {
        $targetId = $target.id
        if ($targetId -ne 'all_users')
        {
            $targetId = Get-M365DSCGroupDisplayNameById -GroupId $target.id
            if ($null -eq $targetId)
            {
                continue
            }
        }

        $result = [ordered]@{
            Id = $targetId
        }
        foreach ($propertyName in (@('TargetType') + $AdditionalProperties))
        {
            if ($null -ne $target.$propertyName)
            {
                $result.Add($propertyName, $target.$propertyName)
            }
        }
        $results += $result
    }

    return , $results
}

<#
.SYNOPSIS
    Replaces the names in the include and exclude targets of an authentication method with ids.

.DESCRIPTION
    A user or group that does not exist is left out of a list of include targets with a warning. The
    function throws when an excluded target, the only target or all include targets do not exist,
    because the setting would apply to other users than configured.

.PARAMETER Settings
    Specifies the settings that contain the targets. The targets are updated in place.

.EXAMPLE
    PS> Update-M365DSCAuthenticationTargets -Settings $updateParameters

.FUNCTIONALITY
    Internal
#>
function Update-M365DSCAuthenticationTargets
{
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory = $true)]
        [AllowNull()]
        [System.Collections.Hashtable]
        $Settings
    )

    foreach ($propertyName in @('IncludeTargets', 'ExcludeTargets', 'IncludeTarget', 'ExcludeTarget'))
    {
        if ($null -eq $Settings.$propertyName)
        {
            continue
        }

        $resolvedTargets = @()
        foreach ($target in $Settings.$propertyName)
        {
            if ($target.TargetType -in @('Group', 'User') -and -not [System.String]::IsNullOrEmpty($target.Id) -and `
                    $target.Id -ne 'all_users' -and -not [System.Guid]::TryParse($target.Id, [ref][System.Guid]::Empty))
            {
                if ($target.TargetType -eq 'Group')
                {
                    $targetId = Get-M365DSCGroupIdByDisplayName -GroupDisplayName $target.Id
                }
                else
                {
                    $targetId = Get-M365DSCUserIdByPrincipalName -UserPrincipalName $target.Id
                }

                if ($null -eq $targetId)
                {
                    if ($propertyName -ne 'IncludeTargets')
                    {
                        throw "Could not resolve the $($target.TargetType) {$($target.Id)} in $propertyName."
                    }
                    continue
                }
                $target.Id = $targetId
            }
            $resolvedTargets += $target
        }

        if ($propertyName -eq 'IncludeTargets')
        {
            if ($resolvedTargets.Count -eq 0 -and $Settings.$propertyName.Count -gt 0)
            {
                throw 'None of the users and groups in IncludeTargets exist.'
            }
            $Settings.$propertyName = $resolvedTargets
        }
    }
}

<#
.SYNOPSIS
    Resolves the display name of an application from its application id.

.DESCRIPTION
    Searches the service principals first, because applications of other tenants have no application object.
    Writes a warning and returns $null when nothing has the application id.
    During an export, names are cached until Clear-M365DSCDirectoryNameCache is called.

.PARAMETER AppId
    Specifies the application id, also known as client id.

.OUTPUTS
    System.String

.EXAMPLE
    PS> Get-M365DSCApplicationNameByAppId -AppId '00000003-0000-0000-c000-000000000000'

.FUNCTIONALITY
    Internal
#>
function Get-M365DSCApplicationNameByAppId
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $AppId
    )

    $cacheKey = "AppId:$AppId"
    $useCache = $Global:M365DSCExportInProgress -eq $true
    if ($useCache -and $Script:M365DSCDirectoryNameCache.ContainsKey($cacheKey))
    {
        return $Script:M365DSCDirectoryNameCache[$cacheKey]
    }

    $filter = "appId eq '$($AppId -replace "'", "''")'"
    $name = (Get-MgServicePrincipal -Filter $filter -Property 'displayName' -ErrorAction Stop).DisplayName
    if ([System.String]::IsNullOrEmpty($name))
    {
        $name = (Get-MgBetaApplication -Filter $filter -Property 'displayName' -ErrorAction Stop).DisplayName
    }

    if ([System.String]::IsNullOrEmpty($name))
    {
        Write-Warning -Message "Could not find an application with application id {$AppId}."
        $name = $null
    }
    if ($useCache)
    {
        $Script:M365DSCDirectoryNameCache[$cacheKey] = $name
    }
    return $name
}

<#
.SYNOPSIS
    Resolves the application id of an application from its display name.

.DESCRIPTION
    Searches the applications of the tenant first, then the service principals.
    Writes a warning and returns $null when nothing or several applications have the display name.

.PARAMETER DisplayName
    Specifies the display name of the application.

.OUTPUTS
    System.String

.EXAMPLE
    PS> Get-M365DSCAppIdByApplicationName -DisplayName 'Microsoft Graph'

.FUNCTIONALITY
    Internal
#>
function Get-M365DSCAppIdByApplicationName
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $DisplayName
    )

    $filter = "displayName eq '$($DisplayName -replace "'", "''")'"
    $applications = @(Get-MgBetaApplication -Filter $filter -Property 'appId' -ErrorAction Stop)
    if ($applications.Count -eq 0)
    {
        $applications = @(Get-MgServicePrincipal -Filter $filter -Property 'appId' -ErrorAction Stop)
    }

    if ($applications.Count -eq 0)
    {
        Write-Warning -Message "Could not find an application with display name {$DisplayName}."
        return $null
    }
    if ($applications.Count -gt 1)
    {
        Write-Warning -Message "Found $($applications.Count) applications with display name {$DisplayName}. Skipping this ambiguous name."
        return $null
    }
    return $applications[0].AppId
}

<#
.SYNOPSIS
    Returns the value of a policy assignment for a configuration.

.DESCRIPTION
    Returns the id of the assigned policy if the configuration contains the id, else the display name.

.PARAMETER AssignedPolicy
    Specifies the policy that is assigned.

.PARAMETER DesiredValue
    Specifies the name or id from the configuration.

.EXAMPLE
    Resolve-M365DSCAssignedPolicyName -AssignedPolicy $policy -DesiredValue $this.TokenIssuancePolicy
#>
function Resolve-M365DSCAssignedPolicyName
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter()]
        [System.Object]
        $AssignedPolicy,

        [Parameter()]
        [System.String]
        $DesiredValue
    )

    if ($null -ne $AssignedPolicy -and $AssignedPolicy.id -eq $DesiredValue)
    {
        return $AssignedPolicy.id
    }

    return $AssignedPolicy.displayName
}

<#
.SYNOPSIS
    Assigns a policy to an application or a service principal.

.DESCRIPTION
    Replaces the assigned policy of the same type. An empty value removes the assignment.
    Writes a warning and keeps the assignment if the policy does not exist.

.PARAMETER ObjectUri
    Specifies the relative address of the object, for example 'applications/<id>'.

.PARAMETER PolicyType
    Specifies the type of the policy as in the address of the Graph API.

.PARAMETER Policy
    Specifies the display name or the id of the policy.

.EXAMPLE
    Update-M365DSCAssignedPolicy -ObjectUri "applications/$($application.Id)" -PolicyType 'tokenIssuancePolicies' -Policy 'SAML Tokens'
#>
function Update-M365DSCAssignedPolicy
{
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $ObjectUri,

        [Parameter(Mandatory = $true)]
        [ValidateSet('claimsMappingPolicies', 'homeRealmDiscoveryPolicies', 'tokenIssuancePolicies')]
        [System.String]
        $PolicyType,

        [Parameter()]
        [System.String]
        $Policy
    )

    $assignmentUri = "/beta/$ObjectUri/$PolicyType"
    $assignedPolicy = (Invoke-M365DSCGraphRequest -Method GET -Uri $assignmentUri).value | Select-Object -First 1

    $newPolicy = $null
    if (-not [System.String]::IsNullOrEmpty($Policy))
    {
        if ($Policy -in @($assignedPolicy.id, $assignedPolicy.displayName))
        {
            return
        }

        $allPolicies = Invoke-M365DSCGraphRequest -Method GET -Uri "/beta/policies/$PolicyType" -All
        $newPolicy = $allPolicies.value | Where-Object -FilterScript { $Policy -in @($_.id, $_.displayName) } | Select-Object -First 1
        if ($null -eq $newPolicy)
        {
            Write-Warning -Message "Could not find the policy {$Policy} in $PolicyType. The assignment of {$ObjectUri} was not changed."
            return
        }
    }

    # Only one policy of each type can be assigned.
    if ($null -ne $assignedPolicy)
    {
        Write-Verbose -Message "Removing the policy {$($assignedPolicy.displayName)} from {$ObjectUri}"
        Invoke-M365DSCGraphRequest -Method DELETE -Uri "$assignmentUri/$($assignedPolicy.id)/`$ref" | Out-Null
    }

    if ($null -ne $newPolicy)
    {
        Write-Verbose -Message "Assigning the policy {$($newPolicy.displayName)} to {$ObjectUri}"
        Invoke-M365DSCGraphRequest -Method POST -Uri "$assignmentUri/`$ref" -Body @{
            '@odata.id' = (Get-MSCloudLoginConnectionProfile -Workload MicrosoftGraph).ResourceUrl + "beta/policies/$PolicyType/$($newPolicy.id)"
        } | Out-Null
    }
}

Export-ModuleMember -Function @(
    'Clear-M365DSCDirectoryNameCache',
    'ConvertFrom-M365DSCAppManagementRestriction',
    'ConvertTo-M365DSCAppManagementRestriction',
    'Get-M365DSCAccessPackageResourceOriginDisplayName',
    'Get-M365DSCAppIdByApplicationName',
    'Get-M365DSCApplicationNameByAppId',
    'Get-M365DSCAuthenticationTargets',
    'Get-M365DSCGroupDisplayNameById',
    'Get-M365DSCGroupIdByDisplayName',
    'Get-M365DSCPrincipalByName',
    'Get-M365DSCPrincipalNameById',
    'Get-M365DSCUserIdByPrincipalName',
    'Get-M365DSCUserPrincipalNameById',
    'Resolve-M365DSCAdministrativeUnitId',
    'Resolve-M365DSCAdministrativeUnitName',
    'Resolve-M365DSCAssignedPolicyName',
    'Update-M365DSCAdministrativeUnitMembership',
    'Update-M365DSCAssignedPolicy',
    'Update-M365DSCAuthenticationTargets'
)
