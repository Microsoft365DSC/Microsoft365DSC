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
    -DscResource 'AADOnPremisesDirectorySynchronization' -GenericStubModule $GenericStubPath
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

            Mock -CommandName Update-MgBetaDirectoryOnPremiseSynchronization -MockWith {
            }

            Mock -CommandName Get-MgBetaDirectoryOnPremiseSynchronization -MockWith {
                return @{
                    Features = @{
                        allowOnPremUpdateOfOnPremisesObjectIdentifierEnabled = $true
                        blockCloudObjectTakeoverThroughHardMatchEnabled      = $true
                        blockSoftMatchEnabled                                = $true
                        bypassDirSyncOverridesEnabled                        = $true
                        cloudPasswordPolicyForPasswordSyncedUsersEnabled     = $true
                        groupWriteBackEnabled                                = $true
                        passwordSyncEnabled                                  = $true
                        quarantineUponProxyAddressesConflictEnabled          = $true
                        quarantineUponUpnConflictEnabled                     = $true
                        softMatchOnUpnEnabled                                = $true
                        synchronizeUpnForManagedUsersEnabled                 = $true
                        unifiedGroupWritebackEnabled                         = $true
                        userForcePasswordChangeOnLogonEnabled                = $true
                        passwordWritebackEnabled                             = $false
                    }
                    Id       = 'FakeStringValue'
                }
            }


            Mock -CommandName Write-M365DSCHost -MockWith {
            }

            Mock -CommandName Save-M365DSCPartialExport -MockWith {
            }

            Mock -CommandName Update-M365DSCExportAuthenticationResults -MockWith {
                return @{}
            }

            Mock -CommandName Get-M365DSCExportContentForResource -MockWith {
                return "AADOnPremisesDirectorySynchronization 'TestInstance' {}`r`n"
            }

            $Script:exportedInstance = $null
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The instance exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    IsSingleInstance = 'Yes'
                    Features         = @{
                        AllowOnPremUpdateOfOnPremisesObjectIdentifierEnabled = $true
                        BlockCloudObjectTakeoverThroughHardMatchEnabled      = $true
                        BlockSoftMatchEnabled                                = $true
                        BypassDirSyncOverridesEnabled                        = $true
                        CloudPasswordPolicyForPasswordSyncedUsersEnabled     = $true
                        GroupWriteBackEnabled                                = $true
                        PasswordSyncEnabled                                  = $true
                        QuarantineUponProxyAddressesConflictEnabled          = $true
                        QuarantineUponUpnConflictEnabled                     = $true
                        SoftMatchOnUpnEnabled                                = $true
                        SynchronizeUpnForManagedUsersEnabled                 = $true
                        UnifiedGroupWritebackEnabled                         = $true
                        UserForcePasswordChangeOnLogonEnabled                = $true
                    }
                    Credential       = $Credential
                }
            }

            It 'Should return the expected values from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'AADOnPremisesDirectorySynchronization' -Property $testParams).Get().ToHashtable()
                $result.IsSingleInstance | Should -Be 'Yes'
                $result.Features.BlockSoftMatchEnabled | Should -Be $true
                Should -Invoke -CommandName 'Get-MgBetaDirectoryOnPremiseSynchronization'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADOnPremisesDirectorySynchronization' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The instance exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    IsSingleInstance = 'Yes'
                    Features         = @{
                        BlockSoftMatchEnabled = $false # Updated property
                    }
                    Credential       = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADOnPremisesDirectorySynchronization' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADOnPremisesDirectorySynchronization' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaDirectoryOnPremiseSynchronization' -Exactly 1 -ParameterFilter {
                    $OnPremisesDirectorySynchronizationId -eq 'FakeStringValue' -and
                    $BodyParameter.Features.Count -eq 1 -and
                    $BodyParameter.Features.BlockSoftMatchEnabled -eq $false
                }
            }
        }

        Context -Name 'The tenant has no directory synchronization' -Fixture {
            BeforeAll {
                $testParams = @{
                    IsSingleInstance = 'Yes'
                    Features         = @{
                        BlockSoftMatchEnabled = $true
                    }
                    Credential       = $Credential
                }

                Mock -CommandName Get-MgBetaDirectoryOnPremiseSynchronization -MockWith {
                    return $null
                }
            }

            It 'Should return no features from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'AADOnPremisesDirectorySynchronization' -Property $testParams).Get().Features | Should -BeNullOrEmpty
            }

            It 'Should throw from the Set method and not update' {
                { (New-M365DSCResourceInstance -ResourceName 'AADOnPremisesDirectorySynchronization' -Property $testParams).Set() } | Should -Throw -ExpectedMessage '*no Entra ID On-Premises Directory Synchronization*'
                Should -Invoke -CommandName 'Update-MgBetaDirectoryOnPremiseSynchronization' -Exactly 0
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AADOnPremisesDirectorySynchronization' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-MgBetaDirectoryOnPremiseSynchronization'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
