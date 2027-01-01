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
    -DscResource 'IntuneDeviceEnrollmentNotification' -GenericStubModule $GenericStubPath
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

            Mock -CommandName New-MgBetaDeviceManagementDeviceEnrollmentConfiguration -MockWith {
                return @{
                    Id                    = 'FakeStringValue'
                    Priority              = 26
                    notificationTemplates = @('Email_11111111-1111-1111-1111-111111111111')
                }
            }

            Mock -CommandName Update-MgBetaDeviceManagementDeviceEnrollmentConfiguration -MockWith {
            }

            Mock -CommandName Remove-MgBetaDeviceManagementDeviceEnrollmentConfiguration -MockWith {
            }

            Mock -CommandName Get-MgBetaDeviceManagementDeviceEnrollmentConfiguration -MockWith {
                return @{
                    Assignments           = @(
                        @{
                            dataType                                   = '#microsoft.graph.allDevicesAssignmentTarget'
                            deviceAndAppManagementAssignmentFilterType = 'none'
                        }
                    )
                    Description           = 'FakeStringValue'
                    DisplayName           = 'FakeStringValue'
                    Id                    = 'FakeStringValue'
                    Priority              = 25
                    RoleScopeTagIds       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    '@odata.type'         = '#microsoft.graph.deviceEnrollmentNotificationConfiguration'
                    notificationTemplates = @('Email_11111111-1111-1111-1111-111111111111')
                    platformType          = 'ios'
                }
            }

            Invoke-Command -ScriptBlock $Global:DscHelper.InitializeRoleScopeTagCache
            Mock -CommandName Invoke-M365DSCGraphBatchRequest -MockWith {
                return @(
                    @{
                        id     = 'Email_11111111-1111-1111-1111-111111111111'
                        status = 200
                        body   = @{
                            id                            = '11111111-1111-1111-1111-111111111111'
                            brandingOptions               = 'includeCompanyLogo,includeDeviceDetails'
                            localizedNotificationMessages = @(
                                @{
                                    isDefault       = $true
                                    locale          = 'en-us'
                                    messageTemplate = 'FakeStringValue'
                                    subject         = 'FakeStringValue'
                                }
                            )
                        }
                    }
                )
            }

            Mock -CommandName New-MgBetaDeviceManagementNotificationMessageTemplate -MockWith {
                return @{
                    Id = '22222222-2222-2222-2222-222222222222'
                }
            }

            Mock -CommandName Update-MgBetaDeviceManagementNotificationMessageTemplate -MockWith {
            }

            Mock -CommandName Remove-MgBetaDeviceManagementNotificationMessageTemplate -MockWith {
            }

            Mock -CommandName Update-M365DSCIntuneLocalizedNotificationMessage -MockWith {
            }

            Mock -CommandName Set-MgBetaDeviceManagementDeviceEnrollmentConfigurationPriority -MockWith {
            }

            Mock -CommandName Get-MgBetaDeviceManagementDeviceEnrollmentConfigurationAssignment -MockWith {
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
                return "IntuneDeviceEnrollmentNotification 'TestInstance' {}`r`n"
            }

            $Script:exportedInstance = $null
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The instance should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    Description           = 'FakeStringValue'
                    DisplayName           = 'FakeStringValue'
                    Id                    = 'FakeStringValue'
                    NotificationTemplates = @(
                        [MSFT_MicrosoftGraphNotificationMessageTemplate] @{
                            BrandingOptions               = @('includeCompanyLogo', 'includeDeviceDetails')
                            LocalizedNotificationMessages = @(
                                [MSFT_DeviceManagementNotificationMessageTemplate] @{
                                    IsDefault       = $true
                                    Locale          = 'en-us'
                                    MessageTemplate = 'FakeStringValue'
                                    Subject         = 'FakeStringValue'
                                }
                            )
                            TemplateType                  = 'email'
                        }
                    )
                    PlatformType          = 'ios'
                    Priority              = 25
                    RoleScopeTagIds       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    Ensure                = 'Present'
                    Credential            = $Credential
                }

                Mock -CommandName Get-MgBetaDeviceManagementDeviceEnrollmentConfiguration -MockWith {
                    return $null
                }
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneDeviceEnrollmentNotification' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementDeviceEnrollmentConfiguration'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceEnrollmentNotification' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceEnrollmentNotification' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgBetaDeviceManagementDeviceEnrollmentConfiguration' -Exactly 1
                Should -Invoke -CommandName 'New-MgBetaDeviceManagementNotificationMessageTemplate' -Exactly 0
                Should -Invoke -CommandName 'Update-M365DSCIntuneLocalizedNotificationMessage' -Exactly 1
                Should -Invoke -CommandName 'Set-MgBetaDeviceManagementDeviceEnrollmentConfigurationPriority' -Exactly 1
            }
        }

        Context -Name 'The instance exists but it SHOULD NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName  = 'FakeStringValue'
                    PlatformType = 'ios'
                    Ensure       = 'Absent'
                    Credential   = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneDeviceEnrollmentNotification' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementDeviceEnrollmentConfiguration'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceEnrollmentNotification' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceEnrollmentNotification' -Property $testParams).Set()
                Should -Invoke -CommandName 'Remove-MgBetaDeviceManagementDeviceEnrollmentConfiguration' -Exactly 1
            }
        }

        Context -Name 'The instance exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Description           = 'FakeStringValue'
                    DisplayName           = 'FakeStringValue'
                    Id                    = 'FakeStringValue'
                    NotificationTemplates = @(
                        [MSFT_MicrosoftGraphNotificationMessageTemplate] @{
                            BrandingOptions               = @('includeCompanyLogo', 'includeDeviceDetails')
                            LocalizedNotificationMessages = @(
                                [MSFT_DeviceManagementNotificationMessageTemplate] @{
                                    IsDefault       = $true
                                    Locale          = 'en-us'
                                    MessageTemplate = 'FakeStringValue'
                                    Subject         = 'FakeStringValue'
                                }
                            )
                            TemplateType                  = 'email'
                        }
                    )
                    PlatformType          = 'ios'
                    Priority              = 25
                    RoleScopeTagIds       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    Ensure                = 'Present'
                    Credential            = $Credential
                }
            }

            It 'Should return the expected values from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceEnrollmentNotification' -Property $testParams).Get().ToHashtable()
                $result.Ensure | Should -Be 'Present'
                $result.Description | Should -Be 'FakeStringValue'
                $result.DisplayName | Should -Be 'FakeStringValue'
                $result.Id | Should -Be 'FakeStringValue'
                $result.NotificationTemplates[0].TemplateType | Should -Be 'email'
                $result.NotificationTemplates[0].BrandingOptions | Should -Be @('includeCompanyLogo', 'includeDeviceDetails')
                $result.NotificationTemplates[0].LocalizedNotificationMessages[0].Subject | Should -Be 'FakeStringValue'
                $result.PlatformType | Should -Be 'ios'
                $result.Priority | Should -Be 25
                $result.RoleScopeTagIds | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementDeviceEnrollmentConfiguration'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceEnrollmentNotification' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The instance exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Description           = 'FakeStringValue'
                    DisplayName           = 'FakeStringValue'
                    Id                    = 'FakeStringValue'
                    NotificationTemplates = @(
                        [MSFT_MicrosoftGraphNotificationMessageTemplate] @{
                            BrandingOptions               = @('includeCompanyLogo', 'includeDeviceDetails')
                            LocalizedNotificationMessages = @(
                                [MSFT_DeviceManagementNotificationMessageTemplate] @{
                                    IsDefault       = $true
                                    Locale          = 'en-us'
                                    MessageTemplate = 'FakeStringValue'
                                    Subject         = 'FakeStringValueDrift' # Updated property
                                }
                            )
                            TemplateType                  = 'push' # Updated property
                        }
                    )
                    PlatformType          = 'ios'
                    Priority              = 25
                    RoleScopeTagIds       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    Ensure                = 'Present'
                    Credential            = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneDeviceEnrollmentNotification' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementDeviceEnrollmentConfiguration'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceEnrollmentNotification' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceEnrollmentNotification' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaDeviceManagementDeviceEnrollmentConfiguration' -Exactly 2
                Should -Invoke -CommandName 'New-MgBetaDeviceManagementNotificationMessageTemplate' -Exactly 1
                Should -Invoke -CommandName 'Remove-MgBetaDeviceManagementNotificationMessageTemplate' -Exactly 1
                Should -Invoke -CommandName 'Update-M365DSCIntuneLocalizedNotificationMessage' -Exactly 1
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'IntuneDeviceEnrollmentNotification' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementDeviceEnrollmentConfiguration'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
