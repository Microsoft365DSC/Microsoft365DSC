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
    -DscResource 'AADRoleManagementAlertConfiguration' -GenericStubModule $GenericStubPath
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

            Mock -CommandName Update-MgBetaIdentityGovernanceRoleManagementAlertConfiguration -MockWith {
            }

            Mock -CommandName Get-MgBetaIdentityGovernanceRoleManagementAlertConfiguration -MockWith {
                return @(
                    @{
                        Id                                          = 'DirectoryRole_12345678-1234-1234-1234-123456789012_TooManyGlobalAdminsAssignedToTenantAlert'
                        IsEnabled                                   = $true
                        '@odata.type'                               = '#microsoft.graph.tooManyGlobalAdminsAssignedToTenantAlertConfiguration'
                        globalAdminCountThreshold                   = 3
                        percentageOfGlobalAdminsOutOfRolesThreshold = 10
                    },
                    @{
                        Id                                   = 'DirectoryRole_12345678-1234-1234-1234-123456789012_SequentialActivationRenewalsAlert'
                        IsEnabled                            = $true
                        '@odata.type'                        = '#microsoft.graph.sequentialActivationRenewalsAlertConfiguration'
                        sequentialActivationCounterThreshold = 3
                        timeIntervalBetweenActivations       = 'P1DT2H'
                    }
                )
            }

            Mock -CommandName Write-M365DSCHost -MockWith {
            }

            Mock -CommandName Save-M365DSCPartialExport -MockWith {
            }

            Mock -CommandName Update-M365DSCExportAuthenticationResults -MockWith {
                return @{}
            }

            Mock -CommandName Get-M365DSCExportContentForResource -MockWith {
                return "AADRoleManagementAlertConfiguration 'TestInstance' {}`r`n"
            }

            $Script:exportedInstance = $null
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The alert does not exist in the tenant' -Fixture {
            BeforeAll {
                $testParams = @{
                    AlertName  = 'StaleSignInAlert'
                    IsEnabled  = $true
                    Duration   = 'P30D'
                    Credential = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADRoleManagementAlertConfiguration' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should throw from the Set method' {
                { (New-M365DSCResourceInstance -ResourceName 'AADRoleManagementAlertConfiguration' -Property $testParams).Set() } | Should -Throw '*does not exist*'
            }
        }

        Context -Name 'The alert is already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    AlertName                                   = 'TooManyGlobalAdminsAssignedToTenantAlert'
                    IsEnabled                                   = $true
                    GlobalAdminCountThreshold                   = 3
                    PercentageOfGlobalAdminsOutOfRolesThreshold = 10
                    Credential                                  = $Credential
                }
            }

            It 'Should return the expected values from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'AADRoleManagementAlertConfiguration' -Property $testParams).Get().ToHashtable()
                $result.AlertName | Should -Be 'TooManyGlobalAdminsAssignedToTenantAlert'
                $result.IsEnabled | Should -Be $true
                $result.GlobalAdminCountThreshold | Should -Be 3
                $result.PercentageOfGlobalAdminsOutOfRolesThreshold | Should -Be 10
                $result.Duration | Should -BeNullOrEmpty
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADRoleManagementAlertConfiguration' -Property $testParams).Test() | Should -Be $true
            }

            It 'Should treat equal durations as the same value' {
                $durationParams = @{
                    AlertName                            = 'SequentialActivationRenewalsAlert'
                    SequentialActivationCounterThreshold = 3
                    TimeIntervalBetweenActivations       = 'PT26H'
                    Credential                           = $Credential
                }
                (New-M365DSCResourceInstance -ResourceName 'AADRoleManagementAlertConfiguration' -Property $durationParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The alert is NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    AlertName                 = 'TooManyGlobalAdminsAssignedToTenantAlert'
                    IsEnabled                 = $false # Updated property
                    GlobalAdminCountThreshold = 5 # Updated property
                    Credential                = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADRoleManagementAlertConfiguration' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the alert from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADRoleManagementAlertConfiguration' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaIdentityGovernanceRoleManagementAlertConfiguration' -Exactly 1 -ParameterFilter {
                    $UnifiedRoleManagementAlertConfigurationId -eq 'DirectoryRole_12345678-1234-1234-1234-123456789012_TooManyGlobalAdminsAssignedToTenantAlert' -and
                    $BodyParameter.'@odata.type' -eq '#microsoft.graph.tooManyGlobalAdminsAssignedToTenantAlertConfiguration' -and
                    $BodyParameter.isEnabled -eq $false -and
                    $BodyParameter.globalAdminCountThreshold -eq 5 -and
                    -not $BodyParameter.ContainsKey('alertName')
                }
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

            It 'Should reverse engineer resource from the Export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AADRoleManagementAlertConfiguration' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-MgBetaIdentityGovernanceRoleManagementAlertConfiguration'
                Should -Invoke -CommandName 'Get-M365DSCExportContentForResource' -Exactly 2
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
