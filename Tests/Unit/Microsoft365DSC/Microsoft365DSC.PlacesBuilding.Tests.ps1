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
    -DscResource 'PlacesBuilding' -GenericStubModule $GenericStubPath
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

            Mock -CommandName New-MgBetaPlace -MockWith {
                return @{
                    Id = 'NewBuildingId'
                }
            }

            Mock -CommandName Wait-M365DSCCondition -MockWith {
                return $true
            }

            Mock -CommandName Update-MgBetaPlace -MockWith {
            }

            Mock -CommandName Remove-MgBetaPlace -MockWith {
            }

            Mock -CommandName Get-MgBetaPlaceAsBuilding -MockWith {
                return @{
                    Address                = @{
                        city            = 'FakeStringValue'
                        countryOrRegion = 'FakeStringValue'
                        postalCode      = 'FakeStringValue'
                        state           = 'FakeStringValue'
                        street          = 'FakeStringValue'
                    }
                    DisplayName            = 'FakeStringValue'
                    GeoCoordinates         = @{
                        altitude  = 2.5
                        latitude  = 2.5
                        longitude = 2.5
                    }
                    Id                     = 'FakeStringValue'
                    IsWheelChairAccessible = $true
                    Label                  = 'FakeStringValue'
                    ParentId               = 'FakeStringValue'
                    Phone                  = 'FakeStringValue'
                    ResourceLinks          = @(
                        @{
                            linkType = 'url'
                            name     = 'FakeStringValue'
                            value    = 'FakeStringValue'
                        }
                    )
                    Tags                   = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    WifiState              = 'enabled'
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
                return "PlacesBuilding 'TestInstance' {}`r`n"
            }

            $Script:exportedInstance = $null
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The instance should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    Address                = @{
                        City            = 'FakeStringValue'
                        CountryOrRegion = 'FakeStringValue'
                        PostalCode      = 'FakeStringValue'
                        State           = 'FakeStringValue'
                        Street          = 'FakeStringValue'
                    }
                    DisplayName            = 'FakeStringValue'
                    GeoCoordinates         = @{
                        Altitude  = 2.5
                        Latitude  = 2.5
                        Longitude = 2.5
                    }
                    Id                     = 'FakeStringValue'
                    IsWheelChairAccessible = $true
                    Label                  = 'FakeStringValue'
                    Phone                  = 'FakeStringValue'
                    ResourceLinks          = @{
                        LinkType = 'url'
                        Name     = 'FakeStringValue'
                        Value    = 'FakeStringValue'
                    }
                    Tags                   = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    WifiState              = 'enabled'
                    Ensure                 = 'Present'
                    Credential             = $Credential
                }

                Mock -CommandName Get-MgBetaPlaceAsBuilding -MockWith {
                    return $null
                }
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'PlacesBuilding' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
                Should -Invoke -CommandName 'Get-MgBetaPlaceAsBuilding'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesBuilding' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesBuilding' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgBetaPlace' -Exactly 1 -ParameterFilter {
                    $BodyParameter.'@odata.type' -eq '#microsoft.graph.building' -and $BodyParameter.address.city -eq 'FakeStringValue'
                }
                Should -Invoke -CommandName 'Remove-MgBetaPlace' -Exactly 0
            }

            It 'Should remove the building and throw from the Set method when Graph does not list it' {
                Mock -CommandName Wait-M365DSCCondition -MockWith {
                    return $false
                }

                { (New-M365DSCResourceInstance -ResourceName 'PlacesBuilding' -Property $testParams).Set() } | Should -Throw -ExpectedMessage '*EnableBuildings*'
                Should -Invoke -CommandName 'Remove-MgBetaPlace' -Exactly 1 -ParameterFilter { $PlaceId -eq 'NewBuildingId' }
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
                ((New-M365DSCResourceInstance -ResourceName 'PlacesBuilding' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaPlaceAsBuilding'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesBuilding' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesBuilding' -Property $testParams).Set()
                Should -Invoke -CommandName 'Remove-MgBetaPlace' -Exactly 1
            }
        }

        Context -Name 'The instance exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Address                = @{
                        City            = 'FakeStringValue'
                        CountryOrRegion = 'FakeStringValue'
                        PostalCode      = 'FakeStringValue'
                        State           = 'FakeStringValue'
                        Street          = 'FakeStringValue'
                    }
                    DisplayName            = 'FakeStringValue'
                    GeoCoordinates         = @{
                        Altitude  = 2.5
                        Latitude  = 2.5
                        Longitude = 2.5
                    }
                    Id                     = 'FakeStringValue'
                    IsWheelChairAccessible = $true
                    Label                  = 'FakeStringValue'
                    Phone                  = 'FakeStringValue'
                    ResourceLinks          = @{
                        LinkType = 'url'
                        Name     = 'FakeStringValue'
                        Value    = 'FakeStringValue'
                    }
                    Tags                   = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    WifiState              = 'enabled'
                    Ensure                 = 'Present'
                    Credential             = $Credential
                }
            }

            It 'Should return the expected values from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'PlacesBuilding' -Property $testParams).Get().ToHashtable()
                $result.Ensure | Should -Be 'Present'
                $result.DisplayName | Should -Be 'FakeStringValue'
                $result.Id | Should -Be 'FakeStringValue'
                $result.IsWheelChairAccessible | Should -Be $true
                $result.Label | Should -Be 'FakeStringValue'
                $result.Phone | Should -Be 'FakeStringValue'
                $result.Tags | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.WifiState | Should -Be 'enabled'
                Should -Invoke -CommandName 'Get-MgBetaPlaceAsBuilding'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesBuilding' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The instance exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Address                = @{
                        City            = 'FakeStringValue'
                        CountryOrRegion = 'FakeStringValue'
                        PostalCode      = 'FakeStringValue'
                        State           = 'FakeStringValue'
                        Street          = 'FakeStringValue'
                    }
                    DisplayName            = 'FakeStringValue'
                    GeoCoordinates         = @{
                        Altitude  = 2.5
                        Latitude  = 2.5
                        Longitude = 2.5
                    }
                    Id                     = 'FakeStringValue'
                    IsWheelChairAccessible = $true
                    Label                  = 'FakeStringValueDrift' # Updated property
                    Phone                  = 'FakeStringValue'
                    ResourceLinks          = @{
                        LinkType = 'url'
                        Name     = 'FakeStringValue'
                        Value    = 'FakeStringValue'
                    }
                    Tags                   = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    WifiState              = 'enabled'
                    Ensure                 = 'Present'
                    Credential             = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'PlacesBuilding' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaPlaceAsBuilding'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesBuilding' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesBuilding' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaPlace' -Exactly 1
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'PlacesBuilding' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-MgBetaPlaceAsBuilding'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
