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
    -DscResource 'IntuneSecurityBaselineLocalAIAgentOpenClaw' -GenericStubModule $GenericStubPath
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

            Mock -CommandName New-MgBetaDeviceManagementConfigurationPolicy -MockWith {
            }

            Mock -CommandName Update-IntuneDeviceConfigurationPolicy -MockWith {
            }

            Mock -CommandName Remove-MgBetaDeviceManagementConfigurationPolicy -MockWith {
            }

            Mock -CommandName Get-MgBetaDeviceManagementConfigurationPolicy -MockWith {
                return @{
                    Id              = 'FakeStringValue'
                    Name            = 'FakeStringValue'
                    Description     = 'FakeStringValue'
                    RoleScopeTagIds = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    settings        = @()
                }
            }

            Invoke-Command -ScriptBlock $Global:DscHelper.InitializeRoleScopeTagCache

            Mock -CommandName Get-MgBetaDeviceManagementConfigurationPolicySetting -MockWith {
                return @{ Id = '0' }
            }

            Mock -CommandName Export-IntuneSettingCatalogPolicySettings -MockWith {
                return @{
                    AllowWSL         = 0
                    AllowWSL1        = 0
                    FirewallRuleName = @(
                        @{
                            Enabled                      = 0
                            Name                         = 'FakeStringValue'
                            InterfaceTypes               = 'RemoteAccess'
                            FilePath                     = 'FakeStringValue'
                            RemotePortRanges             = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                            EdgeTraversal                = 0
                            LocalUserAuthorizedList      = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                            Profiles                     = 1
                            PackageFamilyName            = 'FakeStringValue'
                            PolicyAppId                  = 'FakeStringValue'
                            Description                  = 'FakeStringValue'
                            LocalAddressRanges           = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                            LocalPortRanges              = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                            Type                         = 0
                            Protocol                     = 0
                            Direction                    = 'IN'
                            IcmpTypesAndCodes            = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                            ServiceName                  = 'FakeStringValue'
                            RemoteAddressRanges          = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                            RemoteAddressDynamicKeywords = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                        }
                    )
                }
            }

            Mock -CommandName Get-IntuneSettingCatalogPolicySetting -MockWith {
                return @()
            }

            Mock -CommandName Get-M365DSCExportCachedConfigurationPolicies -ModuleName '_Shared' -MockWith {
                return Get-MgBetaDeviceManagementConfigurationPolicy
            }

            Mock -CommandName Get-MgBetaDeviceManagementConfigurationPolicyAssignment -MockWith {
            }

            Mock -CommandName Update-DeviceConfigurationPolicyAssignment -MockWith {
            }

            Mock -CommandName Write-M365DSCHost -MockWith {
            }

            Mock -CommandName Save-M365DSCPartialExport -ModuleName '_Shared' -MockWith {
            }

            Mock -CommandName Update-M365DSCExportAuthenticationResults -MockWith {
                return @{}
            }

            Mock -CommandName Get-M365DSCExportContentForResource -ModuleName '_Shared' -MockWith {
                return "IntuneSecurityBaselineLocalAIAgentOpenClaw 'TestInstance' {}`r`n"
            }

            $Script:exportedInstance = $null
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The instance should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    AllowWSL         = 0
                    AllowWSL1        = 0
                    Description      = 'FakeStringValue'
                    DisplayName      = 'FakeStringValue'
                    FirewallRuleName = @{
                        Description                  = 'FakeStringValue'
                        Direction                    = 'IN'
                        EdgeTraversal                = 0
                        Enabled                      = 0
                        FilePath                     = 'FakeStringValue'
                        IcmpTypesAndCodes            = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                        InterfaceTypes               = 'RemoteAccess'
                        LocalAddressRanges           = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                        LocalPortRanges              = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                        LocalUserAuthorizedList      = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                        Name                         = 'FakeStringValue'
                        PackageFamilyName            = 'FakeStringValue'
                        PolicyAppId                  = 'FakeStringValue'
                        Profiles                     = 1
                        Protocol                     = 0
                        RemoteAddressDynamicKeywords = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                        RemoteAddressRanges          = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                        RemotePortRanges             = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                        ServiceName                  = 'FakeStringValue'
                        Type                         = 0
                    }
                    Id               = 'FakeStringValue'
                    RoleScopeTagIds  = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    Ensure           = 'Present'
                    Credential       = $Credential
                }

                Mock -CommandName Get-MgBetaDeviceManagementConfigurationPolicy -MockWith {
                    return $null
                }
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneSecurityBaselineLocalAIAgentOpenClaw' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementConfigurationPolicy'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneSecurityBaselineLocalAIAgentOpenClaw' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneSecurityBaselineLocalAIAgentOpenClaw' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgBetaDeviceManagementConfigurationPolicy' -Exactly 1
            }
        }

        Context -Name 'The instance exists but it SHOULD NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName = 'FakeStringValue'
                    Ensure      = 'Absent'
                    Credential  = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneSecurityBaselineLocalAIAgentOpenClaw' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementConfigurationPolicy'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneSecurityBaselineLocalAIAgentOpenClaw' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneSecurityBaselineLocalAIAgentOpenClaw' -Property $testParams).Set()
                Should -Invoke -CommandName 'Remove-MgBetaDeviceManagementConfigurationPolicy' -Exactly 1
            }
        }

        Context -Name 'The instance exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    AllowWSL         = 0
                    AllowWSL1        = 0
                    Description      = 'FakeStringValue'
                    DisplayName      = 'FakeStringValue'
                    FirewallRuleName = @{
                        Description                  = 'FakeStringValue'
                        Direction                    = 'IN'
                        EdgeTraversal                = 0
                        Enabled                      = 0
                        FilePath                     = 'FakeStringValue'
                        IcmpTypesAndCodes            = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                        InterfaceTypes               = 'RemoteAccess'
                        LocalAddressRanges           = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                        LocalPortRanges              = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                        LocalUserAuthorizedList      = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                        Name                         = 'FakeStringValue'
                        PackageFamilyName            = 'FakeStringValue'
                        PolicyAppId                  = 'FakeStringValue'
                        Profiles                     = 1
                        Protocol                     = 0
                        RemoteAddressDynamicKeywords = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                        RemoteAddressRanges          = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                        RemotePortRanges             = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                        ServiceName                  = 'FakeStringValue'
                        Type                         = 0
                    }
                    Id               = 'FakeStringValue'
                    RoleScopeTagIds  = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    Ensure           = 'Present'
                    Credential       = $Credential
                }
            }

            It 'Should return the expected values from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'IntuneSecurityBaselineLocalAIAgentOpenClaw' -Property $testParams).Get().ToHashtable()
                $result.Ensure | Should -Be 'Present'
                $result.AllowWSL | Should -Be 0
                $result.AllowWSL1 | Should -Be 0
                $result.Description | Should -Be 'FakeStringValue'
                $result.DisplayName | Should -Be 'FakeStringValue'
                $result.Id | Should -Be 'FakeStringValue'
                $result.RoleScopeTagIds | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementConfigurationPolicy'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneSecurityBaselineLocalAIAgentOpenClaw' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The instance exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    AllowWSL         = 0
                    AllowWSL1        = 0
                    Description      = 'FakeStringValueDrift' # Updated property
                    DisplayName      = 'FakeStringValue'
                    FirewallRuleName = @{
                        Description                  = 'FakeStringValue'
                        Direction                    = 'IN'
                        EdgeTraversal                = 0
                        Enabled                      = 0
                        FilePath                     = 'FakeStringValue'
                        IcmpTypesAndCodes            = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                        InterfaceTypes               = 'RemoteAccess'
                        LocalAddressRanges           = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                        LocalPortRanges              = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                        LocalUserAuthorizedList      = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                        Name                         = 'FakeStringValue'
                        PackageFamilyName            = 'FakeStringValue'
                        PolicyAppId                  = 'FakeStringValue'
                        Profiles                     = 1
                        Protocol                     = 0
                        RemoteAddressDynamicKeywords = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                        RemoteAddressRanges          = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                        RemotePortRanges             = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                        ServiceName                  = 'FakeStringValue'
                        Type                         = 0
                    }
                    Id               = 'FakeStringValue'
                    RoleScopeTagIds  = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    Ensure           = 'Present'
                    Credential       = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneSecurityBaselineLocalAIAgentOpenClaw' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementConfigurationPolicy'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneSecurityBaselineLocalAIAgentOpenClaw' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneSecurityBaselineLocalAIAgentOpenClaw' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-IntuneDeviceConfigurationPolicy' -Exactly 1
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'IntuneSecurityBaselineLocalAIAgentOpenClaw' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementConfigurationPolicy'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
