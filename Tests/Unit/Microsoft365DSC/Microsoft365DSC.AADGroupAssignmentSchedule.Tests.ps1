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
    -DscResource 'AADGroupAssignmentSchedule' -GenericStubModule $GenericStubPath
Describe -Name $Global:DscHelper.DescribeHeader -Fixture {
    InModuleScope -ModuleName $Global:DscHelper.ModuleName -ScriptBlock {
        Invoke-Command -ScriptBlock $Global:DscHelper.InitializeScript -NoNewScope
        BeforeAll {

            $secpasswd = ConvertTo-SecureString (New-Guid | Out-String) -AsPlainText -Force
            $Credential = New-Object System.Management.Automation.PSCredential ('tenantadmin@onmicrosoft.com', $secpasswd)

            Mock -ModuleName M365DSCUtil -CommandName Confirm-M365DSCDependencies -MockWith {
            }

            Mock -CommandName New-M365DSCConnection -ModuleName '_Shared' -MockWith {
                return 'Credentials'
            }

            Mock -CommandName Add-M365DSCTelemetryEvent -ModuleName '_Shared' -MockWith {
            }

            Mock -CommandName New-M365DSCLogEntry -ModuleName '_Shared' -MockWith {
            }

            Mock -CommandName Get-PSSession -MockWith {
            }

            Mock -CommandName Remove-PSSession -MockWith {
            }

            Mock -CommandName New-MgBetaIdentityGovernancePrivilegedAccessGroupAssignmentScheduleRequest -MockWith {
            }

            Mock -CommandName Stop-MgBetaIdentityGovernancePrivilegedAccessGroupAssignmentScheduleRequest -MockWith {
            }

            Mock -CommandName Get-M365DSCGroupIdByDisplayName -MockWith {
                return 'FakeGroupId'
            }

            Mock -CommandName Get-M365DSCPrincipalByName -MockWith {
                return @{
                    Id   = 'FakePrincipalId'
                    Name = 'john.smith@contoso.com'
                    Type = 'User'
                }
            }

            $schedule = @{
                accessId       = 'member'
                assignmentType = 'assigned'
                createdUsing   = 'FakeRequestId'
                group          = @{
                    displayName = 'Finance Team'
                }
                principal      = @{
                    '@odata.type'     = '#microsoft.graph.user'
                    userPrincipalName = 'john.smith@contoso.com'
                }
                principalId    = 'FakePrincipalId'
                scheduleInfo   = @{
                    startDateTime = [System.DateTime]::new(2025, 1, 23, 8, 0, 0, [System.DateTimeKind]::Utc)
                    expiration    = @{
                        endDateTime = [System.DateTime]::new(2099, 12, 23, 8, 0, 0, [System.DateTimeKind]::Utc)
                        type        = 'afterDateTime'
                    }
                }
                status         = 'Provisioned'
            }

            # Graph does not return an active assignment of a group when the filter contains the principal
            Mock -CommandName Get-MgBetaIdentityGovernancePrivilegedAccessGroupAssignmentSchedule -MockWith {
                if ($PesterBoundParameters.Filter -notlike '*principalId*')
                {
                    return $schedule
                }
            }

            Mock -CommandName Write-M365DSCHost -MockWith {
            }

            Mock -CommandName Save-M365DSCPartialExport -MockWith {
            }

            Mock -CommandName Update-M365DSCExportAuthenticationResults -MockWith {
                return @{}
            }

            Mock -CommandName Get-M365DSCExportContentForResource -ModuleName '_Shared' -MockWith {
                return "AADGroupAssignmentSchedule 'TestInstance' {}`r`n"
            }
        }

        # Test contexts
        Context -Name 'The instance should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    Principal        = 'john.smith@contoso.com'
                    AccessId         = 'member'
                    GroupDisplayName = 'Finance Team'
                    PrincipalType    = 'user'
                    ScheduleInfo     = @{
                        StartDateTime = '2025-01-23T08:00:00.0000000Z'
                        Expiration    = @{
                            EndDateTime = '2099-12-23T08:00:00.0000000Z'
                            Type        = 'afterDateTime'
                        }
                    }
                    Ensure           = 'Present'
                    Credential       = $Credential
                }

                Mock -CommandName Get-MgBetaIdentityGovernancePrivilegedAccessGroupAssignmentSchedule -MockWith {
                    return $null
                }
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADGroupAssignmentSchedule' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
                Should -Invoke -CommandName 'Get-MgBetaIdentityGovernancePrivilegedAccessGroupAssignmentSchedule'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADGroupAssignmentSchedule' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADGroupAssignmentSchedule' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgBetaIdentityGovernancePrivilegedAccessGroupAssignmentScheduleRequest' -Exactly 1 -ParameterFilter {
                    $BodyParameter.action -eq 'adminAssign' -and
                    $BodyParameter.groupId -eq 'FakeGroupId' -and
                    $BodyParameter.principalId -eq 'FakePrincipalId' -and
                    $BodyParameter.scheduleInfo.expiration.endDateTime -eq '2099-12-23T08:00:00.0000000Z'
                }
            }

            It 'Should throw from the Set method when the group does not exist' {
                Mock -CommandName Get-M365DSCGroupIdByDisplayName -MockWith {
                    return $null
                }

                { (New-M365DSCResourceInstance -ResourceName 'AADGroupAssignmentSchedule' -Property $testParams).Set() } |
                    Should -Throw -ExpectedMessage '*Could not resolve the group {Finance Team}*'
            }

            It 'Should not create a schedule that has ended' {
                $testParams.ScheduleInfo.Expiration.EndDateTime = '2025-02-01T08:00:00.0000000Z'
                $instance = New-M365DSCResourceInstance -ResourceName 'AADGroupAssignmentSchedule' -Property $testParams

                $instance.Test() | Should -Be $true
                $instance.Set()
                Should -Invoke -CommandName 'New-MgBetaIdentityGovernancePrivilegedAccessGroupAssignmentScheduleRequest' -Exactly 0
            }
        }

        Context -Name 'The instance exists but it SHOULD NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    Principal        = 'john.smith@contoso.com'
                    AccessId         = 'member'
                    GroupDisplayName = 'Finance Team'
                    Ensure           = 'Absent'
                    Credential       = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADGroupAssignmentSchedule' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaIdentityGovernancePrivilegedAccessGroupAssignmentSchedule'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADGroupAssignmentSchedule' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADGroupAssignmentSchedule' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgBetaIdentityGovernancePrivilegedAccessGroupAssignmentScheduleRequest' -Exactly 1 -ParameterFilter {
                    $BodyParameter.action -eq 'adminRemove'
                }
                Should -Invoke -CommandName 'Stop-MgBetaIdentityGovernancePrivilegedAccessGroupAssignmentScheduleRequest' -Exactly 0
            }

            It 'Should cancel the request of a schedule that has not started yet' {
                Mock -CommandName Get-MgBetaIdentityGovernancePrivilegedAccessGroupAssignmentSchedule -MockWith {
                    $pendingSchedule = $schedule.Clone()
                    $pendingSchedule.status = 'Granted'
                    return $pendingSchedule
                }

                (New-M365DSCResourceInstance -ResourceName 'AADGroupAssignmentSchedule' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgBetaIdentityGovernancePrivilegedAccessGroupAssignmentScheduleRequest' -Exactly 0
                Should -Invoke -CommandName 'Stop-MgBetaIdentityGovernancePrivilegedAccessGroupAssignmentScheduleRequest' -Exactly 1
            }
        }

        Context -Name 'The instance exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Principal        = 'john.smith@contoso.com'
                    AccessId         = 'member'
                    GroupDisplayName = 'Finance Team'
                    PrincipalType    = 'user'
                    ScheduleInfo     = @{
                        StartDateTime = '2025-01-23T08:00:00.0000000Z'
                        Expiration    = @{
                            EndDateTime = '2099-12-23T08:00:00.0000000Z'
                            Type        = 'afterDateTime'
                        }
                    }
                    Ensure           = 'Present'
                    Credential       = $Credential
                }
            }

            It 'Should return the expected values from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'AADGroupAssignmentSchedule' -Property $testParams).Get().ToHashtable()
                $result.Ensure | Should -Be 'Present'
                $result.AccessId | Should -Be 'member'
                $result.PrincipalType | Should -Be 'user'
                $result.ScheduleInfo.StartDateTime | Should -Be '2025-01-23T08:00:00.0000000Z'
                $result.ScheduleInfo.Expiration.EndDateTime | Should -Be '2099-12-23T08:00:00.0000000Z'
                $result.ScheduleInfo.Expiration.Type | Should -Be 'afterDateTime'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADGroupAssignmentSchedule' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The instance exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Principal        = 'john.smith@contoso.com'
                    AccessId         = 'member'
                    GroupDisplayName = 'Finance Team'
                    PrincipalType    = 'user'
                    ScheduleInfo     = @{
                        StartDateTime = '2025-01-23T08:00:00.0000000Z'
                        Expiration    = @{
                            EndDateTime = '2099-12-31T08:00:00.0000000Z' # Updated property
                            Type        = 'afterDateTime'
                        }
                    }
                    Ensure           = 'Present'
                    Credential       = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADGroupAssignmentSchedule' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADGroupAssignmentSchedule' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgBetaIdentityGovernancePrivilegedAccessGroupAssignmentScheduleRequest' -Exactly 1 -ParameterFilter {
                    $BodyParameter.action -eq 'adminUpdate'
                }
                Should -Invoke -CommandName 'Stop-MgBetaIdentityGovernancePrivilegedAccessGroupAssignmentScheduleRequest' -Exactly 0
            }

            It 'Should replace the request of a schedule that has not started yet' {
                Mock -CommandName Get-MgBetaIdentityGovernancePrivilegedAccessGroupAssignmentSchedule -MockWith {
                    $pendingSchedule = $schedule.Clone()
                    $pendingSchedule.status = 'Granted'
                    return $pendingSchedule
                }
                Mock -CommandName Stop-MgBetaIdentityGovernancePrivilegedAccessGroupAssignmentScheduleRequest -MockWith {
                    $Script:isRequestCanceled = $true
                }
                Mock -CommandName New-MgBetaIdentityGovernancePrivilegedAccessGroupAssignmentScheduleRequest -MockWith {
                    if (-not $Script:isRequestCanceled)
                    {
                        throw 'PendingRoleAssignmentRequest'
                    }
                }

                (New-M365DSCResourceInstance -ResourceName 'AADGroupAssignmentSchedule' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgBetaIdentityGovernancePrivilegedAccessGroupAssignmentScheduleRequest' -Exactly 1 -ParameterFilter {
                    $BodyParameter.action -eq 'adminAssign'
                }
                Should -Invoke -CommandName 'Stop-MgBetaIdentityGovernancePrivilegedAccessGroupAssignmentScheduleRequest' -Exactly 1 -ParameterFilter {
                    $PrivilegedAccessGroupAssignmentScheduleRequestId -eq 'FakeRequestId'
                }

                Mock -CommandName New-MgBetaIdentityGovernancePrivilegedAccessGroupAssignmentScheduleRequest -MockWith {
                    throw 'The end date is not allowed.'
                }
                { (New-M365DSCResourceInstance -ResourceName 'AADGroupAssignmentSchedule' -Property $testParams).Set() } |
                    Should -Throw -ExpectedMessage '*was canceled, but the new request failed: The end date is not allowed.'
            }
        }

        Context -Name 'ReverseDSC Tests' -Fixture {
            BeforeAll {
                $Global:CurrentModeIsExport = $true
                $Global:PartialExportFileName = "$(New-Guid).partial.ps1"
                $testParams = @{
                    Credential = $Credential
                }

                Mock -CommandName Get-M365DSCExportCachedCollection -MockWith {
                    return @(
                        [PSCustomObject]@{
                            Id          = 'FakeGroupId'
                            DisplayName = 'Finance Team'
                        }
                    )
                }

                Mock -CommandName Invoke-M365DSCGraphBatchRequest -MockWith {
                    $activatedSchedule = $schedule.Clone()
                    $activatedSchedule.assignmentType = 'activated'
                    return @(
                        @{
                            id   = 'FakeGroupId'
                            body = @{
                                value = @($schedule, $activatedSchedule)
                            }
                        }
                    )
                }
            }

            It 'Should reverse engineer resource from the Export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AADGroupAssignmentSchedule' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-M365DSCExportContentForResource' -ModuleName '_Shared' -Exactly 1 -ParameterFilter {
                    $Results.Principal -eq 'john.smith@contoso.com' -and $Results.GroupDisplayName -eq 'Finance Team'
                }
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
