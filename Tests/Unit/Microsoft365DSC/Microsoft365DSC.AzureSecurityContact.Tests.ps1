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
                id         = '/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Security/securityContacts/default'
                name       = 'default'
                properties = @{
                    emails               = 'security@contoso.com;soc@contoso.com'
                    isEnabled            = $true
                    notificationsByRole  = @{
                        roles = @('Owner')
                        state = 'On'
                    }
                    notificationsSources = @(
                        @{
                            sourceType      = 'Alert'
                            minimalSeverity = 'High'
                        }
                    )
                    phone                = '+12142754038'
                }
            }
        }

        # Test contexts
        Context -Name 'The AzureSecurityContact should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    SubscriptionId       = '00000000-0000-0000-0000-000000000000'
                    Emails               = @('security@contoso.com', 'soc@contoso.com')
                    IsEnabled            = $true
                    NotificationsByRole  = @{
                        Roles = @('Owner')
                        State = 'On'
                    }
                    NotificationsSources = @(
                        @{
                            SourceType      = 'Alert'
                            MinimalSeverity = 'High'
                        }
                    )
                    Phone                = '+12142754038'
                    Ensure               = 'Present'
                    Credential           = $Credential
                }

                Mock -CommandName Invoke-AzRestMethod -ParameterFilter { $Method -eq 'GET' } -MockWith {
                    return @{
                        StatusCode = 404
                    }
                }
            }

            It 'Should return Absent from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureSecurityContact' -Property $testParams).Get().ToHashtable().Ensure | Should -Be 'Absent'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureSecurityContact' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the security contact from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureSecurityContact' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter {
                    $properties = (ConvertFrom-Json "$Payload").properties
                    $Method -eq 'PUT' -and
                    $Path -like '/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Security/securityContacts/default[?]*' -and
                    $properties.emails -eq 'security@contoso.com;soc@contoso.com' -and
                    $properties.notificationsByRole.state -eq 'On' -and
                    $Payload -like '*"notificationsSources":[[]{*'
                }
            }
        }

        Context -Name 'The AzureSecurityContact exists but it SHOULD NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    SubscriptionId = '00000000-0000-0000-0000-000000000000'
                    Ensure         = 'Absent'
                    Credential     = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureSecurityContact' -Property $testParams).Get().ToHashtable().Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureSecurityContact' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the security contact from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureSecurityContact' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter { $Method -eq 'DELETE' }
            }
        }

        Context -Name 'The AzureSecurityContact exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    SubscriptionId       = '00000000-0000-0000-0000-000000000000'
                    Emails               = @('security@contoso.com', 'soc@contoso.com')
                    IsEnabled            = $true
                    NotificationsByRole  = @{
                        Roles = @('Owner')
                        State = 'On'
                    }
                    NotificationsSources = @(
                        @{
                            SourceType      = 'Alert'
                            MinimalSeverity = 'High'
                        }
                    )
                    Phone                = '+12142754038'
                    Ensure               = 'Present'
                    Credential           = $Credential
                }
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureSecurityContact' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The AzureSecurityContact exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    SubscriptionId       = '00000000-0000-0000-0000-000000000000'
                    Emails               = @('security@contoso.com', 'soc@contoso.com')
                    IsEnabled            = $true
                    NotificationsByRole  = @{
                        Roles = @('Owner')
                        State = 'On'
                    }
                    NotificationsSources = @(
                        @{
                            SourceType      = 'Alert'
                            MinimalSeverity = 'Low' # Updated property
                        }
                    )
                    Phone                = '+12142754038'
                    Ensure               = 'Present'
                    Credential           = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureSecurityContact' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should keep the values that are not part of the configuration from the Set method' {
                $testParams.Remove('Emails')
                $testParams.NotificationsByRole = @{
                    State = 'On'
                }
                (New-M365DSCResourceInstance -ResourceName 'AzureSecurityContact' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter {
                    $properties = (ConvertFrom-Json "$Payload").properties
                    $Method -eq 'PUT' -and
                    $properties.emails -eq 'security@contoso.com;soc@contoso.com' -and
                    $properties.notificationsByRole.state -eq 'On' -and
                    $properties.notificationsByRole.roles -contains 'Owner' -and
                    $properties.notificationsSources[0].minimalSeverity -eq 'Low'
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AzureSecurityContact' -MethodName 'Export' -Parameters $testParams
                $result | Should -Match 'SubscriptionId\s+= "00000000-0000-0000-0000-000000000000"'
                $result | Should -Match 'soc@contoso.com'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
