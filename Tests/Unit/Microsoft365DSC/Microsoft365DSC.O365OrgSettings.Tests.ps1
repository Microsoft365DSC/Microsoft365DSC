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
    -DscResource 'O365OrgSettings' -GenericStubModule $GenericStubPath

Describe -Name $Global:DscHelper.DescribeHeader -Fixture {
    InModuleScope -ModuleName $Global:DscHelper.ModuleName -ScriptBlock {
        Invoke-Command -ScriptBlock $Global:DscHelper.InitializeScript -NoNewScope

        BeforeAll {
            $secpasswd = ConvertTo-SecureString (New-Guid | Out-String) -AsPlainText -Force
            $Credential = New-Object System.Management.Automation.PSCredential ('tenantadmin@onmicrosoft.com', $secpasswd)

            Mock -ModuleName M365DSCUtil -CommandName Confirm-M365DSCDependencies -MockWith {
            }

            Mock -CommandName Get-MSCloudLoginConnectionProfile -MockWith {
            }

            Mock -CommandName Reset-MSCloudLoginConnectionProfileContext -MockWith {
            }

            Mock -CommandName New-M365DSCConnection -ModuleName '_Shared' -MockWith {
                return 'Credentials'
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }
            $Script:exportedInstances =$null
            $Script:ExportMode = $false

            Mock -CommandName Get-MgServicePrincipal -MockWith {
            }

            Mock -CommandName Set-DefaultTenantBriefingConfig -MockWith {
            }

            Mock -CommandName Set-DefaultTenantMyAnalyticsFeatureConfig -MockWith {
            }

            Mock -CommandName Invoke-M365DSCGraphRequest -ParameterFilter { $Uri -like '*installationOptions*' } -MockWith {
                return @{
                    '@odata.context' = 'https://graph.microsoft.com/beta/$metadata#admin/microsoft365Apps/installationOptions/$entity'
                    updateChannel = 'current'
                    appsForMac = @{
                        isSkypeForBusinessEnabled = $True
                        isMicrosoft365AppsEnabled = $true
                    }
                    appsForWindows = @{
                        isVisioEnabled            = $True
                        isSkypeForBusinessEnabled = $False
                        isMicrosoft365AppsEnabled = $true
                        isProjectEnabled          = $true
                    }
                }
            }

            Mock -CommandName Invoke-M365DSCGraphRequest -MockWith {
            }

            Mock -CommandName Get-MgBetaAdminReportSetting -MockWith {
                return @{
                    "@odata.type"         = "#microsoft.graph.adminReportSettings"
                    displayConcealedNames = $true
                }
            }

            Mock -CommandName Update-MgBetaAdminReportSetting -MockWith {
            }

            Mock -CommandName Get-M365DSCGroupIdByDisplayName -MockWith {
                return '12345-12345-12345-12345-12345'
            }

            Mock -CommandName Invoke-RestMethod -MockWith {
                return @{
                    allowCalendarSharing             = $false
                    allowRosterCreation              = $true
                    allowTeamsChannelContainerAccess = $true
                    plannerCopilotAllowedGroupId     = '00000000-0000-0000-0000-000000000000'
                }
            }
        }

        # Test contexts
        Context -Name 'When Org Settings are already in the Desired State' -Fixture {
            BeforeAll {
                $testParams = @{
                    AdminCenterReportDisplayConcealedNames     = $True;
                    IsSingleInstance                           = 'Yes'
                    M365WebEnableUsersToOpenFilesFrom3PStorage = $False;
                    InstallationOptionsAppsForMac              = @('isSkypeForBusinessEnabled', 'isMicrosoft365AppsEnabled')
                    InstallationOptionsAppsForWindows          = @('isVisioEnabled', 'isMicrosoft365AppsEnabled', 'isProjectEnabled')
                    InstallationOptionsUpdateChannel           = 'current'
                    VivaInsightsWebExperience                    = $true
                    VivaInsightsDigestEmail                      = $true
                    VivaInsightsOutlookAddInAndInlineSuggestions = $true
                    VivaInsightsScheduleSendSuggestions          = $true
                    PlannerAllowCalendarSharing                = $False
                    PlannerAllowRosterCreation                 = $True
                    PlannerCopilotAllowedGroup                 = ''
                    Credential                                 = $Credential
                }

                Mock -CommandName Get-MgServicePrincipal -MockWith {
                    return @{
                        AccountEnabled = $False
                    }
                }

                Mock -CommandName Get-DefaultTenantBriefingConfig -MockWith {
                    return @{
                        IsEnabledByDefault = 'opt-in'
                    }
                }

                Mock -CommandName Get-DefaultTenantMyAnalyticsFeatureConfig -MockWith {
                    return @{
                        IsDashboardEnabled    = $true
                        IsDigestEmailEnabled  = $true
                        IsAddInEnabled        = $true
                        IsScheduleSendEnabled = $true
                    }
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'O365OrgSettings' -Property $testParams).Get().ToHashtable()).M365WebEnableUsersToOpenFilesFrom3PStorage | Should -Be $False
            }

            It 'Should return true from the Test method' {
                ((New-M365DSCResourceInstance -ResourceName 'O365OrgSettings' -Property $testParams).Test()) | Should -Be $true
            }
        }

        # Test contexts
        Context -Name 'When Org Settings NOT in the Desired State' -Fixture {
            BeforeAll {
                $testParams = @{
                    IsSingleInstance                             = 'Yes'
                    AdminCenterReportDisplayConcealedNames       = $True;
                    InstallationOptionsUpdateChannel             = 'monthlyEnterprise'
                    M365WebEnableUsersToOpenFilesFrom3PStorage   = $True
                    PlannerAllowCalendarSharing                  = $true
                    PlannerAllowRosterCreation                   = $false
                    PlannerAllowTeamsChannelContainerAccess      = $true
                    PlannerCopilotAllowedGroup                   = 'TestGroup'
                    VivaInsightsWebExperience                    = $true
                    VivaInsightsDigestEmail                      = $true
                    VivaInsightsOutlookAddInAndInlineSuggestions = $true
                    VivaInsightsScheduleSendSuggestions          = $true
                    Credential                                   = $Credential
                }

                Mock -CommandName Get-MgServicePrincipal -MockWith {
                    return @{
                        AccountEnabled = $False
                    }
                }

                Mock -CommandName Get-DefaultTenantBriefingConfig -MockWith {
                    return @{
                        IsEnabledByDefault = 'opt-in'
                    }
                }

                Mock -CommandName Get-DefaultTenantMyAnalyticsFeatureConfig -MockWith {
                    return @{
                        IsDashboardEnabled    = $true
                        IsDigestEmailEnabled  = $true
                        IsAddInEnabled        = $true
                        IsScheduleSendEnabled = $true
                    }
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'O365OrgSettings' -Property $testParams).Get().ToHashtable()).M365WebEnableUsersToOpenFilesFrom3PStorage | Should -Be $False
            }

            It 'Should return false from the Test method' {
                ((New-M365DSCResourceInstance -ResourceName 'O365OrgSettings' -Property $testParams).Test()) | Should -Be $false
            }

            It 'Should update values from the SET method' {
                (New-M365DSCResourceInstance -ResourceName 'O365OrgSettings' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-M365DSCGraphRequest -Exactly 1 -ParameterFilter {
                    $Method -eq 'PATCH' -and $Uri -like '*installationOptions*'
                }
                Should -Invoke -CommandName Invoke-RestMethod -Exactly 1 -ParameterFilter {
                    $Method -eq 'PATCH' -and $Body -like '*"allowCalendarSharing": true*' -and $Body -like '*"allowRosterCreation": false*' -and
                    $Body -like '*"plannerCopilotAllowedGroupId": "12345-12345-12345-12345-12345"*' -and
                    $Body -notlike '*allowPlannerCopilot*' -and $Body -notlike '*allowTeamsChannelContainerAccess*'
                }
            }
        }

        Context -Name 'When the Office on the web Service Principal is not registered' -Fixture {
            BeforeAll {
                $testParams = @{
                    IsSingleInstance                           = 'Yes'
                    M365WebEnableUsersToOpenFilesFrom3PStorage = $False
                    Credential                                 = $Credential
                }

                Mock -CommandName New-MgServicePrincipal -MockWith {
                }
            }

            It 'Should return the default value from the Get method without registering a Service Principal' {
                ((New-M365DSCResourceInstance -ResourceName 'O365OrgSettings' -Property $testParams).Get().ToHashtable()).M365WebEnableUsersToOpenFilesFrom3PStorage | Should -Be $True
                Should -Invoke -CommandName New-MgServicePrincipal -Exactly 0
            }

            It 'Should return false from the Test method' {
                ((New-M365DSCResourceInstance -ResourceName 'O365OrgSettings' -Property $testParams).Test()) | Should -Be $false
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

            It 'Should Reverse Engineer resource from the Export method' {
                Mock -CommandName Get-MgServicePrincipal -MockWith {
                    return @{
                        AccountEnabled = $False
                    }
                }

                Mock -CommandName Get-DefaultTenantBriefingConfig -MockWith {
                    return @{
                        IsEnabledByDefault = 'opt-in'
                    }
                }

                Mock -CommandName Get-DefaultTenantMyAnalyticsFeatureConfig -MockWith {
                    return @{
                        IsDashboardEnabled    = $true
                        IsDigestEmailEnabled  = $true
                        IsAddInEnabled        = $true
                        IsScheduleSendEnabled = $true
                    }
                }

                $result = Invoke-M365DSCResourceMethod -ResourceName 'O365OrgSettings' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
            }

            It 'Should Reverse Engineer resource from the Export method when the To Do settings cannot be retrieved' {
                Mock -CommandName Invoke-M365DSCGraphRequest -ParameterFilter { $Uri -like '*todo*' } -MockWith {
                    throw 'Response status code does not indicate success: InternalServerError (Internal Server Error).'
                }

                Mock -CommandName Get-DefaultTenantMyAnalyticsFeatureConfig -MockWith {
                }

                $result = Invoke-M365DSCResourceMethod -ResourceName 'O365OrgSettings' -MethodName 'Export' -Parameters $testParams 3> $null
                $result | Should -Not -BeNullOrEmpty
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
