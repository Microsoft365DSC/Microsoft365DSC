[CmdletBinding()]
param(
)

<#
    Exercises the complex-type hydration path of M365DSCResourceBase through the public
    New-M365DSCResourceInstance seam: assigning a complex-typed property routes through
    _SetProperty -> SanitizeComplexValue -> the hashtable-to-class conversion, which now
    enforces the [ValidateSet] attributes restored on embedded complex classes.

    Uses IntuneCloudProvisioningPolicyWindows365 because its Assignments property targets
    MSFT_DeviceManagementConfigurationPolicyAssignments, whose dataType and
    deviceAndAppManagementAssignmentFilterType members both carry a [ValidateSet].
#>

BeforeAll {
    $repoRoot = Join-Path -Path $PSScriptRoot -ChildPath '..\..\..' -Resolve
    Import-Module -Name (Join-Path -Path $repoRoot -ChildPath 'Modules\Microsoft365DSC\Microsoft365DSC.psd1') -Global

    $Script:NewInstance = {
        param ([System.Collections.Hashtable] $Property)
        New-M365DSCResourceInstance -ResourceName 'IntuneCloudProvisioningPolicyWindows365' -Property $Property
    }

    function Get-ReflectionOracle
    {
        [CmdletBinding()]
        param
        (
            [Parameter(Mandatory = $true)]
            [System.Object]
            $Instance
        )

        $expected = @{}
        foreach ($name in $Instance.GetSchemaPropertyNames())
        {
            $value = $Instance.GetType().GetProperty($name).GetValue($Instance)
            if ($null -ne $value)
            {
                $expected[$name] = $value
            }
        }

        return $expected
    }

    function Assert-SnapshotMatchesOracle
    {
        [CmdletBinding()]
        param
        (
            [Parameter(Mandatory = $true)]
            [System.Object]
            $Instance
        )

        $expected = Get-ReflectionOracle -Instance $Instance
        $actual = $Instance.GetBoundParameters()
        @($actual.Keys | Sort-Object) | Should -Be @($expected.Keys | Sort-Object)
        foreach ($name in $expected.Keys)
        {
            if ($expected[$name] -is [System.Array])
            {
                @($actual[$name]) | Should -Be @($expected[$name])
            }
            else
            {
                $actual[$name] | Should -Be $expected[$name]
            }
        }
    }

    function Set-PropertyByReflection
    {
        [CmdletBinding()]
        param
        (
            [Parameter(Mandatory = $true)]
            [System.Object]
            $Instance,

            [Parameter(Mandatory = $true)]
            [System.String]
            $Name,

            [Parameter(Mandatory = $true)]
            [System.Object]
            $Value
        )

        $Instance.GetType().GetProperty($Name).SetValue($Instance, $Value)
    }
}

Describe 'M365DSCResourceBase complex-type hydration' {
    It 'Hydrates a complex array element with valid ValidateSet values' {
        $instance = & $Script:NewInstance @{
            Assignments = @(
                @{
                    dataType = '#microsoft.graph.groupAssignmentTarget'
                    deviceAndAppManagementAssignmentFilterType = 'include'
                    groupId = '42a638ec-2bf2-47a8-8f5f-176ce2124b7b'
                }
            )
        }

        $instance.Assignments.Count | Should -Be 1
        $instance.Assignments[0].dataType | Should -Be '#microsoft.graph.groupAssignmentTarget'
        $instance.Assignments[0].deviceAndAppManagementAssignmentFilterType | Should -Be 'include'
    }

    It 'Drops a $null value on a ValidateSet member instead of failing the conversion' {
        $instance = & $Script:NewInstance @{
            Assignments = @(
                @{
                    dataType = '#microsoft.graph.groupAssignmentTarget'
                    deviceAndAppManagementAssignmentFilterType = $null
                    groupId = '42a638ec-2bf2-47a8-8f5f-176ce2124b7b'
                }
            )
        }

        $instance.Assignments.Count | Should -Be 1
        $instance.Assignments[0].deviceAndAppManagementAssignmentFilterType | Should -BeNullOrEmpty
        $instance.Assignments[0].groupId | Should -Be '42a638ec-2bf2-47a8-8f5f-176ce2124b7b'
    }

    It 'Drops an empty string on a ValidateSet member instead of failing the conversion' {
        $instance = & $Script:NewInstance @{
            Assignments = @(
                @{
                    dataType = '#microsoft.graph.groupAssignmentTarget'
                    deviceAndAppManagementAssignmentFilterType = ''
                }
            )
        }

        $instance.Assignments.Count | Should -Be 1
        $instance.Assignments[0].deviceAndAppManagementAssignmentFilterType | Should -BeNullOrEmpty
    }

    It 'Keeps $null on members without a ValidateSet' {
        $instance = & $Script:NewInstance @{
            Assignments = @(
                @{
                    dataType = '#microsoft.graph.allDevicesAssignmentTarget'
                    groupId = $null
                }
            )
        }

        $instance.Assignments.Count | Should -Be 1
        $instance.Assignments[0].groupId | Should -BeNull
    }

    It 'Keeps $null string members of a PSCustomObject element instead of turning them into empty strings' {
        $instance = & $Script:NewInstance @{
            Assignments = @(
                [PSCustomObject] @{
                    dataType = '#microsoft.graph.allDevicesAssignmentTarget'
                    groupDisplayName = $null
                    groupId = $null
                }
            )
        }

        $instance.Assignments.Count | Should -Be 1
        $instance.Assignments[0].groupDisplayName | Should -BeNull
        $instance.Assignments[0].groupId | Should -BeNull
    }

    It 'Throws on an out-of-set value and names the offending member' {
        {
            & $Script:NewInstance @{
                Assignments = @(
                    @{
                        dataType = 'not-a-real-target'
                    }
                )
            }
        } | Should -Throw -ExpectedMessage '*dataType*not in the valid set*'
    }

    It 'Names the offending member when its key differs in case from the declared property' {
        {
            & $Script:NewInstance @{
                Assignments = @(
                    @{
                        DATATYPE = 'not-a-real-target'
                    }
                )
            }
        } | Should -Throw -ExpectedMessage "*member 'DATATYPE' value 'not-a-real-target' is not in the valid set*"
    }

    It 'Hydrates every element of a complex array when one element carries a $null ValidateSet member' {
        $instance = & $Script:NewInstance @{
            Assignments = @(
                @{
                    dataType = '#microsoft.graph.groupAssignmentTarget'
                    groupId = '11111111-1111-1111-1111-111111111111'
                },
                @{
                    dataType = '#microsoft.graph.exclusionGroupAssignmentTarget'
                    deviceAndAppManagementAssignmentFilterType = $null
                    groupId = '22222222-2222-2222-2222-222222222222'
                }
            )
        }

        $instance.Assignments.Count | Should -Be 2
        $instance.Assignments[1].dataType | Should -Be '#microsoft.graph.exclusionGroupAssignmentTarget'
    }

    It 'Hydrates a PSCustomObject element the same as a hashtable' {
        $instance = & $Script:NewInstance @{
            Assignments = @(
                [PSCustomObject] @{
                    dataType = '#microsoft.graph.groupAssignmentTarget'
                    deviceAndAppManagementAssignmentFilterType = $null
                    groupId = '42a638ec-2bf2-47a8-8f5f-176ce2124b7b'
                }
            )
        }

        $instance.Assignments.Count | Should -Be 1
        $instance.Assignments[0].groupId | Should -Be '42a638ec-2bf2-47a8-8f5f-176ce2124b7b'
    }

    It 'Hydrates a non-array complex property and recurses into nested members' {
        $instance = & $Script:NewInstance @{
            WindowsSetting = @{
                Locale = 'de-CH'
            }
            DomainJoinConfigurations = @(
                @{
                    DomainJoinType = 'azureADJoin'
                    RegionGroup = $null
                    RegionName = 'automatic'
                }
            )
        }

        $instance.WindowsSetting.Locale | Should -Be 'de-CH'
        $instance.DomainJoinConfigurations.Count | Should -Be 1
        $instance.DomainJoinConfigurations[0].DomainJoinType | Should -Be 'azureADJoin'
        $instance.DomainJoinConfigurations[0].RegionGroup | Should -BeNullOrEmpty
    }

    It 'Restored the [ValidateSet] attribute on the embedded complex class' {
        $instance = & $Script:NewInstance @{
            Assignments = @(
                @{
                    dataType = '#microsoft.graph.groupAssignmentTarget'
                }
            )
        }

        $property = $instance.Assignments[0].GetType().GetProperty('dataType')
        $validateSet = $property.GetCustomAttributes([System.Management.Automation.ValidateSetAttribute], $true)
        $validateSet | Should -Not -BeNullOrEmpty
        $validateSet[0].ValidValues | Should -Contain '#microsoft.graph.groupAssignmentTarget'
    }
}

Describe 'M365DSCResourceBase report context' {
    BeforeAll {
        $Script:RoleGroup = New-M365DSCResourceInstance -ResourceName 'EXORoleGroup' -Property @{
            Name = 'Organization Management'
        }
    }

    It 'Detects the marker wherever reporting appended it' {
        $Script:RoleGroup::IsReportContext(@(@{ IsReport = $true })) | Should -BeTrue
        $Script:RoleGroup::IsReportContext(@((, [System.String[]] @('Members')), @{ IsReport = $true })) | Should -BeTrue
    }

    It 'Treats the drift-path arguments as a live comparison' {
        $Script:RoleGroup::IsReportContext(@()) | Should -BeFalse
        $Script:RoleGroup::IsReportContext(@(, [System.String[]] @('Members'))) | Should -BeFalse
        $Script:RoleGroup::IsReportContext(@(@{ IsReport = $false })) | Should -BeFalse
    }

    It 'Leaves the values untouched instead of resolving members for a report' {
        $desiredValues = @{ Name = 'Organization Management'; Members = @('Some Display Name') }
        $currentValues = @{ Name = 'Organization Management'; Members = @('Another Display Name') }
        $valuesToCheck = $desiredValues.Clone()

        $postProcessing = $Script:RoleGroup.GetCompareParameters().PostProcessing
        $result = & $postProcessing $desiredValues $currentValues $valuesToCheck @(@{ IsReport = $true })

        $result.Item1.Members | Should -Be @('Some Display Name')
        $result.Item2.Members | Should -Be @('Another Display Name')
        $result.Item3.Members | Should -Be @('Some Display Name')
    }
}

Describe 'M365DSCResourceBase time helpers' {
    BeforeAll {
        $Script:Resource = New-M365DSCResourceInstance -ResourceName 'EXORoleGroup' -Property @{
            Name = 'Organization Management'
        }
    }

    It 'Reads a value without offset as UTC' {
        $Script:Resource::ConvertToDateTimeOffset('2030-01-01T00:00:00').Offset | Should -Be ([System.TimeSpan]::Zero)
        $Script:Resource::ConvertToDateTimeOffset([System.DateTime]::new(2030, 1, 1, 0, 0, 0, [System.DateTimeKind]::Unspecified)).UtcDateTime |
            Should -Be ([System.DateTime]::new(2030, 1, 1, 0, 0, 0, [System.DateTimeKind]::Utc))
    }

    It 'Returns null for an empty or unparsable date' {
        $Script:Resource::ConvertToDateTimeOffset($null) | Should -BeNullOrEmpty
        $Script:Resource::ConvertToDateTimeOffset('') | Should -BeNullOrEmpty
        $Script:Resource::ConvertToDateTimeOffset('not a date') | Should -BeNullOrEmpty
    }

    It 'Formats dates as round-trip UTC timestamps' {
        $Script:Resource::FormatDateTime('12/31/2024 11:59:59 PM +00:00') | Should -Be '2024-12-31T23:59:59.0000000Z'
        $Script:Resource::FormatDateTime('2030-01-01T02:00:00+02:00') | Should -Be '2030-01-01T00:00:00.0000000Z'
        $Script:Resource::FormatDateTime([System.DateTime]::new(2030, 1, 1, 0, 0, 0, [System.DateTimeKind]::Utc)) | Should -Be '2030-01-01T00:00:00.0000000Z'
        $Script:Resource::FormatDateTime('not a date') | Should -Be 'not a date'
        $Script:Resource::FormatDateTime($null) | Should -BeNullOrEmpty
    }

    It 'Compares dates by instant' {
        $Script:Resource::IsSameDateTime('2030-01-01T00:00:00.0000000Z', '2030-01-01T00:00:00Z') | Should -BeTrue
        $Script:Resource::IsSameDateTime('2030-01-01T02:00:00+02:00', '2030-01-01T00:00:00Z') | Should -BeTrue
        $Script:Resource::IsSameDateTime('2030-01-01T00:00:01Z', '2030-01-01T00:00:00Z') | Should -BeFalse
        $Script:Resource::IsSameDateTime($null, '') | Should -BeTrue
    }

    It 'Formats durations in their shortest ISO 8601 form' {
        $Script:Resource::FormatDuration('P90DT0H0M0S') | Should -Be 'P90D'
        $Script:Resource::FormatDuration([System.TimeSpan]::FromHours(1)) | Should -Be 'PT1H'
        $Script:Resource::FormatDuration('not a duration') | Should -Be 'not a duration'
        $Script:Resource::FormatDuration($null) | Should -BeNullOrEmpty
    }
}

Describe 'M365DSCResourceBase deprecation warning' {
    BeforeEach {
        Mock -CommandName Write-Warning -ModuleName '_Shared' -MockWith {
        }
    }

    It 'Names the resource, its replacement and the information link' {
        $instance = New-M365DSCResourceInstance -ResourceName 'EXOApplicationAccessPolicy' -Property @{ Identity = 'Contoso Policy' }
        $instance.WarnResourceDeprecated("'EXOManagementRoleAssignment'", 'https://learn.microsoft.com/exchange/permissions-exo/application-rbac')

        Should -Invoke -CommandName Write-Warning -ModuleName '_Shared' -Exactly 2
        Should -Invoke -CommandName Write-Warning -ModuleName '_Shared' -Exactly 1 -ParameterFilter {
            $Message -eq "The resource 'EXOApplicationAccessPolicy' is deprecated. It will be removed in a future release. Please use 'EXOManagementRoleAssignment' instead."
        }
        Should -Invoke -CommandName Write-Warning -ModuleName '_Shared' -Exactly 1 -ParameterFilter {
            $Message -eq 'For more information, please visit https://learn.microsoft.com/exchange/permissions-exo/application-rbac'
        }
    }

    It 'Omits the information line when no link is given' {
        $instance = New-M365DSCResourceInstance -ResourceName 'EXOApplicationAccessPolicy' -Property @{ Identity = 'Contoso Policy' }
        $instance.WarnResourceDeprecated("'EXOManagementRoleAssignment'", $null)

        Should -Invoke -CommandName Write-Warning -ModuleName '_Shared' -Exactly 1
    }
}

Describe 'M365DSCResourceBase type data registration' {
    BeforeAll {
        $Script:Group = New-M365DSCResourceInstance -ResourceName 'AADGroup'
    }

    It 'Registers a serialization depth and no extended type system members' {
        $typeData = Get-TypeData -TypeName 'AADGroup'
        $typeData | Should -Not -BeNullOrEmpty
        $typeData.SerializationDepth | Should -Be 25
        @($Script:Group.GetSchemaPropertyNames()).Count | Should -BeGreaterThan 0
        $typeData.Members.Count | Should -Be 0
    }

    It 'Returns array values as arrays' {
        $instance = New-M365DSCResourceInstance -ResourceName 'AADGroup' -Property @{ Members = @('a') }
        $instance.Members -is [System.Array] | Should -BeTrue
        $instance.Members.Count | Should -Be 1
    }

}

Describe 'M365DSCResourceBase bound parameter snapshot' {
    It 'Matches the reflection result for a factory-built instance' {
        $instance = New-M365DSCResourceInstance -ResourceName 'AADGroup' -Property @{
            DisplayName     = 'Contoso'
            MailNickname    = 'contoso'
            SecurityEnabled = $true
            MailEnabled     = $false
            Members         = @('a@contoso.com', 'b@contoso.com')
            Visibility      = 'Private'
            Ensure          = 'Present'
        }

        Assert-SnapshotMatchesOracle -Instance $instance
        $instance.GetBoundParameters().Count | Should -Be 7
    }

    It 'Tracks FromHashtable, empty strings, nulls and empty arrays' {
        $instance = New-M365DSCResourceInstance -ResourceName 'AADGroup' -Property @{
            DisplayName  = 'Contoso'
            MailNickname = 'contoso'
            Visibility   = 'Private'
            Members      = @('a@contoso.com')
        }

        $instance.FromHashtable(@{ Description = 'd'; Visibility = 'Public' })
        Assert-SnapshotMatchesOracle -Instance $instance
        $instance.GetBoundParameters().Visibility | Should -Be 'Public'

        $instance.FromHashtable(@{ Visibility = '' })
        Assert-SnapshotMatchesOracle -Instance $instance
        $instance.GetBoundParameters().ContainsKey('Visibility') | Should -BeFalse

        $instance.FromHashtable(@{ Description = $null })
        Assert-SnapshotMatchesOracle -Instance $instance
        $instance.GetBoundParameters().ContainsKey('Description') | Should -BeFalse

        $instance.FromHashtable(@{ Members = @() })
        Assert-SnapshotMatchesOracle -Instance $instance
        $instance.GetBoundParameters().ContainsKey('Members') | Should -BeTrue
    }

    It 'Returns a copy' {
        $instance = New-M365DSCResourceInstance -ResourceName 'AADGroup' -Property @{ DisplayName = 'Contoso'; Ensure = 'Present' }
        $first = $instance.GetBoundParameters()
        $first.Ensure = 'Absent'
        $first.Remove('DisplayName')
        $instance.GetBoundParameters().Ensure | Should -Be 'Present'
        $instance.GetBoundParameters().DisplayName | Should -Be 'Contoso'
        $instance.Ensure | Should -Be 'Present'
    }

    It 'Keeps complex values by reference' {
        $instance = New-M365DSCResourceInstance -ResourceName 'AADGroup' -Property @{
            AssignedLicenses = @(@{ SkuId = 'x'; DisabledPlans = @('a') })
        }

        $bound = $instance.GetBoundParameters()
        $bound.AssignedLicenses[0].GetType().Name | Should -Be 'MSFT_AADGroupLicense'
        [System.Object]::ReferenceEquals($bound.AssignedLicenses[0], $instance.AssignedLicenses[0]) | Should -BeTrue
    }

    It 'Includes non-schema properties only in GetAllParameters' {
        $instance = New-M365DSCResourceInstance -ResourceName 'AADGroup' -Property @{ DisplayName = 'Contoso' }
        $instance.Filter = "startsWith(displayName, 'C')"
        $instance.GetBoundParameters().ContainsKey('Filter') | Should -BeFalse
        $instance.GetAllParameters().Filter | Should -Be "startsWith(displayName, 'C')"
        $instance.GetAllParameters().DisplayName | Should -Be 'Contoso'
    }

    It 'Copies the authentication properties to a Get result unless the result sets them' {
        $instance = New-M365DSCResourceInstance -ResourceName 'AADGroup' -Property @{
            DisplayName           = 'Contoso'
            ApplicationId         = 'app'
            TenantId              = 'contoso.onmicrosoft.com'
            CertificateThumbprint = 'thumbprint'
        }

        $result = $instance.AsResult(@{ DisplayName = 'Contoso'; TenantId = 'other.onmicrosoft.com' }).ToHashtable()

        $result.ApplicationId | Should -Be 'app'
        $result.CertificateThumbprint | Should -Be 'thumbprint'
        $result.TenantId | Should -Be 'other.onmicrosoft.com'
        $result.ContainsKey('Credential') | Should -BeFalse
    }

    It 'Reads values that DSC wrote by reflection' {
        $instance = New-M365DSCResourceInstance -ResourceName 'AADGroup'
        Set-PropertyByReflection -Instance $instance -Name 'DisplayName' -Value 'Contoso'
        Set-PropertyByReflection -Instance $instance -Name 'MailNickname' -Value 'contoso'
        Set-PropertyByReflection -Instance $instance -Name 'SecurityEnabled' -Value $true
        Set-PropertyByReflection -Instance $instance -Name 'Members' -Value ([System.String[]] @('a@contoso.com'))

        $bound = $instance.GetBoundParameters()
        $bound.DisplayName | Should -Be 'Contoso'
        $bound.MailNickname | Should -Be 'contoso'
        $bound.SecurityEnabled | Should -BeTrue
        @($bound.Members) | Should -Be @('a@contoso.com')
        Assert-SnapshotMatchesOracle -Instance $instance

        $instance.FromHashtable(@{ Description = 'later' })
        $instance.GetBoundParameters().Description | Should -Be 'later'
        Assert-SnapshotMatchesOracle -Instance $instance
    }

    It 'Detects reflection-populated values when a key is rewritten before the first read' {
        $instance = New-M365DSCResourceInstance -ResourceName 'AADGroup'
        Set-PropertyByReflection -Instance $instance -Name 'DisplayName' -Value 'Contoso'
        Set-PropertyByReflection -Instance $instance -Name 'MailNickname' -Value 'contoso'
        Set-PropertyByReflection -Instance $instance -Name 'Description' -Value 'from dsc'

        $instance.FromHashtable(@{ DisplayName = 'Renamed'; MailNickname = 'renamed' })

        $bound = $instance.GetBoundParameters()
        $bound.DisplayName | Should -Be 'Renamed'
        $bound.MailNickname | Should -Be 'renamed'
        $bound.Description | Should -Be 'from dsc'
        Assert-SnapshotMatchesOracle -Instance $instance
    }

    It 'Detects reflection-populated values when a non-key is written before the first read' {
        $instance = New-M365DSCResourceInstance -ResourceName 'AADGroup'
        Set-PropertyByReflection -Instance $instance -Name 'DisplayName' -Value 'Contoso'
        Set-PropertyByReflection -Instance $instance -Name 'MailNickname' -Value 'contoso'

        $instance.FromHashtable(@{ Description = 'script' })

        $bound = $instance.GetBoundParameters()
        $bound.DisplayName | Should -Be 'Contoso'
        $bound.Description | Should -Be 'script'
        Assert-SnapshotMatchesOracle -Instance $instance
    }

    It 'Captures constructor-time writes' {
        $instance = New-M365DSCResourceInstance -ResourceName 'M365DSCGraphAPIRuleEvaluation'
        $instance.GetBoundParameters().InstancesProperty | Should -Be 'value'
        Assert-SnapshotMatchesOracle -Instance $instance
    }

    It 'Captures constructor-time writes followed by reflection writes' {
        $instance = New-M365DSCResourceInstance -ResourceName 'M365DSCGraphAPIRuleEvaluation'
        Set-PropertyByReflection -Instance $instance -Name 'APIUrl' -Value 'https://graph.microsoft.com/v1.0/users'
        Set-PropertyByReflection -Instance $instance -Name 'RuleDefinition' -Value '*'

        $bound = $instance.GetBoundParameters()
        $bound.APIUrl | Should -Be 'https://graph.microsoft.com/v1.0/users'
        $bound.RuleDefinition | Should -Be '*'
        $bound.InstancesProperty | Should -Be 'value'
        Assert-SnapshotMatchesOracle -Instance $instance
    }

    It 'Matches the reflection result for a fresh instance of every registered resource' {
        $resourcesPath = Join-Path -Path (Get-Module -Name 'Microsoft365DSC').ModuleBase -ChildPath 'DscResources'
        $names = (Get-ChildItem -Path $resourcesPath -Directory -Filter 'MSFT_*').Name -replace '^MSFT_'
        $mismatches = foreach ($name in $names)
        {
            try
            {
                $instance = New-M365DSCResourceInstance -ResourceName $name
            }
            catch
            {
                continue
            }

            $expected = Get-ReflectionOracle -Instance $instance
            $actual = $instance.GetBoundParameters()
            if (@($actual.Keys | Sort-Object) -join ',' -ne (@($expected.Keys | Sort-Object) -join ','))
            {
                $name
            }
        }

        @($mismatches) | Should -BeNullOrEmpty
    }
}

Describe 'M365DSCResourceBase Ensure default' {
    BeforeAll {
        $stubPath = Join-Path -Path $PSScriptRoot -ChildPath '..\Stubs\Microsoft365.psm1' -Resolve
        Import-Module -Name $stubPath -WarningAction SilentlyContinue -Global

        $Script:AUModule = Get-M365DSCResourceModuleName -ResourceName 'AADAdministrativeUnit'
        $secpasswd = ConvertTo-SecureString (New-Guid | Out-String) -AsPlainText -Force
        $Script:Credential = New-Object System.Management.Automation.PSCredential ('tenantadmin@onmicrosoft.com', $secpasswd)

        Mock -CommandName New-M365DSCConnection -ModuleName '_Shared' -MockWith {
            return 'Credentials'
        }

        Mock -CommandName Add-M365DSCTelemetryEvent -ModuleName '_Shared' -MockWith {
        }

        Mock -CommandName Confirm-M365DSCDependencies -ModuleName $Script:AUModule -MockWith {
        }

        Mock -CommandName Get-MgDirectoryAdministrativeUnit -ModuleName $Script:AUModule -MockWith {
        }

        Mock -CommandName New-MgDirectoryAdministrativeUnit -ModuleName $Script:AUModule -MockWith {
            return @{ Id = 'new' }
        }

        Mock -CommandName Start-Sleep -ModuleName $Script:AUModule -MockWith {
        }
    }

    It 'Creates the object when the configuration omits Ensure' {
        $instance = New-M365DSCResourceInstance -ResourceName 'AADAdministrativeUnit' -Property @{
            DisplayName = 'Contoso'
            Credential  = $Script:Credential
        }

        $instance.Set()

        $instance.Ensure | Should -Be 'Present'
        $instance.GetBoundParameters().ContainsKey('Ensure') | Should -BeFalse
        Should -Invoke -CommandName New-MgDirectoryAdministrativeUnit -ModuleName $Script:AUModule -Exactly -Times 1 -ParameterFilter {
            $BodyParameter.DisplayName -eq 'Contoso' -and -not $BodyParameter.ContainsKey('Ensure')
        }
    }

    It 'Keeps an explicit Absent' {
        $instance = New-M365DSCResourceInstance -ResourceName 'AADAdministrativeUnit' -Property @{
            DisplayName = 'Contoso'
            Ensure      = 'Absent'
            Credential  = $Script:Credential
        }

        $instance.Set()

        $instance.Ensure | Should -Be 'Absent'
        $instance.GetBoundParameters().Ensure | Should -Be 'Absent'
        Should -Invoke -CommandName New-MgDirectoryAdministrativeUnit -ModuleName $Script:AUModule -Exactly -Times 0
    }

    It 'Defaults an Ensure that DSC left unset by reflection without binding it' {
        $instance = New-M365DSCResourceInstance -ResourceName 'AADAdministrativeUnit'
        Set-PropertyByReflection -Instance $instance -Name 'DisplayName' -Value 'Contoso'

        $null = $instance.RequiresPowerShellCore()

        $instance.Ensure | Should -Be 'Present'
        $bound = $instance.GetBoundParameters()
        $bound.DisplayName | Should -Be 'Contoso'
        $bound.ContainsKey('Ensure') | Should -BeFalse
        $instance.GetAllParameters().ContainsKey('Ensure') | Should -BeFalse
    }

    It 'Leaves the Ensure of a Get result to Get' {
        $instance = New-M365DSCResourceInstance -ResourceName 'AADAdministrativeUnit' -Property @{
            DisplayName = 'Contoso'
            Credential  = $Script:Credential
        }

        $instance.Get().Ensure | Should -Be 'Absent'
        $instance.Get().ToHashtable().Ensure | Should -Be 'Absent'

        $result = $instance.AsResult(@{ DisplayName = 'Contoso' })
        $result.Ensure | Should -BeNullOrEmpty
        $result.ToHashtable().ContainsKey('Ensure') | Should -BeFalse
    }

    It 'Ignores resources without an Ensure property' {
        $instance = New-M365DSCResourceInstance -ResourceName 'M365DSCGraphAPIRuleEvaluation'

        $null = $instance.RequiresPowerShellCore()

        $instance.GetSchemaPropertyNames() | Should -Not -Contain 'Ensure'
        Assert-SnapshotMatchesOracle -Instance $instance
    }
}

Describe 'M365DSCResourceBase complex property export' {
    BeforeAll {
        $Script:PolicyConfig = New-M365DSCResourceInstance -ResourceName 'SCPolicyConfig' -Property @{
            IsSingleInstance = 'Yes'
            DLPAppGroups     = @(
                @{
                    Name = 'Browsers'
                    Apps = @(
                        @{
                            ExecutableName = 'browser.exe'
                            Name           = 'Browser'
                        }
                    )
                }
            )
            SiteGroups       = @()
        }
    }

    It 'Converts nested complex properties with the class names of their types' {
        $results = $Script:PolicyConfig.ToHashtable()
        $propertyNames = $Script:PolicyConfig.ConvertComplexProperties($results)

        $propertyNames | Should -Contain 'DLPAppGroups'
        $propertyNames | Should -Not -Contain 'IsSingleInstance'
        $results.DLPAppGroups | Should -Match 'MSFT_PolicyConfigDLPAppGroups\{'
        $results.DLPAppGroups | Should -Match 'MSFT_PolicyConfigDLPApp\{'
        $results.IsSingleInstance | Should -Be 'Yes'
    }

    It 'Keeps an empty collection unless it is omitted' {
        $results = $Script:PolicyConfig.ToHashtable()
        $null = $Script:PolicyConfig.ConvertComplexProperties($results)
        $results.ContainsKey('SiteGroups') | Should -BeTrue
        $results.SiteGroups.Count | Should -Be 0

        $results = $Script:PolicyConfig.ToHashtable()
        $null = $Script:PolicyConfig.ConvertComplexProperties($results, @('UnallowedApp'))
        $results.ContainsKey('SiteGroups') | Should -BeTrue

        $results = $Script:PolicyConfig.ToHashtable()
        $null = $Script:PolicyConfig.ConvertComplexProperties($results, @('SiteGroups'))
        $results.ContainsKey('SiteGroups') | Should -BeFalse
    }

    It 'Accepts the missing results of an instance that failed to export' {
        { $Script:PolicyConfig.ConvertComplexProperties($null) } | Should -Not -Throw
    }
}

Describe 'M365DSCResourceBase property validation' {
    It 'Enforces ValidateRange through the factory and FromHashtable' {
        { New-M365DSCResourceInstance -ResourceName 'AADAttributeSet' -Property @{ MaxAttributesPerSet = 501 } } |
            Should -Throw -ExpectedMessage '*outside the valid range*'
        $instance = New-M365DSCResourceInstance -ResourceName 'AADAttributeSet' -Property @{ Id = 'set' }
        { $instance.FromHashtable(@{ MaxAttributesPerSet = 501 }) } | Should -Throw -ExpectedMessage '*outside the valid range*'
        $instance.GetBoundParameters().ContainsKey('MaxAttributesPerSet') | Should -BeFalse
        $instance.FromHashtable(@{ MaxAttributesPerSet = 5 })
        $instance.GetBoundParameters().MaxAttributesPerSet | Should -Be 5
    }

    It 'Enforces ValidateNotNullOrEmpty' {
        { New-M365DSCResourceInstance -ResourceName 'IntuneAppConfigurationDevicePolicy' -Property @{ EncodedSettingXml = '' } } |
            Should -Throw -ExpectedMessage '*may not be null or empty*'
    }

    It 'Enforces ValidateSet' {
        { New-M365DSCResourceInstance -ResourceName 'AADGroup' -Property @{ Visibility = 'Nope' } } |
            Should -Throw -ExpectedMessage '*not valid for property*'
    }

    It 'Nulls an empty collection on a property with enumerated validation' {
        $instance = New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property @{ IncludeGuestOrExternalUserTypes = @() }
        $instance.GetBoundParameters().ContainsKey('IncludeGuestOrExternalUserTypes') | Should -BeFalse
        $instance.FromHashtable(@{ IncludeGuestOrExternalUserTypes = @('none') })
        @($instance.GetBoundParameters().IncludeGuestOrExternalUserTypes) | Should -Be @('none')
    }

    It 'Nulls an empty collection on a property with ValidateNotNullOrEmpty' {
        $instance = New-M365DSCResourceInstance -ResourceName 'IntuneAppConfigurationDevicePolicy' -Property @{ Settings = @() }
        $instance.GetBoundParameters().ContainsKey('Settings') | Should -BeFalse
        $instance.Settings | Should -BeNullOrEmpty
    }

    It 'Enforces ValidateLength and treats an empty string as unset' {
        { New-M365DSCResourceInstance -ResourceName 'EXORoleGroup' -Property @{ Name = ('n' * 65) } } |
            Should -Throw -ExpectedMessage '*length must be between 1 and 64*'
        $instance = New-M365DSCResourceInstance -ResourceName 'EXORoleGroup' -Property @{ Name = ('n' * 64) }
        $instance.Name.Length | Should -Be 64
        $instance.FromHashtable(@{ Name = '' })
        $instance.Name | Should -BeNullOrEmpty
        $instance.GetBoundParameters().ContainsKey('Name') | Should -BeFalse
    }

    It 'Enforces ValidatePattern and treats an empty string as unset' {
        { New-M365DSCResourceInstance -ResourceName 'EXOAcceptedDomain' -Property @{ Identity = 'not a domain!' } } |
            Should -Throw -ExpectedMessage '*does not match the pattern*'
        $instance = New-M365DSCResourceInstance -ResourceName 'EXOAcceptedDomain' -Property @{ Identity = 'contoso.com' }
        $instance.Identity | Should -Be 'contoso.com'
        $instance.FromHashtable(@{ Identity = '' })
        $instance.Identity | Should -BeNullOrEmpty
        $instance.GetBoundParameters().ContainsKey('Identity') | Should -BeFalse
    }
}

Describe 'M365DSCResourceBase properties that only fit one type' {
    It 'Throws for <Name> of <Resource>' -ForEach @(
        @{ Resource = 'AADAdministrativeUnit'; Name = 'Members'; Property = @{ MembershipType = 'Dynamic'; Members = @(@{ Identity = 'user@contoso.com'; Type = 'User' }) } }
        @{ Resource = 'EXOAcceptedDomain'; Name = 'MatchSubDomains'; Property = @{ DomainType = 'Authoritative'; MatchSubDomains = $true } }
        @{ Resource = 'IntuneMobileAppsBuiltInStoreApp'; Name = 'BundleId'; Property = @{ TargetPlatform = 'Android'; BundleId = 'com.contoso' } }
        @{ Resource = 'IntuneMobileAppsBundleMacOS'; Name = 'PreInstallScript'; Property = @{ PackageFileType = 'Dmg'; PreInstallScript = @{ ScriptContent = 'exit 0' } } }
        @{ Resource = 'IntuneMobileAppsMicrosoftEdge'; Name = 'DisplayLanguageLocale'; Property = @{ TargetPlatform = 'macOS'; DisplayLanguageLocale = 'en-US' } }
        @{ Resource = 'IntuneMobileAppsStoreApp'; Name = 'MinimumSupportedOperatingSystem.V8_1'; Property = @{ TargetPlatform = 'ios'; MinimumSupportedOperatingSystem = @{ V8_1 = $false } } }
        @{ Resource = 'IntuneMobileAppsWebLink'; Name = 'UseManagedBrowser'; Property = @{ TargetType = 'macOSWebClip'; UseManagedBrowser = $false } }
        @{ Resource = 'IntuneUserSettingsPolicyWindows365'; Name = 'CrossRegionDisasterRecoverySetting.UserInitiatedDisasterRecoveryAllowed'; Property = @{ CrossRegionDisasterRecoverySetting = @{ DisasterRecoveryType = 'crossRegion'; UserInitiatedDisasterRecoveryAllowed = $true } } }
        @{ Resource = 'IntuneWifiConfigurationPolicyIOS'; Name = 'ProxyAutomaticConfigurationUrl'; Property = @{ ProxySettings = 'manual'; ProxyAutomaticConfigurationUrl = 'https://contoso.com' } }
        @{ Resource = 'IntuneWifiConfigurationPolicyMacOS'; Name = 'ProxyAutomaticConfigurationUrl'; Property = @{ ProxySettings = 'manual'; ProxyAutomaticConfigurationUrl = 'https://contoso.com' } }
        @{ Resource = 'IntuneWifiConfigurationPolicyWindows10'; Name = 'ProxyAutomaticConfigurationUrl'; Property = @{ ProxySetting = 'manual'; ProxyAutomaticConfigurationUrl = 'https://contoso.com' } }
        @{ Resource = 'SPOSearchResultSource'; Name = 'UseAutoDiscover'; Property = @{ Protocol = 'Local'; UseAutoDiscover = $true } }
    ) {
        $instance = New-M365DSCResourceInstance -ResourceName $Resource -Property $Property
        { $instance.Test() } | Should -Throw "The property '$Name' is only supported when *"
    }

    It 'Accepts <Case>' -ForEach @(
        @{ Case = 'the right platform in any casing'; Property = @{ TargetPlatform = 'ios'; BundleId = 'com.contoso' } }
        @{ Case = 'a property without a value'; Property = @{ TargetPlatform = 'android'; BundleId = '' } }
        @{ Case = 'a missing platform'; Property = @{ BundleId = 'com.contoso' } }
        @{ Case = 'an object that should be absent'; Property = @{ TargetPlatform = 'android'; BundleId = 'com.contoso'; Ensure = 'Absent' } }
    ) {
        { (New-M365DSCResourceInstance -ResourceName 'IntuneMobileAppsStoreApp' -Property $Property).ValidateBoundParameters() } | Should -Not -Throw
    }
}

Describe 'M365DSCResourceBase module re-import' {
    It 'Registers the type data again after a forced re-import, in an isolated session' {
        $repoRoot = Join-Path -Path $PSScriptRoot -ChildPath '..\..\..' -Resolve
        $manifestPath = Join-Path -Path $repoRoot -ChildPath 'Modules\Microsoft365DSC\Microsoft365DSC.psd1'
        $isolatedCommand = @"
Import-Module -Name '$manifestPath' -Global
Import-Module -Name '$manifestPath' -Global -Force
`$instance = New-M365DSCResourceInstance -ResourceName 'AADGroup' -Property @{ DisplayName = 'after' }
[PSCustomObject]@{
    DisplayName         = `$instance.DisplayName
    BoundDisplayName    = `$instance.GetBoundParameters().DisplayName
    TypeDataMemberCount = @((Get-TypeData -TypeName 'AADGroup').Members.Keys).Count
    SerializationDepth  = (Get-TypeData -TypeName 'AADGroup').SerializationDepth
} | ConvertTo-Json -Depth 4 -Compress
"@
        $isolatedOutput = & (Get-Process -Id $PID).Path -NoProfile -NonInteractive -Command $isolatedCommand
        $result = $isolatedOutput | ConvertFrom-Json

        $result | Should -Not -BeNullOrEmpty
        $result.DisplayName | Should -Be 'after'
        $result.BoundDisplayName | Should -Be 'after'
        $result.TypeDataMemberCount | Should -Be 0
        $result.SerializationDepth | Should -Be 25
    }
}

Describe 'M365DSCResourceBase GetForExport' {
    BeforeEach {
        $Global:M365DSCExportInstanceErrors = [System.Collections.Generic.List[System.Collections.Hashtable]]::new()
        $Global:M365DSCExportInstanceFailureMessage = $null
    }

    AfterAll {
        $Global:M365DSCExportInstanceErrors = $null
        $Global:M365DSCExportInstanceFailureMessage = $null
    }

    It 'Returns $null and records the failed instance of a multi-instance resource' {
        $instance = New-M365DSCResourceInstance -ResourceName 'EXOCalendarProcessing' -Property @{ Identity = 'Room1@contoso.com' }

        $result = $instance.GetForExport(@{ Identity = 'Room1@contoso.com'; AutomateProcessing = 'Invalid' })

        $result | Should -BeNullOrEmpty
        $Global:M365DSCExportInstanceErrors.Count | Should -Be 1
        $Global:M365DSCExportInstanceErrors[0].ResourceName | Should -Be 'EXOCalendarProcessing'
        $Global:M365DSCExportInstanceErrors[0].InstanceName | Should -Be 'Room1@contoso.com'
        $Global:M365DSCExportInstanceErrors[0].Message | Should -Not -BeNullOrEmpty
        $Global:M365DSCExportInstanceFailureMessage | Should -Be $Global:M365DSCExportInstanceErrors[0].Message
        $instance.RawExportResults | Should -BeNullOrEmpty
    }

    It 'Throws outside of an export' {
        $Global:M365DSCExportInstanceErrors = $null
        $instance = New-M365DSCResourceInstance -ResourceName 'EXOCalendarProcessing' -Property @{ Identity = 'Room1@contoso.com' }

        { $instance.GetForExport(@{ Identity = 'Room1@contoso.com'; AutomateProcessing = 'Invalid' }) } | Should -Throw
    }

    It 'Throws for a single-instance resource' {
        $instance = New-M365DSCResourceInstance -ResourceName 'EXOOrganizationConfig' -Property @{ IsSingleInstance = 'Yes' }

        { $instance.GetForExport(@{ IsSingleInstance = 'No' }) } | Should -Throw
        $Global:M365DSCExportInstanceErrors.Count | Should -Be 0
    }

    It 'Records two <Kind> errors in a row and throws for the third' -ForEach @(
        @{ Kind = 'transient'; CommandName = 'Test-M365DSCTransientError' }
        @{ Kind = 'access'; CommandName = 'Test-M365DSCAccessError' }
    ) {
        Mock -CommandName $CommandName -ModuleName '_Shared' -MockWith { $true }
        $instance = New-M365DSCResourceInstance -ResourceName 'EXOCalendarProcessing' -Property @{ Identity = 'Room1@contoso.com' }
        $errorRecord = [System.Management.Automation.ErrorRecord]::new([System.Exception]::new('Failed'), 'Failed', 'NotSpecified', $null)

        $instance.GetForExport(@{ Identity = 'Room1@contoso.com'; AutomateProcessing = 'Invalid' }) | Should -BeNullOrEmpty
        $instance.AddExportInstanceFailure($errorRecord, 'Room2@contoso.com')
        { $instance.GetForExport(@{ Identity = 'Room3@contoso.com'; AutomateProcessing = 'Invalid' }) } | Should -Throw
        $Global:M365DSCExportInstanceErrors.InstanceName | Should -Be @('Room1@contoso.com', 'Room2@contoso.com')
    }

    It 'Starts the count over after an error of another kind' {
        $Global:M365DSCTestTransientErrors = 0
        Mock -CommandName 'Test-M365DSCTransientError' -ModuleName '_Shared' -MockWith { ($Global:M365DSCTestTransientErrors++ % 3) -ne 2 }
        $instance = New-M365DSCResourceInstance -ResourceName 'EXOCalendarProcessing' -Property @{ Identity = 'Room1@contoso.com' }

        foreach ($attempt in 1..6)
        {
            $instance.GetForExport(@{ Identity = 'Room1@contoso.com'; AutomateProcessing = 'Invalid' }) | Should -BeNullOrEmpty
        }
        $Global:M365DSCExportInstanceErrors.Count | Should -Be 6
        $Global:M365DSCTestTransientErrors = $null
    }

    It 'Clears the failure message of the previous instance' {
        $Global:M365DSCExportInstanceFailureMessage = 'Previous failure'
        $instance = New-M365DSCResourceInstance -ResourceName 'EXOCalendarProcessing' -Property @{ Identity = 'Room1@contoso.com' }

        { $instance.GetForExport(@{ Identity = 'Room1@contoso.com'; AutomateProcessing = 'Invalid' }) } | Should -Not -Throw
        $Global:M365DSCExportInstanceFailureMessage | Should -Not -Be 'Previous failure'
    }
}

Describe 'Export of a skipped instance' {
    AfterEach {
        $Global:M365DSCExportInstanceFailureMessage = $null
        $Global:M365DSCTestHostOutput = $null
    }

    It 'Write-M365DSCHost replaces the <Mark> mark with the failure message and clears it' -ForEach @(
        @{ Mark = 'GreenCheckMark' }
        @{ Mark = 'RedX' }
    ) {
        $Global:M365DSCTestHostOutput = @()
        Mock -CommandName Write-Host -ModuleName 'M365DSCHostOutput' -MockWith { $Global:M365DSCTestHostOutput += [System.String]$Object }
        Mock -CommandName Write-Verbose -ModuleName 'M365DSCHostOutput' -MockWith { $Global:M365DSCTestHostOutput += $Message }
        $Global:M365DSCExportInstanceFailureMessage = 'Simulated failure'

        Write-M365DSCHost -Message (Get-Variable -Name "M365DSCEmoji$Mark" -Scope Global -ValueOnly) -CommitWrite

        $Global:M365DSCExportInstanceFailureMessage | Should -BeNullOrEmpty
        ($Global:M365DSCTestHostOutput -join '') | Should -BeLike "$($Global:M365DSCEmojiRedX)*Simulated failure"
    }

    It 'Write-M365DSCHost keeps the check mark without a failure message' {
        $Global:M365DSCTestHostOutput = @()
        Mock -CommandName Write-Host -ModuleName 'M365DSCHostOutput' -MockWith { $Global:M365DSCTestHostOutput += [System.String]$Object }
        Mock -CommandName Write-Verbose -ModuleName 'M365DSCHostOutput' -MockWith { $Global:M365DSCTestHostOutput += $Message }

        Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite

        ($Global:M365DSCTestHostOutput -join '') | Should -Be $Global:M365DSCEmojiGreenCheckMark
    }
}

Describe 'M365DSCResourceBase SkipExport' {
    BeforeEach {
        $Global:M365DSCExportResourceSkipMessage = $null
    }

    AfterAll {
        $Global:M365DSCExportResourceSkipMessage = $null
    }

    It 'Records the exception message of an error record' {
        $instance = New-M365DSCResourceInstance -ResourceName 'EXOCalendarProcessing' -Property @{ Identity = 'Room1@contoso.com' }
        $errorRecord = [System.Management.Automation.ErrorRecord]::new(
            [System.Exception]::new('Insufficient privileges to complete the operation.'),
            'Forbidden',
            [System.Management.Automation.ErrorCategory]::PermissionDenied,
            $null)

        $instance.SkipExport($errorRecord)

        $Global:M365DSCExportResourceSkipMessage | Should -Be 'Insufficient privileges to complete the operation.'
    }

    It 'Records a message' {
        $instance = New-M365DSCResourceInstance -ResourceName 'EXOCalendarProcessing' -Property @{ Identity = 'Room1@contoso.com' }

        $instance.SkipExport('The current tenant is not registered for this feature.')

        $Global:M365DSCExportResourceSkipMessage | Should -Be 'The current tenant is not registered for this feature.'
    }
}

Describe 'M365DSCIntuneResourceBase Export' {
    BeforeAll {
        Mock -CommandName New-M365DSCConnection -ModuleName '_Shared' -MockWith { return 'Credentials' }
        Mock -CommandName Confirm-M365DSCDependencies -ModuleName '_Shared' -MockWith { }
        Mock -CommandName Add-M365DSCTelemetryEvent -ModuleName '_Shared' -MockWith { }
        Mock -CommandName New-M365DSCLogEntry -ModuleName '_Shared' -MockWith { }
        Mock -CommandName Write-M365DSCHost -ModuleName '_Shared' -MockWith { }
    }

    BeforeEach {
        $Global:M365DSCExportResourceSkipMessage = $null
        $instance = New-M365DSCResourceInstance -ResourceName 'IntuneAntivirusPolicyLinux' -Property @{ DisplayName = 'Policy' }
    }

    AfterAll {
        $Global:M365DSCExportResourceSkipMessage = $null
    }

    It 'Combines the filter of the user with the filter of the resource' {
        $instance.GetMergedFilter("isof('type')") | Should -Be "isof('type')"

        $instance.Filter = "name eq 'a' or name eq 'b'"
        $instance.GetMergedFilter("isof('type')") | Should -Be "(name eq 'a' or name eq 'b') and (isof('type'))"
    }

    It 'Skips the export when the tenant is not registered for Intune' {
        Mock -CommandName Get-M365DSCExportCachedConfigurationPolicies -ModuleName '_Shared' -MockWith { throw 'Request not applicable to target tenant.' }

        $instance.Export() | Should -BeNullOrEmpty
        $Global:M365DSCExportResourceSkipMessage | Should -Be 'Request not applicable to target tenant.'

        Mock -CommandName Get-M365DSCExportCachedConfigurationPolicies -ModuleName '_Shared' -MockWith {
            $exception = [System.Exception]::new('Permission denied.')
            $exception | Add-Member -NotePropertyName StatusCode -NotePropertyValue 401
            throw $exception
        }

        $instance.Export() | Should -BeNullOrEmpty
        $Global:M365DSCExportResourceSkipMessage | Should -Be 'Permission denied.'
    }

    It 'Throws every other error' {
        Mock -CommandName Get-M365DSCExportCachedConfigurationPolicies -ModuleName '_Shared' -MockWith { throw 'Service unavailable. Request id 84013.' }

        { $instance.Export() } | Should -Throw -ExpectedMessage 'Service unavailable. Request id 84013.'
        $Global:M365DSCExportResourceSkipMessage | Should -BeNullOrEmpty
        Should -Invoke -CommandName New-M365DSCLogEntry -ModuleName '_Shared' -Exactly 1
    }
}
