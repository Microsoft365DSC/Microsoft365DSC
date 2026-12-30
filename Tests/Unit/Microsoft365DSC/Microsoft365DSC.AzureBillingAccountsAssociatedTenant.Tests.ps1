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

            Mock -CommandName New-M365DSCAzureBillingAccountsAssociatedTenant -MockWith {
            }

            Mock -CommandName Remove-M365DSCAzureBillingAccountsAssociatedTenant -MockWith {

            }

            Mock -CommandName Get-M365DSCAzureBillingAccount -MockWith {
                return @{
                    value = @(
                        @{
                            name = "12345-12345-12345-12345-12345"
                            properties = @{
                                displayName = 'MyBillingAccount'
                            }
                        }
                    )
                }
            }

            Mock -CommandName Get-M365DSCAzureBillingAccountsAssociatedTenant -MockWith {
                return @{
                    value = @(
                        @{
                            properties = @{
                                billingManagementState      = 'Active'
                                tenantId                    = '7a575036-2dac-4713-8e23-2963cc2c5f37'
                                displayName                 = 'Test Tenant'
                                provisioningManagementState = 'Pending'
                            }
                        }
                    )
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
                    AssociatedTenantId          = "7a575036-2dac-4713-8e23-2963cc2c5f37";
                    BillingAccount              = "MyBillingAccount";
                    BillingManagementState      = "Active";
                    DisplayName                 = "Test Tenant";
                    ProvisioningManagementState = "Pending";
                    Ensure                      = 'Present'
                    SubscriptionId              = "00000000-0000-0000-0000-000000000000"
                    Credential                  = $Credential;
                }

                Mock -CommandName Get-M365DSCAzureBillingAccountsAssociatedTenant -MockWith {
                    return $null
                }
            }
            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AzureBillingAccountsAssociatedTenant' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
            }
            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureBillingAccountsAssociatedTenant' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create a new instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureBillingAccountsAssociatedTenant' -Property $testParams).Set()
                Should -Invoke -CommandName New-M365DSCAzureBillingAccountsAssociatedTenant -Exactly 1
            }
        }

        Context -Name "The instance exists but it SHOULD NOT" -Fixture {
            BeforeAll {
                $testParams = @{
                    AssociatedTenantId          = "7a575036-2dac-4713-8e23-2963cc2c5f37";
                    BillingAccount              = "MyBillingAccount";
                    BillingManagementState      = "Active";
                    DisplayName                 = "Test Tenant";
                    ProvisioningManagementState = "Pending";
                    Ensure                      = 'Absent'
                    SubscriptionId              = "00000000-0000-0000-0000-000000000000"
                    Credential                  = $Credential;
                }
            }
            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AzureBillingAccountsAssociatedTenant' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }
            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureBillingAccountsAssociatedTenant' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureBillingAccountsAssociatedTenant' -Property $testParams).Set()
                Should -Invoke -CommandName Remove-M365DSCAzureBillingAccountsAssociatedTenant -Exactly 1
            }
        }

        Context -Name "The instance exists and values are already in the desired state" -Fixture {
            BeforeAll {
                $testParams = @{
                    AssociatedTenantId          = "7a575036-2dac-4713-8e23-2963cc2c5f37";
                    BillingAccount              = "MyBillingAccount";
                    BillingManagementState      = "Active";
                    DisplayName                 = "Test Tenant";
                    ProvisioningManagementState = "Pending";
                    Ensure                      = 'Present'
                    SubscriptionId              = "00000000-0000-0000-0000-000000000000"
                    Credential                  = $Credential;
                }
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureBillingAccountsAssociatedTenant' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name "The instance exists and values are NOT in the desired state" -Fixture {
            BeforeAll {
                $testParams = @{
                    AssociatedTenantId          = "7a575036-2dac-4713-8e23-2963cc2c5f37";
                    BillingAccount              = "MyBillingAccount";
                    BillingManagementState      = "Not Allowed"; #Drift
                    DisplayName                 = "Test Tenant";
                    ProvisioningManagementState = "Pending";
                    Ensure                      = 'Present'
                    SubscriptionId              = "00000000-0000-0000-0000-000000000000"
                    Credential                  = $Credential;
                }
            }

            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AzureBillingAccountsAssociatedTenant' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureBillingAccountsAssociatedTenant' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should call the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureBillingAccountsAssociatedTenant' -Property $testParams).Set()
                Should -Invoke -CommandName New-M365DSCAzureBillingAccountsAssociatedTenant -Exactly 1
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AzureBillingAccountsAssociatedTenant' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName Get-M365DSCAzureBillingAccountsAssociatedTenant -Exactly 1
            }
        }

        Context -Name 'ReverseDSC Tests when one billing account does not support associated tenants' -Fixture {
            BeforeAll {
                $Global:CurrentModeIsExport = $true
                $Global:PartialExportFileName = "$(New-Guid).partial.ps1"
                $testParams = @{
                    SubscriptionId = "00000000-0000-0000-0000-000000000000"
                    Credential     = $Credential;
                }

                Mock -CommandName New-M365DSCLogEntry -ModuleName '_Shared' -MockWith {
                }

                Mock -CommandName Get-M365DSCAzureBillingAccount -MockWith {
                    return @{
                        value = @(
                            @{
                                name       = 'unsupported-account'
                                properties = @{
                                    displayName = 'UnsupportedAccount'
                                }
                            }
                            @{
                                name       = "12345-12345-12345-12345-12345"
                                properties = @{
                                    displayName = 'MyBillingAccount'
                                }
                            }
                        )
                    }
                }

                Mock -CommandName Get-M365DSCAzureBillingAccountsAssociatedTenant -ParameterFilter { $BillingAccountId -eq 'unsupported-account' } -MockWith {
                    throw 'Azure Billing GET failed (400 BadRequest): InvalidBillingAccountType'
                }
            }

            It 'Should export the associated tenants of the other billing accounts' {
                $Global:M365DSCExportInstanceErrors = [System.Collections.Generic.List[System.Collections.Hashtable]]::new()
                try
                {
                    $result = Invoke-M365DSCResourceMethod -ResourceName 'AzureBillingAccountsAssociatedTenant' -MethodName 'Export' -Parameters $testParams
                    $result | Should -Match 'Test Tenant'
                    $result | Should -Not -Match 'UnsupportedAccount'
                    Should -Invoke -CommandName New-M365DSCLogEntry -ModuleName '_Shared' -Exactly 1
                    $Global:M365DSCExportInstanceErrors.Count | Should -Be 1
                    $Global:M365DSCExportInstanceErrors[0].ResourceName | Should -Be 'AzureBillingAccountsAssociatedTenant'
                    $Global:M365DSCExportInstanceErrors[0].InstanceName | Should -Be 'UnsupportedAccount'
                }
                finally
                {
                    $Global:M365DSCExportInstanceErrors = $null
                }
            }

            It 'Should fail the export when the error is transient' {
                Mock -CommandName Get-M365DSCAzureBillingAccountsAssociatedTenant -ParameterFilter { $BillingAccountId -eq 'unsupported-account' } -MockWith {
                    throw 'Azure Billing GET failed (429 TooManyRequests): Throttled'
                }

                { Invoke-M365DSCResourceMethod -ResourceName 'AzureBillingAccountsAssociatedTenant' -MethodName 'Export' -Parameters $testParams } |
                    Should -Throw -ExpectedMessage '*429*'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
