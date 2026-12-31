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
    -DscResource 'SCFeatureConfiguration' -GenericStubModule $GenericStubPath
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

            Mock -CommandName New-FeatureConfiguration -MockWith {
            }

            Mock -CommandName Set-FeatureConfiguration -MockWith {
            }

            Mock -CommandName Remove-FeatureConfiguration -MockWith {
            }

            Mock -CommandName Get-FeatureConfiguration -MockWith {
                return @{
                    Name             = 'TestPolicy'
                    Comment          = 'Test'
                    Mode             = 'Enable'
                    ScenarioConfig   = '{"Activities":["UploadText"],"EnforcementPlanes":["Browser"],"SensitiveTypeIds":["11111111-1111-1111-1111-111111111111"],"ExcludedSensitiveTypeIds":null,"FileExtensions":null,"MinFileSizeInBytes":1000,"IsIngestionEnabled":false}'
                    Locations        = '[{"Workload":"Applications","Location":"52655","LocationSource":"SaaS","LocationType":"Individual","Inclusions":[{"Type":"Tenant","Identity":"All","DisplayName":"All","Name":"All"}],"Exclusions":[{"Type":"IndividualResource","Identity":"22222222-2222-2222-2222-222222222222","DisplayName":"Adele Vance","Name":"adele@contoso.com"}]},{"Workload":"EndpointDevices","Location":"","LocationSource":"Unknown","LocationType":"Unknown","Inclusions":[{"Type":"Tenant","Identity":"All","DisplayName":"All","Name":"All"}]}]'
                    PolicyRBACScopes = [System.Collections.ArrayList]@('33333333-3333-3333-3333-333333333333')
                }
            }

            Mock -CommandName Get-MgDirectoryAdministrativeUnit -ModuleName M365DSCPrincipalUtil -MockWith {
                return @{
                    Id          = '33333333-3333-3333-3333-333333333333'
                    DisplayName = 'New York Office'
                }
            }

            Mock -CommandName Get-DlpSensitiveInformationType -MockWith {
                return @{
                    Id   = '11111111-1111-1111-1111-111111111111'
                    Name = 'Credit Card Number'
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
                return "SCFeatureConfiguration 'TestInstance' {}`r`n"
            }

            $Script:exportedInstance = $null
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The instance should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name               = 'TestPolicy'
                    Comment            = 'Test'
                    Mode               = 'Enable'
                    Activities         = @('UploadText')
                    EnforcementPlanes  = @('Browser')
                    SensitiveTypeIds   = @('Credit Card Number')
                    IsIngestionEnabled = $false
                    PolicyRBACScopes   = @('New York Office')
                    Locations          = @(
                        @{
                            Workload       = 'Applications'
                            Location       = '52655'
                            LocationSource = 'SaaS'
                            LocationType   = 'Individual'
                            Inclusions     = @(
                                @{
                                    Type     = 'Tenant'
                                    Identity = 'All'
                                }
                            )
                            Exclusions     = @(
                                @{
                                    Type     = 'IndividualResource'
                                    Identity = 'adele@contoso.com'
                                }
                            )
                        }
                        @{
                            Workload   = 'EndpointDevices'
                            Location   = ''
                            Inclusions = @(
                                @{
                                    Type     = 'Tenant'
                                    Identity = 'All'
                                }
                            )
                        }
                    )
                    Ensure             = 'Present'
                    Credential         = $Credential
                }

                Mock -CommandName Get-FeatureConfiguration -MockWith {
                    return $null
                }
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'SCFeatureConfiguration' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
                Should -Invoke -CommandName 'Get-FeatureConfiguration'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'SCFeatureConfiguration' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'SCFeatureConfiguration' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-FeatureConfiguration' -Exactly 1 -ParameterFilter {
                    $config = $ScenarioConfig | ConvertFrom-Json
                    $policyLocations = $Locations | ConvertFrom-Json
                    $FeatureScenario -eq 'KnowYourData' -and
                    $PolicyRBACScopes -contains '33333333-3333-3333-3333-333333333333' -and
                    $config.SensitiveTypeIds[0] -eq '11111111-1111-1111-1111-111111111111' -and
                    $policyLocations[0].Exclusions[0].Identity -eq 'adele@contoso.com' -and
                    $policyLocations[1].Inclusions[0].Type -eq 'Tenant'
                }
            }
        }

        Context -Name 'The instance exists but it SHOULD NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name       = 'TestPolicy'
                    Ensure     = 'Absent'
                    Credential = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'SCFeatureConfiguration' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-FeatureConfiguration'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'SCFeatureConfiguration' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'SCFeatureConfiguration' -Property $testParams).Set()
                Should -Invoke -CommandName 'Remove-FeatureConfiguration' -Exactly 1
            }
        }

        Context -Name 'The instance exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name               = 'TestPolicy'
                    Comment            = 'Test'
                    Mode               = 'Enable'
                    Activities         = @('UploadText')
                    EnforcementPlanes  = @('Browser')
                    SensitiveTypeIds   = @('Credit Card Number')
                    IsIngestionEnabled = $false
                    PolicyRBACScopes   = @('New York Office')
                    Locations          = @(
                        @{
                            Workload       = 'Applications'
                            Location       = '52655'
                            LocationSource = 'SaaS'
                            LocationType   = 'Individual'
                            Inclusions     = @(
                                @{
                                    Type     = 'Tenant'
                                    Identity = 'All'
                                }
                            )
                            Exclusions     = @(
                                @{
                                    Type     = 'IndividualResource'
                                    Identity = 'adele@contoso.com'
                                }
                            )
                        }
                        @{
                            Workload   = 'EndpointDevices'
                            Location   = ''
                            Inclusions = @(
                                @{
                                    Type     = 'Tenant'
                                    Identity = 'All'
                                }
                            )
                        }
                    )
                    Ensure             = 'Present'
                    Credential         = $Credential
                }
            }

            It 'Should return the expected values from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'SCFeatureConfiguration' -Property $testParams).Get().ToHashtable()
                $result.Ensure | Should -Be 'Present'
                $result.Activities | Should -Be @('UploadText')
                $result.SensitiveTypeIds | Should -Be @('Credit Card Number')
                $result.Locations.Count | Should -Be 2
                $result.PolicyRBACScopes | Should -Be @('New York Office')
                $result.Locations[0].Exclusions[0].Identity | Should -Be 'adele@contoso.com'
                Should -Invoke -CommandName 'Get-FeatureConfiguration'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'SCFeatureConfiguration' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The instance exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name               = 'TestPolicy'
                    Comment            = 'Test'
                    Mode               = 'Enable'
                    Activities         = @('DownloadText') # Updated property
                    EnforcementPlanes  = @('Browser')
                    SensitiveTypeIds   = @('Credit Card Number')
                    IsIngestionEnabled = $false
                    PolicyRBACScopes   = @('New York Office')
                    Locations          = @(
                        @{
                            Workload       = 'Applications'
                            Location       = '52655'
                            LocationSource = 'SaaS'
                            LocationType   = 'Individual'
                            Inclusions     = @(
                                @{
                                    Type     = 'Tenant'
                                    Identity = 'All'
                                }
                            )
                            Exclusions     = @(
                                @{
                                    Type     = 'IndividualResource'
                                    Identity = 'megan@contoso.com'
                                }
                            )
                        }
                    )
                    Ensure             = 'Present'
                    Credential         = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'SCFeatureConfiguration' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-FeatureConfiguration'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'SCFeatureConfiguration' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'SCFeatureConfiguration' -Property $testParams).Set()
                Should -Invoke -CommandName 'Set-FeatureConfiguration' -Exactly 1 -ParameterFilter {
                    $config = $ScenarioConfig | ConvertFrom-Json
                    $policyLocations = $Locations | ConvertFrom-Json
                    $config.Activities[0] -eq 'DownloadText' -and
                    $config.MinFileSizeInBytes -eq 1000 -and
                    $policyLocations[0].AddExclusions[0].Identity -eq 'megan@contoso.com' -and
                    $policyLocations[0].RemoveExclusions[0].Identity -eq 'adele@contoso.com' -and
                    $policyLocations[1].Workload -eq 'EndpointDevices' -and
                    $policyLocations[1].RemoveInclusions[0].Identity -eq 'All'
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'SCFeatureConfiguration' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-FeatureConfiguration'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
