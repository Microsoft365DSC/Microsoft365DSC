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
    -DscResource 'PlacesDesk' -GenericStubModule $GenericStubPath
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
            }

            Mock -CommandName Update-MgBetaPlace -MockWith {
            }

            Mock -CommandName Remove-MgBetaPlace -MockWith {
            }

            Mock -CommandName Get-MgBetaPlaceAsDesk -MockWith {
                return @{
                    '@odata.type'          = '#microsoft.graph.desk'
                    DisplayDeviceName      = 'FakeStringValue'
                    DisplayName            = 'FakeStringValue'
                    GeoCoordinates         = @{
                        altitude  = 2.5
                        latitude  = 2.5
                        longitude = 2.5
                    }
                    HeightAdjustableState  = 'enabled'
                    Id                     = 'FakeStringValue'
                    IsWheelChairAccessible = $true
                    Label                  = 'FakeStringValue'
                    Mode                   = @{
                        '@odata.type' = '#microsoft.graph.unavailablePlaceMode'
                        reason        = 'FakeStringValue'
                    }
                    ParentId               = 'FakeSectionId'
                    Phone                  = 'FakeStringValue'
                    Tags                   = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                }
            }

            Mock -CommandName Get-MgBetaPlaceAsBuilding -MockWith {
                return @{
                    DisplayName = 'FakeBuilding'
                    Id          = 'FakeBuildingId'
                }
            }

            Mock -CommandName Get-MgBetaPlaceAsFloor -MockWith {
                return @{
                    DisplayName = 'FakeFloor'
                    Id          = 'FakeFloorId'
                    ParentId    = 'FakeBuildingId'
                }
            }

            Mock -CommandName Get-MgBetaPlaceAsSection -MockWith {
                return @{
                    '@odata.type' = '#microsoft.graph.section'
                    DisplayName   = 'FakeSection'
                    Id            = 'FakeSectionId'
                    ParentId      = 'FakeFloorId'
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
                return "PlacesDesk 'TestInstance' {}`r`n"
            }

            $Script:exportedInstance = $null
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The instance should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    Building               = 'FakeBuilding'
                    DisplayDeviceName      = 'FakeStringValue'
                    DisplayName            = 'FakeStringValue'
                    Floor                  = 'FakeFloor'
                    GeoCoordinates         = @{
                        Altitude  = 2.5
                        Latitude  = 2.5
                        Longitude = 2.5
                    }
                    HeightAdjustableState  = 'enabled'
                    Id                     = 'FakeStringValue'
                    IsWheelChairAccessible = $true
                    Label                  = 'FakeStringValue'
                    Mode                   = @{
                        odataType = '#microsoft.graph.unavailablePlaceMode'
                        Reason    = 'FakeStringValue'
                    }
                    Phone                  = 'FakeStringValue'
                    Section                = 'FakeSection'
                    Tags                   = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    Ensure                 = 'Present'
                    Credential             = $Credential
                }

                Mock -CommandName Get-MgBetaPlaceAsDesk -MockWith {
                    return $null
                }
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'PlacesDesk' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
                Should -Invoke -CommandName 'Get-MgBetaPlaceAsDesk'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesDesk' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesDesk' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgBetaPlace' -Exactly 1 -ParameterFilter {
                    $BodyParameter.'@odata.type' -eq '#microsoft.graph.desk' -and $BodyParameter.parentId -eq 'FakeSectionId' -and $BodyParameter.mode.'@odata.type' -eq '#microsoft.graph.unavailablePlaceMode' -and -not $BodyParameter.ContainsKey('Section')
                }
            }
        }

        Context -Name 'The instance exists but it SHOULD NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    Building    = 'FakeBuilding'
                    DisplayName = 'FakeStringValue'
                    Floor       = 'FakeFloor'
                    Section     = 'FakeSection'
                    Ensure      = 'Absent'
                    Credential  = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'PlacesDesk' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaPlaceAsDesk'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesDesk' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesDesk' -Property $testParams).Set()
                Should -Invoke -CommandName 'Remove-MgBetaPlace' -Exactly 1 -ParameterFilter {
                    $PlaceId -eq 'FakeStringValue'
                }
                Should -Invoke -CommandName 'Update-MgBetaPlace' -Exactly 0
            }
        }

        Context -Name 'The instance exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Building               = 'FakeBuilding'
                    DisplayDeviceName      = 'FakeStringValue'
                    DisplayName            = 'FakeStringValue'
                    Floor                  = 'FakeFloor'
                    GeoCoordinates         = @{
                        Altitude  = 2.5
                        Latitude  = 2.5
                        Longitude = 2.5
                    }
                    HeightAdjustableState  = 'enabled'
                    Id                     = 'FakeStringValue'
                    IsWheelChairAccessible = $true
                    Label                  = 'FakeStringValue'
                    Mode                   = @{
                        odataType = '#microsoft.graph.unavailablePlaceMode'
                        Reason    = 'FakeStringValue'
                    }
                    Phone                  = 'FakeStringValue'
                    Section                = 'FakeSection'
                    Tags                   = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    Ensure                 = 'Present'
                    Credential             = $Credential
                }
            }

            It 'Should return the expected values from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'PlacesDesk' -Property $testParams).Get().ToHashtable()
                $result.Ensure | Should -Be 'Present'
                $result.Building | Should -Be 'FakeBuilding'
                $result.DisplayDeviceName | Should -Be 'FakeStringValue'
                $result.DisplayName | Should -Be 'FakeStringValue'
                $result.Floor | Should -Be 'FakeFloor'
                $result.HeightAdjustableState | Should -Be 'enabled'
                $result.Id | Should -Be 'FakeStringValue'
                $result.IsWheelChairAccessible | Should -Be $true
                $result.Label | Should -Be 'FakeStringValue'
                $result.Phone | Should -Be 'FakeStringValue'
                $result.Section | Should -Be 'FakeSection'
                $result.Tags | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.GeoCoordinates.Latitude | Should -Be 2.5
                $result.Mode.odataType | Should -Be '#microsoft.graph.unavailablePlaceMode'
                Should -Invoke -CommandName 'Get-MgBetaPlaceAsDesk'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesDesk' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The instance exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Building               = 'FakeBuilding'
                    DisplayDeviceName      = 'FakeStringValue'
                    DisplayName            = 'FakeStringValue'
                    Floor                  = 'FakeFloor'
                    GeoCoordinates         = @{
                        Altitude  = 2.5
                        Latitude  = 2.5
                        Longitude = 2.5
                    }
                    HeightAdjustableState  = 'enabled'
                    Id                     = 'FakeStringValue'
                    IsWheelChairAccessible = $true
                    Label                  = 'FakeStringValueDrift' # Updated property
                    Mode                   = @{
                        odataType = '#microsoft.graph.unavailablePlaceMode'
                        Reason    = 'FakeStringValue'
                    }
                    Phone                  = 'FakeStringValue'
                    Section                = 'FakeSection'
                    Tags                   = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    Ensure                 = 'Present'
                    Credential             = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'PlacesDesk' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaPlaceAsDesk'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesDesk' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesDesk' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgBetaPlace' -Exactly 0
                Should -Invoke -CommandName 'Update-MgBetaPlace' -Exactly 1 -ParameterFilter {
                    -not $BodyParameter.ContainsKey('parentId')
                }
            }
        }

        Context -Name 'The desk exists in another section' -Fixture {
            BeforeAll {
                $testParams = @{
                    Building    = 'FakeBuilding'
                    DisplayName = 'FakeStringValue'
                    Floor       = 'FakeFloor'
                    Id          = 'FakeStringValue'
                    Section     = 'AnotherSection'
                    Ensure      = 'Present'
                    Credential  = $Credential
                }
            }

            It 'Should throw from the Set method when the section does not exist' {
                { (New-M365DSCResourceInstance -ResourceName 'PlacesDesk' -Property $testParams).Set() } | Should -Throw -ExpectedMessage '*was not found*'
                Should -Invoke -CommandName 'Update-MgBetaPlace' -Exactly 0
            }

            It 'Should move the desk from the Set method' {
                Mock -CommandName Get-MgBetaPlaceAsSection -ParameterFilter { $All -or $PlaceId -eq 'AnotherSectionId' } -MockWith {
                    return @{
                        '@odata.type' = '#microsoft.graph.section'
                        DisplayName   = 'AnotherSection'
                        Id            = 'AnotherSectionId'
                        ParentId      = 'FakeFloorId'
                    }
                }

                (New-M365DSCResourceInstance -ResourceName 'PlacesDesk' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaPlace' -Exactly 1 -ParameterFilter {
                    $PlaceId -eq 'FakeStringValue' -and $BodyParameter.parentId -eq 'AnotherSectionId'
                }
            }
        }

        Context -Name 'The lookup returns a place of another type' -Fixture {
            BeforeAll {
                $testParams = @{
                    Building    = 'FakeBuilding'
                    DisplayName = 'FakeStringValue'
                    Floor       = 'FakeFloor'
                    Id          = 'FakeStringValue'
                    Section     = 'FakeSection'
                    Ensure      = 'Absent'
                    Credential  = $Credential
                }

                Mock -CommandName Get-MgBetaPlaceAsDesk -MockWith {
                    return $null
                }

                Mock -CommandName Get-MgBetaPlaceAsDesk -ParameterFilter { $PlaceId } -MockWith {
                    return @{
                        '@odata.type' = '#microsoft.graph.workspace'
                        Id            = 'FakeStringValue'
                    }
                }
            }

            It 'Should return Absent from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesDesk' -Property $testParams).Get().ToHashtable().Ensure | Should -Be 'Absent'
            }

            It 'Should not remove the other place from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesDesk' -Property $testParams).Set()
                Should -Invoke -CommandName 'Remove-MgBetaPlace' -Exactly 0
            }
        }

        Context -Name 'The places cannot be read' -Fixture {
            BeforeAll {
                $testParams = @{
                    Building    = 'FakeBuilding'
                    DisplayName = 'FakeStringValue'
                    Floor       = 'FakeFloor'
                    Section     = 'FakeSection'
                    Ensure      = 'Present'
                    Credential  = $Credential
                }

                Mock -CommandName Get-MgBetaPlaceAsDesk -MockWith {
                    return $null
                }

                Mock -CommandName Get-MgBetaPlaceAsDesk -ParameterFilter { $All } -MockWith {
                    throw 'Forbidden'
                }
            }

            It 'Should throw from the Get method' {
                { (New-M365DSCResourceInstance -ResourceName 'PlacesDesk' -Property $testParams).Get() } | Should -Throw -ExpectedMessage '*Forbidden*'
            }

            It 'Should not create the instance from the Set method' {
                { (New-M365DSCResourceInstance -ResourceName 'PlacesDesk' -Property $testParams).Set() } | Should -Throw -ExpectedMessage '*Forbidden*'
                Should -Invoke -CommandName 'New-MgBetaPlace' -Exactly 0
            }
        }

        Context -Name 'Desks with the same name exist in several sections' -Fixture {
            BeforeAll {
                $testParams = @{
                    Building    = 'FakeBuilding'
                    DisplayName = 'FakeStringValue'
                    Floor       = 'FakeFloor'
                    Section     = 'FakeSection'
                    Ensure      = 'Present'
                    Credential  = $Credential
                }

                Mock -CommandName Get-MgBetaPlaceAsDesk -MockWith {
                    return @(
                        @{
                            DisplayName = 'FakeStringValue'
                            Id          = 'AnotherDeskId'
                            ParentId    = 'AnotherSectionId'
                        },
                        @{
                            DisplayName = 'FakeStringValue'
                            Id          = 'FakeDeskId'
                            ParentId    = 'FakeSectionId'
                        }
                    )
                }

                Mock -CommandName Get-MgBetaPlaceAsSection -ParameterFilter { $PlaceId -eq 'AnotherSectionId' } -MockWith {
                    return @{
                        DisplayName = 'AnotherSection'
                        Id          = 'AnotherSectionId'
                        ParentId    = 'FakeFloorId'
                    }
                }
            }

            It 'Should return the desk of the specified section from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesDesk' -Property $testParams).Get().ToHashtable().Id | Should -Be 'FakeDeskId'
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'PlacesDesk' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-MgBetaPlaceAsDesk'
                Should -Invoke -CommandName 'Get-M365DSCExportContentForResource' -Exactly 1 -ParameterFilter {
                    $Results.Section -eq 'FakeSection' -and $Results.GeoCoordinates -like '*MSFT_MicrosoftGraphOutlookGeoCoordinates*'
                }
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
