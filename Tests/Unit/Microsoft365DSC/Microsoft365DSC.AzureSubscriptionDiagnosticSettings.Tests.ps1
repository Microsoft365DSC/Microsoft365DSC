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
                    StatusCode = 200
                    Content    = $Script:currentObject
                }
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }

            $Script:currentObject = ConvertTo-Json -Depth 10 -InputObject @{
                id         = '/subscriptions/00000000-0000-0000-0000-000000000000/providers/microsoft.insights/diagnosticSettings/activity-log'
                name       = 'activity-log'
                properties = @{
                    eventHubName = 'activity-hub'
                    logs         = @(
                        @{
                            category = 'Administrative'
                            enabled  = $true
                        }
                        @{
                            category = 'Security'
                            enabled  = $false
                        }
                        @{
                            category = 'Policy'
                            enabled  = $false
                        }
                    )
                    workspaceId  = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/monitoring/providers/Microsoft.OperationalInsights/workspaces/contoso'
                }
            }
        }

        # Test contexts
        Context -Name 'The AzureSubscriptionDiagnosticSettings should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name           = 'activity-log'
                    SubscriptionId = '00000000-0000-0000-0000-000000000000'
                    Categories     = @(
                        @{
                            Category = 'Administrative'
                            enabled  = $true
                        }
                        @{
                            Category = 'Security'
                            enabled  = $false
                        }
                    )
                    EventHubName   = 'activity-hub'
                    WorkspaceId    = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/monitoring/providers/Microsoft.OperationalInsights/workspaces/contoso'
                    Ensure         = 'Present'
                    Credential     = $Credential
                }

                Mock -CommandName Invoke-AzRestMethod -ParameterFilter { $Method -eq 'GET' } -MockWith {
                    return @{
                        StatusCode = 404
                    }
                }
            }

            It 'Should return Absent from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureSubscriptionDiagnosticSettings' -Property $testParams).Get().ToHashtable().Ensure | Should -Be 'Absent'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureSubscriptionDiagnosticSettings' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the diagnostic setting from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureSubscriptionDiagnosticSettings' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter {
                    $properties = (ConvertFrom-Json "$Payload").properties
                    $Method -eq 'PUT' -and
                    $Path -like '/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Insights/diagnosticSettings/activity-log[?]*' -and
                    $properties.logs.Count -eq 2 -and
                    $properties.logs[0].category -eq 'Administrative' -and
                    $properties.logs[1].enabled -eq $false -and
                    $properties.workspaceId -like '*/workspaces/contoso'
                }
            }
        }

        Context -Name 'The AzureSubscriptionDiagnosticSettings exists but it SHOULD NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name           = 'activity-log'
                    SubscriptionId = '00000000-0000-0000-0000-000000000000'
                    Ensure         = 'Absent'
                    Credential     = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureSubscriptionDiagnosticSettings' -Property $testParams).Get().ToHashtable().Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureSubscriptionDiagnosticSettings' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the diagnostic setting from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureSubscriptionDiagnosticSettings' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter { $Method -eq 'DELETE' }
            }
        }

        Context -Name 'The AzureSubscriptionDiagnosticSettings exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name           = 'activity-log'
                    SubscriptionId = '00000000-0000-0000-0000-000000000000'
                    Categories     = @(
                        @{
                            Category = 'Administrative'
                            enabled  = $true
                        }
                        @{
                            Category = 'Security'
                            enabled  = $false
                        }
                    )
                    EventHubName   = 'activity-hub'
                    WorkspaceId    = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/monitoring/providers/Microsoft.OperationalInsights/workspaces/contoso'
                    Ensure         = 'Present'
                    Credential     = $Credential
                }
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureSubscriptionDiagnosticSettings' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The AzureSubscriptionDiagnosticSettings exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name           = 'activity-log'
                    SubscriptionId = '00000000-0000-0000-0000-000000000000'
                    Categories     = @(
                        @{
                            Category = 'Administrative'
                            enabled  = $true
                        }
                        @{
                            Category = 'Security'
                            enabled  = $false
                        }
                    )
                    EventHubName   = 'activity-hub'
                    WorkspaceId    = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/monitoring/providers/Microsoft.OperationalInsights/workspaces/fabrikam' # Updated property
                    Ensure         = 'Present'
                    Credential     = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureSubscriptionDiagnosticSettings' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should keep the values that are not part of the configuration from the Set method' {
                $testParams.Remove('Categories')
                $testParams.Remove('EventHubName')
                (New-M365DSCResourceInstance -ResourceName 'AzureSubscriptionDiagnosticSettings' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter {
                    $properties = (ConvertFrom-Json "$Payload").properties
                    $Method -eq 'PUT' -and
                    $properties.workspaceId -like '*/workspaces/fabrikam' -and
                    $properties.eventHubName -eq 'activity-hub' -and
                    $properties.logs.category -contains 'Administrative'
                }
            }

            It 'Should replace the categories with the category group from the Set method' {
                $params = @{
                    Name           = 'activity-log'
                    SubscriptionId = '00000000-0000-0000-0000-000000000000'
                    CategoryGroups = @('allLogs')
                    Ensure         = 'Present'
                    Credential     = $Credential
                }
                (New-M365DSCResourceInstance -ResourceName 'AzureSubscriptionDiagnosticSettings' -Property $params).Test() | Should -Be $false
                (New-M365DSCResourceInstance -ResourceName 'AzureSubscriptionDiagnosticSettings' -Property $params).Set()
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter {
                    $logs = (ConvertFrom-Json "$Payload").properties.logs
                    $Method -eq 'PUT' -and @($logs).Count -eq 1 -and $logs.categoryGroup -eq 'allLogs'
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

                Mock -CommandName Get-M365DSCAzureSubscriptionObject -MockWith {
                    return ConvertFrom-Json $Script:currentObject
                }
            }

            It 'Should reverse engineer resource from the Export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AzureSubscriptionDiagnosticSettings' -MethodName 'Export' -Parameters $testParams
                $result | Should -Match 'SubscriptionId\s+= "00000000-0000-0000-0000-000000000000"'
                $result | Should -Match 'Administrative'
                $result | Should -Not -Match 'Policy'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
