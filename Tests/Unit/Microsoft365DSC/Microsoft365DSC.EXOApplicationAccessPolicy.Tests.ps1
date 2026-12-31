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
    -DscResource 'EXOApplicationAccessPolicy' -GenericStubModule $GenericStubPath
Describe -Name $Global:DscHelper.DescribeHeader -Fixture {
    InModuleScope -ModuleName $Global:DscHelper.ModuleName -ScriptBlock {
        Invoke-Command -ScriptBlock $Global:DscHelper.InitializeScript -NoNewScope

        BeforeAll {
            $Script:ExportMode = $false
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

            Mock -CommandName New-ApplicationAccessPolicy -MockWith {
            }

            Mock -CommandName Remove-ApplicationAccessPolicy -MockWith {
            }

            Mock -CommandName Set-ApplicationAccessPolicy -MockWith {
            }

            Mock -CommandName Get-ApplicationAccessPolicy -MockWith {
                return @(@{
                    Identity      = 'ApplicationAccessPolicy1'
                    AccessRight   = 'DenyAccess'
                    AppID         = '3dbc2ae1-7198-45ed-9f9f-d86ba3ec35b5'
                    ScopeIdentity = 'Engineering Staff'
                    Description   = 'Engineering Group Policy'
                })
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }
            $Script:exportedInstances =$null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'Application Access Policy should exist. Application Access Policy is missing. Test should fail.' -Fixture {
            BeforeAll {
                $testParams = @{
                    Identity           = 'ApplicationAccessPolicy1'
                    AccessRight        = 'DenyAccess'
                    AppID              = '3dbc2ae1-7198-45ed-9f9f-d86ba3ec35b5'
                    PolicyScopeGroupId = 'Engineering Staff'
                    Description        = 'Engineering Group Policy'
                    Ensure             = 'Present'
                    Credential         = $Credential
                }

                Mock -CommandName Get-ApplicationAccessPolicy -MockWith {
                    return $null
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOApplicationAccessPolicy' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should call the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOApplicationAccessPolicy' -Property $testParams).Set()
                Should -Invoke -CommandName New-ApplicationAccessPolicy -Exactly 1
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'EXOApplicationAccessPolicy' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
            }
        }

        Context -Name 'Application Access Policy should not exist. Tenant has no Application Access Policy. Test should pass.' -Fixture {
            BeforeAll {
                $testParams = @{
                    Identity   = 'ApplicationAccessPolicy1'
                    Ensure     = 'Absent'
                    Credential = $Credential
                }

                Mock -CommandName Get-ApplicationAccessPolicy -ParameterFilter { $PesterBoundParameters.ContainsKey('Identity') } -MockWith {
                    return $null
                }

                Mock -CommandName Get-ApplicationAccessPolicy -ParameterFilter { -not $PesterBoundParameters.ContainsKey('Identity') } -MockWith {
                    throw "||The operation couldn't be performed because object 'OU=contoso.onmicrosoft.com\*' couldn't be found."
                }

                Mock -CommandName Get-Group -MockWith {
                    return @(@{ WindowsEmailAddress = 'group1@contoso.com' }, @{ WindowsEmailAddress = 'group2@contoso.com' })
                }
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'EXOApplicationAccessPolicy' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
                Should -Invoke -CommandName Get-Group -Exactly 0
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOApplicationAccessPolicy' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'Application Access Policy should exist. Application Access Policy exists. Test should pass.' -Fixture {
            BeforeAll {
                $testParams = @{
                    Identity           = 'ApplicationAccessPolicy1'
                    AccessRight        = 'DenyAccess'
                    AppID              = '3dbc2ae1-7198-45ed-9f9f-d86ba3ec35b5'
                    PolicyScopeGroupId = 'Engineering Staff'
                    Description        = 'Engineering Group Policy'
                    Ensure             = 'Present'
                    Credential         = $Credential
                }

                Mock -CommandName Get-ApplicationAccessPolicy -ParameterFilter { $Identity -eq 'OtherTenantPolicy' } -MockWith {
                    return $null
                }

                Mock -CommandName Get-Group -ParameterFilter { $Identity -eq 'engineering@contoso.com' } -MockWith {
                    return @{
                        Identity            = 'Engineering Staff'
                        WindowsEmailAddress = 'engineering@contoso.com'
                    }
                }
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOApplicationAccessPolicy' -Property $testParams).Test() | Should -Be $true

                $testParams.PolicyScopeGroupId = 'engineering@contoso.com'
                (New-M365DSCResourceInstance -ResourceName 'EXOApplicationAccessPolicy' -Property $testParams).Test() | Should -Be $true

                $testParams.Identity = 'OtherTenantPolicy'
                (New-M365DSCResourceInstance -ResourceName 'EXOApplicationAccessPolicy' -Property $testParams).Test() | Should -Be $true
            }

            It 'Should return Present from the Get Method' {
                ((New-M365DSCResourceInstance -ResourceName 'EXOApplicationAccessPolicy' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }
        }

        Context -Name 'Application Access Policy should exist. Application Access Policy exists, PolicyScopeGroupId mismatch. Test should fail.' -Fixture {
            BeforeAll {
                $testParams = @{
                    Identity           = 'ApplicationAccessPolicy1'
                    AccessRight        = 'DenyAccess'
                    AppID              = '3dbc2ae1-7198-45ed-9f9f-d86ba3ec35b5'
                    PolicyScopeGroupId = 'Finance Team' # Drift
                    Description        = 'Engineering Group Policy'
                    Ensure             = 'Present'
                    Credential         = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOApplicationAccessPolicy' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should call the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOApplicationAccessPolicy' -Property $testParams).Set()
                Should -Invoke -CommandName Remove-ApplicationAccessPolicy -Exactly 1
                Should -Invoke -CommandName New-ApplicationAccessPolicy -Exactly 1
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

            It 'Should Reverse Engineer resource from the Export method when single' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'EXOApplicationAccessPolicy' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
