BeforeAll {
    $Script:IntuneUtilModule = $null
    $Script:ErrorHandlerModule = $null
    $Script:GraphUtilModule = $null
    $Script:DllLoaderModule = $null

    $stubFunctions = @{
        'Microsoft365.psm1' = @(
            'Invoke-MgGraphRequest',
            'Get-MgGroup',
            'Get-MgBetaDeviceManagementAssignmentFilter',
            'Get-MgBetaDeviceManagementDeviceConfiguration',
            'Get-MgBetaDeviceAppManagementMobileAppCategory',
            'Get-MgBetaDeviceManagementTemplateCategory',
            'Get-MgBetaDeviceManagementTemplateCategoryRecommendedSetting'
        )
        'Generic.psm1'      = @(
            'New-M365DSCLogEntry',
            'Get-MSCloudLoginConnectionProfile'
        )
    }

    foreach ($stubModule in $stubFunctions.Keys)
    {
        $missingFunctions = @($stubFunctions[$stubModule] | Where-Object -FilterScript { -not (Test-Path -Path "Function:\$_") })
        if ($missingFunctions.Count -gt 0)
        {
            Import-Module -Name "$PSScriptRoot/../Stubs/$stubModule" -Function $missingFunctions -Global -WarningAction SilentlyContinue
        }
    }

    if ($null -eq (Get-Module -Name 'Microsoft365DSC'))
    {
        $Script:DllLoaderModule = Import-Module "$PSScriptRoot/../../../Modules/Microsoft365DSC/Modules/M365DSCDllLoader.psm1" -Global -PassThru
        $Script:ErrorHandlerModule = Import-Module "$PSScriptRoot/../../../Modules/Microsoft365DSC/Modules/M365DSCErrorHandler.psm1" -Global -PassThru
        $Script:GraphUtilModule = Import-Module "$PSScriptRoot/../../../Modules/Microsoft365DSC/Modules/M365DSCGraphUtil.psm1" -Global -DisableNameChecking -PassThru
        $Script:IntuneUtilModule = Import-Module "$PSScriptRoot/../../../Modules/Microsoft365DSC/Modules/M365DSCIntuneUtil.psm1" -DisableNameChecking -PassThru
    }

    $Script:PolicyId = '9c1e2f4a-1111-4222-8333-944455556666'

    function New-TestGraphError
    {
        param ([System.String] $ErrorId, [System.Int32] $StatusCode = 0)

        $exception = [System.Exception]::new("Graph call failed: $ErrorId")
        if ($StatusCode -gt 0)
        {
            $exception = [Microsoft.PowerShell.Commands.HttpResponseException]::new("Graph call failed: $ErrorId", [System.Net.Http.HttpResponseMessage]::new($StatusCode))
        }
        return [System.Management.Automation.ErrorRecord]::new($exception, $ErrorId, [System.Management.Automation.ErrorCategory]::NotSpecified, $null)
    }
}

AfterAll {
    if ($null -ne $Script:IntuneUtilModule)
    {
        Remove-Module -ModuleInfo $Script:IntuneUtilModule -Force -ErrorAction SilentlyContinue
    }
    if ($null -ne $Script:GraphUtilModule)
    {
        Remove-Module -ModuleInfo $Script:GraphUtilModule -Force -ErrorAction SilentlyContinue
    }
    if ($null -ne $Script:ErrorHandlerModule)
    {
        Remove-Module -ModuleInfo $Script:ErrorHandlerModule -Force -ErrorAction SilentlyContinue
    }
    if ($null -ne $Script:DllLoaderModule)
    {
        Remove-Module -ModuleInfo $Script:DllLoaderModule -Force -ErrorAction SilentlyContinue
    }
    foreach ($stubName in $Script:DefinedStubs)
    {
        Remove-Item -Path "Function:\global:$stubName" -ErrorAction SilentlyContinue
    }
}

Describe 'Update-DeviceConfigurationPolicyAssignment' {
    BeforeEach {
        Mock -ModuleName M365DSCIntuneUtil -CommandName New-M365DSCLogEntry
        Mock -ModuleName M365DSCIntuneUtil -CommandName Invoke-MgGraphRequest
    }

    Context 'When Graph accepts the assignments' {
        It 'Should post the assignments to the policy' {
            $targets = @(@{ dataType = '#microsoft.graph.allDevicesAssignmentTarget' })

            { Update-DeviceConfigurationPolicyAssignment -DeviceConfigurationPolicyId $Script:PolicyId -Targets $targets } | Should -Not -Throw

            Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Invoke-MgGraphRequest -Exactly -Times 1 -ParameterFilter {
                $Method -eq 'POST' -and $Uri -eq "/beta/deviceManagement/configurationPolicies/$($Script:PolicyId)/assign"
            }
            Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName New-M365DSCLogEntry -Exactly -Times 0
        }
    }

    Context 'When Graph rejects the assignments' {
        BeforeEach {
            Mock -ModuleName M365DSCIntuneUtil -CommandName Invoke-MgGraphRequest -MockWith {
                $errorRecord = [System.Management.Automation.ErrorRecord]::new(
                    [System.Exception]::new('Response status code does not indicate success: BadRequest (Bad Request).'),
                    'GraphRequestFailed',
                    [System.Management.Automation.ErrorCategory]::InvalidOperation,
                    $null
                )
                $errorRecord.ErrorDetails = [System.Management.Automation.ErrorDetails]::new('{"error":{"code":"NotSupported","message":"Assigning Entra groups is not supported for this policy."}}')
                throw $errorRecord
            }
        }

        It 'Should throw an error naming the policy and the service error' {
            $targets = @(@{ dataType = '#microsoft.graph.allDevicesAssignmentTarget' })

            { Update-DeviceConfigurationPolicyAssignment -DeviceConfigurationPolicyId $Script:PolicyId -Targets $targets } |
                Should -Throw -ExpectedMessage "Failed to update the assignments of policy {$($Script:PolicyId)}:*NotSupported*"

            Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName New-M365DSCLogEntry -Exactly -Times 1
        }
    }
}

Describe 'Update-DeviceAppManagementPolicyAssignment' {
    BeforeEach {
        Mock -ModuleName M365DSCIntuneUtil -CommandName New-M365DSCLogEntry
        Mock -ModuleName M365DSCIntuneUtil -CommandName Invoke-MgGraphRequest
    }

    Context 'When Graph accepts the assignments' {
        It 'Should post the assignments to the app' {
            $assignments = @(@{
                    intent = 'required'
                    target = @{ '@odata.type' = '#microsoft.graph.allLicensedUsersAssignmentTarget' }
                })

            { Update-DeviceAppManagementPolicyAssignment -AppManagementPolicyId $Script:PolicyId -Assignments $assignments } | Should -Not -Throw

            Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Invoke-MgGraphRequest -Exactly -Times 1 -ParameterFilter {
                $Method -eq 'POST' -and $Uri -eq "/beta/deviceAppManagement/mobileApps/$($Script:PolicyId)/assign"
            }
            Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName New-M365DSCLogEntry -Exactly -Times 0
        }
    }

    Context 'When Graph rejects the assignments' {
        BeforeEach {
            Mock -ModuleName M365DSCIntuneUtil -CommandName Invoke-MgGraphRequest -MockWith {
                $errorRecord = [System.Management.Automation.ErrorRecord]::new(
                    [System.Exception]::new('Response status code does not indicate success: BadRequest (Bad Request).'),
                    'GraphRequestFailed',
                    [System.Management.Automation.ErrorCategory]::InvalidOperation,
                    $null
                )
                $errorRecord.ErrorDetails = [System.Management.Automation.ErrorDetails]::new('{"error":{"code":"NotSupported","message":"Assigning Entra groups is not supported for this policy."}}')
                throw $errorRecord
            }
        }

        It 'Should throw an error naming the app and the service error' {
            $assignments = @(@{
                    intent = 'required'
                    target = @{ '@odata.type' = '#microsoft.graph.allLicensedUsersAssignmentTarget' }
                })

            { Update-DeviceAppManagementPolicyAssignment -AppManagementPolicyId $Script:PolicyId -Assignments $assignments } |
                Should -Throw -ExpectedMessage "Failed to update the assignments of policy {$($Script:PolicyId)}:*NotSupported*"

            Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName New-M365DSCLogEntry -Exactly -Times 1
        }
    }
}

Describe 'Wait-M365DSCIntuneMobileAppPublished' {
    BeforeEach {
        Mock -ModuleName M365DSCErrorHandler -CommandName Start-Sleep
    }

    Context 'When the app is already published' {
        BeforeEach {
            Mock -ModuleName M365DSCIntuneUtil -CommandName Invoke-MgGraphRequest -MockWith {
                return @{ publishingState = 'published' }
            }
        }

        It 'Should read the publishing state once without waiting' {
            Wait-M365DSCIntuneMobileAppPublished -AppId $Script:PolicyId

            Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Invoke-MgGraphRequest -Exactly -Times 1 -ParameterFilter {
                $Method -eq 'GET' -and $Uri -eq "/beta/deviceAppManagement/mobileApps/$($Script:PolicyId)?`$select=publishingState"
            }
            Should -Invoke -ModuleName M365DSCErrorHandler -CommandName Start-Sleep -Exactly -Times 0
        }
    }

    Context 'When the app is still processing' {
        BeforeEach {
            $Script:publishingStates = @('processing', 'processing', 'published')
            $Script:stateIndex = 0
            Mock -ModuleName M365DSCIntuneUtil -CommandName Invoke-MgGraphRequest -MockWith {
                return @{ publishingState = $Script:publishingStates[$Script:stateIndex++] }
            }
        }

        It 'Should read the publishing state until the app is published' {
            Wait-M365DSCIntuneMobileAppPublished -AppId $Script:PolicyId -RetryDelayInSeconds 0

            Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Invoke-MgGraphRequest -Exactly -Times 3
        }
    }
}

Describe 'Get-M365DSCIntuneGroup lookup errors' {
    Context 'When the group does not exist' {
        It 'Shouldn''t return anything for a <Name>' -ForEach @(
            @{ Name = 'Request_ResourceNotFound error'; ErrorId = 'Request_ResourceNotFound'; StatusCode = 0 }
            @{ Name = 'malformed id'; ErrorId = 'Request_BadRequest'; StatusCode = 0 }
            @{ Name = '404 response'; ErrorId = 'HttpError'; StatusCode = 404 }
        ) {
            $Script:GroupError = New-TestGraphError -ErrorId $ErrorId -StatusCode $StatusCode
            Mock -ModuleName M365DSCIntuneUtil -CommandName Get-MgGroup -MockWith { throw $Script:GroupError }

            Get-M365DSCIntuneGroup -GroupId 'deleted' | Should -BeNullOrEmpty
        }
    }

    Context 'When the lookup fails for another reason' {
        It 'Should throw for a <Name>' -ForEach @(
            @{ Name = 'denied request'; ErrorId = 'Authorization_RequestDenied'; StatusCode = 0 }
            @{ Name = '403 response'; ErrorId = 'HttpError'; StatusCode = 403 }
            @{ Name = 'transport failure'; ErrorId = 'HttpError'; StatusCode = 0 }
        ) {
            $Script:GroupError = New-TestGraphError -ErrorId $ErrorId -StatusCode $StatusCode
            Mock -ModuleName M365DSCIntuneUtil -CommandName Get-MgGroup -MockWith { throw $Script:GroupError }

            { Get-M365DSCIntuneGroup -GroupId 'g1' } | Should -Throw
            { Get-M365DSCIntuneGroup -DisplayName 'Group 1' } | Should -Throw
        }
    }
}

Describe 'Intune assignment group resolution' {
    BeforeEach {
        Mock -ModuleName M365DSCIntuneUtil -CommandName New-M365DSCLogEntry
        Mock -ModuleName M365DSCIntuneUtil -CommandName Invoke-MgGraphRequest
        Mock -ModuleName M365DSCIntuneUtil -CommandName Get-MgBetaDeviceManagementAssignmentFilter
        Mock -ModuleName M365DSCIntuneUtil -CommandName Get-MgGroup -MockWith {
            if ($GroupId -eq 'g1' -or $Filter -eq "displayName eq 'Group 1'") { return @{ Id = 'g1'; DisplayName = 'Group 1' } }
            if ($GroupId) { throw (New-TestGraphError -ErrorId 'Request_ResourceNotFound') }
        }
        Clear-M365DSCIntuneAssignmentFilterCache
    }

    It 'Should name the missing group id when the group was deleted' {
        $assignments = @(@{ dataType = '#microsoft.graph.groupAssignmentTarget'; groupId = 'deleted' })

        $result = ConvertTo-IntunePolicyAssignment -Assignments $assignments -WarningVariable warnings -WarningAction SilentlyContinue

        $result.Count | Should -Be 0
        $warnings | Should -HaveCount 1
        "$($warnings[0])" | Should -BeLike '*group with Id {deleted}*'

        $exclusions = @(@{ dataType = '#microsoft.graph.exclusionGroupAssignmentTarget'; groupId = 'deleted' })
        { ConvertTo-IntunePolicyAssignment -Assignments $exclusions -WarningAction SilentlyContinue } | Should -Throw -ExpectedMessage '*exclusion group with Id {deleted}*'
    }

    It 'Should resolve the group by display name when the id is unknown' {
        $assignments = @(@{ dataType = '#microsoft.graph.groupAssignmentTarget'; groupId = 'deleted'; groupDisplayName = 'Group 1' })

        $result = ConvertTo-IntuneMobileAppAssignment -Assignments $assignments

        $result[0].target.groupId | Should -Be 'g1'
    }

    Context 'When the group lookup is denied' {
        BeforeEach {
            Mock -ModuleName M365DSCIntuneUtil -CommandName Get-MgGroup -MockWith {
                throw (New-TestGraphError -ErrorId 'Authorization_RequestDenied' -StatusCode 403)
            }
        }

        It 'Should throw instead of dropping or replacing the assignments' {
            $assignments = @(@{ dataType = '#microsoft.graph.groupAssignmentTarget'; groupId = 'g1' })

            { ConvertTo-IntunePolicyAssignment -Assignments $assignments } | Should -Throw
            { ConvertTo-IntuneMobileAppAssignment -Assignments $assignments } | Should -Throw

            $targets = @(@{ target = @{ '@odata.type' = '#microsoft.graph.groupAssignmentTarget'; groupId = 'g1' } })

            { Update-DeviceConfigurationPolicyAssignment -DeviceConfigurationPolicyId $Script:PolicyId -Targets $targets } |
                Should -Throw -ExpectedMessage "Failed to update the assignments of policy {$($Script:PolicyId)}:*"
            { Update-DeviceAppManagementPolicyAssignment -AppManagementPolicyId $Script:PolicyId -Assignments @(@{ intent = 'required'; target = $targets[0].target }) } |
                Should -Throw -ExpectedMessage "Failed to update the assignments of policy {$($Script:PolicyId)}:*"

            Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Invoke-MgGraphRequest -Exactly -Times 0
        }
    }
}

Describe 'Update-DeviceAppManagementPolicyAssignment targets' {
    BeforeEach {
        Mock -ModuleName M365DSCIntuneUtil -CommandName New-M365DSCLogEntry
        Mock -ModuleName M365DSCIntuneUtil -CommandName Invoke-MgGraphRequest
    }

    It 'Should use the target of each assignment, whatever its type' {
        $assignments = @(
            @{ intent = 'required'; target = @{ '@odata.type' = '#microsoft.graph.allLicensedUsersAssignmentTarget' } }
            @{ intent = 'available'; target = [PSCustomObject]@{ '@odata.type' = '#microsoft.graph.allDevicesAssignmentTarget' } }
        )

        Update-DeviceAppManagementPolicyAssignment -AppManagementPolicyId $Script:PolicyId -Assignments $assignments

        Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Invoke-MgGraphRequest -Exactly -Times 1 -ParameterFilter {
            ($Body | ConvertFrom-Json).mobileAppAssignments[1].target.'@odata.type' -eq '#microsoft.graph.allDevicesAssignmentTarget'
        }
    }
}

Describe 'Intune assignment filter cache' {
    BeforeEach {
        Mock -ModuleName M365DSCIntuneUtil -CommandName Get-MgGroup -MockWith { return @{ Id = 'g1'; DisplayName = 'Group 1' } }
        Clear-M365DSCIntuneAssignmentFilterCache
        $Script:FilteredAssignments = @(@{
                dataType                                          = '#microsoft.graph.groupAssignmentTarget'
                groupId                                           = 'g1'
                deviceAndAppManagementAssignmentFilterType        = 'include'
                deviceAndAppManagementAssignmentFilterId          = 'f1'
                deviceAndAppManagementAssignmentFilterDisplayName = 'Filter 1'
            })
    }

    It 'Should read the filters once for a tenant without filters' {
        Mock -ModuleName M365DSCIntuneUtil -CommandName Get-MgBetaDeviceManagementAssignmentFilter
        $assignments = @(@{ Target = @{ '@odata.type' = '#microsoft.graph.allDevicesAssignmentTarget' } })

        $null = ConvertFrom-IntunePolicyAssignment -Assignments $assignments
        $null = ConvertFrom-IntuneMobileAppAssignment -Assignments @(@{ intent = 'required'; Target = $assignments[0].Target })

        Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Get-MgBetaDeviceManagementAssignmentFilter -Exactly -Times 1
    }

    It 'Should read the filters and role scope tags again for another tenant' {
        $Script:Tenant = 'a'
        Mock -ModuleName M365DSCIntuneUtil -CommandName Get-MSCloudLoginConnectionProfile -MockWith { return @{ TenantId = $Script:Tenant } }
        Mock -ModuleName M365DSCIntuneUtil -CommandName Get-MgBetaDeviceManagementAssignmentFilter -MockWith { return @(@{ Id = "filter-$($Script:Tenant)"; DisplayName = 'Filter 1' }) }
        Mock -ModuleName M365DSCIntuneUtil -CommandName Get-MgBetaDeviceManagementRoleScopeTag -MockWith { return @(@{ Id = "tag-$($Script:Tenant)"; DisplayName = 'Helpdesk' }) }

        foreach ($tenant in @('a', 'a', 'b'))
        {
            $Script:Tenant = $tenant
            (ConvertTo-IntunePolicyAssignment -Assignments $Script:FilteredAssignments)[0].target.deviceAndAppManagementAssignmentFilterId | Should -Be "filter-$tenant"
            Resolve-M365DSCIntuneRoleScopeTagIds -RoleScopeTagIds @('Helpdesk') | Should -Be "tag-$tenant"
        }

        Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Get-MgBetaDeviceManagementRoleScopeTag -Exactly -Times 2
        [Microsoft365DSC.Intune.RoleScopeTagCache]::Reset()
    }

    It 'Should read the filters again after a failed read' {
        Mock -ModuleName M365DSCIntuneUtil -CommandName Get-MgBetaDeviceManagementAssignmentFilter -MockWith { throw 'Forbidden' }
        $assignments = @(@{ Target = @{ '@odata.type' = '#microsoft.graph.allDevicesAssignmentTarget' } })

        { ConvertFrom-IntunePolicyAssignment -Assignments $assignments } | Should -Not -Throw
        { ConvertFrom-IntunePolicyAssignment -Assignments $assignments } | Should -Not -Throw

        Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Get-MgBetaDeviceManagementAssignmentFilter -Exactly -Times 2
    }

    It 'Should read the filters again for a filter created after they were cached' {
        $Script:FilterReads = 0
        Mock -ModuleName M365DSCIntuneUtil -CommandName Get-MgBetaDeviceManagementAssignmentFilter -MockWith {
            $Script:FilterReads++
            if ($Script:FilterReads -gt 1) { return @(@{ Id = 'f1'; DisplayName = 'Filter 1' }) }
        }

        $policyResult = ConvertTo-IntunePolicyAssignment -Assignments $Script:FilteredAssignments
        $appResult = ConvertTo-IntuneMobileAppAssignment -Assignments $Script:FilteredAssignments

        $policyResult[0].target.deviceAndAppManagementAssignmentFilterId | Should -Be 'f1'
        $appResult[0].target.deviceAndAppManagementAssignmentFilterId | Should -Be 'f1'
        Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Get-MgBetaDeviceManagementAssignmentFilter -Exactly -Times 2
    }

    It 'Should resolve the filter by display name when the id is unknown and its display name on export' {
        Mock -ModuleName M365DSCIntuneUtil -CommandName Get-MgBetaDeviceManagementAssignmentFilter -MockWith { return @(@{ Id = 'f2'; DisplayName = 'Filter 1' }) }
        $exportAssignments = @(@{ Target = @{ '@odata.type' = '#microsoft.graph.allDevicesAssignmentTarget'; DeviceAndAppManagementAssignmentFilterType = 'include'; DeviceAndAppManagementAssignmentFilterId = 'f2' } })

        $result = ConvertTo-IntunePolicyAssignment -Assignments $Script:FilteredAssignments
        $exportResult = ConvertFrom-IntunePolicyAssignment -Assignments $exportAssignments

        $result[0].target.deviceAndAppManagementAssignmentFilterId | Should -Be 'f2'
        $exportResult[0].deviceAndAppManagementAssignmentFilterDisplayName | Should -Be 'Filter 1'
    }

    It 'Should throw instead of assigning without an unknown filter' {
        Mock -ModuleName M365DSCIntuneUtil -CommandName Get-MgBetaDeviceManagementAssignmentFilter

        { ConvertTo-IntunePolicyAssignment -Assignments $Script:FilteredAssignments } | Should -Throw -ExpectedMessage '*could not be found*'
        { ConvertTo-IntuneMobileAppAssignment -Assignments $Script:FilteredAssignments } | Should -Throw -ExpectedMessage '*could not be found*'
    }

    It 'Should throw when the filters cannot be read' {
        Mock -ModuleName M365DSCIntuneUtil -CommandName Get-MgBetaDeviceManagementAssignmentFilter -MockWith { throw 'Forbidden' }

        { ConvertTo-IntunePolicyAssignment -Assignments $Script:FilteredAssignments } | Should -Throw -ExpectedMessage '*Forbidden*'
    }

    It 'Should not read the filters when no assignment uses one' {
        Mock -ModuleName M365DSCIntuneUtil -CommandName Get-MgBetaDeviceManagementAssignmentFilter
        $assignments = @(@{ dataType = '#microsoft.graph.allDevicesAssignmentTarget'; deviceAndAppManagementAssignmentFilterType = 'none' })

        $result = ConvertTo-IntunePolicyAssignment -Assignments $assignments

        $result[0].target.'@odata.type' | Should -Be '#microsoft.graph.allDevicesAssignmentTarget'
        Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Get-MgBetaDeviceManagementAssignmentFilter -Exactly -Times 0
    }
}
Describe 'Update-DeviceAppManagementAppCategory' {
    BeforeEach {
        Mock -ModuleName M365DSCIntuneUtil -CommandName Invoke-MgGraphRequest
        Mock -ModuleName M365DSCIntuneUtil -CommandName Get-MSCloudLoginConnectionProfile -MockWith {
            return @{ ResourceUrl = 'https://graph.microsoft.com/' }
        }
        Mock -ModuleName M365DSCIntuneUtil -CommandName Get-MgBetaDeviceAppManagementMobileAppCategory -ParameterFilter { $MobileAppCategoryId -eq 'c1' } -MockWith {
            return [pscustomobject]@{ Id = 'c1'; DisplayName = 'One' }
        }
        Mock -ModuleName M365DSCIntuneUtil -CommandName Get-MgBetaDeviceAppManagementMobileAppCategory -ParameterFilter { $Filter -eq "DisplayName eq 'Two'" } -MockWith {
            return [pscustomobject]@{ Id = 'c2'; DisplayName = 'Two' }
        }
        Mock -ModuleName M365DSCIntuneUtil -CommandName Get-MgBetaDeviceAppManagementMobileAppCategory -ParameterFilter { $Filter -eq "DisplayName eq 'Dup'" } -MockWith {
            return @(
                [pscustomobject]@{ Id = 'd1'; DisplayName = 'Dup' },
                [pscustomobject]@{ Id = 'd2'; DisplayName = 'Dup' }
            )
        }
        $Script:App = [pscustomobject]@{ Id = 'app1'; Categories = @() }
    }

    Context 'When a category after the first has no Id' {
        It 'Should resolve each category on its own' {
            $categories = @(
                [pscustomobject]@{ Id = 'c1'; DisplayName = 'One' },
                [pscustomobject]@{ DisplayName = 'Two' }
            )

            Update-DeviceAppManagementAppCategory -App $Script:App -Categories $categories

            Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Invoke-MgGraphRequest -Exactly -Times 1 -ParameterFilter {
                $Method -eq 'POST' -and $Uri -eq '/beta/deviceAppManagement/mobileApps/app1/categories/$ref' -and
                $Body.'@odata.id' -eq 'https://graph.microsoft.com/beta/deviceAppManagement/mobileAppCategories/c1'
            }
            Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Invoke-MgGraphRequest -Exactly -Times 1 -ParameterFilter {
                $Method -eq 'POST' -and $Uri -eq '/beta/deviceAppManagement/mobileApps/app1/categories/$ref' -and
                $Body.'@odata.id' -eq 'https://graph.microsoft.com/beta/deviceAppManagement/mobileAppCategories/c2'
            }
        }
    }

    Context 'When the DisplayName matches several categories' {
        It 'Should throw instead of posting an invalid reference' {
            $categories = @([pscustomobject]@{ DisplayName = 'Dup' })

            { Update-DeviceAppManagementAppCategory -App $Script:App -Categories $categories } |
                Should -Throw -ExpectedMessage 'Multiple Mobile App Categories with DisplayName Dup found.'
            Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Invoke-MgGraphRequest -Exactly -Times 0
        }
    }
}

Describe 'Update-IntuneDeviceConfigurationPolicy' {
    BeforeAll {
        Mock -CommandName Get-MSCloudLoginConnectionProfile -ModuleName 'M365DSCIntuneUtil' -MockWith {
            return @{ ResourceUrl = 'https://graph.microsoft.com/' }
        }
        Mock -CommandName Invoke-MgGraphRequest -ModuleName 'M365DSCIntuneUtil' -MockWith {
            if ($Method -eq 'GET')
            {
                return @{ description = 'Current'; roleScopeTagIds = @('0', '1') }
            }
            $Script:SentPolicy = $Body | ConvertFrom-Json
        }
    }

    It 'Should keep the description and the scope tags of the policy when they are not specified' {
        Update-IntuneDeviceConfigurationPolicy -DeviceConfigurationPolicyId $Script:PolicyId -Name 'Edge' -Description $null -RoleScopeTagIds $null -Settings @()

        $Script:SentPolicy.description | Should -Be 'Current'
        $Script:SentPolicy.roleScopeTagIds | Should -Be @('0', '1')
    }

    It 'Should send an empty description and empty scope tags when they are specified' {
        Update-IntuneDeviceConfigurationPolicy -DeviceConfigurationPolicyId $Script:PolicyId -Name 'Edge' -Description '' -RoleScopeTagIds @() -Settings @()

        $Script:SentPolicy.description | Should -BeExactly ''
        $Script:SentPolicy.roleScopeTagIds | Should -HaveCount 0
        Should -Invoke -CommandName Invoke-MgGraphRequest -ModuleName 'M365DSCIntuneUtil' -Times 0 -Exactly -ParameterFilter { $Method -eq 'GET' }
    }
}

Describe 'Get-M365DSCIntuneBaselineTemplateId' {
    BeforeAll {
        $Script:BaselineTemplates = [ordered]@{ 'baseline_1' = '128'; 'baseline_2' = '139'; 'baseline_3' = '150' }
    }

    It 'Should return <Expected> for version <Requested> and a policy that is <Ensure> with version <Current>' -ForEach @(
        @{ Requested = ''; Ensure = 'Absent'; Current = $null; Expected = 'baseline_2' }
        @{ Requested = '150'; Ensure = 'Absent'; Current = $null; Expected = 'baseline_3' }
        @{ Requested = ''; Ensure = 'Present'; Current = '128'; Expected = 'baseline_1' }
        @{ Requested = '150'; Ensure = 'Present'; Current = '128'; Expected = 'baseline_3' }
        @{ Requested = '150'; Ensure = 'Present'; Current = $null; Expected = 'baseline_3' }
    ) {
        Get-M365DSCIntuneBaselineTemplateId -BaselineTemplates $Script:BaselineTemplates -DefaultVersion '139' `
            -BaselineVersion $Requested -CurrentInstance @{ Ensure = $Ensure; BaselineVersion = $Current } | Should -Be $Expected
    }

    It 'Should throw instead of moving a policy with an unknown version' {
        { Get-M365DSCIntuneBaselineTemplateId -BaselineTemplates $Script:BaselineTemplates -DefaultVersion '139' `
                -CurrentInstance @{ Ensure = 'Present'; DisplayName = 'Edge' } } | Should -Throw "*'Edge'*not supported*128, 139, 150*"
    }
}

Describe 'Confirm-M365DSCIntuneBaselineSetting' {
    BeforeAll {
        Mock -CommandName Write-Warning -ModuleName 'M365DSCIntuneUtil' -MockWith { }
        Mock -CommandName Get-M365DSCSettingCatalogTemplate -ModuleName 'M365DSCIntuneUtil' -MockWith {
            return @(
                @{ SettingDefinitions = @(@{ Id = 'device_vendor_siteperprocess'; Name = 'SitePerProcess'; OffsetUri = '/Config/SitePerProcess' }) }
                @{
                    SettingInstanceTemplate = @{ SettingDefinitionId = 'user_vendor_allowspotlight' }
                    SettingDefinitions      = @(
                        @{ Id = 'user_vendor_allowspotlight'; Name = 'AllowSpotlight'; OffsetUri = '/Config/AllowSpotlight' }
                        @{ Id = 'device_vendor_allowtips'; Name = 'AllowTips'; OffsetUri = '/Config/AllowTips' }
                    )
                }
                @{
                    SettingDefinitions = @(
                        @{ Id = 'device_vendor_hardenedpaths'; Name = 'Pol_HardenedPaths'; OffsetUri = '/Config/HardenedUNCPaths' }
                        @{
                            Id          = 'device_vendor_hardenedpaths_pol_hardenedpaths'
                            Name        = 'Pol_HardenedPaths'
                            OffsetUri   = '/Config/HardenedUNCPaths'
                            dependentOn = @(@{ dependentOn = 'device_vendor_hardenedpaths_1'; parentSettingId = 'device_vendor_hardenedpaths' })
                        }
                    )
                }
            )
        }
    }

    It 'Should accept settings of the version' {
        Confirm-M365DSCIntuneBaselineSetting -Settings @{ SitePerProcess = '1'; AllowTips = '1'; pol_hardenedpaths = @() } -TemplateId 'baseline_1' -BaselineVersion '128'
        Confirm-M365DSCIntuneBaselineSetting -Settings @{ AllowSpotlight = '1'; AllowTips = '1' } -TemplateId 'baseline_1' -BaselineVersion '128' -Scope 'User'
        Confirm-M365DSCIntuneBaselineSetting -Settings $null -TemplateId 'baseline_1' -BaselineVersion '128'
        Should -Invoke -CommandName Write-Warning -ModuleName 'M365DSCIntuneUtil' -Times 0 -Exactly
    }

    It 'Should throw for a setting of another version when the configuration names the version' {
        { Confirm-M365DSCIntuneBaselineSetting -Settings @{ SitePerProcess = '1'; WebSQLAccess = '1' } -TemplateId 'baseline_1' -BaselineVersion '128' } |
            Should -Throw '*WebSQLAccess.'
    }

    It 'Should warn when the configuration does not name the version' {
        Confirm-M365DSCIntuneBaselineSetting -Settings @{ WebSQLAccess = '1' } -TemplateId 'baseline_1'
        Should -Invoke -CommandName Write-Warning -ModuleName 'M365DSCIntuneUtil' -Times 1 -Exactly
    }

    It 'Should check the settings against their own scope' {
        { Confirm-M365DSCIntuneBaselineSetting -Settings @{ AllowTips = '1' } -TemplateId 'baseline_1' -BaselineVersion '128' -Scope 'Device' } |
            Should -Throw '*AllowTips.'
    }
}

Describe 'Get-M365DSCIntuneDeviceConfigurationSettings' {
    BeforeEach {
        Mock -ModuleName M365DSCIntuneUtil -CommandName Get-MgBetaDeviceManagementTemplateCategory -MockWith {
            return @(
                [pscustomobject]@{ Id = 'cat1' },
                [pscustomobject]@{ Id = 'cat2' }
            )
        }
        Mock -ModuleName M365DSCIntuneUtil -CommandName Get-MgBetaDeviceManagementTemplateCategoryRecommendedSetting -MockWith {
            return [pscustomobject]@{
                '@odata.type' = '#microsoft.graph.deviceManagementStringSettingInstance'
                Id            = "setting-$DeviceManagementTemplateSettingCategoryId"
                DefinitionId  = 'deviceConfiguration--policy_BlockEnabled'
                ValueJson     = '"default"'
            }
        }
    }

    It 'Should read the settings of every template category' {
        $result = Get-M365DSCIntuneDeviceConfigurationSettings -Properties @{} -TemplateId 'template1'

        $result.Count | Should -Be 2
        Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Get-MgBetaDeviceManagementTemplateCategoryRecommendedSetting -Exactly -Times 1 -ParameterFilter {
            $DeviceManagementTemplateSettingCategoryId -eq 'cat1'
        }
        Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Get-MgBetaDeviceManagementTemplateCategoryRecommendedSetting -Exactly -Times 1 -ParameterFilter {
            $DeviceManagementTemplateSettingCategoryId -eq 'cat2'
        }
    }
}

Describe 'Remove-ComplexFunctionsFromFilterQuery' {
    BeforeEach {
        Mock -ModuleName M365DSCIntuneUtil -CommandName Write-Warning
    }

    It 'Should return <Expected> for <Query>' -ForEach @(
        @{ Query = "displayName eq 'a' and startswith(displayName,'b') and platforms eq 'c'"; Expected = "displayName eq 'a' and platforms eq 'c'" }
        @{ Query = "startswith(displayName,'b') and platforms eq 'c'"; Expected = "platforms eq 'c'" }
        @{ Query = "platforms eq 'c' and endswith(displayName,'b')"; Expected = "platforms eq 'c'" }
        @{ Query = "displayName eq 'a' or contains(displayName,'b')"; Expected = "displayName eq 'a'" }
        @{ Query = "startswith(displayName,'b')"; Expected = '' }
        @{ Query = "startswith(displayName,'a') and endswith(displayName,'b')"; Expected = '' }
        @{ Query = "(startswith(displayName,'a') or contains(displayName,'b')) and platforms eq 'c'"; Expected = "platforms eq 'c'" }
        @{ Query = "displayName eq 'foo()'"; Expected = "displayName eq 'foo()'" }
        @{ Query = "displayName eq 'Win ( ) Baseline'"; Expected = "displayName eq 'Win ( ) Baseline'" }
        @{ Query = "displayName eq 'Win ( ) Baseline' and startswith(displayName,'b')"; Expected = "displayName eq 'Win ( ) Baseline'" }
        @{ Query = "((startswith(displayName,'b'))) and platforms eq 'c'"; Expected = "platforms eq 'c'" }
        @{ Query = "platforms eq 'c' and (startswith(displayName,'b'))"; Expected = "platforms eq 'c'" }
        @{ Query = "startsWith(displayName,'b') and platforms eq 'c'"; Expected = "platforms eq 'c'" }
        @{ Query = "platforms eq 'c' and EndsWith(displayName,'a'')b')"; Expected = "platforms eq 'c'" }
    ) {
        Remove-ComplexFunctionsFromFilterQuery -FilterQuery $Query | Should -BeExactly $Expected
    }

    It 'Should warn only when a function is combined with or' {
        $null = Remove-ComplexFunctionsFromFilterQuery -FilterQuery "displayName eq 'a' and startswith(displayName,'b')"
        Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Write-Warning -Exactly -Times 0

        $null = Remove-ComplexFunctionsFromFilterQuery -FilterQuery "displayName eq 'a' or startswith(displayName,'b')"
        Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Write-Warning -Exactly -Times 1
    }
}

Describe 'Find-GraphDataUsingComplexFunctions' {
    BeforeAll {
        $Script:Policies = @(
            [pscustomobject]@{ displayName = '[Win] Baseline' },
            [pscustomobject]@{ displayName = 'Win Baseline' },
            [pscustomobject]@{ displayName = "O'Brien policy" },
            [pscustomobject]@{ displayName = 'Policy *' }
        )
    }

    It 'Should treat brackets and wildcards in the value literally and ignore case' {
        $result = Find-GraphDataUsingComplexFunctions -Policies $Script:Policies -ComplexFunctions @("startswith(displayName,'[Win]')")
        @($result).displayName | Should -Be @('[Win] Baseline')

        $result = Find-GraphDataUsingComplexFunctions -Policies $Script:Policies -ComplexFunctions @("endswith( displayName ,'*')")
        @($result).displayName | Should -Be @('Policy *')

        $result = Find-GraphDataUsingComplexFunctions -Policies $Script:Policies -ComplexFunctions @("contains(displayName,'baseline')")
        @($result).Count | Should -Be 2
    }

    It 'Should unescape doubled single quotes' {
        $complexFunctions = Get-ComplexFunctionsFromFilterQuery -FilterQuery "startswith(displayName,'o''brien')"
        $result = Find-GraphDataUsingComplexFunctions -Policies $Script:Policies -ComplexFunctions $complexFunctions

        @($result).displayName | Should -Be @("O'Brien policy")

        $complexFunctions = Get-ComplexFunctionsFromFilterQuery -FilterQuery "startsWith(displayName,'o''brien p')"
        $result = Find-GraphDataUsingComplexFunctions -Policies $Script:Policies -ComplexFunctions $complexFunctions

        @($result).displayName | Should -Be @("O'Brien policy")
    }
}

Describe 'Wait-ForFileProcessing' {
    BeforeEach {
        Mock -ModuleName M365DSCIntuneUtil -CommandName Start-Sleep
    }

    It 'Should throw on a timed out state' {
        Mock -ModuleName M365DSCIntuneUtil -CommandName Invoke-MgGraphRequest -MockWith {
            return @{ uploadState = 'commitFileTimedOut' }
        }

        { Wait-ForFileProcessing -AppId 'app1' -OdataType 'microsoft.graph.iosLobApp' -FileId 'f1' -ContentVersionId '1' -UploadStatePrefix 'CommitFile' } |
            Should -Throw -ExpectedMessage '*commitFileTimedOut*'
    }

    It 'Should throw after the attempt limit when the state never changes' {
        Mock -ModuleName M365DSCIntuneUtil -CommandName Invoke-MgGraphRequest -MockWith {
            return @{ uploadState = 'commitFilePending' }
        }

        { Wait-ForFileProcessing -AppId 'app1' -OdataType 'microsoft.graph.iosLobApp' -FileId 'f1' -ContentVersionId '1' -UploadStatePrefix 'CommitFile' } |
            Should -Throw -ExpectedMessage 'File processing did not reach CommitFileSuccess after 120 attempts (last state: commitFilePending).'
    }

    It 'Should return the file once the success state is reached' {
        $Script:uploadStates = @('commitFilePending', 'transientError', 'commitFileSuccess')
        $Script:uploadStateIndex = 0
        Mock -ModuleName M365DSCIntuneUtil -CommandName Invoke-MgGraphRequest -MockWith {
            return @{ uploadState = $Script:uploadStates[$Script:uploadStateIndex++] }
        }

        $file = Wait-ForFileProcessing -AppId 'app1' -OdataType 'microsoft.graph.iosLobApp' -FileId 'f1' -ContentVersionId '1' -UploadStatePrefix 'CommitFile'

        $file.uploadState | Should -Be 'commitFileSuccess'
    }
}

Describe 'Invoke-M365DSCIntuneMobileAppInitialUpload' {
    BeforeEach {
        Mock -ModuleName M365DSCIntuneUtil -CommandName Start-Sleep
        Mock -ModuleName M365DSCIntuneUtil -CommandName Write-Warning
        Mock -ModuleName M365DSCIntuneUtil -CommandName Write-Verbose
        Mock -ModuleName M365DSCIntuneUtil -CommandName Invoke-RestMethod
        Mock -ModuleName M365DSCIntuneUtil -CommandName Invoke-MgGraphRequest -MockWith {
            if ($Method -eq 'GET')
            {
                return @{ id = 'f1'; uploadState = 'azureStorageUriRequestSuccess'; azureStorageUri = 'https://storage.example/blob?sv=1&sig=secret' }
            }
            return @{ id = '1' }
        }
        Mock -ModuleName M365DSCIntuneUtil -CommandName Invoke-WebRequest -MockWith {
            throw 'Forbidden'
        }
    }

    It 'Should stop after five failed uploads without committing the file or logging the SAS token' {
        { Invoke-M365DSCIntuneMobileAppInitialUpload -AppId 'app1' -OdataType '#microsoft.graph.iosLobApp' -FileExtension 'ipa' } |
            Should -Throw -ExpectedMessage 'Failed to upload the initial content of app {app1} to Azure Storage after 5 attempts.'

        Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Invoke-WebRequest -Exactly -Times 5
        Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Invoke-RestMethod -Exactly -Times 0
        Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Invoke-MgGraphRequest -Exactly -Times 0 -ParameterFilter { $Uri -like '*/commit' }
        Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Write-Verbose -ParameterFilter { $Message -eq 'Uploading file to Azure Storage: https://storage.example/blob' }
        Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Write-Verbose -Exactly -Times 0 -ParameterFilter { $Message -like '*sig=*' }
    }
}

Describe 'Intune certificate references' {
    BeforeAll {
        $Script:referenceParameters = @{
            PolicyId  = $Script:PolicyId
            ODataType = 'microsoft.graph.windowsWifiEnterpriseEAPConfiguration'
        }
    }

    BeforeEach {
        $Script:reference = @{
            value = @(
                @{ id = 'root1'; displayName = 'Root 1' }
                @{ id = 'root2'; displayName = 'Root 2' }
            )
        }
        Mock -ModuleName M365DSCIntuneUtil -CommandName Get-MSCloudLoginConnectionProfile -MockWith {
            return @{ ResourceUrl = 'https://graph.microsoft.com/' }
        }
        Mock -ModuleName M365DSCIntuneUtil -CommandName Invoke-M365DSCGraphRequest -MockWith {
            if ($Method -eq 'GET')
            {
                return $Script:reference
            }
        }
        Mock -ModuleName M365DSCIntuneUtil -CommandName Get-MgBetaDeviceManagementDeviceConfiguration -MockWith {
            if ($DeviceConfigurationId -eq $Script:PolicyId -or $Filter -eq "displayName eq 'Contoso''s Root'")
            {
                return @{ id = 'known'; '@odata.type' = '#microsoft.graph.windows81TrustedRootCertificate' }
            }
        }
    }

    It 'Should return a list, a single certificate and nothing' {
        (Get-M365DSCIntuneCertificateReference @referenceParameters -Name 'rootCertificatesForServerValidation').id | Should -Be @('root1', 'root2')

        $Script:reference = @{ id = 'identity1'; displayName = 'Identity 1' }
        (Get-M365DSCIntuneCertificateReference @referenceParameters -Name 'identityCertificateForClientAuthentication').id | Should -Be 'identity1'

        $Script:reference = $null
        Get-M365DSCIntuneCertificateReference @referenceParameters -Name 'identityCertificateForClientAuthentication' | Should -BeNullOrEmpty
    }

    It 'Should return the display names, and the id when the configuration contains it' {
        $certificateNames = Get-M365DSCIntuneCertificateName @referenceParameters -Name 'rootCertificatesForServerValidation' -DesiredValues 'root2'
        $certificateNames | Should -Be @('Root 1', 'root2')

        $Script:reference = @{ id = 'identity1'; displayName = 'Identity 1' }
        Get-M365DSCIntuneCertificateName @referenceParameters -Name 'identityCertificateForClientAuthentication' | Should -Be 'Identity 1'
    }

    It 'Should find a certificate by id, by display name and throw when it does not exist' {
        $type = '#microsoft.graph.windows81TrustedRootCertificate'
        Resolve-M365DSCIntuneCertificateId -Certificate $Script:PolicyId -ODataType $type | Should -Be 'known'
        Resolve-M365DSCIntuneCertificateId -Certificate "Contoso's Root" -ODataType $type | Should -Be 'known'
        Resolve-M365DSCIntuneCertificateId -Certificate '' -ODataType $type | Should -BeNullOrEmpty
        Resolve-M365DSCIntuneCertificateId -Certificate ([System.Guid]::Empty) -DisplayName "Contoso's Root" -ODataType $type | Should -Be 'known'
        Resolve-M365DSCIntuneCertificateId -Certificate $null -DisplayName "Contoso's Root" -ODataType $type | Should -Be 'known'
        { Resolve-M365DSCIntuneCertificateId -Certificate 'Missing' -ODataType $type } | Should -Throw -ExpectedMessage '*{Missing}*'
        { Resolve-M365DSCIntuneCertificateId -Certificate $Script:PolicyId -ODataType '#microsoft.graph.windows81SCEPCertificateProfile' } | Should -Throw
    }

    It 'Should bind a list and a single certificate and skip an empty single certificate' {
        $bindings = ConvertTo-M365DSCIntuneCertificateBinding -CertificateIds @{
            rootCertificatesForServerValidation        = @('root1')
            identityCertificateForClientAuthentication = @('identity1')
            rootCertificateForClientValidation         = @()
        }

        $bindings.Count | Should -Be 2
        , $bindings['rootCertificatesForServerValidation@odata.bind'] | Should -BeOfType [System.Array]
        $bindings['identityCertificateForClientAuthentication@odata.bind'] | Should -BeLike "*deviceConfigurations('identity1')"
    }

    It 'Should add and remove certificates of a list' {
        Update-M365DSCIntuneCertificateReference @referenceParameters -CertificateIds @{ rootCertificatesForServerValidation = @('root2', 'root3') }

        Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Invoke-M365DSCGraphRequest -Exactly -Times 1 -ParameterFilter { $Method -eq 'POST' -and $Body -like "*('root3')*" }
        Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Invoke-M365DSCGraphRequest -Exactly -Times 1 -ParameterFilter { $Method -eq 'DELETE' -and $Uri -like '*/rootCertificatesForServerValidation/root1/$ref' }
        Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Invoke-M365DSCGraphRequest -Exactly -Times 2 -ParameterFilter { $Method -ne 'GET' }
    }

    It 'Should replace and remove a single certificate' {
        $Script:reference = @{ id = 'identity1'; displayName = 'Identity 1' }
        Update-M365DSCIntuneCertificateReference @referenceParameters -CertificateIds @{ identityCertificateForClientAuthentication = @('identity2') }
        Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Invoke-M365DSCGraphRequest -Exactly -Times 1 -ParameterFilter { $Method -eq 'PUT' -and $Body -like "*('identity2')*" }
        Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Invoke-M365DSCGraphRequest -Exactly -Times 0 -ParameterFilter { $Method -eq 'DELETE' }

        Update-M365DSCIntuneCertificateReference @referenceParameters -CertificateIds @{ identityCertificateForClientAuthentication = @() }
        Should -Invoke -ModuleName M365DSCIntuneUtil -CommandName Invoke-M365DSCGraphRequest -Exactly -Times 1 -ParameterFilter { $Method -eq 'DELETE' -and $Uri -like "*`$ref?`$id=*('identity1')" }
    }
}
