[CmdletBinding()]
param(
)

$M365DSCTestFolder = Join-Path -Path $PSScriptRoot `
    -ChildPath '..\..\Unit' `
    -Resolve
$CmdletModule = (Join-Path -Path $M365DSCTestFolder `
        -ChildPath '\Stubs\Microsoft365.psm1' `
        -Resolve)
$GenericStubPath = (Join-Path -Path $M365DSCTestFolder `
        -ChildPath '\Stubs\Generic.psm1' `
        -Resolve)
Import-Module -Name (Join-Path -Path $M365DSCTestFolder `
        -ChildPath '\UnitTestHelper.psm1' `
        -Resolve)
$Global:DscHelper = New-M365DscUnitTestHelper -StubModule $CmdletModule `
    -DscResource 'AADRoleAssignmentScheduleRequest' -GenericStubModule $GenericStubPath

Describe -Name $Global:DscHelper.DescribeHeader -Fixture {
    InModuleScope -ModuleName $Global:DscHelper.ModuleName -ScriptBlock {
        Invoke-Command -ScriptBlock $Global:DscHelper.InitializeScript -NoNewScope
        BeforeAll {
            $Global:CurrentModeIsExport = $false
            $secpasswd = ConvertTo-SecureString (New-Guid | Out-String) -AsPlainText -Force
            $Credential = New-Object System.Management.Automation.PSCredential ('tenantadmin@onmicrosoft.com', $secpasswd)
            $Script:exportedInstances = $null
            $Script:ExportMode = $null
            Mock -CommandName Add-M365DSCTelemetryEvent -ModuleName '_Shared' -MockWith {
            }

            Mock -ModuleName M365DSCUtil -CommandName Confirm-M365DSCDependencies -MockWith {
            }

            Mock -CommandName New-M365DSCConnection -ModuleName '_Shared' -MockWith {
                return 'Credentials'
            }

            Mock -CommandName New-MgBetaRoleManagementDirectoryRoleAssignmentScheduleRequest -MockWith {
            }

            Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgUser -MockWith {
                return @{
                    Id = '123456'
                    UserPrincipalName = 'John.Smith@contoso.com'
                }
            }

            Mock -CommandName Get-MgBetaDirectoryObjectById -MockWith {
                return @{
                    Id = '123456'
                    '@odata.type' = '#microsoft.graph.user'
                    userPrincipalName = 'John.Smith@contoso.com'
                }
            }

            Mock -CommandName Get-MgBetaRoleManagementDirectoryRoleDefinition -MockWith {
                return @{
                    DisplayName      = 'Teams Communications Administrator'
                    Id               = '12345'
                    DirectoryScopeId = '/'
                }
            }

            Mock -CommandName Get-MgBetaRoleManagementDirectoryRoleAssignmentSchedule -MockWith {
                return @{
                    Action               = "AdminAssign";
                    Id                   = '12345-12345-12345-12345-12345'
                    DirectoryScopeId     = "/";
                    IsValidationOnly     = $False;
                    PrincipalId          = "123456";
                    RoleDefinitionId     = "12345";
                    ScheduleInfo         = @{
                        startDateTime   = [System.DateTime]::Parse('2023-09-01T02:40:44Z')
                        expiration      = @{
                            endDateTime = [System.DateTime]::Parse('2025-10-31T02:40:09Z')
                            type        = 'afterDateTime'
                        }
                    };
                }
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }
            $Script:exportedInstances =$null
            $Script:ExportMode = $false
        }
        # Test contexts
        Context -Name 'The instance should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    DirectoryScopeId     = "/";
                    Ensure               = "Present";
                    Principal            = "John.Smith@contoso.com";
                    PrincipalType        = "User"
                    RoleDefinition       = "Teams Communications Administrator";
                    ScheduleInfo         = [MSFT_AADRoleAssignmentScheduleRequestSchedule] @{
                        startDateTime   = '2023-09-01T02:40:44Z'
                        expiration = [MSFT_AADRoleAssignmentScheduleRequestScheduleExpiration] @{
                            endDateTime = '2099-10-31T02:40:09Z'
                            type        = 'afterDateTime'
                        }
                    }
                    Credential  = $Credential
                }

                Mock -CommandName Get-MgBetaRoleManagementDirectoryRoleAssignmentSchedule -MockWith {
                    return $null
                }

                $endedParams = $testParams.Clone()
                $endedParams.ScheduleInfo = [MSFT_AADRoleAssignmentScheduleRequestSchedule] @{
                    startDateTime = '2023-09-01T02:40:44Z'
                    expiration = [MSFT_AADRoleAssignmentScheduleRequestScheduleExpiration] @{
                        endDateTime = '2025-10-31T02:40:09Z'
                        type = 'afterDateTime'
                    }
                }
                $passedDurationParams = $testParams.Clone()
                $passedDurationParams.ScheduleInfo = [MSFT_AADRoleAssignmentScheduleRequestSchedule] @{
                    startDateTime = '2023-09-01T02:40:44Z'
                    expiration = [MSFT_AADRoleAssignmentScheduleRequestScheduleExpiration] @{
                        duration = 'P30D'
                        type = 'afterDuration'
                    }
                }
                $durationWithoutStartParams = $testParams.Clone()
                $durationWithoutStartParams.ScheduleInfo = [MSFT_AADRoleAssignmentScheduleRequestSchedule] @{
                    expiration = [MSFT_AADRoleAssignmentScheduleRequestScheduleExpiration] @{
                        duration = 'P30D'
                        type = 'afterDuration'
                    }
                }
            }
            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADRoleAssignmentScheduleRequest' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
            }
            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADRoleAssignmentScheduleRequest' -Property $testParams).Test() | Should -Be $false
            }
            It 'Should Create the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADRoleAssignmentScheduleRequest' -Property $testParams).Set()
                Should -Invoke -CommandName New-MgBetaRoleManagementDirectoryRoleAssignmentScheduleRequest -Exactly 1
            }
            It 'Should return true from the Test method when the schedule has ended' {
                (New-M365DSCResourceInstance -ResourceName 'AADRoleAssignmentScheduleRequest' -Property $endedParams).Test() | Should -Be $true
                (New-M365DSCResourceInstance -ResourceName 'AADRoleAssignmentScheduleRequest' -Property $passedDurationParams).Test() | Should -Be $true
            }
            It 'Should return false from the Test method for a duration without a start' {
                (New-M365DSCResourceInstance -ResourceName 'AADRoleAssignmentScheduleRequest' -Property $durationWithoutStartParams).Test() | Should -Be $false
            }
            It 'Should create the instance from the Set method for a duration without a start and no live schedule' {
                (New-M365DSCResourceInstance -ResourceName 'AADRoleAssignmentScheduleRequest' -Property $durationWithoutStartParams).Set()
                Should -Invoke -CommandName New-MgBetaRoleManagementDirectoryRoleAssignmentScheduleRequest -Exactly 1
            }
            It 'Should not create the instance from the Set method when the schedule has ended' {
                (New-M365DSCResourceInstance -ResourceName 'AADRoleAssignmentScheduleRequest' -Property $endedParams).Set()
                (New-M365DSCResourceInstance -ResourceName 'AADRoleAssignmentScheduleRequest' -Property $passedDurationParams).Set()
                Should -Invoke -CommandName New-MgBetaRoleManagementDirectoryRoleAssignmentScheduleRequest -Exactly 0
            }
        }

        Context -Name 'The instance exists but it SHOULD NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    DirectoryScopeId     = "/";
                    Ensure               = "Absent";
                    Principal            = "John.Smith@contoso.com";
                    RoleDefinition       = "Teams Communications Administrator";
                    ScheduleInfo         = [MSFT_AADRoleAssignmentScheduleRequestSchedule] @{
                        startDateTime   = '2023-09-01T02:40:44Z'
                        expiration = [MSFT_AADRoleAssignmentScheduleRequestScheduleExpiration] @{
                            endDateTime = '2025-10-31T02:40:09Z'
                            type        = 'afterDateTime'
                        }
                    }
                    Credential  = $Credential
                }
            }

            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADRoleAssignmentScheduleRequest' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADRoleAssignmentScheduleRequest' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should Remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADRoleAssignmentScheduleRequest' -Property $testParams).Set()
                Should -Invoke -CommandName New-MgBetaRoleManagementDirectoryRoleAssignmentScheduleRequest -Exactly 1
            }
        }
        Context -Name 'The instance Exists and Values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    DirectoryScopeId     = "/";
                    Ensure               = "Present";
                    PrincipalType        = "User"
                    Principal            = "John.Smith@contoso.com";
                    RoleDefinition       = "Teams Communications Administrator";
                    ScheduleInfo         = [MSFT_AADRoleAssignmentScheduleRequestSchedule] @{
                        expiration = [MSFT_AADRoleAssignmentScheduleRequestScheduleExpiration] @{
                            duration    = 'P180D'
                            type        = 'afterDuration'
                        }
                    }
                    Credential  = $Credential
                }

                Mock -CommandName Get-MgBetaRoleManagementDirectoryRoleAssignmentSchedule -MockWith {
                    $start = [System.DateTime]::UtcNow.Date.AddDays(-10)
                    return @{
                        Id               = '12345-12345-12345-12345-12345'
                        DirectoryScopeId = '/'
                        PrincipalId      = '123456'
                        RoleDefinitionId = '12345'
                        ScheduleInfo     = @{
                            startDateTime = $start
                            expiration    = @{
                                endDateTime = $start.AddDays(180)
                                type        = 'afterDateTime'
                            }
                        }
                    }
                }
            }

            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADRoleAssignmentScheduleRequest' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADRoleAssignmentScheduleRequest' -Property $testParams).Test() | Should -Be $true

                $testParams.ScheduleInfo.expiration = [MSFT_AADRoleAssignmentScheduleRequestScheduleExpiration] @{
                    endDateTime = [System.DateTime]::UtcNow.Date.AddDays(170).ToString('o')
                    type        = 'afterDateTime'
                }
                (New-M365DSCResourceInstance -ResourceName 'AADRoleAssignmentScheduleRequest' -Property $testParams).Test() | Should -Be $true
            }
        }
        Context -Name 'The instance has a duration without a start and the live schedule exists' -Fixture {
            BeforeAll {
                $testParams = @{
                    DirectoryScopeId = '/'
                    Ensure           = 'Present'
                    PrincipalType    = 'User'
                    Principal        = 'John.Smith@contoso.com'
                    RoleDefinition   = 'Teams Communications Administrator'
                    ScheduleInfo     = [MSFT_AADRoleAssignmentScheduleRequestSchedule] @{
                        expiration = [MSFT_AADRoleAssignmentScheduleRequestScheduleExpiration] @{
                            duration = 'P30D'
                            type     = 'afterDuration'
                        }
                    }
                    Credential       = $Credential
                }
                $Script:LiveScheduleStart = [System.DateTime]::UtcNow.Date
                $Script:LiveScheduleDays = 30
                Mock -CommandName Get-MgBetaRoleManagementDirectoryRoleAssignmentSchedule -MockWith {
                    return @{
                        Id               = '12345-12345-12345-12345-12345'
                        DirectoryScopeId = '/'
                        PrincipalId      = '123456'
                        RoleDefinitionId = '12345'
                        ScheduleInfo     = @{
                            startDateTime = $Script:LiveScheduleStart
                            expiration    = @{
                                endDateTime = $Script:LiveScheduleStart.AddDays($Script:LiveScheduleDays)
                                type        = 'afterDateTime'
                            }
                        }
                    }
                }
            }

            It 'Should return true from the Test method and not update from the Set method when the live end has passed' {
                $Script:LiveScheduleStart = [System.DateTime]::UtcNow.Date.AddDays(-60)
                $Script:LiveScheduleDays = 20
                (New-M365DSCResourceInstance -ResourceName 'AADRoleAssignmentScheduleRequest' -Property $testParams).Test() | Should -Be $true
                (New-M365DSCResourceInstance -ResourceName 'AADRoleAssignmentScheduleRequest' -Property $testParams).Set()
                Should -Invoke -CommandName New-MgBetaRoleManagementDirectoryRoleAssignmentScheduleRequest -Exactly 0
            }

            It 'Should compare and update the instance when the live end lies ahead' {
                $Script:LiveScheduleStart = [System.DateTime]::UtcNow.Date.AddDays(-10)
                $Script:LiveScheduleDays = 30
                $testParams.ScheduleInfo.Expiration.Duration = 'P60D'
                (New-M365DSCResourceInstance -ResourceName 'AADRoleAssignmentScheduleRequest' -Property $testParams).Test() | Should -Be $false
                (New-M365DSCResourceInstance -ResourceName 'AADRoleAssignmentScheduleRequest' -Property $testParams).Set()
                Should -Invoke -CommandName New-MgBetaRoleManagementDirectoryRoleAssignmentScheduleRequest -Exactly 1
            }
        }

        Context -Name 'The instance Exists and specified Values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    DirectoryScopeId     = "/";
                    Ensure               = "Present";
                    PrincipalType        = "User"
                    Principal            = "John.Smith@contoso.com";
                    RoleDefinition       = "Teams Communications Administrator";
                    ScheduleInfo         = [MSFT_AADRoleAssignmentScheduleRequestSchedule] @{
                        startDateTime   = '2025-09-01T02:40:44Z'
                        expiration = [MSFT_AADRoleAssignmentScheduleRequestScheduleExpiration] @{
                            endDateTime = (Get-Date).AddYears(1).ToString("yyyy-MM-ddTHH:mm:ssZ") # Drift
                            type        = 'afterDateTime'
                        }
                    }
                    Credential  = $Credential
                }
            }

            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADRoleAssignmentScheduleRequest' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADRoleAssignmentScheduleRequest' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should call the Set to Update the instance' {
                (New-M365DSCResourceInstance -ResourceName 'AADRoleAssignmentScheduleRequest' -Property $testParams).Set()
                Should -Invoke -CommandName New-MgBetaRoleManagementDirectoryRoleAssignmentScheduleRequest -Exactly 1
            }
        }
        Context -Name 'ReverseDSC Tests' -Fixture {
            BeforeAll {
                $Global:CurrentModeIsExport = $true
                $Global:PartialExportFileName = "$(New-Guid).partial.ps1"
                $testParams = @{
                    Credential = $Credential
                }
            }

            It 'Should Reverse Engineer resource from the Export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AADRoleAssignmentScheduleRequest' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -ModuleName M365DSCPrincipalUtil -CommandName Get-MgUser -Exactly 0
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
