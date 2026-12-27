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
    -DscResource 'DefenderCustomDetectionRule' -GenericStubModule $GenericStubPath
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

            Mock -CommandName Invoke-M365DSCGraphRequest -MockWith {
                if ($Method -eq 'GET')
                {
                    return @{
                        value = @(
                            @{
                                id              = '12'
                                displayName     = 'Contoso Rule'
                                description     = 'Contoso description'
                                status          = 'autoDisabled'
                                isEnabled       = $false
                                queryCondition  = @{ queryText = "DeviceEvents`r`n| take 1" }
                                schedule        = @{ frequency = 'P1D'; lookback = 'P7D'; period = '24H' }
                                detectionAction = @{
                                    alertTemplate         = @{
                                        title           = 'Alert title'
                                        description     = 'Alert description'
                                        severity        = 'medium'
                                        category        = 'Execution'
                                        customDetails   = @{ File = 'FileName' }
                                        tactics         = @(@{ tactic = 'Execution'; techniques = @(@{ technique = 'T1059'; subTechniques = @() }) })
                                        entityMappings  = @{ hosts = @(@{ deviceIdColumn = 'DeviceId'; nameColumn = '' }); files = @() }
                                        mitreTechniques = @('T1059')
                                        impactedAssets  = @(@{ '@odata.type' = '#microsoft.graph.security.impactedDeviceAsset'; identifier = 'deviceId' })
                                    }
                                    automatedActions      = @{ blockFiles = @() }
                                    responseActions       = @()
                                    organizationalScope   = $null
                                    incidentConfiguration = @{
                                        isExcludedFromIncidentCorrelation = $false
                                        alertGroupingConfiguration        = @{ isEnabled = $true; groupByEntities = 'machine, user'; matchingMethod = 'selected'; lookbackDuration = 'P1D' }
                                    }
                                }
                            }
                        )
                    }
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
                return "DefenderCustomDetectionRule 'TestInstance' {}`r`n"
            }

            $Script:exportedInstance = $null
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The rule should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName     = 'Contoso Rule'
                    Description     = 'Contoso description'
                    DetectionAction = [MSFT_MicrosoftGraphSecurityDetectionAction] @{
                        AlertTemplate = [MSFT_MicrosoftGraphSecurityAlertTemplate] @{
                            CustomDetails  = @([MSFT_MicrosoftGraphSecurityAlertCustomDetails] @{ Name = 'File'; Value = 'FileName' })
                            Description    = 'Alert description'
                            EntityMappings = [MSFT_MicrosoftGraphSecurityEntityMappingConfiguration] @{
                                Hosts = @([MSFT_MicrosoftGraphSecurityHostEntityMapping] @{ DeviceIdColumn = 'DeviceId' })
                            }
                            Severity       = 'medium'
                            Tactics        = @(
                                [MSFT_MicrosoftGraphSecurityMitreTactic] @{
                                    Tactic     = 'Execution'
                                    Techniques = @([MSFT_MicrosoftGraphSecurityMitreTechnique] @{ Technique = 'T1059' })
                                }
                            )
                            Title          = 'Alert title'
                        }
                        IncidentConfiguration = [MSFT_MicrosoftGraphSecurityIncidentConfiguration] @{
                            AlertGroupingConfiguration = [MSFT_MicrosoftGraphSecurityAlertGroupingConfiguration] @{
                                GroupByEntities  = @('user', 'machine')
                                IsEnabled        = $true
                                LookbackDuration = 'PT24H'
                                MatchingMethod   = 'selected'
                            }
                        }
                    }
                    QueryCondition  = [MSFT_MicrosoftGraphSecurityQueryCondition] @{
                        QueryText = "DeviceEvents`n| take 1"
                    }
                    Schedule        = [MSFT_MicrosoftGraphSecurityRuleSchedule] @{
                        Frequency = 'PT24H'
                    }
                    Status          = 'disabled'
                    Ensure          = 'Present'
                    Credential      = $Credential
                }

                Mock -CommandName Invoke-M365DSCGraphRequest -MockWith {
                    return @{
                        value = @()
                    }
                }
            }

            It 'Should return Absent from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'DefenderCustomDetectionRule' -Property $testParams).Get().ToHashtable().Ensure | Should -Be 'Absent'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'DefenderCustomDetectionRule' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the rule from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'DefenderCustomDetectionRule' -Property $testParams).Set()
                Should -Invoke -CommandName 'Invoke-M365DSCGraphRequest' -Exactly 1 -ParameterFilter {
                    $Method -eq 'POST' -and
                    $Body.displayName -eq 'Contoso Rule' -and
                    $Body.detectionAction.alertTemplate.customDetails.File -eq 'FileName' -and
                    $Body.detectionAction.incidentConfiguration.alertGroupingConfiguration.groupByEntities -eq 'user,machine' -and
                    $Body.detectionAction.alertTemplate.entityMappings.hosts[0].deviceIdColumn -eq 'DeviceId' -and
                    -not $Body.ContainsKey('ensure')
                }
            }
        }

        Context -Name 'The rule exists but it SHOULD NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName = 'Contoso Rule'
                    Ensure      = 'Absent'
                    Credential  = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'DefenderCustomDetectionRule' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the rule from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'DefenderCustomDetectionRule' -Property $testParams).Set()
                Should -Invoke -CommandName 'Invoke-M365DSCGraphRequest' -Exactly 1 -ParameterFilter { $Method -eq 'DELETE' -and $Uri -like '*/detectionRules/12' }
            }
        }

        Context -Name 'The rule is already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName     = 'Contoso Rule'
                    Description     = 'Contoso description'
                    DetectionAction = [MSFT_MicrosoftGraphSecurityDetectionAction] @{
                        AlertTemplate = [MSFT_MicrosoftGraphSecurityAlertTemplate] @{
                            CustomDetails  = @([MSFT_MicrosoftGraphSecurityAlertCustomDetails] @{ Name = 'File'; Value = 'FileName' })
                            Description    = 'Alert description'
                            EntityMappings = [MSFT_MicrosoftGraphSecurityEntityMappingConfiguration] @{
                                Hosts = @([MSFT_MicrosoftGraphSecurityHostEntityMapping] @{ DeviceIdColumn = 'DeviceId' })
                            }
                            Severity       = 'medium'
                            Tactics        = @(
                                [MSFT_MicrosoftGraphSecurityMitreTactic] @{
                                    Tactic     = 'Execution'
                                    Techniques = @([MSFT_MicrosoftGraphSecurityMitreTechnique] @{ Technique = 'T1059' })
                                }
                            )
                            Title          = 'Alert title'
                        }
                        IncidentConfiguration = [MSFT_MicrosoftGraphSecurityIncidentConfiguration] @{
                            AlertGroupingConfiguration = [MSFT_MicrosoftGraphSecurityAlertGroupingConfiguration] @{
                                GroupByEntities  = @('user', 'machine')
                                IsEnabled        = $true
                                LookbackDuration = 'PT24H'
                                MatchingMethod   = 'selected'
                            }
                        }
                    }
                    QueryCondition  = [MSFT_MicrosoftGraphSecurityQueryCondition] @{
                        QueryText = "DeviceEvents`n| take 1"
                    }
                    Schedule        = [MSFT_MicrosoftGraphSecurityRuleSchedule] @{
                        Frequency = 'PT24H'
                    }
                    Status          = 'disabled'
                    Ensure          = 'Present'
                    Credential      = $Credential
                }
            }

            It 'Should return the values without unused and deprecated properties from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'DefenderCustomDetectionRule' -Property $testParams).Get().ToHashtable()
                $result.Status | Should -Be 'disabled'
                $result.Schedule.Lookback | Should -Be 'P7D'
                $result.DetectionAction.AlertTemplate.EntityMappings.Hosts[0].NameColumn | Should -BeNullOrEmpty
                $result.DetectionAction.AutomatedActions.BlockFiles | Should -BeNullOrEmpty
                $result.DetectionAction.AlertTemplate.CustomDetails[0].Value | Should -Be 'FileName'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'DefenderCustomDetectionRule' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The rule is NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName     = 'Contoso Rule'
                    Description     = 'Contoso description'
                    DetectionAction = [MSFT_MicrosoftGraphSecurityDetectionAction] @{
                        AlertTemplate = [MSFT_MicrosoftGraphSecurityAlertTemplate] @{
                            CustomDetails  = @([MSFT_MicrosoftGraphSecurityAlertCustomDetails] @{ Name = 'File'; Value = 'FileName' })
                            Description    = 'Alert description'
                            EntityMappings = [MSFT_MicrosoftGraphSecurityEntityMappingConfiguration] @{
                                Hosts = @([MSFT_MicrosoftGraphSecurityHostEntityMapping] @{ DeviceIdColumn = 'DeviceId' })
                            }
                            Severity       = 'high'
                            Tactics        = @(
                                [MSFT_MicrosoftGraphSecurityMitreTactic] @{
                                    Tactic     = 'Execution'
                                    Techniques = @([MSFT_MicrosoftGraphSecurityMitreTechnique] @{ Technique = 'T1059' })
                                }
                            )
                            Title          = 'Alert title'
                        }
                        IncidentConfiguration = [MSFT_MicrosoftGraphSecurityIncidentConfiguration] @{
                            AlertGroupingConfiguration = [MSFT_MicrosoftGraphSecurityAlertGroupingConfiguration] @{
                                GroupByEntities  = @('user', 'machine')
                                IsEnabled        = $true
                                LookbackDuration = 'PT24H'
                                MatchingMethod   = 'selected'
                            }
                        }
                    }
                    QueryCondition  = [MSFT_MicrosoftGraphSecurityQueryCondition] @{
                        QueryText = "DeviceEvents`n| take 1"
                    }
                    Schedule        = [MSFT_MicrosoftGraphSecurityRuleSchedule] @{
                        Frequency = 'PT24H'
                    }
                    Status          = 'disabled'
                    Ensure          = 'Present'
                    Credential      = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'DefenderCustomDetectionRule' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the rule from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'DefenderCustomDetectionRule' -Property $testParams).Set()
                Should -Invoke -CommandName 'Invoke-M365DSCGraphRequest' -Exactly 1 -ParameterFilter {
                    $Method -eq 'PATCH' -and $Uri -like '*/detectionRules/12' -and $Body.detectionAction.alertTemplate.severity -eq 'high'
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'DefenderCustomDetectionRule' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-M365DSCExportContentForResource' -Exactly 1 -ParameterFilter {
                    $Results.DetectionAction -like '*MSFT_MicrosoftGraphSecurityHostEntityMapping*' -and $Results.Schedule -like '*P1D*'
                }
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
