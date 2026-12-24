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
    -DscResource 'EXOSmimeConfig' -GenericStubModule $GenericStubPath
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

            Mock -CommandName Get-PSSession -MockWith {
            }

            Mock -CommandName Remove-PSSession -MockWith {
            }

            Mock -CommandName Set-SmimeConfig -MockWith {
            }

            Mock -CommandName Get-SmimeConfig -MockWith {
                return @{
                    OWAAlwaysSign           = $false
                    OWACRLRetrievalTimeout  = 10000
                    OWAEncryptionAlgorithms = '6610'
                }
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }
        }

        # Test contexts
        Context -Name 'The settings are in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    IsSingleInstance        = 'Yes'
                    OWAAlwaysSign           = $false
                    OWACRLRetrievalTimeout  = 10000
                    OWAEncryptionAlgorithms = '6610'
                    Credential              = $Credential
                }
            }

            It 'Should return the settings from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOSmimeConfig' -Property $testParams).Get().ToHashtable().OWACRLRetrievalTimeout | Should -Be 10000
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOSmimeConfig' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The settings are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    IsSingleInstance = 'Yes'
                    OWAAlwaysSign    = $true
                    Credential       = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOSmimeConfig' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update only the specified settings from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOSmimeConfig' -Property $testParams).Set()
                Should -Invoke -CommandName 'Set-SmimeConfig' -Exactly 1 -ParameterFilter {
                    $OWAAlwaysSign -eq $true -and $null -eq $OWAEncryptionAlgorithms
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'EXOSmimeConfig' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
