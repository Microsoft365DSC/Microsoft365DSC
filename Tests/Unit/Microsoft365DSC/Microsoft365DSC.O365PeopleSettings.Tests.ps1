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
    -DscResource 'O365PeopleSettings' -GenericStubModule $GenericStubPath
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

            Mock -CommandName Update-MgBetaAdminPeoplePronoun -MockWith {
            }

            Mock -CommandName Update-MgBetaAdminPeopleNamePronunciation -MockWith {
            }

            Mock -CommandName Update-MgBetaAdminPeoplePhotoUpdateSetting -MockWith {
            }

            Mock -CommandName Get-MgBetaAdminPeoplePronoun -MockWith {
                return @{
                    IsEnabledInOrganization = $true
                }
            }

            Mock -CommandName Get-MgBetaAdminPeopleNamePronunciation -MockWith {
                return @{
                    IsEnabledInOrganization = $false
                }
            }

            Mock -CommandName Get-MgBetaAdminPeoplePhotoUpdateSetting -MockWith {
                return @{
                    Source       = 'cloud'
                    AllowedRoles = @('62e90394-69f5-4237-9190-012177145e10')
                }
            }

            Mock -CommandName Get-MgBetaRoleManagementDirectoryRoleDefinition -MockWith {
                if ($UnifiedRoleDefinitionId -eq '62e90394-69f5-4237-9190-012177145e10' -or $Filter -eq "displayName eq 'Global Administrator'")
                {
                    return @{
                        Id          = '62e90394-69f5-4237-9190-012177145e10'
                        DisplayName = 'Global Administrator'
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
                return "O365PeopleSettings 'TestInstance' {}`r`n"
            }

            $Script:exportedInstance = $null
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The settings are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    IsSingleInstance                         = 'Yes'
                    IsPronounsEnabledInOrganization          = $true
                    IsNamePronunciationEnabledInOrganization = $false
                    PhotoUpdateSource                        = 'cloud'
                    PhotoUpdateAllowedRoles                  = @('Global Administrator')
                    Credential                               = $Credential
                }
            }

            It 'Should return the expected values from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'O365PeopleSettings' -Property $testParams).Get().ToHashtable()
                $result.IsPronounsEnabledInOrganization | Should -Be $true
                $result.IsNamePronunciationEnabledInOrganization | Should -Be $false
                $result.PhotoUpdateSource | Should -Be 'cloud'
                $result.PhotoUpdateAllowedRoles | Should -Be @('Global Administrator')
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'O365PeopleSettings' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The settings are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    IsSingleInstance                         = 'Yes'
                    IsPronounsEnabledInOrganization          = $false # Updated property
                    IsNamePronunciationEnabledInOrganization = $true # Updated property
                    PhotoUpdateAllowedRoles                  = @() # Updated property
                    Credential                               = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'O365PeopleSettings' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the settings from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'O365PeopleSettings' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaAdminPeoplePronoun' -Exactly 1 -ParameterFilter { $BodyParameter.isEnabledInOrganization -eq $false }
                Should -Invoke -CommandName 'Update-MgBetaAdminPeopleNamePronunciation' -Exactly 1 -ParameterFilter { $BodyParameter.isEnabledInOrganization -eq $true }
                Should -Invoke -CommandName 'Update-MgBetaAdminPeoplePhotoUpdateSetting' -Exactly 1 -ParameterFilter {
                    $BodyParameter.allowedRoles.Count -eq 0 -and
                    -not $BodyParameter.ContainsKey('source')
                }
            }

            It 'Should only update the configured settings' {
                $pronounParams = @{
                    IsSingleInstance                = 'Yes'
                    IsPronounsEnabledInOrganization = $false
                    Credential                      = $Credential
                }
                (New-M365DSCResourceInstance -ResourceName 'O365PeopleSettings' -Property $pronounParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaAdminPeoplePronoun' -Exactly 1
                Should -Invoke -CommandName 'Update-MgBetaAdminPeopleNamePronunciation' -Exactly 0
                Should -Invoke -CommandName 'Update-MgBetaAdminPeoplePhotoUpdateSetting' -Exactly 0
            }

            It 'Should throw when a role does not exist' {
                $unknownRoleParams = @{
                    IsSingleInstance        = 'Yes'
                    PhotoUpdateSource       = 'cloud'
                    PhotoUpdateAllowedRoles = @('Unknown Role')
                    Credential              = $Credential
                }
                { (New-M365DSCResourceInstance -ResourceName 'O365PeopleSettings' -Property $unknownRoleParams).Set() } | Should -Throw '*was not found*'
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'O365PeopleSettings' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-MgBetaAdminPeoplePronoun'
                Should -Invoke -CommandName 'Get-M365DSCExportContentForResource' -Exactly 1
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
