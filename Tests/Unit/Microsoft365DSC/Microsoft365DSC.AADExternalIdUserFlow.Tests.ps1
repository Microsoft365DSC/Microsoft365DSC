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
    -DscResource 'AADExternalIdUserFlow' -GenericStubModule $GenericStubPath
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

            Mock -CommandName New-MgBetaIdentityAuthenticationEventFlow -MockWith {
            }

            Mock -CommandName Update-MgBetaIdentityAuthenticationEventFlow -MockWith {
            }

            Mock -CommandName Remove-MgBetaIdentityAuthenticationEventFlow -MockWith {
            }

            Mock -CommandName New-MgBetaIdentityAuthenticationEventFlowIncludeApplication -MockWith {
            }

            Mock -CommandName Remove-MgBetaIdentityAuthenticationEventFlowIncludeApplication -MockWith {
            }

            Mock -CommandName New-MgBetaIdentityAuthenticationEventFlowAsOnAuthenticationMethodLoadStartExternalUserSelfServiceSignUpIdentityProviderByRef -MockWith {
            }

            Mock -CommandName Remove-MgBetaIdentityAuthenticationEventFlowAsOnAuthenticationMethodLoadStartExternalUserSelfServiceSignUpIdentityProviderBaseByRef -MockWith {
            }

            Mock -CommandName New-MgBetaIdentityAuthenticationEventFlowAsOnGraphAPretributeCollectionExternalUserSelfServiceSignUpAttributeByRef -MockWith {
            }

            Mock -CommandName Remove-MgBetaIdentityAuthenticationEventFlowAsOnGraphAPretributeCollectionExternalUserSelfServiceSignUpAttributeIdentityUserFlowAttributeByRef -MockWith {
            }

            Mock -CommandName Get-MSCloudLoginConnectionProfile -MockWith {
                return @{ ResourceUrl = 'https://graph.microsoft.com/' }
            }

            Mock -CommandName Get-MgBetaIdentityAuthenticationEventFlow -MockWith {
                return @{
                    '@odata.type'                   = '#microsoft.graph.externalUsersSelfServiceSignUpEventsFlow'
                    id                              = 'FakeFlowId'
                    displayName                     = 'FakeStringValue'
                    description                     = 'FakeStringValue'
                    conditions                      = @{ applications = @{ includeApplications = @(@{ appId = '11111111-1111-1111-1111-111111111111' }) } }
                    onInteractiveAuthFlowStart      = @{ isSignUpAllowed = $true }
                    onAuthenticationMethodLoadStart = @{ identityProviders = @(@{ id = 'EmailPassword-OAUTH'; displayName = 'Email with password' }) }
                    onAttributeCollection           = @{
                        attributes              = @(
                            @{ id = 'displayName'; displayName = 'Display Name' }
                            @{ id = 'extension_1234_Color'; displayName = 'Favorite Color' }
                        )
                        attributeCollectionPage = @{
                            views = @(
                                @{
                                    title       = 'FakeTitle'
                                    description = 'FakePageDescription'
                                    inputs      = @(
                                        @{ attribute = 'displayName'; label = 'Display Name'; inputType = 'text'; hidden = $false; editable = $true; required = $true; writeToDirectory = $true; validationRegEx = '^[a-zA-Z_][0-9a-zA-Z_ ]*[0-9a-zA-Z_]+$'; options = @() }
                                        @{ attribute = 'extension_1234_Color'; label = 'Color'; inputType = 'radioSingleSelect'; hidden = $false; editable = $true; required = $false; writeToDirectory = $true; validationRegEx = '^.*'; options = @(@{ label = 'Red'; value = 'red' }) }
                                    )
                                }
                            )
                        }
                    }
                }
            }

            Mock -CommandName Get-MgBetaIdentityUserFlowAttribute -MockWith {
                return @(
                    @{ id = 'displayName'; displayName = 'Display Name' }
                    @{ id = 'city'; displayName = 'City' }
                    @{ id = 'extension_1234_Color'; displayName = 'Favorite Color' }
                )
            }

            Mock -CommandName Get-MgBetaIdentityProvider -MockWith {
                return @(
                    @{ id = 'EmailPassword-OAUTH'; displayName = 'Email with password' }
                    @{ id = 'Google-OAUTH'; displayName = 'Google' }
                )
            }

            Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgBetaApplication -MockWith {
                return @{ AppId = '11111111-1111-1111-1111-111111111111'; DisplayName = 'Woodgrove Shop' }
            } -ParameterFilter { $Filter -like "*11111111*" -or $Filter -like "*Woodgrove Shop*" }

            Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgBetaApplication -MockWith {
                return @{ AppId = '22222222-2222-2222-2222-222222222222'; DisplayName = 'Woodgrove Drive' }
            } -ParameterFilter { $Filter -like "*Woodgrove Drive*" }

            Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgBetaApplication -MockWith {
            }

            Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgServicePrincipal -MockWith {
            }

            Mock -CommandName Write-M365DSCHost -MockWith {
            }

            Mock -CommandName Save-M365DSCPartialExport -MockWith {
            }

            Mock -CommandName Update-M365DSCExportAuthenticationResults -MockWith {
                return @{}
            }

            Mock -CommandName Get-M365DSCExportContentForResource -MockWith {
                return "AADExternalIdUserFlow 'TestInstance' {}`r`n"
            }

            $Script:exportedInstance = $null
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The instance should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    Applications      = @('Woodgrove Shop')
                    Attributes        = @(
                        @{ Attribute = 'displayName'; Label = 'Display Name'; InputType = 'text'; Hidden = $false; Editable = $true; Required = $true; WriteToDirectory = $true; ValidationRegEx = '^[a-zA-Z_][0-9a-zA-Z_ ]*[0-9a-zA-Z_]+$' }
                        @{ Attribute = 'Favorite Color'; Label = 'Color'; InputType = 'radioSingleSelect'; Hidden = $false; Editable = $true; Required = $false; WriteToDirectory = $true; ValidationRegEx = '^.*'; Options = @(@{ Label = 'Red'; Value = 'red' }) }
                    )
                    Description       = 'FakeStringValue'
                    DisplayName       = 'FakeStringValue'
                    IdentityProviders = @('Email with password')
                    IsSignUpAllowed   = $true
                    PageDescription   = 'FakePageDescription'
                    PageTitle         = 'FakeTitle'
                    Ensure            = 'Present'
                    Credential        = $Credential
                }

                Mock -CommandName Get-MgBetaIdentityAuthenticationEventFlow -MockWith {
                    return $null
                }
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADExternalIdUserFlow' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
                Should -Invoke -CommandName 'Get-MgBetaIdentityAuthenticationEventFlow'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADExternalIdUserFlow' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADExternalIdUserFlow' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgBetaIdentityAuthenticationEventFlow' -Exactly 1 -ParameterFilter {
                    $BodyParameter.onAuthenticationMethodLoadStart.identityProviders[0].id -eq 'EmailPassword-OAUTH' -and
                    $BodyParameter.conditions.applications.includeApplications[0].appId -eq '11111111-1111-1111-1111-111111111111' -and
                    $BodyParameter.onAttributeCollection.attributes[1].id -eq 'extension_1234_Color' -and
                    $BodyParameter.onAttributeCollection.attributeCollectionPage.views[0].inputs[1].attribute -eq 'extension_1234_Color' -and
                    $BodyParameter.onAttributeCollection.attributeCollectionPage.views[0].title -eq 'FakeTitle' -and
                    $BodyParameter.onInteractiveAuthFlowStart.isSignUpAllowed -eq $true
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
                ((New-M365DSCResourceInstance -ResourceName 'AADExternalIdUserFlow' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaIdentityAuthenticationEventFlow'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADExternalIdUserFlow' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADExternalIdUserFlow' -Property $testParams).Set()
                Should -Invoke -CommandName 'Remove-MgBetaIdentityAuthenticationEventFlow' -Exactly 1
            }
        }

        Context -Name 'The instance exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Applications      = @('Woodgrove Shop')
                    Attributes        = @(
                        @{ Attribute = 'displayName'; Label = 'Display Name'; InputType = 'text'; Hidden = $false; Editable = $true; Required = $true; WriteToDirectory = $true; ValidationRegEx = '^[a-zA-Z_][0-9a-zA-Z_ ]*[0-9a-zA-Z_]+$' }
                        @{ Attribute = 'Favorite Color'; Label = 'Color'; InputType = 'radioSingleSelect'; Hidden = $false; Editable = $true; Required = $false; WriteToDirectory = $true; ValidationRegEx = '^.*'; Options = @(@{ Label = 'Red'; Value = 'red' }) }
                    )
                    Description       = 'FakeStringValue'
                    DisplayName       = 'FakeStringValue'
                    IdentityProviders = @('Email with password')
                    IsSignUpAllowed   = $true
                    PageDescription   = 'FakePageDescription'
                    PageTitle         = 'FakeTitle'
                    Ensure            = 'Present'
                    Credential        = $Credential
                }
            }

            It 'Should return the expected values from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'AADExternalIdUserFlow' -Property $testParams).Get().ToHashtable()
                $result.Ensure | Should -Be 'Present'
                $result.Description | Should -Be 'FakeStringValue'
                $result.DisplayName | Should -Be 'FakeStringValue'
                $result.Id | Should -Be 'FakeFlowId'
                $result.Applications | Should -Be 'Woodgrove Shop'
                $result.IdentityProviders | Should -Be 'Email with password'
                $result.Attributes.Attribute | Should -Be @('displayName', 'Favorite Color')
                $result.IsSignUpAllowed | Should -Be $true
                $result.PageDescription | Should -Be 'FakePageDescription'
                $result.PageTitle | Should -Be 'FakeTitle'
                Should -Invoke -CommandName 'Get-MgBetaIdentityAuthenticationEventFlow'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADExternalIdUserFlow' -Property $testParams).Test() | Should -Be $true
            }

            It 'Should return false from the Test method when the order of the attributes differs' {
                $reorderedParams = $testParams.Clone()
                $reorderedParams.Attributes = @($testParams.Attributes[1], $testParams.Attributes[0])
                (New-M365DSCResourceInstance -ResourceName 'AADExternalIdUserFlow' -Property $reorderedParams).Test() | Should -Be $false
            }
        }

        Context -Name 'The instance exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Applications      = @('Woodgrove Drive')
                    Attributes        = @(@{ Attribute = 'city'; Label = 'City'; InputType = 'text'; Required = $true })
                    Description       = 'FakeStringValueDrift' # Updated property
                    DisplayName       = 'FakeStringValue'
                    IdentityProviders = @('Google')
                    IsSignUpAllowed   = $true
                    PageDescription   = 'FakePageDescription'
                    PageTitle         = 'FakeTitle'
                    Ensure            = 'Present'
                    Credential        = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADExternalIdUserFlow' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaIdentityAuthenticationEventFlow'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADExternalIdUserFlow' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADExternalIdUserFlow' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaIdentityAuthenticationEventFlow' -Exactly 1
                Should -Invoke -CommandName 'New-MgBetaIdentityAuthenticationEventFlowIncludeApplication' -Exactly 1
                Should -Invoke -CommandName 'Remove-MgBetaIdentityAuthenticationEventFlowIncludeApplication' -Exactly 1
                Should -Invoke -CommandName 'New-MgBetaIdentityAuthenticationEventFlowAsOnAuthenticationMethodLoadStartExternalUserSelfServiceSignUpIdentityProviderByRef' -Exactly 1
                Should -Invoke -CommandName 'Remove-MgBetaIdentityAuthenticationEventFlowAsOnAuthenticationMethodLoadStartExternalUserSelfServiceSignUpIdentityProviderBaseByRef' -Exactly 1
                Should -Invoke -CommandName 'New-MgBetaIdentityAuthenticationEventFlowAsOnGraphAPretributeCollectionExternalUserSelfServiceSignUpAttributeByRef' -Exactly 1
                Should -Invoke -CommandName 'Remove-MgBetaIdentityAuthenticationEventFlowAsOnGraphAPretributeCollectionExternalUserSelfServiceSignUpAttributeIdentityUserFlowAttributeByRef' -Exactly 2
            }

            It 'Should keep the attributes when only the title of the page changes' {
                $titleParams = @{
                    DisplayName = 'FakeStringValue'
                    PageTitle   = 'FakeTitleDrift'
                    Ensure      = 'Present'
                    Credential  = $Credential
                }
                (New-M365DSCResourceInstance -ResourceName 'AADExternalIdUserFlow' -Property $titleParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaIdentityAuthenticationEventFlow' -Exactly 1 -ParameterFilter {
                    $BodyParameter.onAttributeCollection.attributeCollectionPage.views[0].inputs.Count -eq 2 -and
                    $BodyParameter.onAttributeCollection.attributeCollectionPage.views[0].description -eq 'FakePageDescription'
                }
            }

            It 'Should skip a missing application in the Set method' {
                $missingParams = $testParams.Clone()
                $missingParams.Applications = @('Woodgrove Shop', 'Missing Application')
                (New-M365DSCResourceInstance -ResourceName 'AADExternalIdUserFlow' -Property $missingParams).Set()
                Should -Invoke -CommandName 'New-MgBetaIdentityAuthenticationEventFlowIncludeApplication' -Exactly 0
                Should -Invoke -CommandName 'Remove-MgBetaIdentityAuthenticationEventFlowIncludeApplication' -Exactly 0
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AADExternalIdUserFlow' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-MgBetaIdentityAuthenticationEventFlow'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
