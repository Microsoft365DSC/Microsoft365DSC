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
    -DscResource 'AADNetworkAccessThreatIntelligencePolicy' -GenericStubModule $GenericStubPath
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

            Mock -CommandName New-MgBetaNetworkAccessThreatIntelligencePolicy -MockWith {
                return @{
                    Id = 'FakeStringValue'
                }
            }

            Mock -CommandName Update-MgBetaNetworkAccessThreatIntelligencePolicy -MockWith {
            }

            Mock -CommandName Remove-MgBetaNetworkAccessThreatIntelligencePolicy -MockWith {
            }

            Mock -CommandName New-MgBetaNetworkAccessThreatIntelligencePolicyRule -MockWith {
            }

            Mock -CommandName Update-MgBetaNetworkAccessThreatIntelligencePolicyRule -MockWith {
            }

            Mock -CommandName Remove-MgBetaNetworkAccessThreatIntelligencePolicyRule -MockWith {
            }

            $policyRules = @(
                @{
                    id                 = 'rule-1'
                    name               = 'Rule 1'
                    description        = 'FakeStringValue'
                    priority           = 100
                    action             = 'block'
                    settings           = @{
                        status = 'enabled'
                    }
                    matchingConditions = @{
                        severity     = 'high'
                        destinations = @(
                            @{
                                '@odata.type' = '#microsoft.graph.networkaccess.threatIntelligenceFqdnDestination'
                                values        = @('www.contoso.com')
                            }
                        )
                    }
                }
                @{
                    id                 = 'default-rule'
                    name               = 'Default threat intel rule'
                    priority           = 65000
                    action             = 'block'
                    settings           = @{
                        status = 'enabled'
                    }
                    matchingConditions = @{
                        severity     = 'high'
                        destinations = @()
                    }
                }
            )

            Mock -CommandName Get-MgBetaNetworkAccessThreatIntelligencePolicyRule -MockWith {
                return $policyRules
            }

            Mock -CommandName Get-MgBetaNetworkAccessThreatIntelligencePolicy -MockWith {
                return @{
                    Id          = 'FakeStringValue'
                    Name        = 'FakeStringValue'
                    Description = 'FakeStringValue'
                    policyRules = $policyRules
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
                return "AADNetworkAccessThreatIntelligencePolicy 'TestInstance' {}`r`n"
            }

            $Script:exportedInstance = $null
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The instance should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name        = 'FakeStringValue'
                    Id          = 'FakeStringValue'
                    Description = 'FakeStringValue'
                    PolicyRules = @(
                        @{
                            Name               = 'Rule 1'
                            Description        = 'FakeStringValue'
                            Priority           = 100
                            Action             = 'block'
                            Settings           = @{
                                Status = 'enabled'
                            }
                            MatchingConditions = @{
                                Destinations = @(
                                    @{
                                        odataType = '#microsoft.graph.networkaccess.threatIntelligenceFqdnDestination'
                                        Values    = @('www.contoso.com')
                                    }
                                )
                            }
                        }
                    )
                    Ensure      = 'Present'
                    Credential  = $Credential
                }

                Mock -CommandName Get-MgBetaNetworkAccessThreatIntelligencePolicy -MockWith {
                    return $null
                }
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADNetworkAccessThreatIntelligencePolicy' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
                Should -Invoke -CommandName 'Get-MgBetaNetworkAccessThreatIntelligencePolicy'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADNetworkAccessThreatIntelligencePolicy' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADNetworkAccessThreatIntelligencePolicy' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgBetaNetworkAccessThreatIntelligencePolicy' -Exactly 1 -ParameterFilter {
                    $BodyParameter.settings.defaultAction -eq 'allow'
                }
            }
        }

        Context -Name 'The instance exists but it SHOULD NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name       = 'FakeStringValue'
                    Ensure     = 'Absent'
                    Credential = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADNetworkAccessThreatIntelligencePolicy' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaNetworkAccessThreatIntelligencePolicy'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADNetworkAccessThreatIntelligencePolicy' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADNetworkAccessThreatIntelligencePolicy' -Property $testParams).Set()
                Should -Invoke -CommandName 'Remove-MgBetaNetworkAccessThreatIntelligencePolicy' -Exactly 1
            }
        }

        Context -Name 'The instance exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name        = 'FakeStringValue'
                    Id          = 'FakeStringValue'
                    Description = 'FakeStringValue'
                    PolicyRules = @(
                        @{
                            Name               = 'Rule 1'
                            Description        = 'FakeStringValue'
                            Priority           = 100
                            Action             = 'block'
                            Settings           = @{
                                Status = 'enabled'
                            }
                            MatchingConditions = @{
                                Destinations = @(
                                    @{
                                        odataType = '#microsoft.graph.networkaccess.threatIntelligenceFqdnDestination'
                                        Values    = @('www.contoso.com')
                                    }
                                )
                            }
                        }
                    )
                    Ensure      = 'Present'
                    Credential  = $Credential
                }
            }

            It 'Should return the expected values from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'AADNetworkAccessThreatIntelligencePolicy' -Property $testParams).Get().ToHashtable()
                $result.Ensure | Should -Be 'Present'
                $result.Name | Should -Be 'FakeStringValue'
                $result.Description | Should -Be 'FakeStringValue'
                $result.PolicyRules.Count | Should -Be 1
                $result.PolicyRules[0].Name | Should -Be 'Rule 1'
                $result.PolicyRules[0].Priority | Should -Be 100
                $result.PolicyRules[0].Settings.Status | Should -Be 'enabled'
                $result.PolicyRules[0].MatchingConditions.Destinations[0].Values | Should -Be @('www.contoso.com')
                Should -Invoke -CommandName 'Get-MgBetaNetworkAccessThreatIntelligencePolicy'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADNetworkAccessThreatIntelligencePolicy' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The instance exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name        = 'FakeStringValue'
                    Id          = 'FakeStringValue'
                    Description = 'FakeStringValueDrift' # Updated property
                    PolicyRules = @(
                        @{
                            Name               = 'Rule 1'
                            Description        = 'FakeStringValue'
                            Priority           = 100
                            Action             = 'block'
                            Settings           = @{
                                Status = 'enabled'
                            }
                            MatchingConditions = @{
                                Destinations = @(
                                    @{
                                        odataType = '#microsoft.graph.networkaccess.threatIntelligenceFqdnDestination'
                                        Values    = @('www.contoso.com')
                                    }
                                )
                            }
                        }
                    )
                    Ensure      = 'Present'
                    Credential  = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADNetworkAccessThreatIntelligencePolicy' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaNetworkAccessThreatIntelligencePolicy'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADNetworkAccessThreatIntelligencePolicy' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADNetworkAccessThreatIntelligencePolicy' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaNetworkAccessThreatIntelligencePolicy' -Exactly 1
            }
        }

        Context -Name 'The rules of the policy are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name        = 'FakeStringValue'
                    PolicyRules = @(
                        @{
                            Name               = 'Rule 1'
                            Description        = 'FakeStringValue'
                            Priority           = 200
                            Action             = 'block'
                            Settings           = @{
                                Status = 'enabled'
                            }
                            MatchingConditions = @{
                                Destinations = @(
                                    @{
                                        odataType = '#microsoft.graph.networkaccess.threatIntelligenceFqdnDestination'
                                        Values    = @('www.contoso.com')
                                    }
                                )
                            }
                        }
                        @{
                            Name               = 'Rule 2'
                            Description        = 'FakeStringValue'
                            Priority           = 100
                            Action             = 'allow'
                            Settings           = @{
                                Status = 'enabled'
                            }
                            MatchingConditions = @{
                                Destinations = @(
                                    @{
                                        odataType = '#microsoft.graph.networkaccess.threatIntelligenceFqdnDestination'
                                        Values    = @('www.contoso.com')
                                    }
                                )
                            }
                        }
                    )
                    Ensure      = 'Present'
                    Credential  = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADNetworkAccessThreatIntelligencePolicy' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should replace a rule whose priority changes and keep the rules of the service' {
                (New-M365DSCResourceInstance -ResourceName 'AADNetworkAccessThreatIntelligencePolicy' -Property $testParams).Set()
                Should -Invoke -CommandName 'Remove-MgBetaNetworkAccessThreatIntelligencePolicyRule' -Exactly 1
                Should -Invoke -CommandName 'Remove-MgBetaNetworkAccessThreatIntelligencePolicyRule' -Exactly 1 -ParameterFilter { $PolicyRuleId -eq 'rule-1' }
                Should -Invoke -CommandName 'New-MgBetaNetworkAccessThreatIntelligencePolicyRule' -Exactly 2 -ParameterFilter {
                    $BodyParameter.matchingConditions.severity -eq 'high' -and
                    $BodyParameter.'@odata.type' -eq '#microsoft.graph.networkaccess.threatIntelligenceRule'
                }
                Should -Invoke -CommandName 'Update-MgBetaNetworkAccessThreatIntelligencePolicyRule' -Exactly 0
            }

            It 'Should update a rule that keeps its name and priority' {
                $testParams.PolicyRules = @($testParams.PolicyRules[0])
                $testParams.PolicyRules[0].Priority = 100
                $testParams.PolicyRules[0].Settings.Status = 'disabled'
                (New-M365DSCResourceInstance -ResourceName 'AADNetworkAccessThreatIntelligencePolicy' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaNetworkAccessThreatIntelligencePolicyRule' -Exactly 1 -ParameterFilter {
                    $PolicyRuleId -eq 'rule-1' -and $BodyParameter.settings.status -eq 'disabled'
                }
                Should -Invoke -CommandName 'New-MgBetaNetworkAccessThreatIntelligencePolicyRule' -Exactly 0
                Should -Invoke -CommandName 'Remove-MgBetaNetworkAccessThreatIntelligencePolicyRule' -Exactly 0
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AADNetworkAccessThreatIntelligencePolicy' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-MgBetaNetworkAccessThreatIntelligencePolicy'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
