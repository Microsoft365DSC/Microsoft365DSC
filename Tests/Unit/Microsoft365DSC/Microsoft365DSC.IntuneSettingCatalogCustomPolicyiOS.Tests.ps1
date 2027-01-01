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
    -DscResource 'IntuneSettingCatalogCustomPolicyiOS' -GenericStubModule $GenericStubPath
Describe -Name $Global:DscHelper.DescribeHeader -Fixture {
    InModuleScope -ModuleName $Global:DscHelper.ModuleName -ScriptBlock {
        Invoke-Command -ScriptBlock $Global:DscHelper.InitializeScript -NoNewScope
        BeforeAll {

            $secpasswd = ConvertTo-SecureString (New-Guid | Out-String) -AsPlainText -Force
            $Credential = New-Object System.Management.Automation.PSCredential ('tenantadmin@onmicrosoft.com', $secpasswd)

            Mock -ModuleName M365DSCUtil -CommandName Confirm-M365DSCDependencies -MockWith {
            }

            # The base class of the resource is in the module _Shared
            Mock -CommandName New-M365DSCConnection -ModuleName '_Shared' -MockWith {
                return 'Credentials'
            }

            Mock -CommandName Add-M365DSCTelemetryEvent -ModuleName '_Shared' -MockWith {
            }

            Mock -CommandName New-M365DSCLogEntry -ModuleName '_Shared' -MockWith {
            }

            Mock -CommandName New-MgBetaDeviceManagementConfigurationPolicy -ModuleName '_Shared' -MockWith {
                return @{ Id = 'NewPolicyId' }
            }

            Mock -CommandName Update-IntuneDeviceConfigurationPolicy -ModuleName '_Shared' -MockWith {
            }

            Mock -CommandName Remove-MgBetaDeviceManagementConfigurationPolicy -ModuleName '_Shared' -MockWith {
            }

            Mock -CommandName Update-DeviceConfigurationPolicyAssignment -ModuleName '_Shared' -MockWith {
            }

            Mock -CommandName Get-MgBetaDeviceManagementConfigurationPolicyAssignment -ModuleName '_Shared' -MockWith {
            }

            Mock -CommandName Get-MgBetaDeviceManagementConfigurationPolicy -ModuleName '_Shared' -MockWith {
                return @{
                    Description     = 'FakeDescription'
                    Id              = 'FakePolicyId'
                    Name            = "Policy's Name"
                    Platforms       = 'iOS'
                    RoleScopeTagIds = @('0')
                    Technologies    = 'FakeTechnology'
                    Settings        = @(
                        @{
                            Id              = '0'
                            SettingInstance = @{
                                '@odata.type'       = '#microsoft.graph.deviceManagementConfigurationChoiceSettingInstance'
                                settingDefinitionId = 'choice'
                                choiceSettingValue  = @{
                                    value    = 'choice_true'
                                    children = @()
                                }
                            }
                        }
                        @{
                            Id              = '1'
                            SettingInstance = @{
                                '@odata.type'               = '#microsoft.graph.deviceManagementConfigurationGroupSettingCollectionInstance'
                                settingDefinitionId         = 'group'
                                groupSettingCollectionValue = @(
                                    @{
                                        children = @(
                                            @{
                                                '@odata.type'       = '#microsoft.graph.deviceManagementConfigurationSimpleSettingInstance'
                                                settingDefinitionId = 'group_number'
                                                simpleSettingValue  = @{
                                                    '@odata.type' = '#microsoft.graph.deviceManagementConfigurationIntegerSettingValue'
                                                    value         = 0
                                                }
                                            }
                                            @{
                                                '@odata.type'       = '#microsoft.graph.deviceManagementConfigurationSimpleSettingInstance'
                                                settingDefinitionId = 'group_negative'
                                                simpleSettingValue  = @{
                                                    '@odata.type' = '#microsoft.graph.deviceManagementConfigurationIntegerSettingValue'
                                                    value         = -1
                                                }
                                            }
                                            @{
                                                '@odata.type'                = '#microsoft.graph.deviceManagementConfigurationSimpleSettingCollectionInstance'
                                                settingDefinitionId          = 'group_texts'
                                                simpleSettingCollectionValue = @(
                                                    @{
                                                        '@odata.type' = '#microsoft.graph.deviceManagementConfigurationStringSettingValue'
                                                        value         = '10'
                                                    }
                                                )
                                            }
                                        )
                                    }
                                )
                            }
                        }
                        @{
                            Id              = '2'
                            SettingInstance = @{
                                '@odata.type'       = '#microsoft.graph.deviceManagementConfigurationSimpleSettingInstance'
                                settingDefinitionId = 'secret'
                                simpleSettingValue  = @{
                                    '@odata.type' = '#microsoft.graph.deviceManagementConfigurationSecretSettingValue'
                                    value         = 'FakeToken'
                                    valueState    = 'encryptedValueToken'
                                }
                            }
                        }
                    )
                }
            }

            Mock -CommandName Write-M365DSCHost -ModuleName '_Shared' -MockWith {
            }

            Mock -CommandName Save-M365DSCPartialExport -ModuleName '_Shared' -MockWith {
            }

            Invoke-Command -ScriptBlock $Global:DscHelper.InitializeRoleScopeTagCache

            $desiredSettings = @(
                @{
                    SettingInstance = @{
                        odataType           = '#microsoft.graph.deviceManagementConfigurationChoiceSettingInstance'
                        SettingDefinitionId = 'choice'
                        ChoiceSettingValue  = @{
                            Value = 'choice_true'
                        }
                    }
                }
                @{
                    SettingInstance = @{
                        odataType                   = '#microsoft.graph.deviceManagementConfigurationGroupSettingCollectionInstance'
                        SettingDefinitionId         = 'group'
                        GroupSettingCollectionValue = @(
                            @{
                                Children = @(
                                    @{
                                        odataType           = '#microsoft.graph.deviceManagementConfigurationSimpleSettingInstance'
                                        SettingDefinitionId = 'group_number'
                                        SimpleSettingValue  = @{
                                            odataType = '#microsoft.graph.deviceManagementConfigurationIntegerSettingValue'
                                            IntValue  = 0
                                        }
                                    }
                                    @{
                                        odataType           = '#microsoft.graph.deviceManagementConfigurationSimpleSettingInstance'
                                        SettingDefinitionId = 'group_negative'
                                        SimpleSettingValue  = @{
                                            odataType   = '#microsoft.graph.deviceManagementConfigurationIntegerSettingValue'
                                            StringValue = '-1'
                                        }
                                    }
                                    @{
                                        odataType                    = '#microsoft.graph.deviceManagementConfigurationSimpleSettingCollectionInstance'
                                        SettingDefinitionId          = 'group_texts'
                                        SimpleSettingCollectionValue = @(
                                            @{
                                                odataType   = '#microsoft.graph.deviceManagementConfigurationStringSettingValue'
                                                StringValue = '10'
                                            }
                                        )
                                    }
                                )
                            }
                        )
                    }
                }
                @{
                    SettingInstance = @{
                        odataType           = '#microsoft.graph.deviceManagementConfigurationSimpleSettingInstance'
                        SettingDefinitionId = 'secret'
                        SimpleSettingValue  = @{
                            odataType   = '#microsoft.graph.deviceManagementConfigurationSecretSettingValue'
                            StringValue = 'FakeToken'
                            ValueState  = 'encryptedValueToken'
                        }
                    }
                }
            )
        }

        # Test contexts
        Context -Name 'The policy should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    Description = 'FakeDescription'
                    Name        = "Policy's Name"
                    Settings    = $desiredSettings
                    Ensure      = 'Present'
                    Credential  = $Credential
                }

                Mock -CommandName Get-MgBetaDeviceManagementConfigurationPolicy -ModuleName '_Shared' -MockWith {
                    return $null
                }
            }

            It 'Should return Absent from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneSettingCatalogCustomPolicyiOS' -Property $testParams).Get().Ensure | Should -Be 'Absent'
                Should -Invoke -CommandName Get-MgBetaDeviceManagementConfigurationPolicy -ModuleName '_Shared' -Exactly 1 -ParameterFilter {
                    $Filter -eq "name eq 'Policy''s Name' and platforms eq 'iOS' and templateReference/templateFamily eq 'none' and (technologies has 'mdm' or technologies has 'appleRemoteManagement')"
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneSettingCatalogCustomPolicyiOS' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the policy from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneSettingCatalogCustomPolicyiOS' -Property $testParams).Set()
                Should -Invoke -CommandName New-MgBetaDeviceManagementConfigurationPolicy -ModuleName '_Shared' -Exactly 1 -ParameterFilter {
                    $children = $BodyParameter.settings[1].settingInstance.groupSettingCollectionValue[0].children
                    $BodyParameter.platforms -eq 'iOS' -and
                    $BodyParameter.technologies -eq 'mdm,appleRemoteManagement' -and
                    $children[0].simpleSettingValue.value -eq 0 -and
                    $children[2].simpleSettingCollectionValue[0].value -eq '10'
                }
                Should -Invoke -CommandName Update-DeviceConfigurationPolicyAssignment -ModuleName '_Shared' -Exactly 1
            }
        }

        Context -Name 'The policy exists but it SHOULD NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    Id         = 'FakePolicyId'
                    Name       = "Policy's Name"
                    Ensure     = 'Absent'
                    Credential = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneSettingCatalogCustomPolicyiOS' -Property $testParams).Get().Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneSettingCatalogCustomPolicyiOS' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the policy from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneSettingCatalogCustomPolicyiOS' -Property $testParams).Set()
                Should -Invoke -CommandName Remove-MgBetaDeviceManagementConfigurationPolicy -ModuleName '_Shared' -Exactly 1 -ParameterFilter {
                    $DeviceManagementConfigurationPolicyId -eq 'FakePolicyId'
                }
            }
        }

        Context -Name 'The policy exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Description = 'FakeDescription'
                    Id          = 'FakePolicyId'
                    Name        = "Policy's Name"
                    Settings    = $desiredSettings
                    Ensure      = 'Present'
                    Credential  = $Credential
                }
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneSettingCatalogCustomPolicyiOS' -Property $testParams).Test() | Should -Be $true
            }

            It 'Should only compare a secret that is specified as a token' {
                $secretValue = $testParams.Settings[2].SettingInstance.SimpleSettingValue
                $secretValue.StringValue = 'OtherToken'
                (New-M365DSCResourceInstance -ResourceName 'IntuneSettingCatalogCustomPolicyiOS' -Property $testParams).Test() | Should -Be $false

                $secretValue.StringValue = 'PlainText'
                $secretValue.ValueState = 'notEncrypted'
                (New-M365DSCResourceInstance -ResourceName 'IntuneSettingCatalogCustomPolicyiOS' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The policy exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Description = 'FakeDescription'
                    Name        = "Policy's Name"
                    Settings    = @($desiredSettings[0])
                    Ensure      = 'Present'
                    Credential  = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneSettingCatalogCustomPolicyiOS' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the policy and keep its technologies and assignments' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneSettingCatalogCustomPolicyiOS' -Property $testParams).Set()
                Should -Invoke -CommandName Update-IntuneDeviceConfigurationPolicy -ModuleName '_Shared' -Exactly 1 -ParameterFilter {
                    $DeviceConfigurationPolicyId -eq 'FakePolicyId' -and $Technologies -eq 'FakeTechnology' -and $Settings.Count -eq 1
                }
                Should -Invoke -CommandName Update-DeviceConfigurationPolicyAssignment -ModuleName '_Shared' -Exactly 0
            }

            It 'Should keep the settings that are not specified' {
                $testParams.Remove('Settings')
                $testParams.Description = 'OtherDescription'
                (New-M365DSCResourceInstance -ResourceName 'IntuneSettingCatalogCustomPolicyiOS' -Property $testParams).Set()
                Should -Invoke -CommandName Update-IntuneDeviceConfigurationPolicy -ModuleName '_Shared' -Exactly 1 -ParameterFilter {
                    $Settings.Count -eq 3 -and $Settings[2].settingInstance.simpleSettingValue.value -eq 'FakeToken'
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

            It 'Should reverse engineer the resource from the Export method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'IntuneSettingCatalogCustomPolicyiOS' -Property $testParams).Export()
                $result | Should -Match 'IntValue = 0'
                $result | Should -Match 'StringValue = "10"'
                Should -Invoke -CommandName Get-MgBetaDeviceManagementConfigurationPolicy -ModuleName '_Shared' -Exactly 1
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
