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
    -DscResource 'IntuneDeviceCompliancePolicyAndroidOpenSourceProject' -GenericStubModule $GenericStubPath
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

            Mock -CommandName New-MgBetaDeviceManagementDeviceCompliancePolicy -MockWith {
            }

            Mock -CommandName Update-MgBetaDeviceManagementDeviceCompliancePolicy -MockWith {
            }

            Mock -CommandName Remove-MgBetaDeviceManagementDeviceCompliancePolicy -MockWith {
            }

            Mock -CommandName Get-MgBetaDeviceManagementDeviceCompliancePolicy -MockWith {
                return @{
                    Assignments                           = @(
                        @{
                            dataType                                   = '#microsoft.graph.allDevicesAssignmentTarget'
                            deviceAndAppManagementAssignmentFilterType = 'none'
                        }
                    )
                    Description                           = 'FakeStringValue'
                    DisplayName                           = 'FakeStringValue'
                    Id                                    = 'FakeStringValue'
                    RoleScopeTagIds                       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    '@odata.type'                         = '#microsoft.graph.aospDeviceOwnerCompliancePolicy'
                    minAndroidSecurityPatchLevel          = 'FakeStringValue'
                    osMaximumVersion                      = 'FakeStringValue'
                    osMinimumVersion                      = 'FakeStringValue'
                    passwordMinimumLength                 = 25
                    passwordMinutesOfInactivityBeforeLock = 25
                    passwordRequired                      = $true
                    passwordRequiredType                  = 'deviceDefault'
                    scheduledActionsForRule               = @(
                        @{
                            ruleName                      = 'PasswordRequired'
                            scheduledActionConfigurations = @(
                                @{
                                    actionType             = 'block'
                                    gracePeriodHours       = 24
                                    notificationTemplateId = '00000000-0000-0000-0000-000000000000'
                                }
                                @{
                                    actionType                = 'notification'
                                    gracePeriodHours          = 48
                                    notificationTemplateId    = 'FakeTemplateId'
                                    notificationMessageCCList = @('FakeGroupId')
                                }
                            )
                        }
                    )
                    securityBlockJailbrokenDevices        = $true
                    storageRequireEncryption              = $true
                }
            }

            Invoke-Command -ScriptBlock $Global:DscHelper.InitializeRoleScopeTagCache
            Mock -CommandName Get-M365DSCExportCachedCollection -MockWith {
                return Get-MgBetaDeviceManagementDeviceCompliancePolicy
            }
            Mock -CommandName Get-MgBetaDeviceManagementDeviceCompliancePolicyAssignment -MockWith {
            }

            Mock -CommandName Invoke-MgBetaScheduleDeviceManagementDeviceCompliancePolicyActionForRule -MockWith {
            }

            Mock -ModuleName M365DSCIntuneUtil -CommandName Get-MgBetaDeviceManagementNotificationMessageTemplate -MockWith {
                return @{
                    Id          = 'FakeTemplateId'
                    DisplayName = 'Contoso Notification'
                }
            }

            Mock -ModuleName M365DSCIntuneUtil -CommandName Get-M365DSCIntuneGroup -MockWith {
                return @{
                    DisplayName = 'Service Desk'
                }
            }

            Mock -ModuleName M365DSCIntuneUtil -CommandName Get-M365DSCGroupIdByDisplayName -MockWith {
                return 'FakeGroupId'
            }

            Mock -CommandName Update-DeviceConfigurationPolicyAssignment -MockWith {
            }

            Mock -CommandName Write-M365DSCHost -MockWith {
            }

            Mock -CommandName Save-M365DSCPartialExport -MockWith {
            }

            Mock -CommandName Update-M365DSCExportAuthenticationResults -MockWith {
                return @{}
            }

            Mock -CommandName Get-M365DSCExportContentForResource -MockWith {
                return "IntuneDeviceCompliancePolicyAndroidOpenSourceProject 'TestInstance' {}`r`n"
            }

            $Script:exportedInstance = $null
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The instance should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    Description                           = 'FakeStringValue'
                    DisplayName                           = 'FakeStringValue'
                    Id                                    = 'FakeStringValue'
                    MinAndroidSecurityPatchLevel          = 'FakeStringValue'
                    OsMaximumVersion                      = 'FakeStringValue'
                    OsMinimumVersion                      = 'FakeStringValue'
                    PasswordMinimumLength                 = 25
                    PasswordMinutesOfInactivityBeforeLock = 25
                    PasswordRequired                      = $true
                    PasswordRequiredType                  = 'deviceDefault'
                    RoleScopeTagIds                       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    ScheduledActionsForRule               = @(
                        @{
                            actionType       = 'block'
                            gracePeriodHours = 24
                        }
                        @{
                            actionType                = 'notification'
                            gracePeriodHours          = 48
                            notificationTemplateId    = 'Contoso Notification'
                            notificationMessageCCList = @('Service Desk')
                        }
                    )
                    SecurityBlockJailbrokenDevices        = $true
                    StorageRequireEncryption              = $true
                    Ensure                                = 'Present'
                    Credential                            = $Credential
                }

                Mock -CommandName Get-MgBetaDeviceManagementDeviceCompliancePolicy -MockWith {
                    return $null
                }
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneDeviceCompliancePolicyAndroidOpenSourceProject' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementDeviceCompliancePolicy'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceCompliancePolicyAndroidOpenSourceProject' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceCompliancePolicyAndroidOpenSourceProject' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgBetaDeviceManagementDeviceCompliancePolicy' -Exactly 1 -ParameterFilter {
                    $actions = $BodyParameter.scheduledActionsForRule[0].scheduledActionConfigurations
                    $actions.Count -eq 2 -and
                    $actions[1].notificationTemplateId -eq 'FakeTemplateId' -and
                    $actions[1].notificationMessageCCList[0] -eq 'FakeGroupId'
                }
            }

            It 'Should mark the device as noncompliant at once when no action is specified' {
                $testParams.Remove('ScheduledActionsForRule')
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceCompliancePolicyAndroidOpenSourceProject' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgBetaDeviceManagementDeviceCompliancePolicy' -Exactly 1 -ParameterFilter {
                    $actions = $BodyParameter.scheduledActionsForRule[0].scheduledActionConfigurations
                    $actions.Count -eq 1 -and
                    $actions[0].actionType -eq 'block' -and
                    $actions[0].gracePeriodHours -eq 0
                }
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
                ((New-M365DSCResourceInstance -ResourceName 'IntuneDeviceCompliancePolicyAndroidOpenSourceProject' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementDeviceCompliancePolicy'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceCompliancePolicyAndroidOpenSourceProject' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceCompliancePolicyAndroidOpenSourceProject' -Property $testParams).Set()
                Should -Invoke -CommandName 'Remove-MgBetaDeviceManagementDeviceCompliancePolicy' -Exactly 1
            }
        }

        Context -Name 'The instance exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Description                           = 'FakeStringValue'
                    DisplayName                           = 'FakeStringValue'
                    Id                                    = 'FakeStringValue'
                    MinAndroidSecurityPatchLevel          = 'FakeStringValue'
                    OsMaximumVersion                      = 'FakeStringValue'
                    OsMinimumVersion                      = 'FakeStringValue'
                    PasswordMinimumLength                 = 25
                    PasswordMinutesOfInactivityBeforeLock = 25
                    PasswordRequired                      = $true
                    PasswordRequiredType                  = 'deviceDefault'
                    RoleScopeTagIds                       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    ScheduledActionsForRule               = @(
                        @{
                            actionType       = 'block'
                            gracePeriodHours = 24
                        }
                        @{
                            actionType                = 'notification'
                            gracePeriodHours          = 48
                            notificationTemplateId    = 'Contoso Notification'
                            notificationMessageCCList = @('Service Desk')
                        }
                    )
                    SecurityBlockJailbrokenDevices        = $true
                    StorageRequireEncryption              = $true
                    Ensure                                = 'Present'
                    Credential                            = $Credential
                }
            }

            It 'Should return the expected values from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceCompliancePolicyAndroidOpenSourceProject' -Property $testParams).Get().ToHashtable()
                $result.Ensure | Should -Be 'Present'
                $result.Description | Should -Be 'FakeStringValue'
                $result.DisplayName | Should -Be 'FakeStringValue'
                $result.Id | Should -Be 'FakeStringValue'
                $result.MinAndroidSecurityPatchLevel | Should -Be 'FakeStringValue'
                $result.OsMaximumVersion | Should -Be 'FakeStringValue'
                $result.OsMinimumVersion | Should -Be 'FakeStringValue'
                $result.PasswordMinimumLength | Should -Be 25
                $result.PasswordMinutesOfInactivityBeforeLock | Should -Be 25
                $result.PasswordRequired | Should -Be $true
                $result.PasswordRequiredType | Should -Be 'deviceDefault'
                $result.RoleScopeTagIds | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.ScheduledActionsForRule.Count | Should -Be 2
                $result.ScheduledActionsForRule[1].notificationTemplateId | Should -Be 'Contoso Notification'
                $result.ScheduledActionsForRule[1].notificationMessageCCList | Should -Be @('Service Desk')
                $result.SecurityBlockJailbrokenDevices | Should -Be $true
                $result.StorageRequireEncryption | Should -Be $true
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementDeviceCompliancePolicy'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceCompliancePolicyAndroidOpenSourceProject' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The instance exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Description                           = 'FakeStringValueDrift' # Updated property
                    DisplayName                           = 'FakeStringValue'
                    Id                                    = 'FakeStringValue'
                    MinAndroidSecurityPatchLevel          = 'FakeStringValue'
                    OsMaximumVersion                      = 'FakeStringValue'
                    OsMinimumVersion                      = 'FakeStringValue'
                    PasswordMinimumLength                 = 25
                    PasswordMinutesOfInactivityBeforeLock = 25
                    PasswordRequired                      = $true
                    PasswordRequiredType                  = 'deviceDefault'
                    RoleScopeTagIds                       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    ScheduledActionsForRule               = @(
                        @{
                            actionType       = 'block'
                            gracePeriodHours = 24
                        }
                        @{
                            actionType                = 'notification'
                            gracePeriodHours          = 48
                            notificationTemplateId    = 'Contoso Notification'
                            notificationMessageCCList = @('Service Desk')
                        }
                    )
                    SecurityBlockJailbrokenDevices        = $true
                    StorageRequireEncryption              = $true
                    Ensure                                = 'Present'
                    Credential                            = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneDeviceCompliancePolicyAndroidOpenSourceProject' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementDeviceCompliancePolicy'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceCompliancePolicyAndroidOpenSourceProject' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceCompliancePolicyAndroidOpenSourceProject' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaDeviceManagementDeviceCompliancePolicy' -Exactly 1
                Should -Invoke -CommandName 'Invoke-MgBetaScheduleDeviceManagementDeviceCompliancePolicyActionForRule' -Exactly 1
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'IntuneDeviceCompliancePolicyAndroidOpenSourceProject' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementDeviceCompliancePolicy'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
