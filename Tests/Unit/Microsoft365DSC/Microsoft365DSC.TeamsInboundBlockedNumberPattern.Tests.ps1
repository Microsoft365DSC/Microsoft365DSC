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
    -DscResource 'TeamsInboundBlockedNumberPattern' -GenericStubModule $GenericStubPath

Describe -Name $Global:DscHelper.DescribeHeader -Fixture {
    InModuleScope -ModuleName $Global:DscHelper.ModuleName -ScriptBlock {
        Invoke-Command -ScriptBlock $Global:DscHelper.InitializeScript -NoNewScope

        BeforeAll {
            $secpasswd = ConvertTo-SecureString ((New-Guid).ToString()) -AsPlainText -Force
            $Credential = New-Object System.Management.Automation.PSCredential ('tenantadmin@onmicrosoft.com', $secpasswd)

            $Global:PartialExportFileName = 'c:\TestPath'

            Mock -ModuleName M365DSCUtil -CommandName Confirm-M365DSCDependencies -MockWith {
            }

            Mock -CommandName Save-M365DSCPartialExport -MockWith {
            }

            Mock -CommandName New-M365DSCConnection -ModuleName '_Shared' -MockWith {
                return 'Credentials'
            }

            Mock -CommandName Get-CsInboundBlockedNumberPattern -MockWith {
                return @{
                    Identity    = 'M365DSC-TestPolicy'
                    Description = 'Block calls from known spam numbers'
                    Enabled     = $true
                    Pattern     = '^\+15550100\d{2}$'
                }
            }

            Mock -CommandName Set-CsInboundBlockedNumberPattern -MockWith {
            }

            Mock -CommandName New-CsInboundBlockedNumberPattern -MockWith {
            }

            Mock -CommandName Remove-CsInboundBlockedNumberPattern -MockWith {
            }

            Mock -CommandName Write-M365DSCHost -MockWith {
            }
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        Context -Name 'When the instance does not exist but should' -Fixture {
            BeforeAll {
                $testParams = @{
                    Identity    = 'M365DSC-TestPolicy'
                    Description = 'Block calls from known spam numbers'
                    Enabled     = $true
                    Pattern     = '^\+15550100\d{2}$'
                    Ensure      = 'Present'
                    Credential  = $Credential
                }

                Mock -CommandName Get-CsInboundBlockedNumberPattern -MockWith {
                    return $null
                }
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'TeamsInboundBlockedNumberPattern' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsInboundBlockedNumberPattern' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsInboundBlockedNumberPattern' -Property $testParams).Set()
                Should -Invoke -CommandName New-CsInboundBlockedNumberPattern -Exactly 1
            }
        }

        Context -Name 'When the instance exists and is not in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Identity    = 'M365DSC-TestPolicy'
                    Description = 'Block calls from known spam numbers drift' # Drift
                    Enabled     = $true
                    Pattern     = '^\+15550100\d{2}$'
                    Ensure      = 'Present'
                    Credential  = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'TeamsInboundBlockedNumberPattern' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsInboundBlockedNumberPattern' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsInboundBlockedNumberPattern' -Property $testParams).Set()
                Should -Invoke -CommandName Set-CsInboundBlockedNumberPattern -Exactly 1
            }
        }

        Context -Name 'When the instance exists and is in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Identity    = 'M365DSC-TestPolicy'
                    Description = 'Block calls from known spam numbers'
                    Enabled     = $true
                    Pattern     = '^\+15550100\d{2}$'
                    Ensure      = 'Present'
                    Credential  = $Credential
                }
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsInboundBlockedNumberPattern' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'When the instance exists but should not' -Fixture {
            BeforeAll {
                $testParams = @{
                    Identity    = 'M365DSC-TestPolicy'
                    Description = 'Block calls from known spam numbers'
                    Enabled     = $true
                    Pattern     = '^\+15550100\d{2}$'
                    Ensure      = 'Absent'
                    Credential  = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsInboundBlockedNumberPattern' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsInboundBlockedNumberPattern' -Property $testParams).Set()
                Should -Invoke -CommandName Remove-CsInboundBlockedNumberPattern -Exactly 1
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'TeamsInboundBlockedNumberPattern' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
