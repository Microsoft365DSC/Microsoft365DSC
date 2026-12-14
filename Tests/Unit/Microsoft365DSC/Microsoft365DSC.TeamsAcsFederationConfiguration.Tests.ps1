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
    -DscResource 'TeamsAcsFederationConfiguration' -GenericStubModule $GenericStubPath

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

            Mock -CommandName Get-CsTeamsAcsFederationConfiguration -MockWith {
                return @{
                    Identity                       = 'Global'
                    AllowedAcsResources            = @('6b1a9c5e-4b1d-4f2a-9c3e-1a2b3c4d5e01')
                    EnableAcsUsers                 = $true
                    HideBannerForAllowedAcsUsers   = $false
                    LabelForAllowedAcsUsers        = 'External'
                    RequireAcsFederationForMeeting = $true
                }
            }

            Mock -CommandName Set-CsTeamsAcsFederationConfiguration -MockWith {
            }

            Mock -CommandName Write-M365DSCHost -MockWith {
            }
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        Context -Name 'When the settings are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    IsSingleInstance               = 'Yes'
                    AllowedAcsResources            = @('6b1a9c5e-4b1d-4f2a-9c3e-1a2b3c4d5e01')
                    EnableAcsUsers                 = $true
                    HideBannerForAllowedAcsUsers   = $false
                    LabelForAllowedAcsUsers        = 'External'
                    RequireAcsFederationForMeeting = $true
                    Credential                     = $Credential
                }
            }

            It 'Should return the values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'TeamsAcsFederationConfiguration' -Property $testParams).Get().ToHashtable()).AllowedAcsResources | Should -Be @('6b1a9c5e-4b1d-4f2a-9c3e-1a2b3c4d5e01')
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsAcsFederationConfiguration' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'When the settings are not in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    IsSingleInstance               = 'Yes'
                    AllowedAcsResources            = @('6b1a9c5e-4b1d-4f2a-9c3e-1a2b3c4d5e01', 'drift-value') # Drift
                    EnableAcsUsers                 = $true
                    HideBannerForAllowedAcsUsers   = $false
                    LabelForAllowedAcsUsers        = 'External'
                    RequireAcsFederationForMeeting = $true
                    Credential                     = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsAcsFederationConfiguration' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should call the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsAcsFederationConfiguration' -Property $testParams).Set()
                Should -Invoke -CommandName Set-CsTeamsAcsFederationConfiguration -Exactly 1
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'TeamsAcsFederationConfiguration' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
