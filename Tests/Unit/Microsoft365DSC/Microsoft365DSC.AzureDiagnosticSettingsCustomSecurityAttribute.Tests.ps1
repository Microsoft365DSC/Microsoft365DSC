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

$CurrentScriptPath = $PSCommandPath.Split('\')
$CurrentScriptName = $CurrentScriptPath[$CurrentScriptPath.Length -1]
$ResourceName      = $CurrentScriptName.Split('.')[1]
$Global:DscHelper = New-M365DscUnitTestHelper -StubModule $CmdletModule `
    -DscResource $ResourceName -GenericStubModule $GenericStubPath

Describe -Name $Global:DscHelper.DescribeHeader -Fixture {
    InModuleScope -ModuleName $Global:DscHelper.ModuleName -ScriptBlock {
        Invoke-Command -ScriptBlock $Global:DscHelper.InitializeScript -NoNewScope
        BeforeAll {

            $secpasswd = ConvertTo-SecureString (New-Guid | Out-String) -AsPlainText -Force
            $Credential = New-Object System.Management.Automation.PSCredential ('tenantadmin@onmicrosoft.com', $secpasswd)

            Mock -ModuleName M365DSCUtil -CommandName Confirm-M365DSCDependencies -MockWith {
            }

            Mock -CommandName New-M365DSCConnection -ModuleName '_Shared' -MockWith {
                return "Credentials"
            }

            Mock -CommandName Invoke-AzRestMethod -MockWith {
                return @{
                    Content = (ConvertTo-Json @{
                        value = @(
                            @{
                                name = 'TestDiag'
                                id   = 'providers/microsoft.aadiam/diagnosticSettings/TestDiag'
                                type = 'Microsoft.Insights/diagnosticSettings'
                                location = 'global'
                                properties = @{
                                    storageAccountId= "/subscriptions/f854132c-570e-4c98-a4c9-3cd902de77dd/resourceGroups/TBD/providers/Microsoft.Storage/storageAccounts/demostore";
                                    workspaceId                 = "/subscriptions/f854132c-570e-4c98-a4c9-3cd902de77dd/resourceGroups/TBD/providers/Microsoft.OperationalInsights/workspaces/MySentinelWorkspace";
                                    eventHubAuthorizationRuleId = "/subscriptions/f854132c-570e-4c98-a4c9-3cd902de77dd/resourceGroups/TBD/providers/Microsoft.EventHub/namespaces/myhub/authorizationrules/RootManageSharedAccessKey";
                                    eventhubName = $null
                                    logs = @(
                                        @{
                                            category = 'AuditLogs'
                                            enabled = $true
                                        },
                                        @{
                                            category = 'SignInLogs'
                                            enabled = $true
                                        }
                                    )
                                }
                            }
                        )
                    } -Depth 10 -Compress)
                }
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }
            $Script:exportedInstances =$null
            $Script:ExportMode = $false
        }
        # Test contexts
        Context -Name "The instance should exist but it DOES NOT" -Fixture {
            BeforeAll {
                $testParams = @{
                    Categories                  = @(
                        ([MSFT_AzureDiagnosticSettingsCustomSecurityAttributeCategory] @{
                            category = 'AuditLogs'
                            enabled = $True
                        })
                        ([MSFT_AzureDiagnosticSettingsCustomSecurityAttributeCategory] @{
                            category = 'SignInLogs'
                            enabled = $True
                        })
                    );
                    Ensure                      = "Present";
                    EventHubAuthorizationRuleId = "/subscriptions/f854132c-570e-4c98-a4c9-3cd902de77dd/resourceGroups/TBD/providers/Microsoft.EventHub/namespaces/myhub/authorizationrules/RootManageSharedAccessKey";
                    EventHubName                = "myhub";
                    Name                        = "TestDiag";
                    StorageAccountId            = "/subscriptions/f854132c-570e-4c98-a4c9-3cd902de77dd/resourceGroups/TBD/providers/Microsoft.Storage/storageAccounts/demostore";
                    WorkspaceId                 = "/subscriptions/f854132c-570e-4c98-a4c9-3cd902de77dd/resourceGroups/TBD/providers/Microsoft.OperationalInsights/workspaces/MySentinelWorkspace";
                    SubscriptionId              = "00000000-0000-0000-0000-000000000000"
                    Credential                  = $Credential;
                }

                Mock -CommandName Invoke-AzRestMethod -MockWith {
                    return @{
                        Content = '{}'
                    }
                }
            }
            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AzureDiagnosticSettingsCustomSecurityAttribute' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
            }
            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureDiagnosticSettingsCustomSecurityAttribute' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create a new instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureDiagnosticSettingsCustomSecurityAttribute' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 2

                Mock -CommandName Invoke-AzRestMethod -ParameterFilter { $Method -ne 'GET' } -MockWith {
                    return @{ StatusCode = 400; Content = '{"error":{"code":"BadRequest","message":"Rejected"}}' }
                }
                { (New-M365DSCResourceInstance -ResourceName 'AzureDiagnosticSettingsCustomSecurityAttribute' -Property $testParams).Set() } | Should -Throw -ExpectedMessage '*BadRequest Rejected*'
            }
        }

        Context -Name "The instance exists but it SHOULD NOT" -Fixture {
            BeforeAll {
                $testParams = @{
                    Categories                  = @(
                        ([MSFT_AzureDiagnosticSettingsCustomSecurityAttributeCategory] @{
                            category = 'AuditLogs'
                            enabled = $True
                        })
                        ([MSFT_AzureDiagnosticSettingsCustomSecurityAttributeCategory] @{
                            category = 'SignInLogs'
                            enabled = $True
                        })
                    );
                    Ensure                      = "Absent";
                    EventHubAuthorizationRuleId = "/subscriptions/f854132c-570e-4c98-a4c9-3cd902de77dd/resourceGroups/TBD/providers/Microsoft.EventHub/namespaces/myhub/authorizationrules/RootManageSharedAccessKey";
                    Name                        = "TestDiag";
                    StorageAccountId            = "/subscriptions/f854132c-570e-4c98-a4c9-3cd902de77dd/resourceGroups/TBD/providers/Microsoft.Storage/storageAccounts/demostore";
                    WorkspaceId                 = "/subscriptions/f854132c-570e-4c98-a4c9-3cd902de77dd/resourceGroups/TBD/providers/Microsoft.OperationalInsights/workspaces/MySentinelWorkspace";
                    SubscriptionId              = "00000000-0000-0000-0000-000000000000"
                    Credential                  = $Credential;
                }
            }
            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AzureDiagnosticSettingsCustomSecurityAttribute' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }
            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureDiagnosticSettingsCustomSecurityAttribute' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureDiagnosticSettingsCustomSecurityAttribute' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 2

                Mock -CommandName Invoke-AzRestMethod -ParameterFilter { $Method -ne 'GET' } -MockWith {
                    return @{ StatusCode = 400; Content = '{"error":{"code":"BadRequest","message":"Rejected"}}' }
                }
                { (New-M365DSCResourceInstance -ResourceName 'AzureDiagnosticSettingsCustomSecurityAttribute' -Property $testParams).Set() } | Should -Throw -ExpectedMessage '*BadRequest Rejected*'

                Mock -CommandName Invoke-AzRestMethod -MockWith {
                    return @{ StatusCode = 403; Content = '{"error":{"code":"AuthorizationFailed","message":"Refused"}}' }
                }
                { (New-M365DSCResourceInstance -ResourceName 'AzureDiagnosticSettingsCustomSecurityAttribute' -Property $testParams).Get() } | Should -Throw -ExpectedMessage '*AuthorizationFailed Refused*'
            }
        }

        Context -Name "The instance exists and values are already in the desired state" -Fixture {
            BeforeAll {
                $testParams = @{
                    Categories                  = @(
                        ([MSFT_AzureDiagnosticSettingsCustomSecurityAttributeCategory] @{
                            category = 'AuditLogs'
                            enabled = $True
                        })
                        ([MSFT_AzureDiagnosticSettingsCustomSecurityAttributeCategory] @{
                            category = 'SignInLogs'
                            enabled = $True
                        })
                    );
                    Ensure                      = "Present";
                    EventHubAuthorizationRuleId = "/subscriptions/f854132c-570e-4c98-a4c9-3cd902de77dd/resourceGroups/TBD/providers/Microsoft.EventHub/namespaces/myhub/authorizationrules/RootManageSharedAccessKey";
                    Name                        = "TestDiag";
                    StorageAccountId            = "/subscriptions/f854132c-570e-4c98-a4c9-3cd902de77dd/resourceGroups/TBD/providers/Microsoft.Storage/storageAccounts/demostore";
                    WorkspaceId                 = "/subscriptions/f854132c-570e-4c98-a4c9-3cd902de77dd/resourceGroups/TBD/providers/Microsoft.OperationalInsights/workspaces/MySentinelWorkspace";
                    SubscriptionId              = "00000000-0000-0000-0000-000000000000"
                    Credential                  = $Credential;
                }
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureDiagnosticSettingsCustomSecurityAttribute' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name "The instance exists and values are NOT in the desired state" -Fixture {
            BeforeAll {
                $testParams = @{
                    Categories                  = @(
                        ([MSFT_AzureDiagnosticSettingsCustomSecurityAttributeCategory] @{
                            category = 'AuditLogs'
                            enabled = $True
                        })
                        ([MSFT_AzureDiagnosticSettingsCustomSecurityAttributeCategory] @{
                            category = 'SignInLogs'
                            enabled = $false # Drift
                        })
                    );
                    Ensure                      = "Present";
                    EventHubAuthorizationRuleId = "/subscriptions/f854132c-570e-4c98-a4c9-3cd902de77dd/resourceGroups/TBD/providers/Microsoft.EventHub/namespaces/myhub/authorizationrules/RootManageSharedAccessKey";
                    Name                        = "TestDiag";
                    StorageAccountId            = "/subscriptions/f854132c-570e-4c98-a4c9-3cd902de77dd/resourceGroups/TBD/providers/Microsoft.Storage/storageAccounts/demostore";
                    WorkspaceId                 = "/subscriptions/f854132c-570e-4c98-a4c9-3cd902de77dd/resourceGroups/TBD/providers/Microsoft.OperationalInsights/workspaces/MySentinelWorkspace";
                    SubscriptionId              = "00000000-0000-0000-0000-000000000000"
                    Credential                  = $Credential;
                }
            }

            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AzureDiagnosticSettingsCustomSecurityAttribute' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureDiagnosticSettingsCustomSecurityAttribute' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should call the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureDiagnosticSettingsCustomSecurityAttribute' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 2
            }
        }

        Context -Name 'ReverseDSC Tests' -Fixture {
            BeforeAll {
                $Global:CurrentModeIsExport = $true
                $Global:PartialExportFileName = "$(New-Guid).partial.ps1"
                $testParams = @{
                    SubscriptionId = "00000000-0000-0000-0000-000000000000"
                    Credential     = $Credential;
                }
            }
            It 'Should Reverse Engineer resource from the Export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AzureDiagnosticSettingsCustomSecurityAttribute' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
