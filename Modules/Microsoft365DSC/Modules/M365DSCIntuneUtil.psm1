<#
.SYNOPSIS
    Loads the Intune RoleScopeTag cache from Graph.

.DESCRIPTION
    Reads every role scope tag of the connected tenant once and hands them to the cache the resolve
    functions read from. The tags are read again when the connection changes to another tenant.
    A tenant that does not grant the permission to read them is recorded as such, so the rest of the
    run passes role scope tags through untouched instead of repeating a call that has already failed.
    A transient error, such as throttling or a server error, leaves the cache unread and the next
    call reads the tags again.

.PARAMETER Force
    Reloads the tags even when they have already been read.

.EXAMPLE
    Initialize-M365DSCIntuneRoleScopeTagCache
#>
function Initialize-M365DSCIntuneRoleScopeTagCache
{
    [CmdletBinding()]
    param(
        [Parameter()]
        [switch]
        $Force
    )

    Initialize-M365DSCDllLoader -ErrorAction Stop

    $tenantId = [System.String](Get-M365DSCIntuneConnectedTenantId)
    if ([Microsoft365DSC.Intune.RoleScopeTagCache]::IsPopulated)
    {
        if (-not $Force -and [Microsoft365DSC.Intune.RoleScopeTagCache]::TenantId -eq $tenantId)
        {
            return
        }

        [Microsoft365DSC.Intune.RoleScopeTagCache]::Reset()
    }

    Write-Verbose -Message 'Refreshing Intune RoleScopeTag cache from Graph'

    try
    {
        $tags = Get-MgBetaDeviceManagementRoleScopeTag -All -ErrorAction Stop
    }
    catch
    {
        if (Test-M365DSCTransientError -ErrorRecord $_)
        {
            Write-Warning -Message "Unable to read the Intune role scope tags. $($_.Exception.Message)"
            return
        }

        [Microsoft365DSC.Intune.RoleScopeTagCache]::MarkUnavailable($tenantId)
        Write-Warning -Message "Unable to read the Intune role scope tags. $($_.Exception.Message) They are reported and written as their raw ids for the rest of this run."
        return
    }

    [Microsoft365DSC.Intune.RoleScopeTagCache]::Populate(
        [System.Object[]]@($tags),
        [System.Func[System.Object, System.String]] { param($tag) [System.String]$tag.Id },
        [System.Func[System.Object, System.String]] { param($tag) [System.String]$tag.DisplayName },
        $tenantId)
}

<#
.SYNOPSIS
    Resolves Intune RoleScopeTag Names to their Id.

.DESCRIPTION
    Resolves RoleScopeTag Names into their corresponding Ids.
    If a tag has been deleted, this will return the raw name and emit a warning.
    Throws when the role scope tags could not be read because of a transient error.

.PARAMETER RoleScopeTagIds
    One or more RoleScopeTag Names to resolve into Ids.

.EXAMPLE
    Resolve-M365DSCIntuneRoleScopeTagIds -RoleScopeTagIds @('Default', 'Second')
#>
function Resolve-M365DSCIntuneRoleScopeTagIds
{
    [CmdletBinding()]
    [OutputType([System.String[]])]
    param(
        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [AllowNull()]
        [System.String[]]
        $RoleScopeTagIds
    )

    if ($RoleScopeTagIds.Count -eq 0)
    {
        return ,@()
    }

    Initialize-M365DSCIntuneRoleScopeTagCache

    if (-not [Microsoft365DSC.Intune.RoleScopeTagCache]::IsAvailable)
    {
        return ,([System.String[]]$RoleScopeTagIds)
    }

    $unreadMessage = "The Intune role scope tags could not be read. Unable to resolve the role scope tags {$($RoleScopeTagIds -join ', ')}."
    if (-not [Microsoft365DSC.Intune.RoleScopeTagCache]::IsPopulated)
    {
        throw $unreadMessage
    }

    # A tag created after the cache was loaded is found after one reload per call
    $reloaded = $false
    $ids = @()
    foreach ($id in $RoleScopeTagIds)
    {
        foreach ($attempt in 1..2)
        {
            $resolvedIds = $null
            $resolvedName = $null
            $found = [Microsoft365DSC.Intune.RoleScopeTagCache]::TryGetIds($id, [ref]$resolvedIds) -or
                [Microsoft365DSC.Intune.RoleScopeTagCache]::TryGetName($id, [ref]$resolvedName)
            if ($found -or $reloaded)
            {
                break
            }

            Initialize-M365DSCIntuneRoleScopeTagCache -Force
            $reloaded = $true
            if (-not [Microsoft365DSC.Intune.RoleScopeTagCache]::IsAvailable)
            {
                return ,([System.String[]]$RoleScopeTagIds)
            }
            if (-not [Microsoft365DSC.Intune.RoleScopeTagCache]::IsPopulated)
            {
                throw $unreadMessage
            }
        }

        if ($null -ne $resolvedIds)
        {
            $ids += $resolvedIds
        }
        elseif ($null -ne $resolvedName)
        {
            # Already an id, return it as-is
            $ids += $id
        }
        else
        {
            Write-Warning -Message "RoleScopeTag with Name or Id {$id} not found in the directory. It may have been deleted or renamed. Skipping it."
        }
    }

    return ,$ids
}

<#
.SYNOPSIS
    Resolves Intune RoleScopeTag Ids to their current DisplayNames.

.DESCRIPTION
    Resolves RoleScopeTag Ids returned by Graph into their current DisplayNames.
    If a tag has been renamed since the Id was retrieved, this will return the new name.
    If a tag has been deleted, this will return the raw Id and emit a warning.

.PARAMETER CurrentValues
    One or more current RoleScopeTagIds as returned by Graph.

.PARAMETER DesiredValues
    One or more bound RoleScopeTagIds that should be excluded from the resolution and returned as-is.

.EXAMPLE
    Resolve-M365DSCIntuneRoleScopeTagNames -CurrentValues @('0', '4') -DesiredValues @('0')
#>
function Resolve-M365DSCIntuneRoleScopeTagNames
{
    [CmdletBinding()]
    [OutputType([System.String[]])]
    param(
        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [AllowNull()]
        [System.String[]]
        $CurrentValues,

        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [AllowNull()]
        [System.String[]]
        $DesiredValues
    )

    if ($CurrentValues.Count -eq 0)
    {
        return ,@()
    }

    Initialize-M365DSCIntuneRoleScopeTagCache

    if (-not [Microsoft365DSC.Intune.RoleScopeTagCache]::IsAvailable -or
        -not [Microsoft365DSC.Intune.RoleScopeTagCache]::IsPopulated)
    {
        return ,([System.String[]]$CurrentValues)
    }

    # A tag created after the cache was loaded is found after one reload per call
    $reloaded = $false
    $names = @()
    foreach ($id in $CurrentValues)
    {
        if ($DesiredValues -contains $id)
        {
            $names += $id
            continue
        }

        $resolvedName = $null
        $found = [Microsoft365DSC.Intune.RoleScopeTagCache]::TryGetName($id, [ref]$resolvedName)
        $isKnownAsMissing = $false
        if (-not $found -and $Global:M365DSCExportInProgress)
        {
            $unknownTagKey = "$(Get-M365DSCIntuneConnectedTenantId)|$id"
            $isKnownAsMissing = $Script:UnknownRoleScopeTags.ContainsKey($unknownTagKey)
        }
        if (-not $found -and -not $reloaded -and -not $isKnownAsMissing)
        {
            Initialize-M365DSCIntuneRoleScopeTagCache -Force
            $reloaded = $true
            if (-not [Microsoft365DSC.Intune.RoleScopeTagCache]::IsAvailable -or
                -not [Microsoft365DSC.Intune.RoleScopeTagCache]::IsPopulated)
            {
                return ,([System.String[]]$CurrentValues)
            }
            $found =[Microsoft365DSC.Intune.RoleScopeTagCache]::TryGetName($id, [ref]$resolvedName)
        }

        if (-not $found)
        {
            if ($Global:M365DSCExportInProgress)
            {
                $Script:UnknownRoleScopeTags[$unknownTagKey] = $true
            }
            Write-Warning -Message "RoleScopeTag with Id {$id} not found in the directory. It may have been deleted or renamed."
            $resolvedName = $id
        }

        $names += $resolvedName
    }

    return ,$names
}

<#
.SYNOPSIS
    Loads the Intune assignment filters into the module cache.

.DESCRIPTION
    Reads the assignment filters of the connected tenant once and caches their id and display name.
    A tenant without filters is cached as an empty list. A failed read leaves the cache unset and the
    next call reads again.

.PARAMETER Reload
    Reads the filters again even when they are cached. Read errors then propagate.
#>
function Initialize-M365DSCIntuneAssignmentFilterCache
{
    [CmdletBinding()]
    param
    (
        [Parameter()]
        [switch]
        $Reload
    )

    $tenantId = [System.String](Get-M365DSCIntuneConnectedTenantId)
    if (-not $Reload -and $null -ne $Script:IntuneAssignmentFilters -and $Script:IntuneAssignmentFiltersTenantId -eq $tenantId)
    {
        return
    }

    $Script:IntuneAssignmentFilters = $null
    try
    {
        $filters = @()
        foreach ($filter in (Get-MgBetaDeviceManagementAssignmentFilter -All -ErrorAction Stop))
        {
            $filters += @{
                FilterId    = $filter.Id
                DisplayName = $filter.DisplayName
            }
        }
        $Script:IntuneAssignmentFilters = $filters
        $Script:IntuneAssignmentFiltersTenantId = $tenantId
    }
    catch
    {
        if ($Reload)
        {
            throw
        }
        Write-Verbose -Message "Could not read the Intune assignment filters: $_"
    }
}

<#
.SYNOPSIS
    Resolves an Intune assignment filter by id or display name.

.DESCRIPTION
    Looks the filter up in the module cache by id, then by display name. On a miss, reads the filters
    again once, since the filter may have been created after the cache was loaded. Throws when the
    filter still cannot be found, because an assignment without its filter targets more devices.

.PARAMETER FilterId
    Specifies the assignment filter identifier.

.PARAMETER FilterDisplayName
    Specifies the assignment filter display name.

.OUTPUTS
    System.Collections.Hashtable
#>
function Resolve-M365DSCIntuneAssignmentFilter
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param (
        [Parameter()]
        [System.String]
        $FilterId,

        [Parameter()]
        [System.String]
        $FilterDisplayName
    )

    foreach ($reload in @($false, $true))
    {
        Initialize-M365DSCIntuneAssignmentFilterCache -Reload:$reload

        $filter = $null
        if (-not [System.String]::IsNullOrEmpty($FilterId))
        {
            $filter = $Script:IntuneAssignmentFilters | Where-Object -Property FilterId -EQ $FilterId | Select-Object -First 1
        }
        if ($null -eq $filter -and -not [System.String]::IsNullOrEmpty($FilterDisplayName))
        {
            $filter = $Script:IntuneAssignmentFilters | Where-Object -Property DisplayName -EQ $FilterDisplayName | Select-Object -First 1
        }
        if ($null -ne $filter)
        {
            return $filter
        }
    }

    $message = "Assignment filter with Id {$FilterId} and DisplayName {$FilterDisplayName} could not be found in the directory. "
    $message += 'The assignment is not applied without its filter, as it would target more devices. '
    $message += 'Please update your DSC resource extract with the correct filterId or filterDisplayName.'
    throw $message
}

<#
.SYNOPSIS
    Resolves the id of the group an Intune assignment targets.

.DESCRIPTION
    Looks the group up by id, then by display name. Writes a warning and returns $null when the group
    cannot be found, its display name is not unique, or neither value is given. Lookup errors other
    than a missing group propagate.

.PARAMETER GroupId
    Specifies the group identifier from the assignment.

.PARAMETER GroupDisplayName
    Specifies the group display name from the assignment.

.OUTPUTS
    System.String
#>
function Resolve-M365DSCIntuneAssignmentGroupId
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param (
        [Parameter()]
        [System.String]
        $GroupId,

        [Parameter()]
        [System.String]
        $GroupDisplayName
    )

    if (-not [System.String]::IsNullOrEmpty($GroupId))
    {
        $group = Get-M365DSCIntuneGroup -GroupId $GroupId
        if ($null -ne $group)
        {
            return $group.Id
        }

        if ([System.String]::IsNullOrEmpty($GroupDisplayName))
        {
            $message = "Skipping assignment for the group with Id {$GroupId} as it could not be found in the directory. "
            $message += 'Please update your DSC resource extract with the correct groupId or groupDisplayName.'
            Write-Warning -Message $message
            return $null
        }
        Write-Verbose -Message "The group with Id {$GroupId} could not be found. Resolving it by DisplayName {$GroupDisplayName}."
    }
    elseif ([System.String]::IsNullOrEmpty($GroupDisplayName))
    {
        Write-Warning -Message 'Skipping assignment: missing both groupId and groupDisplayName.'
        return $null
    }

    [System.Object[]]$groups = Get-M365DSCIntuneGroup -DisplayName $GroupDisplayName
    if ($null -eq $groups -or $groups.Count -eq 0)
    {
        $message = "Skipping assignment for the group with DisplayName {$GroupDisplayName} as it could not be found in the directory. "
        $message += 'Please update your DSC resource extract with the correct groupId or groupDisplayName.'
        Write-Warning -Message $message
        return $null
    }

    if ($groups.Count -gt 1)
    {
        $message = "Skipping assignment for the group with DisplayName {$GroupDisplayName} as it is not unique in the directory. "
        $message += 'Please update your DSC resource extract with the correct groupId or a unique group DisplayName.'
        Write-Warning -Message $message
        return $null
    }

    return $groups[0].Id
}

<#
.SYNOPSIS
    Throws when the group of an exclusion assignment could not be resolved.

.DESCRIPTION
    An assignment that is applied without its exclusion targets more devices. Include and other
    assignment types are skipped by the caller instead.

.PARAMETER DataType
    Specifies the @odata.type of the assignment target.

.PARAMETER GroupId
    Specifies the group identifier from the assignment.

.PARAMETER GroupDisplayName
    Specifies the group display name from the assignment.

.FUNCTIONALITY
    Private
#>
function Assert-M365DSCIntuneExclusionGroupResolved
{
    [CmdletBinding()]
    param (
        [Parameter()]
        [System.String]
        $DataType,

        [Parameter()]
        [System.String]
        $GroupId,

        [Parameter()]
        [System.String]
        $GroupDisplayName
    )

    if ($DataType -eq '#microsoft.graph.exclusionGroupAssignmentTarget')
    {
        $message = "The exclusion group with Id {$GroupId} and DisplayName {$GroupDisplayName} could not be resolved. "
        $message += 'The assignments are not applied without the exclusion, as they would target more devices. '
        $message += 'Please update your DSC resource extract with the correct groupId or a unique groupDisplayName.'
        throw $message
    }
}

<#
.SYNOPSIS
    Throws when the assignments of an enrollment configuration contain an excluded group.

.DESCRIPTION
    Intune stores an excluded group of an enrollment configuration as an included group.

.PARAMETER DisplayName
    Specifies the display name of the enrollment configuration.

.PARAMETER Assignments
    Specifies the assignments of the configuration.

.EXAMPLE
    Assert-M365DSCIntuneNoExcludedGroup -DisplayName $this.DisplayName -Assignments $this.Assignments
#>
function Assert-M365DSCIntuneNoExcludedGroup
{
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        [System.String]
        $DisplayName,

        [Parameter()]
        [System.Object[]]
        $Assignments
    )

    if ($Assignments.dataType -contains '#microsoft.graph.exclusionGroupAssignmentTarget')
    {
        throw "The enrollment configuration {$DisplayName} cannot exclude groups. Intune would assign the configuration to them."
    }
}

<#
.SYNOPSIS
    Returns the tenant id of the Microsoft Graph connection.

.OUTPUTS
    System.String. $null when there is no connection profile.

.FUNCTIONALITY
    Private
#>
function Get-M365DSCIntuneConnectedTenantId
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param ()

    try
    {
        return (Get-MSCloudLoginConnectionProfile -Workload MicrosoftGraph -ErrorAction Stop).TenantId
    }
    catch
    {
        return $null
    }
}

<#
.SYNOPSIS
    Tests whether a failed group lookup means the group does not exist.

.DESCRIPTION
    Returns $true for a 404 or for the 400 Graph returns on a malformed id. Any other failure, such as
    a missing permission or a network error, returns $false.

.PARAMETER ErrorRecord
    Specifies the error raised by the group lookup.

.OUTPUTS
    System.Boolean
#>
function Test-M365DSCIntuneGroupNotFoundError
{
    [CmdletBinding()]
    [OutputType([System.Boolean])]
    param (
        [Parameter(Mandatory = $true)]
        [System.Management.Automation.ErrorRecord]
        $ErrorRecord
    )

    if ($ErrorRecord.FullyQualifiedErrorId -like 'Request_ResourceNotFound*' -or
        $ErrorRecord.FullyQualifiedErrorId -like 'Request_BadRequest*')
    {
        return $true
    }

    $exception = $ErrorRecord.Exception
    $statusCode = $null
    if ($null -ne $exception.PSObject.Properties['StatusCode'])
    {
        $statusCode = $exception.StatusCode
    }
    elseif ($null -ne $exception.PSObject.Properties['Response'] -and $null -ne $exception.Response)
    {
        $statusCode = $exception.Response.StatusCode
    }

    return ($null -ne $statusCode -and [System.Int32]$statusCode -in @(400, 404))
}

<#
.SYNOPSIS
    Converts Microsoft Graph Intune policy assignments into DSC-friendly hashtables.

.DESCRIPTION
    Transforms assignment objects returned by Intune policy endpoints into hashtables used by Microsoft365DSC.
    It resolves group display names and, when enabled, enriches assignments with device filter metadata.

.PARAMETER Assignments
    Specifies the Intune assignment objects returned by Microsoft Graph.

.PARAMETER IncludeDeviceFilter
    Indicates whether assignment filter type, identifier, and display name should be included.

.OUTPUTS
    System.Collections.Hashtable[]
#>
function ConvertFrom-IntunePolicyAssignment
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable[]])]
    param (
        [Parameter(Mandatory = $true)]
        [System.Array]
        $Assignments,

        [Parameter()]
        [System.Boolean]
        $IncludeDeviceFilter = $true
    )

    Initialize-M365DSCIntuneAssignmentFilterCache

    $assignmentResult = @()
    foreach ($assignment in $Assignments)
    {
        if (-not [System.String]::IsNullOrEmpty($assignment.source) -and $assignment.source -ne 'direct')
        {
            continue
        }

        $groupDisplayName = $null
        $hashAssignment = [ordered]@{}
        $dataType = $assignment.Target.'@odata.type'
        $groupId = $assignment.Target.groupId
        $collectionId = $assignment.Target.collectionId

        $hashAssignment.Add('dataType', $dataType)
        if (-not [System.String]::IsNullOrEmpty($groupId))
        {
            $hashAssignment.Add('groupId', $groupId)

            $group = Get-M365DSCIntuneGroup -GroupId $groupId
            if ($null -ne $group)
            {
                $groupDisplayName = $group.DisplayName
            }
        }
        if ($dataType -eq '#microsoft.graph.allLicensedUsersAssignmentTarget')
        {
            $groupDisplayName = 'All users'
        }
        if ($dataType -eq '#microsoft.graph.allDevicesAssignmentTarget')
        {
            $groupDisplayName = 'All devices'
        }
        if ($null -ne $groupDisplayName)
        {
            $hashAssignment.Add('groupDisplayName', $groupDisplayName)
        }
        if (-not [System.String]::IsNullOrEmpty($collectionId))
        {
            $hashAssignment.Add('collectionId', $collectionId)
        }
        if ($IncludeDeviceFilter)
        {
            if ($null -ne $assignment.Target.DeviceAndAppManagementAssignmentFilterType)
            {
                $hashAssignment.Add('deviceAndAppManagementAssignmentFilterType', $assignment.Target.DeviceAndAppManagementAssignmentFilterType.ToString())
            }
            if ($null -ne $assignment.Target.DeviceAndAppManagementAssignmentFilterId)
            {
                $filterId = $assignment.Target.DeviceAndAppManagementAssignmentFilterId
                $hashAssignment.Add('deviceAndAppManagementAssignmentFilterId', $filterId)
                $hashAssignment.Add('deviceAndAppManagementAssignmentFilterDisplayName', (($Script:IntuneAssignmentFilters | Where-Object -Property FilterId -EQ $filterId).DisplayName))
            }
        }

        $assignmentResult += $hashAssignment
    }

    return ,$assignmentResult
}

<#
.SYNOPSIS
    Converts DSC assignment hashtables into Intune policy assignment payloads.

.DESCRIPTION
    Builds Microsoft Graph assignment payloads from DSC-style hashtables for policy assignment operations.
    It resolves groups by id or display name and optionally adds assignment filter values.

.PARAMETER Assignments
    Specifies the DSC assignment hashtables to convert.

.PARAMETER IncludeDeviceFilter
    Indicates whether assignment filter information should be added to generated targets.

.OUTPUTS
    Hashtable[]
#>
function ConvertTo-IntunePolicyAssignment
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable[]])]
    param
    (
        [Parameter(Mandatory = $true)]
        [AllowNull()]
        $Assignments,

        [Parameter()]
        [System.Boolean]
        $IncludeDeviceFilter = $true
    )

    if ($null -eq $Assignments)
    {
        return ,@()
    }

    $assignmentResult = @()
    foreach ($assignment in $Assignments)
    {
        $target = @{
            '@odata.type' = $assignment.dataType
        }
        if ($IncludeDeviceFilter)
        {
            if ($null -ne $assignment.DeviceAndAppManagementAssignmentFilterType -and $assignment.DeviceAndAppManagementAssignmentFilterType -ne 'none')
            {
                $filter = Resolve-M365DSCIntuneAssignmentFilter -FilterId $assignment.DeviceAndAppManagementAssignmentFilterId `
                    -FilterDisplayName $assignment.DeviceAndAppManagementAssignmentFilterDisplayName
                $target.Add('deviceAndAppManagementAssignmentFilterType', $assignment.DeviceAndAppManagementAssignmentFilterType)
                $target.Add('deviceAndAppManagementAssignmentFilterId', $filter.FilterId)
            }
        }
        if ($assignment.dataType -like '*CollectionAssignmentTarget')
        {
            $target.Add('collectionId', $assignment.collectionId)
        }
        elseif ($assignment.dataType -like '*GroupAssignmentTarget')
        {
            $groupId = Resolve-M365DSCIntuneAssignmentGroupId -GroupId $assignment.groupId -GroupDisplayName $assignment.groupDisplayName
            if ($null -eq $groupId)
            {
                Assert-M365DSCIntuneExclusionGroupResolved -DataType $assignment.dataType -GroupId $assignment.groupId -GroupDisplayName $assignment.groupDisplayName
                $target = $null
            }
            else
            {
                $target.Add('groupId', $groupId)
            }
        }

        if ($null -ne $target)
        {
            $assignmentResult += @{ target = $target }
        }
    }

    return ,$assignmentResult
}

<#
.SYNOPSIS
    Converts mobile app assignment objects into DSC hashtables.

.DESCRIPTION
    Transforms Intune mobile app assignments into hashtables used by Microsoft365DSC resources.
    It includes assignment intent, group display names, optional filter details, and assignment settings when present.

.PARAMETER Assignments
    Specifies the mobile app assignment objects returned by Microsoft Graph.

.PARAMETER IncludeDeviceFilter
    Indicates whether assignment filter details should be included in the output.

.OUTPUTS
    System.Collections.Hashtable[]
#>
function ConvertFrom-IntuneMobileAppAssignment
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable[]])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Array]
        $Assignments,

        [Parameter()]
        [System.Boolean]
        $IncludeDeviceFilter = $true
    )

    Initialize-M365DSCIntuneAssignmentFilterCache

    $assignmentResult = @()
    foreach ($assignment in $Assignments)
    {
        $groupDisplayName = $null
        $hashAssignment = @{}
        $dataType = $assignment.Target.'@odata.type'
        $groupId = $assignment.Target.groupId

        $hashAssignment.Add('dataType', $dataType)
        if (-not [System.String]::IsNullOrEmpty($groupId))
        {
            $hashAssignment.Add('groupId', $groupId)

            $group = Get-M365DSCIntuneGroup -GroupId $groupId
            if ($null -ne $group)
            {
                $groupDisplayName = $group.DisplayName
            }
        }

        if ($dataType -eq '#microsoft.graph.allLicensedUsersAssignmentTarget')
        {
            $groupDisplayName = 'All users'
        }
        if ($dataType -eq '#microsoft.graph.allDevicesAssignmentTarget')
        {
            $groupDisplayName = 'All devices'
        }
        if ($null -ne $groupDisplayName)
        {
            $hashAssignment.Add('groupDisplayName', $groupDisplayName)
        }

        $hashAssignment.Add('intent', $assignment.intent.ToString())

        if ($IncludeDeviceFilter)
        {
            if ($null -ne $assignment.Target.DeviceAndAppManagementAssignmentFilterType)
            {
                $hashAssignment.Add('deviceAndAppManagementAssignmentFilterType', $assignment.Target.DeviceAndAppManagementAssignmentFilterType.ToString())
            }
            if ($null -ne $assignment.Target.DeviceAndAppManagementAssignmentFilterId)
            {
                $filterId = $assignment.Target.DeviceAndAppManagementAssignmentFilterId
                $hashAssignment.Add('deviceAndAppManagementAssignmentFilterId', $filterId)
                $hashAssignment.Add('deviceAndAppManagementAssignmentFilterDisplayName', (($Script:IntuneAssignmentFilters | Where-Object -Property FilterId -EQ $filterId).DisplayName))
            }
        }

        if ($null -ne $assignment.settings -and $assignment.settings.Count -gt 0)
        {
            $settings = (Convert-M365DSCDRGComplexTypeToHashtable -ComplexObject $assignment.settings)
            if ($settings.Contains('@odata.type'))
            {
                $settings['odataType'] = $settings['@odata.type']
                $settings.Remove('@odata.type')
            }

            $hashAssignment.Add('assignmentSettings', $settings)
        }

        $assignmentResult += $hashAssignment
    }

    return ,$assignmentResult
}

<#
.SYNOPSIS
    Converts DSC mobile app assignment hashtables into Graph request payloads.

.DESCRIPTION
    Creates Intune mobile app assignment payloads from DSC-style hashtables.
    It resolves target groups, applies optional assignment filters, and maps assignment settings into the expected schema.

.PARAMETER Assignments
    Specifies the mobile app assignment hashtables to convert.

.PARAMETER IncludeDeviceFilter
    Indicates whether assignment filter fields should be emitted in the generated targets.

.OUTPUTS
    Hashtable[]
#>
function ConvertTo-IntuneMobileAppAssignment
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable[]])]
    param
    (
        [Parameter(Mandatory = $true)]
        [AllowNull()]
        $Assignments,

        [Parameter()]
        [System.Boolean]
        $IncludeDeviceFilter = $true
    )

    if ($null -eq $Assignments)
    {
        return ,@()
    }

    $assignmentResult = @()
    foreach ($assignment in $Assignments)
    {
        $formattedAssignment = @{}
        $target = @{
            '@odata.type' = $assignment.dataType
        }

        # Handle Device Filters
        if ($IncludeDeviceFilter)
        {
            if ($null -ne $assignment.DeviceAndAppManagementAssignmentFilterType -and
                $assignment.DeviceAndAppManagementAssignmentFilterType -ne 'none')
            {
                $filter = Resolve-M365DSCIntuneAssignmentFilter -FilterId $assignment.DeviceAndAppManagementAssignmentFilterId `
                    -FilterDisplayName $assignment.DeviceAndAppManagementAssignmentFilterDisplayName
                $target.Add('deviceAndAppManagementAssignmentFilterType', $assignment.DeviceAndAppManagementAssignmentFilterType)
                $target.Add('deviceAndAppManagementAssignmentFilterId', $filter.FilterId)
            }
        }

        # Add intent (required for app assignments)
        $formattedAssignment.Add('intent', $assignment.intent)

        if ($assignment.dataType -like '*groupAssignmentTarget')
        {
            $groupId = Resolve-M365DSCIntuneAssignmentGroupId -GroupId $assignment.groupId -GroupDisplayName $assignment.groupDisplayName
            if ($null -eq $groupId)
            {
                Assert-M365DSCIntuneExclusionGroupResolved -DataType $assignment.dataType -GroupId $assignment.groupId -GroupDisplayName $assignment.groupDisplayName
                $target = $null
            }
            else
            {
                $target.Add('groupId', $groupId)
            }
        }
        # Add target if valid
        if ($null -ne $target)
        {
            $formattedAssignment.Add('target', $target)

            # Add assignment settings if present
            if ($null -ne $assignment.assignmentSettings)
            {
                $settings = Convert-M365DSCDRGComplexTypeToHashtable -ComplexObject $assignment.assignmentSettings
                $formattedAssignment.Add('settings', $settings)
                $formattedAssignment.settings.Add('@odata.type', $formattedAssignment.settings.odataType)
                $formattedAssignment.settings.Remove('odataType') | Out-Null
            }
            $assignmentResult += $formattedAssignment
        }
    }
    return ,$assignmentResult
}

<#
.SYNOPSIS
    Retrieves cached Intune configuration policies by templateId or filter.

.DESCRIPTION
    Fetches Intune configuration policies from the local cache if available, or queries Microsoft Graph using the provided templateId or filter.
    This function is used to optimize retrieval of configuration policies during DSC operations.

.PARAMETER TemplateId
    Specifies the templateIds of the configuration policies to retrieve.

.PARAMETER Filter
    Specifies an optional OData filter string to apply when querying configuration policies.

.OUTPUTS
    List of configuration policy objects from cache or Microsoft Graph.
#>
function Get-M365DSCExportCachedConfigurationPolicies
{
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [System.String[]]
        $TemplateId,

        [Parameter(Mandatory = $false)]
        [System.String]
        $Filter
    )

    Initialize-M365DSCDllLoader -ErrorAction Stop

    $templateFilter = "templateReference/templateId eq '$($TemplateId -join "' or templateReference/templateId eq '")'"
    if ([System.String]::IsNullOrEmpty($Filter))
    {
        $Filter = $templateFilter
    }

    # Fetch from cache when the filter is the templateId filter of these templates
    if ($Filter -eq $templateFilter -and [Microsoft365DSC.Intune.ConfigurationPolicyCache]::IsPopulated)
    {
        $cacheValue = @()
        foreach ($id in $TemplateId)
        {
            $policies = [Microsoft365DSC.Intune.ConfigurationPolicyCache]::GetByTemplateId($id)
            if ($null -ne $policies)
            {
                $cacheValue += $policies
            }
        }

        if ($cacheValue.Count -eq 0)
        {
            # A missing entry means the template has no policies
            return ,@()
        }
        return $cacheValue
    }

    return Get-MgBetaDeviceManagementConfigurationPolicy -All `
        -Filter $Filter `
        -ExpandProperty 'assignments' `
        -ErrorAction Stop
}


<#
.SYNOPSIS
    Returns the assignments expanded on a Graph item, or $null when they must be fetched.

.DESCRIPTION
    Reads the 'assignments' navigation property of an item returned with $expand=assignments. Returns
    $null when the item carries no expanded assignments or when Graph truncated them.

.PARAMETER Instance
    Specifies the Graph item, as a hashtable or object.

.OUTPUTS
    System.Object[]
#>
function Get-M365DSCIntuneExpandedAssignments
{
    [CmdletBinding()]
    [OutputType([System.Object[]])]
    param (
        [Parameter(Mandatory = $true)]
        [AllowNull()]
        [System.Object]
        $Instance
    )

    if ($null -eq $Instance)
    {
        return $null
    }

    if ($Instance -is [System.Collections.IDictionary])
    {
        if ($Instance.Contains('assignments@odata.nextLink') -or -not $Instance.Contains('assignments'))
        {
            return $null
        }

        return , [System.Object[]]@($Instance['assignments'] | Where-Object -FilterScript { $null -ne $_ })
    }

    $properties = $Instance.PSObject.Properties
    if ($null -ne $properties['assignments@odata.nextLink'])
    {
        return $null
    }

    $property = $properties['assignments']
    if ($null -eq $property)
    {
        return $null
    }

    return , [System.Object[]]@($property.Value | Where-Object -FilterScript { $null -ne $_ })
}

<#
.SYNOPSIS
    Returns the applicability rules of an Intune device configuration policy.

.DESCRIPTION
    Reads the device mode, edition and version rule of the policy. A rule without any value is returned as $null.

.PARAMETER Policy
    Specifies the policy returned by Microsoft Graph.

.OUTPUTS
    System.Collections.Hashtable

.EXAMPLE
    PS> Get-M365DSCIntuneApplicabilityRules -Policy $policy

.FUNCTIONALITY
    Internal
#>
function Get-M365DSCIntuneApplicabilityRules
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Object]
        $Policy
    )

    $ruleProperties = @{
        DeviceMode = @('DeviceMode', 'Name', 'RuleType')
        OsEdition  = @('Name', 'OsEditionTypes', 'RuleType')
        OsVersion  = @('MaxOSVersion', 'MinOSVersion', 'Name', 'RuleType')
    }

    $rules = @{}
    foreach ($ruleName in $ruleProperties.Keys)
    {
        $currentRule = $Policy."DeviceManagementApplicabilityRule$ruleName"
        $rule = [ordered]@{}
        foreach ($propertyName in $ruleProperties[$ruleName])
        {
            $rule.Add($propertyName, $currentRule.$propertyName)
        }

        if ($rule.Values.Where({ $null -ne $_ }).Count -eq 0)
        {
            $rule = $null
        }
        $rules.Add($ruleName, $rule)
    }

    return $rules
}

<#
.SYNOPSIS
    Returns the assignments of an Intune policy or app as DSC-friendly hashtables.

.DESCRIPTION
    Uses the assignments expanded on the instance when there are any. Otherwise, the assignments are requested with the
    script block. Only direct assignments are returned.

.PARAMETER ScriptBlock
    Specifies the command that requests the assignments from Microsoft Graph.

.PARAMETER Instance
    Specifies the policy that can contain expanded assignments.

.PARAMETER MobileApp
    Indicates that the assignments belong to a mobile app.

.OUTPUTS
    System.Collections.Hashtable[]

.EXAMPLE
    PS> Get-M365DSCIntuneAssignments -Instance $policy -ScriptBlock { Get-MgBetaDeviceManagementDeviceConfigurationAssignment -DeviceConfigurationId $policy.Id }

.FUNCTIONALITY
    Internal
#>
function Get-M365DSCIntuneAssignments
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable[]])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Management.Automation.ScriptBlock]
        $ScriptBlock,

        [Parameter()]
        [System.Object]
        $Instance,

        [Parameter()]
        [System.Management.Automation.SwitchParameter]
        $MobileApp
    )

    $assignments = Get-M365DSCIntuneExpandedAssignments -Instance $Instance
    if ($null -eq $assignments)
    {
        $assignments = & $ScriptBlock
    }

    if ($MobileApp)
    {
        $assignments = @($assignments | Where-Object -Property source -EQ 'direct')
    }

    if ($assignments.Count -eq 0)
    {
        return , @()
    }

    if ($MobileApp)
    {
        return , (ConvertFrom-IntuneMobileAppAssignment -Assignments $assignments)
    }

    return , (ConvertFrom-IntunePolicyAssignment -Assignments $assignments)
}

<#
.SYNOPSIS
    Resolves an Entra group by identifier or display name.

.DESCRIPTION
    Looks a group up by id or by an exact display name match and returns its id and display name.
    Results are served from the export group cache while an export session is active.
    Lookup errors other than a missing group, such as a missing permission, are thrown.

.PARAMETER GroupId
    Specifies the group identifier. Returns a single group, or $null when not found.

.PARAMETER DisplayName
    Specifies the exact display name. Returns the matching groups as an array, empty when none match.

.OUTPUTS
    System.Object
#>
function Get-M365DSCIntuneGroup
{
    [CmdletBinding(DefaultParameterSetName = 'ById')]
    param (
        [Parameter(Mandatory = $true, ParameterSetName = 'ById')]
        [System.String]
        $GroupId,

        [Parameter(Mandatory = $true, ParameterSetName = 'ByDisplayName')]
        [System.String]
        $DisplayName
    )

    $cacheAvailable = $null -ne ('Microsoft365DSC.Intune.IntuneGroupCache' -as [System.Type]) -and
        [Microsoft365DSC.Intune.IntuneGroupCache]::IsEnabled

    if ($PSCmdlet.ParameterSetName -eq 'ById')
    {
        $group = $null
        if ($cacheAvailable -and [Microsoft365DSC.Intune.IntuneGroupCache]::TryGetById($GroupId, [ref] $group))
        {
            return $group
        }

        try
        {
            $group = Get-MgGroup -GroupId $GroupId -Property 'id,displayName' -ErrorAction Stop
        }
        catch
        {
            # A permission or transport failure must not look like a deleted group
            if (-not (Test-M365DSCIntuneGroupNotFoundError -ErrorRecord $_))
            {
                throw
            }
            $group = $null
        }

        if ($cacheAvailable)
        {
            [Microsoft365DSC.Intune.IntuneGroupCache]::SetById($GroupId, $group)
        }
        return $group
    }

    $groups = $null
    if ($cacheAvailable -and [Microsoft365DSC.Intune.IntuneGroupCache]::TryGetByName($DisplayName, [ref] $groups))
    {
        return , [System.Object[]]$groups
    }

    $escapedName = $DisplayName -replace "'", "''"
    [System.Object[]]$groups = @(Get-MgGroup -Filter "displayName eq '$escapedName'" -Property 'id,displayName' -All -ErrorAction Stop | Where-Object -FilterScript { $null -ne $_ })
    if ($cacheAvailable)
    {
        [Microsoft365DSC.Intune.IntuneGroupCache]::SetByName($DisplayName, $groups)
    }
    return , $groups
}

<#
.SYNOPSIS
    Updates assignments on an Intune device configuration policy.

.DESCRIPTION
    Builds and submits assignment payloads for a device configuration policy.
    It resolves groups when needed and posts the final assignment set to the selected Graph endpoint.
    Throws when Graph rejects the assignments.

.PARAMETER DeviceConfigurationPolicyId
    Specifies the identifier of the device configuration policy to update.

.PARAMETER Targets
    Specifies assignment targets to apply to the policy.

.PARAMETER Repository
    Specifies the Graph repository segment used to address the policy resource.

.PARAMETER APIVersion
    Specifies the Graph API version to call.

.PARAMETER RootIdentifier
    Specifies the root property name used for the assignment payload body.

.OUTPUTS
    System.Collections.Hashtable
#>
function Update-DeviceConfigurationPolicyAssignment
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param (
        [Parameter(Mandatory = $true)]
        [System.String]
        $DeviceConfigurationPolicyId,

        [Parameter()]
        [System.Array]
        $Targets,

        [Parameter()]
        [System.String]
        $Repository = 'deviceManagement/configurationPolicies',

        [Parameter()]
        [ValidateSet('v1.0', 'beta')]
        [System.String]
        $APIVersion = 'beta',

        [Parameter()]
        [System.String]
        $RootIdentifier = 'assignments'
    )

    try
    {
        $deviceManagementPolicyAssignments = @()
        $Uri = "/$APIVersion/$Repository/$DeviceConfigurationPolicyId/assign"

        foreach ($target in $targets)
        {
            $targetAssignment = @{}
            $formattedTarget = @{'@odata.type' = $target.dataType }
            if ($null -ne $target.runRemediationScript)
            {
                $targetAssignment.Add('runRemediationScript', $target.runRemediationScript)
            }
            if ($null -ne $target.runSchedule)
            {
                $targetAssignment.Add('runSchedule', $target.runSchedule)
            }
            if ($target.target -is [System.Collections.Hashtable])
            {
                $target = $target.target
            }
            if (-not $formattedTarget.'@odata.type' -and $target.'@odata.type')
            {
                $formattedTarget.'@odata.type' = $target.'@odata.type'
            }
            if ($target.groupId -or ($target.groupDisplayName -and $formattedTarget.'@odata.type' -like '*GroupAssignmentTarget'))
            {
                $groupId = Resolve-M365DSCIntuneAssignmentGroupId -GroupId $target.groupId -GroupDisplayName $target.groupDisplayName
                if ($null -eq $groupId)
                {
                    Assert-M365DSCIntuneExclusionGroupResolved -DataType $formattedTarget.'@odata.type' -GroupId $target.groupId -GroupDisplayName $target.groupDisplayName
                    continue
                }
                $formattedTarget.Add('groupId', $groupId)
            }
            if ($target.collectionId)
            {
                $formattedTarget.Add('collectionId', $target.collectionId)
            }
            if ($target.deviceAndAppManagementAssignmentFilterType)
            {
                $formattedTarget.Add('deviceAndAppManagementAssignmentFilterType', $target.deviceAndAppManagementAssignmentFilterType)
            }
            if ($target.deviceAndAppManagementAssignmentFilterId)
            {
                $formattedTarget.Add('deviceAndAppManagementAssignmentFilterId', $target.deviceAndAppManagementAssignmentFilterId)
            }
            $targetAssignment.Add('target', $formattedTarget)
            $deviceManagementPolicyAssignments += $targetAssignment
        }

        $body = @{$RootIdentifier = $deviceManagementPolicyAssignments } | ConvertTo-Json -Depth 20
        Write-Verbose -Message $body

        Invoke-MgGraphRequest -Method POST -Uri $Uri -Body $body -ErrorAction Stop
    }
    catch
    {
        $message = "Failed to update the assignments of policy {$DeviceConfigurationPolicyId}: $($_.ToString())"
        New-M365DSCLogEntry -Message $message `
            -Exception $_ `
            -Source $($MyInvocation.MyCommand.Source) `
            -TenantId (Get-M365DSCIntuneConnectedTenantId)

        throw $message
    }
}

<#
.SYNOPSIS
    Updates assignments on an Intune app management policy.

.DESCRIPTION
    Creates and submits mobile app assignment payloads for the target app policy.
    The function resolves assignment groups and filter settings before posting the payload to Graph.
    Throws when Graph rejects the assignments.

.PARAMETER AppManagementPolicyId
    Specifies the identifier of the app management policy to update.

.PARAMETER Assignments
    Specifies the mobile app assignments to apply.

.PARAMETER Repository
    Specifies the Graph repository segment used to address the app resource.

.PARAMETER APIVersion
    Specifies the Graph API version to call.

.PARAMETER RootIdentifier
    Specifies the root property name used for the assignment payload body.

.OUTPUTS
    System.Collections.Hashtable
#>
function Update-DeviceAppManagementPolicyAssignment
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param (
        [Parameter(Mandatory = $true)]
        [System.String]
        $AppManagementPolicyId,

        [Parameter()]
        [System.Array]
        $Assignments,

        [Parameter()]
        [System.String]
        $Repository = 'deviceAppManagement/mobileApps',

        [Parameter()]
        [ValidateSet('v1.0', 'beta')]
        [System.String]
        $APIVersion = 'beta',

        [Parameter()]
        [System.String]
        $RootIdentifier = 'mobileAppAssignments'
    )

    try
    {
        $appManagementPolicyAssignments = @()
        $Uri = "/$APIVersion/$Repository/$AppManagementPolicyId/assign"

        foreach ($assignment in $Assignments)
        {
            $formattedAssignment = @{
                '@odata.type' = '#microsoft.graph.mobileAppAssignment'
                intent        = $assignment.intent
            }
            if ($assignment.settings)
            {
                $formattedAssignment.Add('settings', $assignment.settings)
            }

            $target = $assignment.target

            $formattedTarget = @{'@odata.type' = $target.dataType }
            if (-not $formattedTarget.'@odata.type' -and $target.'@odata.type')
            {
                $formattedTarget.'@odata.type' = $target.'@odata.type'
            }
            if ($target.groupId -or ($target.groupDisplayName -and $formattedTarget.'@odata.type' -like '*GroupAssignmentTarget'))
            {
                $groupId = Resolve-M365DSCIntuneAssignmentGroupId -GroupId $target.groupId -GroupDisplayName $target.groupDisplayName
                if ($null -eq $groupId)
                {
                    Assert-M365DSCIntuneExclusionGroupResolved -DataType $formattedTarget.'@odata.type' -GroupId $target.groupId -GroupDisplayName $target.groupDisplayName
                    continue
                }
                $formattedTarget.Add('groupId', $groupId)
            }
            if ($target.deviceAndAppManagementAssignmentFilterType)
            {
                $formattedTarget.Add('deviceAndAppManagementAssignmentFilterType', $target.deviceAndAppManagementAssignmentFilterType)
            }
            if ($target.deviceAndAppManagementAssignmentFilterId)
            {
                $formattedTarget.Add('deviceAndAppManagementAssignmentFilterId', $target.deviceAndAppManagementAssignmentFilterId)
            }
            $formattedAssignment.Add('target', $formattedTarget)
            $appManagementPolicyAssignments += $formattedAssignment
        }

        $body = @{ $RootIdentifier = $appManagementPolicyAssignments } | ConvertTo-Json -Depth 20
        Write-Verbose -Message $body

        Invoke-MgGraphRequest -Method POST -Uri $Uri -Body $body -ErrorAction Stop
    }
    catch
    {
        $message = "Failed to update the assignments of policy {$AppManagementPolicyId}: $($_.ToString())"
        New-M365DSCLogEntry -Message $message `
            -Exception $_ `
            -Source $($MyInvocation.MyCommand.Source) `
            -TenantId (Get-M365DSCIntuneConnectedTenantId)

        throw $message
    }
}

<#
.SYNOPSIS
    Waits until an Intune mobile app is published.

.DESCRIPTION
    Reads the publishing state of the app until it is published or the attempts are used up.
    Graph accepts assignments only for a published app. Returns after one read when the app is already published.

.PARAMETER AppId
    Specifies the identifier of the mobile app.

.PARAMETER MaxAttempts
    Specifies the maximum number of reads. Default is 6.

.PARAMETER RetryDelayInSeconds
    Specifies the delay between reads. Default is 3 seconds.
#>
function Wait-M365DSCIntuneMobileAppPublished
{
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        [System.String]
        $AppId,

        [Parameter()]
        [System.Int32]
        $MaxAttempts = 6,

        [Parameter()]
        [System.Int32]
        $RetryDelayInSeconds = 3
    )

    $uri = "/beta/deviceAppManagement/mobileApps/$($AppId)?`$select=publishingState"
    $published = Wait-M365DSCCondition -Description "the publishing of mobile app {$AppId}" `
        -MaxAttempts $MaxAttempts `
        -RetryDelayInSeconds $RetryDelayInSeconds `
        -ScriptBlock {
            (Invoke-MgGraphRequest -Method GET -Uri $uri -ErrorAction Stop).publishingState -eq 'published'
        }

    if (-not $published)
    {
        Write-Warning -Message "Mobile app {$AppId} was not published after $MaxAttempts attempts. Assigning it may fail."
    }
}

<#
.SYNOPSIS
    Synchronizes Intune mobile app category assignments.

.DESCRIPTION
    Adds or removes mobile app categories for a target app.
    In compare mode, it computes differences and only applies required adds or removals.

.PARAMETER App
    Specifies the mobile app object to update.

.PARAMETER Categories
    Specifies the category set to add or compare against.

.PARAMETER Compare
    Indicates that categories should be reconciled by difference instead of only added.
#>
function Update-DeviceAppManagementAppCategory
{
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        $App,

        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [System.Array]
        $Categories,

        [Parameter()]
        [switch]
        $Compare
    )

    $resourceUrl = (Get-MSCloudLoginConnectionProfile -Workload MicrosoftGraph).ResourceUrl
    $categoryRefUri = "/beta/deviceAppManagement/mobileApps/$($App.Id)/categories/`$ref"

    if ($Compare)
    {
        [array]$referenceObject = if ($null -ne $App.Categories.DisplayName)
        {
            $App.Categories.DisplayName
        }
        else
        {
            , @()
        }
        [array]$differenceObject = if ($null -ne $Categories.DisplayName)
        {
            $Categories.DisplayName
        }
        else
        {
            , @()
        }
        $delta = Compare-Object -ReferenceObject $referenceObject -DifferenceObject $differenceObject -PassThru
        foreach ($diff in $delta)
        {
            if ($diff.SideIndicator -eq '=>')
            {
                $category = $Categories | Where-Object -Property DisplayName -EQ $diff | Select-Object -First 1
                $currentCategory = Resolve-M365DSCIntuneMobileAppCategory -Category $category
                Invoke-MgGraphRequest -Uri $categoryRefUri -Method 'POST' -Body @{
                    '@odata.id' = "$($resourceUrl)beta/deviceAppManagement/mobileAppCategories/$($currentCategory.Id)"
                }
            }
            else
            {
                $category = $App.Categories | Where-Object -Property DisplayName -EQ $diff
                Invoke-MgGraphRequest -Uri "/beta/deviceAppManagement/mobileApps/$($App.Id)/categories/$($category.Id)/`$ref" -Method 'DELETE'
            }
        }
    }
    else
    {
        foreach ($category in $Categories)
        {
            $currentCategory = Resolve-M365DSCIntuneMobileAppCategory -Category $category
            Invoke-MgGraphRequest -Uri $categoryRefUri -Method 'POST' -Body @{
                '@odata.id' = "$($resourceUrl)beta/deviceAppManagement/mobileAppCategories/$($currentCategory.Id)"
            }
        }
    }
}

<#
.SYNOPSIS
    Resolves a desired mobile app category to exactly one existing category.

.DESCRIPTION
    Looks the category up by Id first and falls back to an exact DisplayName match.
    Throws when no category or more than one category matches.

.PARAMETER Category
    Specifies the desired category with a DisplayName and an optional Id.

.OUTPUTS
    System.Object
#>
function Resolve-M365DSCIntuneMobileAppCategory
{
    [CmdletBinding()]
    [OutputType([System.Object])]
    param (
        [Parameter(Mandatory = $true)]
        [System.Object]
        $Category
    )

    $currentCategory = $null
    if (-not [System.String]::IsNullOrEmpty($Category.Id))
    {
        $currentCategory = Get-MgBetaDeviceAppManagementMobileAppCategory -MobileAppCategoryId $Category.Id -ErrorAction SilentlyContinue
    }

    if ($null -eq $currentCategory)
    {
        $currentCategory = Get-MgBetaDeviceAppManagementMobileAppCategory -Filter "DisplayName eq '$($Category.DisplayName -replace "'", "''")'"
    }

    $currentCategory = @($currentCategory | Where-Object -FilterScript { $null -ne $_ })
    if ($currentCategory.Count -eq 0)
    {
        throw "Mobile App Category with DisplayName $($Category.DisplayName) not found."
    }
    if ($currentCategory.Count -gt 1)
    {
        throw "Multiple Mobile App Categories with DisplayName $($Category.DisplayName) found."
    }

    return $currentCategory[0]
}

<#
.SYNOPSIS
    Builds setting instances for an Intune configuration template.

.DESCRIPTION
    Retrieves recommended setting definitions for a template category and merges them with provided property values.
    The function outputs settings in the format expected by configuration policy update calls.

.PARAMETER Properties
    Specifies desired property values keyed by setting suffix.

.PARAMETER TemplateId
    Specifies the Intune configuration template identifier.

.OUTPUTS
    System.Collections.Hashtable
#>
function Get-M365DSCIntuneDeviceConfigurationSettings
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $Properties,

        [Parameter()]
        [System.String]
        $TemplateId
    )

    $templateSettings = @()
    foreach ($templateCategoryId in (Get-MgBetaDeviceManagementTemplateCategory -DeviceManagementTemplateId $TemplateId).Id)
    {
        $templateSettings += Get-MgBetaDeviceManagementTemplateCategoryRecommendedSetting `
            -DeviceManagementTemplateId $TemplateId `
            -DeviceManagementTemplateSettingCategoryId $templateCategoryId
    }

    $results = @()
    foreach ($setting in $templateSettings)
    {
        $result = @{}
        $settingType = $setting.'@odata.type'
        $settingValue = $null
        # The longest matching suffix wins. 'BlockEnabled' is preferred over 'Enabled'
        $currentValueKey = $Properties.Keys | Where-Object -FilterScript {
            ([System.String]$setting.DefinitionId).EndsWith([System.String]$_, [System.StringComparison]::OrdinalIgnoreCase)
        } | Sort-Object -Property Length -Descending | Select-Object -First 1
        if ($null -ne $currentValueKey)
        {
            $settingValue = $Properties.$currentValueKey
        }

        $requiresValueJson = $false
        switch ($settingType)
        {
            {
                ( $_ -eq '#microsoft.graph.deviceManagementStringSettingInstance' ) -or
                ( $_ -eq '#microsoft.graph.deviceManagementBooleanSettingInstance' )
            }
            {
                if ([System.String]::IsNullOrEmpty($settingValue))
                {
                    $settingValue = $setting.ValueJson | ConvertFrom-Json
                }
            }
            '#microsoft.graph.deviceManagementCollectionSettingInstance'
            {
                $requiresValueJson = $true
                if ($null -eq $settingValue)
                {
                    $settingValue = ConvertTo-Json -InputObject @()
                }
                else
                {
                    $settingValue = ConvertTo-Json -InputObject ([System.Array]$settingValue)
                }
            }
            default
            {
                if ($null -eq $settingValue)
                {
                    $settingValue = $setting.ValueJson | ConvertFrom-Json
                }
            }
        }

        $result.Add('@odata.type', $settingType)
        $result.Add('Id', $setting.Id)
        $result.Add('definitionId', $setting.DefinitionId)

        if ($requiresValueJson)
        {
            $result.Add('valueJson', $settingValue)
        }
        else
        {
            $result.Add('value', $settingValue)
        }

        $results += $result
    }

    return $results
}

<#
.SYNOPSIS
    Retrieves the decrypted value for an OMA setting secret reference.

.DESCRIPTION
    Extracts the parent policy identifier from a secret reference value id and calls Graph to return the plain-text OMA setting value.
    Returns null when the identifier is invalid or decryption fails.

.PARAMETER SecretReferenceValueId
    Specifies the secret reference identifier associated with an encrypted OMA setting value.

.PARAMETER APIVersion
    Specifies the Graph API version to call.

.OUTPUTS
    System.String
#>
function Get-OmaSettingPlainTextValue
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param(
        [Parameter(Mandatory = $true)]
        [System.String]
        $SecretReferenceValueId,

        [Parameter()]
        [ValidateSet('v1.0', 'beta')]
        [System.String]
        $APIVersion = 'beta'
    )

    <#
        e.g. PolicyId for SecretReferenceValueId '35ea58ec-2a79-471d-8eea-7e28e6cd2722_bdf6c690-05fb-4d02-835d-5a7406c35d58_abe32712-2255-445f-a35e-0c6f143d82ca'
        is 'bdf6c690-05fb-4d02-835d-5a7406c35d58'
    #>
    $splitSecretReferenceValueId = $SecretReferenceValueId.Split('_')
    if ($splitSecretReferenceValueId.Count -ne 3)
    {
        return $null
    }
    $policyId = $splitSecretReferenceValueId[1]

    $repository = 'deviceManagement/deviceConfigurations'
    $uri = "/{0}/{1}/{2}/getOmaSettingPlainTextValue(secretReferenceValueId='{3}')" -f $APIVersion, $repository, $policyId, $SecretReferenceValueId

    try
    {
        $result = Invoke-MgGraphRequest -Method GET -Uri $uri -ErrorAction Stop
    }
    catch
    {
        $message = 'Error decrypting OmaSetting with SecretReferenceValueId {0}:' -f $SecretReferenceValueId
        New-M365DSCLogEntry -Message $message `
            -Exception $_ `
            -Source $($MyInvocation.MyCommand.Source) `
            -TenantId (Get-M365DSCIntuneConnectedTenantId)

        return $null
    }

    if (-not [System.String]::IsNullOrEmpty($result.Value))
    {
        return $result.Value
    }

    return $null
}

<#
.SYNOPSIS
    Constructs setting catalog policy settings from DSC parameters.

.DESCRIPTION
    Builds setting catalog policy setting objects from DSC input values.
    It can start from a template id or use preloaded setting templates for nested calls.

.PARAMETER DSCParams
    Specifies DSC parameter values used to build setting instances.

.PARAMETER TemplateId
    Specifies the setting catalog template identifier used in the Start parameter set.

.PARAMETER SettingTemplates
    Specifies preloaded setting templates used in the DeviceAndUserSettings parameter set.

.PARAMETER ContainsDeviceAndUserSettings
    Indicates whether the policy contains both device and user settings.

.OUTPUTS
    System.Object[]
#>
function Get-IntuneSettingCatalogPolicySetting
{
    [CmdletBinding()]
    [OutputType([System.Object[]])]
    param (
        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $DSCParams,

        [Parameter(
            Mandatory = $true,
            ParameterSetName = 'Start'
        )]
        [System.String]
        $TemplateId,

        [Parameter(
            Mandatory = $true,
            ParameterSetName = 'DeviceAndUserSettings'
        )]
        [System.Array]
        $SettingTemplates,

        [Parameter(ParameterSetName = 'Start')]
        [switch]
        $ContainsDeviceAndUserSettings
    )

    $DSCParams.Remove('Identity') | Out-Null
    $DSCParams.Remove('DisplayName') | Out-Null
    $DSCParams.Remove('Description') | Out-Null

    if ($PSCmdlet.ParameterSetName -eq 'Start')
    {
        $SettingTemplates = Get-M365DSCSettingCatalogTemplate -TemplateId $TemplateId
    }

    Initialize-M365DSCDllLoader -ErrorAction Stop

    return ,[Microsoft365DSC.Intune.SettingCatalogPolicySettingBuilder]::Build(
        [System.Collections.Generic.List[object]]@($SettingTemplates),
        $DSCParams,
        $ContainsDeviceAndUserSettings.IsPresent)
}

<#
.SYNOPSIS
    Returns the setting templates of a Settings Catalog template, with their setting definitions.

.DESCRIPTION
    Fetches the template once per process and serves every later request for the same template id
    from the cache. The payload of a security baseline runs to several megabytes, and every Set of
    every instance would otherwise download it again.

.PARAMETER TemplateId
    Specifies the configuration policy template id, including its version suffix.

.EXAMPLE
    Get-M365DSCSettingCatalogTemplate -TemplateId '66df8dce-0166-4b82-92f7-1f74e3ca17a3_4'

.OUTPUTS
    System.Object[]
#>
function Get-M365DSCSettingCatalogTemplate
{
    [CmdletBinding()]
    [OutputType([System.Object[]])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $TemplateId
    )

    Initialize-M365DSCDllLoader -ErrorAction Stop

    $templates = $null
    if ([Microsoft365DSC.Intune.SettingTemplateCache]::TryGet($TemplateId, [ref] $templates))
    {
        return , $templates
    }

    $templates = [System.Object[]] @(Get-MgBetaDeviceManagementConfigurationPolicyTemplateSettingTemplate `
            -DeviceManagementConfigurationPolicyTemplateId $TemplateId `
            -ExpandProperty 'settingDefinitions' `
            -All `
            -ErrorAction Stop)
    [Microsoft365DSC.Intune.SettingTemplateCache]::Set($TemplateId, $templates)

    return , $templates
}

<#
.SYNOPSIS
    Returns the templateId of the baseline version a policy is created or updated with.

.DESCRIPTION
    Uses the requested version. Without one, an existing policy keeps its version and a new policy
    gets the default version.

.PARAMETER BaselineTemplates
    Specifies the supported versions, with the templateId as key and the version as value.

.PARAMETER DefaultVersion
    Specifies the version of a new policy.

.PARAMETER BaselineVersion
    Specifies the version from the configuration.

.PARAMETER CurrentInstance
    Specifies the current values of the policy.

.OUTPUTS
    System.String
#>
function Get-M365DSCIntuneBaselineTemplateId
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Collections.IDictionary]
        $BaselineTemplates,

        [Parameter(Mandatory = $true)]
        [System.String]
        $DefaultVersion,

        [Parameter()]
        [System.String]
        $BaselineVersion,

        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $CurrentInstance
    )

    $version = $BaselineVersion
    if ([System.String]::IsNullOrEmpty($version) -and $CurrentInstance.Ensure -eq 'Present')
    {
        $version = $CurrentInstance.BaselineVersion
        if ([System.String]::IsNullOrEmpty($version))
        {
            throw "The policy '$($CurrentInstance.DisplayName)' uses a baseline version that is not supported. " +
                "Specify BaselineVersion to move it to one of these versions: $($BaselineTemplates.Values -join ', ')."
        }
    }

    if ([System.String]::IsNullOrEmpty($version))
    {
        $version = $DefaultVersion
    }

    return $BaselineTemplates.Keys | Where-Object -FilterScript { $BaselineTemplates[$_] -eq $version }
}

<#
.SYNOPSIS
    Checks that the settings of a configuration exist in a baseline version.

.DESCRIPTION
    Throws when the configuration specifies a version where the property is not supported in.
    Otherwise it writes a warning, because the version then comes from the policy or from the default.

.PARAMETER Settings
    Specifies the settings, with the property name as key.

.PARAMETER TemplateId
    Specifies the templateId of the baseline version.

.PARAMETER BaselineVersion
    Specifies the version from the configuration.

.PARAMETER Scope
    Specifies whether the settings belong to the device or to the user part of the baseline.
#>
function Confirm-M365DSCIntuneBaselineSetting
{
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory = $true)]
        [AllowNull()]
        [System.Collections.IDictionary]
        $Settings,

        [Parameter(Mandatory = $true)]
        [System.String]
        $TemplateId,

        [Parameter()]
        [System.String]
        $BaselineVersion,

        [Parameter()]
        [ValidateSet('All', 'Device', 'User')]
        [System.String]
        $Scope = 'All'
    )

    if ($null -eq $Settings -or $Settings.Count -eq 0)
    {
        return
    }

    Initialize-M365DSCDllLoader -ErrorAction Stop

    $definitions = [System.Collections.Generic.List[System.Object]]::new()
    foreach ($template in (Get-M365DSCSettingCatalogTemplate -TemplateId $TemplateId))
    {
        # The root setting decides the scope, a user setting can have children of the device scope
        $isUserTemplate = $template.SettingInstanceTemplate.SettingDefinitionId -like 'user_*'
        if ($Scope -eq 'All' -or ($Scope -eq 'User') -eq $isUserTemplate)
        {
            $definitions.AddRange([System.Object[]] $template.SettingDefinitions)
        }
    }

    $settingNames = @()
    foreach ($definition in $definitions)
    {
        $name = [Microsoft365DSC.Intune.SettingsCatalogHelper]::GetSettingName($definition, $definitions)
        $settingNames += $name
        # A group of settings with the name of its parent is exposed without the parent prefix
        $settingNames += $name -replace '^(.+)_\1$', '$1'
    }

    $unknown = @($Settings.Keys | Where-Object -FilterScript { $_ -notin $settingNames } | Sort-Object)
    if ($unknown.Count -eq 0)
    {
        return
    }

    $message = "The baseline version of the policy does not have these settings: $($unknown -join ', ')."
    if (-not [System.String]::IsNullOrEmpty($BaselineVersion))
    {
        throw $message
    }
    Write-Warning -Message "$message They are ignored."
}

<#
.SYNOPSIS
    Exports Intune setting catalog settings into DSC hashtable format.

.DESCRIPTION
    Converts setting catalog instances from Graph into the return hashtable used by export routines.

.PARAMETER Settings
    Specifies the settings collection to export.

.PARAMETER ReturnHashtable
    Specifies the hashtable that receives exported values.

.PARAMETER AllSettingDefinitions
    Specifies all available setting definitions for name and value resolution.

.PARAMETER ContainsDeviceAndUserSettings
    Indicates whether the policy contains both device and user settings.

.OUTPUTS
    System.Collections.Hashtable
#>
function Export-IntuneSettingCatalogPolicySettings
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param(
        [Parameter(Mandatory = $true)]
        $Settings,

        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $ReturnHashtable,

        [Parameter()]
        [System.Array]
        $AllSettingDefinitions,

        [Parameter()]
        [switch]
        $ContainsDeviceAndUserSettings
    )

    Initialize-M365DSCDllLoader -ErrorAction Stop

    return [Microsoft365DSC.Intune.SettingCatalogPolicyExporter]::Export($Settings, $ReturnHashtable, $AllSettingDefinitions, $ContainsDeviceAndUserSettings)
}

<#
.SYNOPSIS
    Updates an Intune configuration policy definition.

.DESCRIPTION
    Builds a policy update payload and sends it to the Intune configuration policy endpoint.
    Optional template and creation source values are included only when supplied. The policy keeps
    its description and its role scope tags when they are $null.

.PARAMETER DeviceConfigurationPolicyId
    Specifies the identifier of the configuration policy to update.

.PARAMETER Name
    Specifies the policy display name.

.PARAMETER Description
    Specifies the policy description.

.PARAMETER Platforms
    Specifies the target platform value for the policy.

.PARAMETER Technologies
    Specifies the technologies value for the policy.

.PARAMETER TemplateReferenceId
    Specifies the template identifier to reference in the policy payload.

.PARAMETER CreationSource
    Specifies the creation source value to include in the payload.

.PARAMETER Settings
    Specifies the settings collection to apply to the policy.

.PARAMETER RoleScopeTagIds
    Specifies role scope tag identifiers assigned to the policy.

.OUTPUTS
    System.Collections.Hashtable
#>
function Update-IntuneDeviceConfigurationPolicy
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $DeviceConfigurationPolicyId,

        [Parameter()]
        [System.String]
        $Name,

        [Parameter()]
        [AllowNull()]
        [System.Object]
        $Description,

        [Parameter()]
        [System.String]
        $Platforms,

        [Parameter()]
        [System.String]
        $Technologies,

        [Parameter()]
        [System.String]
        $TemplateReferenceId,

        [Parameter()]
        [AllowNull()]
        [System.String]
        $CreationSource,

        [Parameter()]
        [System.Array]
        $Settings,

        [Parameter()]
        [System.String[]]
        $RoleScopeTagIds
    )

    try
    {
        $Uri = (Get-MSCloudLoginConnectionProfile -Workload MicrosoftGraph).ResourceUrl + "beta/deviceManagement/configurationPolicies/$DeviceConfigurationPolicyId"

        if ($null -eq $Description -or $null -eq $RoleScopeTagIds)
        {
            $currentPolicy = Invoke-MgGraphRequest -Method GET -Uri "$Uri`?`$select=description,roleScopeTagIds" -ErrorAction Stop
            if ($null -eq $Description)
            {
                $Description = $currentPolicy.description
            }
            if ($null -eq $RoleScopeTagIds)
            {
                $RoleScopeTagIds = $currentPolicy.roleScopeTagIds
            }
        }

        $policy = @{
            'name'            = $Name
            'description'     = $Description
            'platforms'       = $Platforms
            'technologies'    = $Technologies
            'settings'        = $Settings
            'roleScopeTagIds' = $RoleScopeTagIds
        }

        if ($PSBoundParameters.ContainsKey('TemplateReferenceId'))
        {
            $policy.Add('templateReference', @{ 'templateId' = $TemplateReferenceId })
        }

        if ($PSBoundParameters.ContainsKey('CreationSource') -and -not [System.String]::IsNullOrEmpty($CreationSource))
        {
            $policy.Add('creationSource', $CreationSource)
        }

        $body = $policy | ConvertTo-Json -Depth 20
        Write-Verbose -Message "Updating policy {$DeviceConfigurationPolicyId} '$Name' with $(@($Settings).Count) setting(s)"
        Invoke-MgGraphRequest -Method PUT -Uri $Uri -Body $body -ErrorAction Stop
    }
    catch
    {
        New-M365DSCLogEntry -Message 'Error updating data:' `
            -Exception $_ `
            -Source $($MyInvocation.MyCommand.Source) `
            -TenantId (Get-M365DSCIntuneConnectedTenantId)

        throw
    }
}

$Script:UnknownRoleScopeTags = @{}

# Matches the startswith/endswith/contains filter functions that Graph does not support server-side
$Script:M365DSCComplexFilterFunctionsRegex = "(?i)(?:startswith|endswith|contains)\(([^,]*?),\s*'((?:[^']|'')*)'\)"

# Matches a complex filter function together with a 'not' in front of it
$Script:M365DSCComplexFilterClauseRegex = "(?i)(?:\bnot\s*\(\s*$Script:M365DSCComplexFilterFunctionsRegex\s*\)|\bnot\s+$Script:M365DSCComplexFilterFunctionsRegex|$Script:M365DSCComplexFilterFunctionsRegex)"

<#
.SYNOPSIS
    Extracts startswith, endswith, and contains clauses from a filter query.

.DESCRIPTION
    Parses an OData-like filter string and returns complex function fragments.
    These fragments can then be evaluated against in-memory policy objects.

.PARAMETER FilterQuery
    Specifies the filter query string to parse.

.OUTPUTS
    System.Array
#>
function Get-ComplexFunctionsFromFilterQuery
{
    [CmdletBinding()]
    [OutputType([System.Array])]
    param (
        [Parameter()]
        [System.String]
        $FilterQuery
    )

    [System.Array]$complexFunctions = [System.Text.RegularExpressions.Regex]::Matches($FilterQuery, $Script:M365DSCComplexFilterClauseRegex) | ForEach-Object {
        $_.Value
    }

    return $complexFunctions
}

<#
.SYNOPSIS
    Removes complex function clauses from a filter query.

.DESCRIPTION
    Removes startswith, endswith, and contains clauses from an OData-like filter string.
    The resulting query can be sent to Graph while complex predicates are evaluated locally.

.PARAMETER FilterQuery
    Specifies the filter query string to simplify.

.OUTPUTS
    System.String
#>
function Remove-ComplexFunctionsFromFilterQuery
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param (
        [Parameter()]
        [System.String]
        $FilterQuery
    )

    $functionsRegex = $Script:M365DSCComplexFilterFunctionsRegex
    $connectorRegex = '\s+(?i:and|or)\s+'
    if (-not [System.Text.RegularExpressions.Regex]::IsMatch($FilterQuery, $functionsRegex))
    {
        return $FilterQuery
    }

    if ([System.Text.RegularExpressions.Regex]::IsMatch($FilterQuery, "(?i:\bor)\s+(?:$functionsRegex)|(?:$functionsRegex)\s+(?i:or\b)"))
    {
        Write-Warning -Message "Filter clauses combined with 'or' and startswith/endswith/contains are evaluated as 'and'."
    }

    # Remove each function and its negation together with one adjacent connector
    $clauseRegex = $Script:M365DSCComplexFilterClauseRegex
    $basicFilterQuery = [System.Text.RegularExpressions.Regex]::Replace($FilterQuery, "$connectorRegex(?:$clauseRegex)", '')
    $basicFilterQuery = [System.Text.RegularExpressions.Regex]::Replace($basicFilterQuery, "(?:$clauseRegex)(?:$connectorRegex)?", '')

    # Remove empty groups outside string literals until none are left, then leftover connectors
    $emptyGroupRegex = "'(?:[^']|'')*'|(?<empty>(?<=^|[\s(])\(\s*\)(?=$|[\s)]))"
    do
    {
        $previousFilterQuery = $basicFilterQuery
        $basicFilterQuery = [System.Text.RegularExpressions.Regex]::Replace($basicFilterQuery, $emptyGroupRegex, {
            param($match)
            if ($match.Groups['empty'].Success)
            {
                return ''
            }
            return $match.Value
        })
    } while ($basicFilterQuery -ne $previousFilterQuery)
    $basicFilterQuery = $basicFilterQuery.Trim() -replace '^(and|or)\s+', '' -replace '\s+(and|or)$', ''

    return $basicFilterQuery.Trim()
}

<#
.SYNOPSIS
    Applies complex filter function fragments to a policy collection.

.DESCRIPTION
    Evaluates startswith, endswith, and contains predicates against policy properties.
    Returns only policies that satisfy all provided complex function conditions.

.PARAMETER Policies
    Specifies the policy collection to filter.

.PARAMETER ComplexFunctions
    Specifies parsed complex function expressions to apply.

.OUTPUTS
    System.Array
#>
function Find-GraphDataUsingComplexFunctions
{
    [CmdletBinding()]
    [OutputType([System.Array])]
    param (
        [Parameter()]
        [System.Array]
        $Policies,

        [Parameter()]
        [System.Array]
        $ComplexFunctions
    )

    $comparison = [System.StringComparison]::OrdinalIgnoreCase
    $functionRegex = "^(?i)(startswith|endswith|contains)\(([^,]*?),\s*'((?:[^']|'')*)'\)$"
    foreach ($function in $ComplexFunctions)
    {
        # A negated function keeps the policies that do not match it
        $negate = $false
        $negationMatch = [System.Text.RegularExpressions.Regex]::Match($function, '^(?i)not\s*\(\s*(.+?)\s*\)$|^(?i)not\s+(.+)$')
        if ($negationMatch.Success)
        {
            $negate = $true
            $function = if ($negationMatch.Groups[1].Success) { $negationMatch.Groups[1].Value } else { $negationMatch.Groups[2].Value }
        }

        $functionMatch = [System.Text.RegularExpressions.Regex]::Match($function, $functionRegex)
        if (-not $functionMatch.Success)
        {
            continue
        }

        $property = $functionMatch.Groups[2].Value.Trim()
        $value = $functionMatch.Groups[3].Value.Replace("''", "'")
        switch ($functionMatch.Groups[1].Value.ToLowerInvariant())
        {
            'startswith'
            {
                $Policies = $Policies | Where-Object -FilterScript { ($null -ne $_.$property -and ([System.String]$_.$property).StartsWith($value, $comparison)) -ne $negate }
            }
            'endswith'
            {
                $Policies = $Policies | Where-Object -FilterScript { ($null -ne $_.$property -and ([System.String]$_.$property).EndsWith($value, $comparison)) -ne $negate }
            }
            'contains'
            {
                $Policies = $Policies | Where-Object -FilterScript { ($null -ne $_.$property -and ([System.String]$_.$property).Contains($value, $comparison)) -ne $negate }
            }
        }
    }

    return $Policies
}

<#
.SYNOPSIS
    Performs the initial content upload flow for an Intune mobile app.

.DESCRIPTION
    Creates a content version and placeholder file, uploads sample encrypted content to Azure Storage, commits the file, and updates the app with the committed content version.
    This helper supports app creation flows that require an initial content artifact.

.PARAMETER AppId
    Specifies the target mobile app identifier.

.PARAMETER OdataType
    Specifies the mobile app OData type used for content endpoints.

.PARAMETER FileExtension
    Specifies the file extension used when creating the sample content file.
#>
function Invoke-M365DSCIntuneMobileAppInitialUpload
{
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        [System.String]
        $AppId,

        [Parameter(Mandatory = $true)]
        [System.String]
        $OdataType,

        [Parameter(Mandatory = $true)]
        [System.String]
        $FileExtension
    )

    $OdataType = $OdataType.Replace('#', '')
    $contentVersionsUri = "beta/deviceAppManagement/mobileApps/$($AppId)/$OdataType/contentVersions"
    $contentVersion = Invoke-MgGraphRequest -Method POST -Uri $contentVersionsUri -Body @{}

    $manifest = $null
    $size = 1
    $sizeEncrypted = 64
    $base64File = '+drh1SKfuLjdp37gfv8EuWqOTt06m0TirqJJ0xQvrd5sm6NkiYBY8vBkFM+9ZwHRskO83NEfsLPtTzLB9FFsKA=='
    $encryptionKey = 'yqjlzT5KYpwU0wkr5eJGGukMB0Ar8iGqYX3B0lJJnKk='
    $fileDigest = 'ypeBEsobvcr6wjGzmiPcTaeG7/gUfE5yuYB3ha/uSLs='
    $initializationVector = 'bJujZImAWPLwZBTPvWcB0Q=='
    $mac = '+drh1SKfuLjdp37gfv8EuWqOTt06m0TirqJJ0xQvrd4='
    $macKey = 'mGfhTn/0AB3fftWzENQcoU34xghAfvVq23PoiBD81tM='
    switch ($OdataType)
    {
        'microsoft.graph.androidLobApp'
        {
            $size = 13168
            $sizeEncrypted = 13232
            $manifest = $([System.Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes('<?xml version="1.0" encoding="utf-8"?><AndroidManifestProperties xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><Package>a.a</Package><PackageVersionCode>1</PackageVersionCode><PackageVersionName>1.0</PackageVersionName><ApplicationName>Sample.apk</ApplicationName><MinSdkVersion>24</MinSdkVersion><AWTVersion></AWTVersion></AndroidManifestProperties>')))
            $base64File = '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'
            $encryptionKey = '3uV+NpJnmT5vaufsl9xalZJqwpFmACdOT1OQH9LBJNQ='
            $fileDigest = 'EVykpzyjw9oNRwY4NR/JJNC7rjgSauvcOcuQ/hjHQu0='
            $initializationVector = 'd/kzcmL9UjjMlPxQdPIA6g=='
            $mac = 'l+rn68BUBB1/+Od1k1JnMcqcbzrbf7vhcy+zofWz6YY='
            $macKey = 'kb7oEqtP0SJGiy6jrkj0rUggcCmkcb3AkFkXTYovnLc='
        }
        'microsoft.graph.windowsMobileMSI'
        {
            $manifest = $([System.Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes('<MobileMsiData MsiExecutionContext="User" MsiRequiresReboot="false" MsiUpgradeCode="{00000000-0000-0000-0000-000000000000}" MsiIsMachineInstall="false" MsiIsUserInstall="true" MsiRequiresLogon="true" MsiIncludesServices="false" MsiContainsSystemRegistryKeys="false" MsiContainsSystemFolders="false"></MobileMsiData>')))
        }
        'microsoft.graph.windowsUniversalAppx'
        {
            $manifest = $([System.Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes("Sample.$($FileExtension)".ToUpper())))
        }
    }

    $fileUri = "beta/deviceAppManagement/mobileApps/$($AppId)/$OdataType/contentVersions/$($contentVersion.id)/files"
    $file = Invoke-MgGraphRequest -Method POST `
        -Uri $fileUri `
        -Body @{
            '@odata.type' = '#microsoft.graph.mobileAppContentFile'
            name          = "Sample.$($FileExtension)"
            size          = $size
            sizeEncrypted = $sizeEncrypted
            isDependency  = $false
            manifest      = $manifest
        }

    $file = Wait-ForFileProcessing -AppId $AppId -OdataType $OdataType -FileId $file.id -ContentVersionId $contentVersion.id -UploadStatePrefix 'AzureStorageUriRequest'

    # Upload the encrypted Sample file to Azure Storage
    $sasUri = $file.azureStorageUri
    $uri = "$($sasUri)&comp=block&blockid=0001"
    $iso = [System.Text.Encoding]::GetEncoding('iso-8859-1')
    $encodedBody = $iso.GetString([System.Convert]::FromBase64String($base64File))
    $maxUploadAttempts = 5
    $success = $false
    $breakCounter = 0
    do
    {
        $breakCounter++
        try
        {
            # Strip the SAS token to prevent it from being logged
            Write-Verbose -Message "Uploading file to Azure Storage: $(($sasUri -split '\?', 2)[0])"
            Invoke-WebRequest -Uri $uri -Method PUT -Body $encodedBody -Headers @{
                'content-type' = 'text/plain; charset=iso-8859-1'
                'x-ms-blob-type' = 'BlockBlob'
            } -ErrorAction Stop -UseBasicParsing | Out-Null
            Write-Verbose -Message 'File uploaded successfully to Azure Storage.'
            $success = $true
        }
        catch
        {
            Write-Warning -Message "Failed to upload file to Azure Storage (attempt $breakCounter of $maxUploadAttempts): $($_.Exception.Message)"
            if ($breakCounter -lt $maxUploadAttempts)
            {
                Start-Sleep -Seconds 2
            }
        }
    } while (-not $success -and $breakCounter -lt $maxUploadAttempts)

    if (-not $success)
    {
        throw "Failed to upload the initial content of app {$AppId} to Azure Storage after $breakCounter attempts."
    }

    # Finalize the upload to Azure Storage
    $uri = "$($sasUri)&comp=blocklist"
    $xml = '<?xml version="1.0" encoding="utf-8"?><BlockList><Latest>0001</Latest></BlockList>'
    Invoke-RestMethod -Uri $uri -Method PUT -Body $xml

    # Commit the file and update the app
    $jsonCommit = @{
        fileEncryptionInfo = @{
            fileDigestAlgorithm  = 'SHA256'
            encryptionKey        = $encryptionKey
            initializationVector = $initializationVector
            fileDigest           = $fileDigest
            mac                  = $mac
            profileIdentifier    = 'ProfileVersion1'
            macKey               = $macKey
        }
    }
    $commitUri = "beta/deviceAppManagement/mobileApps/$AppId/$OdataType/contentVersions/$($contentVersion.id)/files/$($file.id)/commit"
    Invoke-MgGraphRequest -Method POST -Uri $commitUri -Body $($jsonCommit | ConvertTo-Json -Depth 10)

    Wait-ForFileProcessing -AppId $AppId -OdataType $OdataType -FileId $file.id -ContentVersionId $contentVersion.id -UploadStatePrefix 'CommitFile'

    # Update the app with the committed content version
    Invoke-MgGraphRequest -Method PATCH -Uri "beta/deviceAppManagement/mobileApps/$AppId" -Body @{
        '@odata.type'           = "#$OdataType"
        committedContentVersion = '1'
    }
}

<#
.SYNOPSIS
    Waits until Intune mobile app content file processing completes.

.DESCRIPTION
    Polls the mobile app content file endpoint until the upload state reaches the expected success state.
    Throws when the upload state enters a failed, timed out or error state, or when the state does not
    reach success within 120 attempts.

.PARAMETER AppId
    Specifies the target mobile app identifier.

.PARAMETER OdataType
    Specifies the mobile app OData type used for the file endpoint.

.PARAMETER FileId
    Specifies the content file identifier.

.PARAMETER ContentVersionId
    Specifies the content version identifier containing the file.

.PARAMETER UploadStatePrefix
    Specifies the upload state prefix that is combined with Success for completion checks.

.OUTPUTS
    System.Object
#>
function Wait-ForFileProcessing
{
    [CmdletBinding()]
    [OutputType([System.Object])]
    param (
        [Parameter(Mandatory = $true)]
        [System.String]
        $AppId,

        [Parameter(Mandatory = $true)]
        [System.String]
        $OdataType,

        [Parameter(Mandatory = $true)]
        [System.String]
        $FileId,

        [Parameter(Mandatory = $true)]
        [System.String]
        $ContentVersionId,

        [Parameter(Mandatory = $true)]
        [System.String]
        $UploadStatePrefix
    )

    $fileUri = "beta/deviceAppManagement/mobileApps/$($AppId)/$OdataType/contentVersions/$ContentVersionId/files/$($FileId)"

    Write-Verbose -Message "Waiting for file processing to complete for AppId: $AppId, OdataType: $OdataType, FileId: $FileId, ContentVersionId: $ContentVersionId"
    $file = Invoke-MgGraphRequest -Method GET -Uri $fileUri

    $maxAttempts = 120
    $attempt = 0
    while ($file.uploadState -ne "$($UploadStatePrefix)Success")
    {
        if ($file.uploadState -like '*Failed' -or $file.uploadState -like '*TimedOut' -or $file.uploadState -eq 'error')
        {
            throw "File upload failed with state: $($file.uploadState). Please check the file and try again."
        }

        $attempt++
        if ($attempt -ge $maxAttempts)
        {
            throw "File processing did not reach $($UploadStatePrefix)Success after $maxAttempts attempts (last state: $($file.uploadState))."
        }

        Start-Sleep -Seconds 1
        Write-Verbose -Message "Current upload state: $($file.uploadState). Waiting for processing to complete..."
        $file = Invoke-MgGraphRequest -Method GET -Uri $fileUri
    }

    $file
}

<#
.SYNOPSIS
    Clears the cached Intune assignment filters.

.DESCRIPTION
    Removes the assignment filters cached by the assignment conversion functions. The next
    conversion reads them from the tenant again.
#>
function Clear-M365DSCIntuneAssignmentFilterCache
{
    [CmdletBinding()]
    param ()

    $Script:IntuneAssignmentFilters = $null
}

<#
.SYNOPSIS
    Returns the certificate profiles that an Intune device configuration policy references.

.DESCRIPTION
    Returns nothing when the policy has no certificate profile for the reference. Other errors are thrown.

.PARAMETER PolicyId
    Specifies the id of the device configuration policy.

.PARAMETER ODataType
    Specifies the type of the policy, for example microsoft.graph.windowsWifiEnterpriseEAPConfiguration.

.PARAMETER Name
    Specifies the name of the reference, for example rootCertificatesForServerValidation.

.OUTPUTS
    System.Object[]

.EXAMPLE
    PS> Get-M365DSCIntuneCertificateReference -PolicyId $policy.Id -ODataType 'microsoft.graph.windowsWifiEnterpriseEAPConfiguration' -Name 'rootCertificatesForServerValidation'

.FUNCTIONALITY
    Internal
#>
function Get-M365DSCIntuneCertificateReference
{
    [CmdletBinding()]
    [OutputType([System.Object[]])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $PolicyId,

        [Parameter(Mandatory = $true)]
        [System.String]
        $ODataType,

        [Parameter(Mandatory = $true)]
        [System.String]
        $Name
    )

    $uri = "/beta/deviceManagement/deviceConfigurations/$PolicyId/$ODataType/$Name"
    $response = Invoke-M365DSCGraphRequest -Method GET -Uri $uri -ErrorAction SilentlyContinue

    # Graph returns a list or a single certificate, depending on the reference
    return @($response) + @($response.value) | Where-Object -Property id
}

<#
.SYNOPSIS
    Returns the display names of the certificate profiles that an Intune device configuration policy references.

.DESCRIPTION
    Returns the id of a certificate profile when DesiredValues contains this id.
    Returns a list for rootCertificatesForServerValidation and a single value for every other reference.

.PARAMETER PolicyId
    Specifies the id of the device configuration policy.

.PARAMETER ODataType
    Specifies the type of the policy, for example microsoft.graph.windowsWifiEnterpriseEAPConfiguration.

.PARAMETER Name
    Specifies the name of the reference, for example rootCertificatesForServerValidation.

.PARAMETER DesiredValues
    Specifies the ids or display names of the configuration.

.OUTPUTS
    System.String[]

.EXAMPLE
    PS> Get-M365DSCIntuneCertificateName -PolicyId $policy.Id -ODataType 'microsoft.graph.iosVpnConfiguration' -Name 'identityCertificate' -DesiredValues $this.IdentityCertificate

.FUNCTIONALITY
    Internal
#>
function Get-M365DSCIntuneCertificateName
{
    [CmdletBinding()]
    [OutputType([System.String[]])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $PolicyId,

        [Parameter(Mandatory = $true)]
        [System.String]
        $ODataType,

        [Parameter(Mandatory = $true)]
        [System.String]
        $Name,

        [Parameter()]
        [System.String[]]
        $DesiredValues = @()
    )

    $certificateNames = @()
    $references = Get-M365DSCIntuneCertificateReference -PolicyId $PolicyId -ODataType $ODataType -Name $Name
    foreach ($reference in $references)
    {
        $certificateName = $reference.displayName
        if ($reference.id -in $DesiredValues)
        {
            $certificateName = $reference.id
        }
        $certificateNames += $certificateName
    }

    if ($Name -eq 'rootCertificatesForServerValidation')
    {
        return , $certificateNames
    }

    return $certificateNames | Select-Object -First 1
}

<#
.SYNOPSIS
    Returns the request properties that bind certificate profiles to a new Intune device configuration policy.

.PARAMETER CertificateIds
    Specifies the ids of the certificate profiles for each reference name.

.OUTPUTS
    System.Collections.Hashtable

.EXAMPLE
    PS> ConvertTo-M365DSCIntuneCertificateBinding -CertificateIds @{ rootCertificate = @($certificateId) }

.FUNCTIONALITY
    Internal
#>
function ConvertTo-M365DSCIntuneCertificateBinding
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $CertificateIds
    )

    $resourceUrl = (Get-MSCloudLoginConnectionProfile -Workload MicrosoftGraph).ResourceUrl
    $bindings = @{}
    foreach ($certificateName in $CertificateIds.Keys)
    {
        $references = @()
        foreach ($certificateId in $CertificateIds[$certificateName])
        {
            $references += "$($resourceUrl)beta/deviceManagement/deviceConfigurations('$certificateId')"
        }

        if ($certificateName -eq 'rootCertificatesForServerValidation')
        {
            $bindings["$certificateName@odata.bind"] = $references
        }
        elseif ($references.Count -gt 0)
        {
            $bindings["$certificateName@odata.bind"] = $references[0]
        }
    }

    return $bindings
}

<#
.SYNOPSIS
    Returns the ids of Intune certificate profiles.

.DESCRIPTION
    Throws an error when a certificate profile does not exist.

.PARAMETER Certificate
    Specifies the ids or display names of the certificate profiles.

.PARAMETER DisplayName
    Specifies the display names to search for when Certificate is empty or has an id that does not exist. The order is the same as in Certificate.

.PARAMETER ODataType
    Specifies the accepted types of certificate profiles.

.OUTPUTS
    System.String[]

.EXAMPLE
    PS> Resolve-M365DSCIntuneCertificateId -Certificate 'Contoso Root CA' -ODataType '#microsoft.graph.windows81TrustedRootCertificate'

.FUNCTIONALITY
    Internal
#>
function Resolve-M365DSCIntuneCertificateId
{
    [CmdletBinding()]
    [OutputType([System.String[]])]
    param
    (
        [Parameter()]
        [System.String[]]
        $Certificate = @(),

        [Parameter()]
        [System.String[]]
        $DisplayName = @(),

        [Parameter(Mandatory = $true)]
        [System.String[]]
        $ODataType
    )

    $certificateIds = @()
    $certificateCount = [System.Math]::Max($Certificate.Count, $DisplayName.Count)
    for ($i = 0; $i -lt $certificateCount; $i++)
    {
        $nameOrId = ''
        if ($i -lt $Certificate.Count)
        {
            $nameOrId = $Certificate[$i]
        }

        $certificateProfile = $null
        if ([System.Guid]::TryParse($nameOrId, [ref][System.Guid]::Empty))
        {
            $certificateProfile = Get-MgBetaDeviceManagementDeviceConfiguration -DeviceConfigurationId $nameOrId -ErrorAction SilentlyContinue |
                Where-Object -Property '@odata.type' -In -Value $ODataType
        }

        if ($null -eq $certificateProfile)
        {
            if ($i -lt $DisplayName.Count -and -not [System.String]::IsNullOrEmpty($DisplayName[$i]))
            {
                $nameOrId = $DisplayName[$i]
            }

            if ([System.String]::IsNullOrEmpty($nameOrId))
            {
                continue
            }

            $certificateProfile = Get-MgBetaDeviceManagementDeviceConfiguration -All -Filter "displayName eq '$($nameOrId -replace "'", "''")'" |
                Where-Object -Property '@odata.type' -In -Value $ODataType |
                Select-Object -First 1
        }

        if ($null -eq $certificateProfile)
        {
            throw "Could not find the certificate profile {$nameOrId}."
        }

        $certificateIds += $certificateProfile.Id
    }

    return , $certificateIds
}

<#
.SYNOPSIS
    Updates the certificate profiles that an Intune device configuration policy references.

.DESCRIPTION
    Adds the missing certificate profiles and removes the profiles that are not specified.
    References that are not in CertificateIds stay unchanged.

.PARAMETER PolicyId
    Specifies the id of the device configuration policy.

.PARAMETER ODataType
    Specifies the type of the policy, for example microsoft.graph.windowsWifiEnterpriseEAPConfiguration.

.PARAMETER CertificateIds
    Specifies the ids of the certificate profiles for each reference name. An empty list removes all profiles of the reference.

.EXAMPLE
    PS> Update-M365DSCIntuneCertificateReference -PolicyId $policy.Id -ODataType 'microsoft.graph.iosVpnConfiguration' -CertificateIds @{ identityCertificate = @($certificateId) }

.FUNCTIONALITY
    Internal
#>
function Update-M365DSCIntuneCertificateReference
{
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $PolicyId,

        [Parameter(Mandatory = $true)]
        [System.String]
        $ODataType,

        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $CertificateIds
    )

    $resourceUrl = (Get-MSCloudLoginConnectionProfile -Workload MicrosoftGraph).ResourceUrl
    foreach ($name in $CertificateIds.Keys)
    {
        $isCollection = $name -eq 'rootCertificatesForServerValidation'
        $uri = "/beta/deviceManagement/deviceConfigurations/$PolicyId/$ODataType/$name"
        $desiredIds = $CertificateIds[$name]
        $currentIds = @((Get-M365DSCIntuneCertificateReference -PolicyId $PolicyId -ODataType $ODataType -Name $name).id)

        $method = 'PUT'
        if ($isCollection)
        {
            $method = 'POST'
        }

        $idsToAdd = $desiredIds | Where-Object -FilterScript { $_ -notin $currentIds }
        foreach ($id in $idsToAdd)
        {
            $body = @{
                '@odata.id' = "$($resourceUrl)beta/deviceManagement/deviceConfigurations('$id')"
            }
            $null = Invoke-M365DSCGraphRequest -Method $method -Uri "$uri/`$ref" -Body ($body | ConvertTo-Json) -ErrorAction Stop
        }

        $idsToRemove = $currentIds | Where-Object -FilterScript { $_ -notin $desiredIds }
        foreach ($id in $idsToRemove)
        {
            if ($isCollection)
            {
                $null = Invoke-M365DSCGraphRequest -Method DELETE -Uri "$uri/$id/`$ref" -ErrorAction Stop
            }
            elseif ($desiredIds.Count -eq 0)
            {
                $reference = "$($resourceUrl)beta/deviceManagement/deviceConfigurations('$id')"
                $null = Invoke-M365DSCGraphRequest -Method DELETE -Uri "$uri/`$ref?`$id=$reference" -ErrorAction Stop
            }
        }
    }
}

<#
.SYNOPSIS
    Reads the actions for noncompliance of an Intune compliance policy.

.PARAMETER Policy
    Specifies the policy with its expanded scheduledActionsForRule.

.PARAMETER TemplatePropertyName
    Specifies the name of the property that receives the display name of the notification template.

.OUTPUTS
    System.Object[]

.EXAMPLE
    PS> Get-M365DSCIntuneScheduledAction -Policy $policy
#>
function Get-M365DSCIntuneScheduledAction
{
    [CmdletBinding()]
    [OutputType([System.Object[]])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Object]
        $Policy,

        [Parameter()]
        [System.String]
        $TemplatePropertyName = 'notificationTemplateId'
    )

    $scheduledActions = @()
    foreach ($actionConfiguration in $Policy.scheduledActionsForRule.scheduledActionConfigurations)
    {
        $scheduledAction = @{
            actionType       = $actionConfiguration.actionType
            gracePeriodHours = $actionConfiguration.gracePeriodHours
        }

        if ($actionConfiguration.notificationMessageCCList.Count -gt 0)
        {
            $groupNames = @()
            foreach ($groupId in $actionConfiguration.notificationMessageCCList)
            {
                $groupNames += (Get-M365DSCIntuneGroup -GroupId $groupId).DisplayName
            }
            $scheduledAction.notificationMessageCCList = $groupNames
        }

        $templateId = $actionConfiguration.notificationTemplateId
        if (-not [System.String]::IsNullOrEmpty($templateId) -and $templateId -ne [System.Guid]::Empty)
        {
            $template = Get-MgBetaDeviceManagementNotificationMessageTemplate -NotificationMessageTemplateId $templateId -ErrorAction SilentlyContinue
            $scheduledAction.$TemplatePropertyName = $template.DisplayName
        }

        $scheduledActions += $scheduledAction
    }

    return , $scheduledActions
}

<#
.SYNOPSIS
    Converts the actions for noncompliance of an Intune compliance policy into the format of Microsoft Graph.

.DESCRIPTION
    Resolves the names of the notification templates and groups. Intune requires exactly one block action in a policy.

.PARAMETER ScheduledActions
    Specifies the actions of the configuration.

.PARAMETER AddBlockAction
    Adds a block action without a grace period if the list does not contain a block action.

.OUTPUTS
    System.Object[]

.EXAMPLE
    PS> ConvertTo-M365DSCIntuneScheduledAction -ScheduledActions $this.ScheduledActionsForRule
#>
function ConvertTo-M365DSCIntuneScheduledAction
{
    [CmdletBinding()]
    [OutputType([System.Object[]])]
    param
    (
        [Parameter()]
        [System.Object[]]
        $ScheduledActions = @(),

        [Parameter()]
        [System.Management.Automation.SwitchParameter]
        $AddBlockAction
    )

    $actionConfigurations = @()
    foreach ($scheduledAction in $ScheduledActions)
    {
        $templateName = $scheduledAction.NotificationTemplateId
        if ([System.String]::IsNullOrEmpty($templateName))
        {
            $templateName = $scheduledAction.NotificationTemplate
        }

        $templateId = [System.Guid]::Empty.ToString()
        if (-not [System.String]::IsNullOrEmpty($templateName))
        {
            # Intune has a second, unused template with the name of the default template
            $template = Get-MgBetaDeviceManagementNotificationMessageTemplate -All |
                Where-Object -FilterScript { $_.DisplayName -eq $templateName -and $_.Id -ne '8ca486fc-bee8-4ef2-983b-21e8908d11b8' } |
                Select-Object -First 1
            if ($null -eq $template)
            {
                throw "The referenced Intune Notification Template with DisplayName {$templateName} was not found"
            }
            $templateId = $template.Id
        }

        $groupIds = @()
        foreach ($groupName in $scheduledAction.NotificationMessageCCList)
        {
            $groupId = Get-M365DSCGroupIdByDisplayName -GroupDisplayName $groupName
            if ($null -ne $groupId)
            {
                $groupIds += $groupId
            }
        }

        $actionConfigurations += @{
            actionType                = $scheduledAction.ActionType
            gracePeriodHours          = $scheduledAction.GracePeriodHours
            notificationTemplateId    = $templateId
            notificationMessageCCList = $groupIds
        }
    }

    if ($AddBlockAction -and 'block' -notin $actionConfigurations.actionType)
    {
        $actionConfigurations += @{
            actionType                = 'block'
            gracePeriodHours          = 0
            notificationTemplateId    = [System.Guid]::Empty.ToString()
            notificationMessageCCList = @()
        }
    }

    return , @(
        @{
            ruleName                      = 'PasswordRequired'
            scheduledActionConfigurations = $actionConfigurations
        }
    )
}

<#
.SYNOPSIS
    Updates the localized messages of a notification message template.

.DESCRIPTION
    Adds and updates the desired messages and removes the messages of all other locales.

.PARAMETER NotificationMessageTemplateId
    Specifies the id of the template.

.PARAMETER CurrentMessages
    Specifies the messages that the template has.

.PARAMETER DesiredMessages
    Specifies the messages that the template should have, as hashtables in the format of the Graph API.

.EXAMPLE
    Update-M365DSCIntuneLocalizedNotificationMessage -NotificationMessageTemplateId $template.Id -CurrentMessages $currentMessages -DesiredMessages $desiredMessages
#>
function Update-M365DSCIntuneLocalizedNotificationMessage
{
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        [System.String]
        $NotificationMessageTemplateId,

        [Parameter()]
        [System.Object[]]
        $CurrentMessages,

        [Parameter()]
        [System.Object[]]
        $DesiredMessages
    )

    # The service only moves the default flag to another message and does not delete the default message.
    $sortedMessages = $DesiredMessages | Sort-Object -Property isDefault -Descending
    foreach ($message in $sortedMessages)
    {
        $parameters = @{
            NotificationMessageTemplateId = $NotificationMessageTemplateId
            BodyParameter                 = $message.Clone()
        }
        if (-not $message.isDefault)
        {
            $parameters.BodyParameter.Remove('isDefault')
        }

        if ($message.locale -in $CurrentMessages.locale)
        {
            Write-Verbose -Message "Updating the localized message {$($message.locale)} of the template with Id {$NotificationMessageTemplateId}"
            $parameters.BodyParameter.Remove('locale')
            $parameters.LocalizedNotificationMessageId = "$($NotificationMessageTemplateId)_$($message.locale)"
            Update-MgBetaDeviceManagementNotificationMessageTemplateLocalizedNotificationMessage @parameters | Out-Null
        }
        else
        {
            Write-Verbose -Message "Adding the localized message {$($message.locale)} to the template with Id {$NotificationMessageTemplateId}"
            New-MgBetaDeviceManagementNotificationMessageTemplateLocalizedNotificationMessage @parameters | Out-Null
        }
    }

    foreach ($message in $CurrentMessages)
    {
        if ($message.locale -in $DesiredMessages.locale)
        {
            continue
        }

        Write-Verbose -Message "Removing the localized message {$($message.locale)} from the template with Id {$NotificationMessageTemplateId}"
        Remove-MgBetaDeviceManagementNotificationMessageTemplateLocalizedNotificationMessage `
            -NotificationMessageTemplateId $NotificationMessageTemplateId `
            -LocalizedNotificationMessageId "$($NotificationMessageTemplateId)_$($message.locale)"
    }
}

Export-ModuleMember -Function @(
    'Assert-M365DSCIntuneNoExcludedGroup',
    'Clear-M365DSCIntuneAssignmentFilterCache',
    'Confirm-M365DSCIntuneBaselineSetting',
    'ConvertFrom-IntuneMobileAppAssignment',
    'ConvertFrom-IntunePolicyAssignment',
    'ConvertTo-IntuneMobileAppAssignment',
    'ConvertTo-IntunePolicyAssignment',
    'ConvertTo-M365DSCIntuneCertificateBinding',
    'ConvertTo-M365DSCIntuneScheduledAction',
    'Export-IntuneSettingCatalogPolicySettings',
    'Find-GraphDataUsingComplexFunctions',
    'Get-ComplexFunctionsFromFilterQuery',
    'Get-IntuneSettingCatalogPolicySetting',
    'Get-M365DSCExportCachedConfigurationPolicies',
    'Get-M365DSCSettingCatalogTemplate',
    'Get-M365DSCIntuneApplicabilityRules',
    'Get-M365DSCIntuneAssignments',
    'Get-M365DSCIntuneBaselineTemplateId',
    'Get-M365DSCIntuneCertificateName',
    'Get-M365DSCIntuneCertificateReference',
    'Get-M365DSCIntuneDeviceConfigurationSettings',
    'Get-M365DSCIntuneExpandedAssignments',
    'Get-M365DSCIntuneGroup',
    'Get-M365DSCIntuneScheduledAction',
    'Get-OmaSettingPlainTextValue',
    'Invoke-M365DSCIntuneMobileAppInitialUpload',
    'Remove-ComplexFunctionsFromFilterQuery',
    'Resolve-M365DSCIntuneCertificateId',
    'Resolve-M365DSCIntuneRoleScopeTagIds',
    'Resolve-M365DSCIntuneRoleScopeTagNames',
    'Update-DeviceAppManagementAppCategory',
    'Update-DeviceAppManagementPolicyAssignment',
    'Update-DeviceConfigurationPolicyAssignment',
    'Update-IntuneDeviceConfigurationPolicy',
    'Update-M365DSCIntuneCertificateReference',
    'Update-M365DSCIntuneLocalizedNotificationMessage',
    'Wait-ForFileProcessing',
    'Wait-M365DSCIntuneMobileAppPublished'
)
