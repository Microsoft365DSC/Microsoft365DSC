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
    -DscResource 'PlacesTenantSettings' -GenericStubModule $GenericStubPath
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

            Mock -CommandName Set-PlacesSettings -MockWith {
            }

            function New-PlacesSetting
            {
                param ($Name, $ScopedValues, $Collection = 'Places')

                $settingValues = @()
                foreach ($entry in $ScopedValues)
                {
                    $isBoolean = $entry.Value -is [System.Boolean]
                    $stringValue = ''
                    if (-not $isBoolean)
                    {
                        $stringValue = $entry.Value
                    }

                    $settingValues += @{
                        ScopeId    = $entry.ScopeId
                        ScopeValue = @{
                            HasBoolValue = $isBoolean
                            BoolValue    = $isBoolean -and $entry.Value
                            StringValue  = $stringValue
                        }
                    }
                }

                return @{
                    Name         = "$Collection.$Name"
                    ScopedValues = $settingValues
                }
            }

            $Script:groupScope = 'OID:53212aff-b481-41b1-970b-2ca512e6ae53@ef2a9712-22c7-4bcb-8a8c-bc2a4256201c'

            Mock -CommandName Get-PlacesSettings -ParameterFilter { $Collection -eq 'Presence' } -MockWith {
                return New-PlacesSetting -Collection 'Presence' -Name 'WorkplaceWifiNetworkSSIDList' -ScopedValues @{ ScopeId = 'Default'; Value = 'Corp;Guest' }
            }

            Mock -CommandName Get-PlacesSettings -ParameterFilter { $Collection -eq 'Places' } -MockWith {
                return @(
                    New-PlacesSetting -Name 'EnableBuildings' -ScopedValues @{ ScopeId = 'Default'; Value = $true }
                    New-PlacesSetting -Name 'EnablePlacesWebApp' -ScopedValues @{ ScopeId = 'Default'; Value = $true }
                    New-PlacesSetting -Name 'PlacesFinderEnabled' -ScopedValues @{ ScopeId = 'Default'; Value = $false }, @{ ScopeId = $Script:groupScope; Value = $true }
                    New-PlacesSetting -Name 'SpaceAnalyticsEnabled' -ScopedValues @{ ScopeId = 'Default'; Value = $false }
                    New-PlacesSetting -Name 'SpaceAnalyticsBuildingsList' -ScopedValues @{ ScopeId = 'Default'; Value = 'All' }
                )
            }

            Mock -CommandName Write-M365DSCHost -MockWith {
            }

            Mock -CommandName Update-M365DSCExportAuthenticationResults -MockWith {
                return @{}
            }

            Mock -CommandName Get-M365DSCExportContentForResource -MockWith {
                return "PlacesTenantSettings 'TestInstance' {}`r`n"
            }

            $Script:exportedInstance = $null
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The settings are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    EnableBuildings              = @('Default:true')
                    EnablePlacesWebApp           = @('Default:true')
                    IsSingleInstance             = 'Yes'
                    PlacesFinderEnabled          = @("$($Script:groupScope):true", 'Default:false')
                    SpaceAnalyticsBuildingsList  = 'Default:All'
                    SpaceAnalyticsEnabled        = @('Default:false')
                    WorkplaceWifiNetworkSSIDList = 'Default:Corp;Guest'
                    Credential                   = $Credential
                }
            }

            It 'Should return the scoped values from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'PlacesTenantSettings' -Property $testParams).Get().ToHashtable()
                $result.EnableBuildings | Should -Be @('Default:true')
                $result.EnablePlacesWebApp | Should -Be @('Default:true')
                $result.IsSingleInstance | Should -Be 'Yes'
                $result.PlacesFinderEnabled | Should -Be @('Default:false', "$($Script:groupScope):true")
                $result.SpaceAnalyticsBuildingsList | Should -Be 'Default:All'
                $result.SpaceAnalyticsEnabled | Should -Be @('Default:false')
                $result.WorkplaceWifiNetworkSSIDList | Should -Be 'Default:Corp;Guest'
                Should -Invoke -CommandName 'Get-PlacesSettings' -ParameterFilter { $ReadFromPrimary }
            }

            It 'Should return true from the Test method when the scopes are in another order' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesTenantSettings' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'A group scope is NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    IsSingleInstance    = 'Yes'
                    PlacesFinderEnabled = @('Default:false', "$($Script:groupScope):false") # Updated property
                    Credential          = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesTenantSettings' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update only the configured setting from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesTenantSettings' -Property $testParams).Set()
                Should -Invoke -CommandName 'Set-PlacesSettings' -Exactly 1 -ParameterFilter {
                    $PlacesFinderEnabled -eq "Default:false,$($Script:groupScope):false" -and
                    [System.String]::IsNullOrEmpty($EnableBuildings)
                }
            }

            It 'Should throw from the Set method when a service principal is specified' {
                $servicePrincipalParams = $testParams.Clone()
                $servicePrincipalParams.Remove('Credential')
                $servicePrincipalParams.ApplicationId = (New-Guid).Guid
                $servicePrincipalParams.TenantId = 'contoso.onmicrosoft.com'
                $servicePrincipalParams.CertificateThumbprint = 'ABCDEF'

                { (New-M365DSCResourceInstance -ResourceName 'PlacesTenantSettings' -Property $servicePrincipalParams).Set() } |
                    Should -Throw -ExpectedMessage '*cannot be updated with a service principal*'
                Should -Invoke -CommandName 'Set-PlacesSettings' -Exactly 0
            }
        }

        Context -Name 'The wireless networks are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    IsSingleInstance             = 'Yes'
                    WorkplaceWifiNetworkSSIDList = 'Default:Corp' # Updated property
                    Credential                   = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesTenantSettings' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update only the Presence collection from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesTenantSettings' -Property $testParams).Set()
                Should -Invoke -CommandName 'Set-PlacesSettings' -Exactly 1
                Should -Invoke -CommandName 'Set-PlacesSettings' -Exactly 1 -ParameterFilter {
                    $Collection -eq 'Presence' -and $WorkplaceWifiNetworkSSIDList -eq 'Default:Corp'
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'PlacesTenantSettings' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-PlacesSettings' -Exactly 2
                Should -Invoke -ModuleName '_Shared' -CommandName 'Save-M365DSCPartialExport' -Exactly 1
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
