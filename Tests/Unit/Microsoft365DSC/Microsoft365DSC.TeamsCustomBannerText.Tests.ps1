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
    -DscResource 'TeamsCustomBannerText' -GenericStubModule $GenericStubPath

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

            Mock -CommandName Get-CsTeamsCustomBannerText -MockWith {
                return @{
                    Id          = '6b1a9c5e-4b1d-4f2a-9c3e-1a2b3c4d5e01'
                    Identity    = 'Global/6b1a9c5e-4b1d-4f2a-9c3e-1a2b3c4d5e01'
                    Description = 'Banner for the compliance recording policy'
                    Text        = 'This call is recorded for compliance purposes.'
                }
            }

            Mock -CommandName Set-CsTeamsCustomBannerText -MockWith {
            }

            Mock -CommandName New-CsTeamsCustomBannerText -MockWith {
            }

            Mock -CommandName Remove-CsTeamsCustomBannerText -MockWith {
            }

            Mock -CommandName Write-M365DSCHost -MockWith {
            }
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        Context -Name 'When the instance does not exist but should' -Fixture {
            BeforeAll {
                $testParams = @{
                    Id          = '6b1a9c5e-4b1d-4f2a-9c3e-1a2b3c4d5e01'
                    Description = 'Banner for the compliance recording policy'
                    Text        = 'This call is recorded for compliance purposes.'
                    Ensure      = 'Present'
                    Credential  = $Credential
                }

                Mock -CommandName Get-CsTeamsCustomBannerText -MockWith {
                    return $null
                }
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'TeamsCustomBannerText' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsCustomBannerText' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsCustomBannerText' -Property $testParams).Set()
                Should -Invoke -CommandName New-CsTeamsCustomBannerText -Exactly 1
            }
        }

        Context -Name 'When the instance exists and is not in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Id          = '6b1a9c5e-4b1d-4f2a-9c3e-1a2b3c4d5e01'
                    Description = 'Banner for the compliance recording policy drift' # Drift
                    Text        = 'This call is recorded for compliance purposes.'
                    Ensure      = 'Present'
                    Credential  = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'TeamsCustomBannerText' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsCustomBannerText' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsCustomBannerText' -Property $testParams).Set()
                Should -Invoke -CommandName Set-CsTeamsCustomBannerText -Exactly 1
            }
        }

        Context -Name 'When the instance exists and is in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Id          = '6b1a9c5e-4b1d-4f2a-9c3e-1a2b3c4d5e01'
                    Description = 'Banner for the compliance recording policy'
                    Text        = 'This call is recorded for compliance purposes.'
                    Ensure      = 'Present'
                    Credential  = $Credential
                }
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsCustomBannerText' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'When the instance exists but should not' -Fixture {
            BeforeAll {
                $testParams = @{
                    Id          = '6b1a9c5e-4b1d-4f2a-9c3e-1a2b3c4d5e01'
                    Description = 'Banner for the compliance recording policy'
                    Text        = 'This call is recorded for compliance purposes.'
                    Ensure      = 'Absent'
                    Credential  = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsCustomBannerText' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsCustomBannerText' -Property $testParams).Set()
                Should -Invoke -CommandName Remove-CsTeamsCustomBannerText -Exactly 1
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'TeamsCustomBannerText' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
