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
    -DscResource 'PlacesRoom' -GenericStubModule $GenericStubPath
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

            Mock -CommandName Get-MgBetaPlaceAsRoom -MockWith {
                return @{
                    '@odata.type'          = '#microsoft.graph.room'
                    Address                = @{
                        city            = 'FakeStringValue'
                        countryOrRegion = 'FakeStringValue'
                        postalCode      = 'FakeStringValue'
                        state           = 'FakeStringValue'
                        street          = 'FakeStringValue'
                    }
                    AudioDeviceName        = 'FakeStringValue'
                    Building               = 'FakeStringValue'
                    Capacity               = 4
                    DisplayDeviceName      = 'FakeStringValue'
                    DisplayName            = 'FakeStringValue'
                    EmailAddress           = 'fake@contoso.com'
                    FloorLabel             = 'FakeStringValue'
                    FloorNumber            = 4
                    GeoCoordinates         = @{
                        altitude  = 2.5
                        latitude  = 2.5
                        longitude = 2.5
                    }
                    Id                     = 'FakeStringValue'
                    IsTeamsEnabled         = $true
                    IsWheelChairAccessible = $true
                    Label                  = 'FakeStringValue'
                    Nickname               = 'FakeStringValue'
                    ParentId               = 'FakeSectionId'
                    Phone                  = 'FakeStringValue'
                    Tags                   = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    VideoDeviceName        = 'FakeStringValue'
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
                return "PlacesRoom 'TestInstance' {}`r`n"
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
                    AudioDeviceName        = 'FakeStringValue'
                    Building               = 'FakeStringValue'
                    Capacity               = 4
                    DisplayDeviceName      = 'FakeStringValue'
                    DisplayName            = 'FakeStringValue'
                    EmailAddress           = 'fake@contoso.com'
                    FloorLabel             = 'FakeStringValue'
                    FloorNumber            = 4
                    GeoCoordinates         = @{
                        Altitude  = 2.5
                        Latitude  = 2.5
                        Longitude = 2.5
                    }
                    IsTeamsEnabled         = $true
                    IsWheelChairAccessible = $true
                    Label                  = 'FakeStringValue'
                    Nickname               = 'FakeStringValue'
                    ParentBuilding         = 'FakeBuilding'
                    ParentFloor            = 'FakeFloor'
                    ParentSection          = 'FakeSection'
                    Phone                  = 'FakeStringValue'
                    Tags                   = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    VideoDeviceName        = 'FakeStringValue'
                    Ensure                 = 'Present'
                    Credential             = $Credential
                }

                Mock -CommandName Get-MgBetaPlaceAsRoom -MockWith {
                    return $null
                }
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'PlacesRoom' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
                Should -Invoke -CommandName 'Get-MgBetaPlaceAsRoom'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesRoom' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the instance and set its properties from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesRoom' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgBetaPlace' -Exactly 1 -ParameterFilter {
                    $BodyParameter.'@odata.type' -eq '#microsoft.graph.room' -and $BodyParameter.emailAddress -eq 'fake@contoso.com' -and $BodyParameter.parentId -eq 'FakeSectionId' -and -not $BodyParameter.ContainsKey('address')
                }
                Should -Invoke -CommandName 'Update-MgBetaPlace' -Exactly 1 -ParameterFilter {
                    $PlaceId -eq 'fake@contoso.com' -and $BodyParameter.address.city -eq 'FakeStringValue' -and -not $BodyParameter.ContainsKey('emailAddress') -and -not $BodyParameter.ContainsKey('parentSection')
                }
            }
        }

        Context -Name 'The instance exists but it SHOULD NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    EmailAddress = 'fake@contoso.com'
                    Ensure       = 'Absent'
                    Credential   = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'PlacesRoom' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaPlaceAsRoom'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesRoom' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesRoom' -Property $testParams).Set()
                Should -Invoke -CommandName 'Remove-MgBetaPlace' -Exactly 1 -ParameterFilter {
                    $PlaceId -eq 'FakeStringValue'
                }
                Should -Invoke -CommandName 'Update-MgBetaPlace' -Exactly 0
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
                    AudioDeviceName        = 'FakeStringValue'
                    Building               = 'FakeStringValue'
                    Capacity               = 4
                    DisplayDeviceName      = 'FakeStringValue'
                    DisplayName            = 'FakeStringValue'
                    EmailAddress           = 'fake@contoso.com'
                    FloorLabel             = 'FakeStringValue'
                    FloorNumber            = 4
                    GeoCoordinates         = @{
                        Altitude  = 2.5
                        Latitude  = 2.5
                        Longitude = 2.5
                    }
                    IsTeamsEnabled         = $true
                    IsWheelChairAccessible = $true
                    Label                  = 'FakeStringValue'
                    Nickname               = 'FakeStringValue'
                    ParentBuilding         = 'FakeBuilding'
                    ParentFloor            = 'FakeFloor'
                    ParentSection          = 'FakeSection'
                    Phone                  = 'FakeStringValue'
                    Tags                   = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    VideoDeviceName        = 'FakeStringValue'
                    Ensure                 = 'Present'
                    Credential             = $Credential
                }
            }

            It 'Should return the expected values from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'PlacesRoom' -Property $testParams).Get().ToHashtable()
                $result.Ensure | Should -Be 'Present'
                $result.AudioDeviceName | Should -Be 'FakeStringValue'
                $result.Building | Should -Be 'FakeStringValue'
                $result.Capacity | Should -Be 4
                $result.DisplayDeviceName | Should -Be 'FakeStringValue'
                $result.DisplayName | Should -Be 'FakeStringValue'
                $result.EmailAddress | Should -Be 'fake@contoso.com'
                $result.FloorLabel | Should -Be 'FakeStringValue'
                $result.FloorNumber | Should -Be 4
                $result.IsTeamsEnabled | Should -Be $true
                $result.IsWheelChairAccessible | Should -Be $true
                $result.Label | Should -Be 'FakeStringValue'
                $result.Nickname | Should -Be 'FakeStringValue'
                $result.ParentBuilding | Should -Be 'FakeBuilding'
                $result.ParentFloor | Should -Be 'FakeFloor'
                $result.ParentSection | Should -Be 'FakeSection'
                $result.Phone | Should -Be 'FakeStringValue'
                $result.Tags | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.VideoDeviceName | Should -Be 'FakeStringValue'
                $result.Address.City | Should -Be 'FakeStringValue'
                $result.GeoCoordinates.Latitude | Should -Be 2.5
                Should -Invoke -CommandName 'Get-MgBetaPlaceAsRoom'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesRoom' -Property $testParams).Test() | Should -Be $true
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
                    AudioDeviceName        = 'FakeStringValue'
                    Building               = 'FakeStringValue'
                    Capacity               = 4
                    DisplayDeviceName      = 'FakeStringValue'
                    DisplayName            = 'FakeStringValue'
                    EmailAddress           = 'fake@contoso.com'
                    FloorLabel             = 'FakeStringValue'
                    FloorNumber            = 4
                    GeoCoordinates         = @{
                        Altitude  = 2.5
                        Latitude  = 2.5
                        Longitude = 2.5
                    }
                    IsTeamsEnabled         = $true
                    IsWheelChairAccessible = $true
                    Label                  = 'FakeStringValueDrift' # Updated property
                    Nickname               = 'FakeStringValue'
                    ParentBuilding         = 'FakeBuilding'
                    ParentFloor            = 'FakeFloor'
                    ParentSection          = 'FakeSection'
                    Phone                  = 'FakeStringValue'
                    Tags                   = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    VideoDeviceName        = 'FakeStringValue'
                    Ensure                 = 'Present'
                    Credential             = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'PlacesRoom' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaPlaceAsRoom'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesRoom' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesRoom' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgBetaPlace' -Exactly 0
                Should -Invoke -CommandName 'Update-MgBetaPlace' -Exactly 1 -ParameterFilter {
                    -not $BodyParameter.ContainsKey('parentId')
                }
            }
        }

        Context -Name 'The room exists in another section' -Fixture {
            BeforeAll {
                $testParams = @{
                    EmailAddress   = 'fake@contoso.com'
                    ParentBuilding = 'FakeBuilding'
                    ParentFloor    = 'FakeFloor'
                    ParentSection  = 'AnotherSection'
                    Ensure         = 'Present'
                    Credential     = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesRoom' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should throw from the Set method when the section does not exist' {
                { (New-M365DSCResourceInstance -ResourceName 'PlacesRoom' -Property $testParams).Set() } | Should -Throw -ExpectedMessage '*was not found*'
                Should -Invoke -CommandName 'Update-MgBetaPlace' -Exactly 0
            }

            It 'Should move the room from the Set method' {
                Mock -CommandName Get-MgBetaPlaceAsSection -ParameterFilter { $All -or $PlaceId -eq 'AnotherSectionId' } -MockWith {
                    return @{
                        '@odata.type' = '#microsoft.graph.section'
                        DisplayName   = 'AnotherSection'
                        Id            = 'AnotherSectionId'
                        ParentId      = 'FakeFloorId'
                    }
                }

                (New-M365DSCResourceInstance -ResourceName 'PlacesRoom' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaPlace' -Exactly 1 -ParameterFilter {
                    $PlaceId -eq 'fake@contoso.com' -and $BodyParameter.parentId -eq 'AnotherSectionId'
                }
            }

            It 'Should move the room to the floor when the section is empty' {
                $floorParams = $testParams.Clone()
                $floorParams.ParentSection = ''
                Mock -CommandName Get-MgBetaPlaceAsSection -ParameterFilter { $PlaceId -eq 'FakeFloorId' } -MockWith {
                    return @{
                        '@odata.type' = '#microsoft.graph.floor'
                        DisplayName   = 'FakeFloor'
                        Id            = 'FakeFloorId'
                        ParentId      = 'FakeBuildingId'
                    }
                }

                (New-M365DSCResourceInstance -ResourceName 'PlacesRoom' -Property $floorParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaPlace' -Exactly 1 -ParameterFilter {
                    $BodyParameter.parentId -eq 'FakeFloorId'
                }
            }
        }

        Context -Name 'The lookup returns a place of another type' -Fixture {
            BeforeAll {
                $testParams = @{
                    EmailAddress = 'fake@contoso.com'
                    Ensure       = 'Absent'
                    Credential   = $Credential
                }

                Mock -CommandName Get-MgBetaPlaceAsRoom -MockWith {
                    return $null
                }

                Mock -CommandName Get-MgBetaPlaceAsRoom -ParameterFilter { $PlaceId } -MockWith {
                    return @{
                        '@odata.type' = '#microsoft.graph.workspace'
                        Id            = 'FakeStringValue'
                    }
                }
            }

            It 'Should return Absent from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesRoom' -Property $testParams).Get().ToHashtable().Ensure | Should -Be 'Absent'
            }

            It 'Should not remove the other place from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesRoom' -Property $testParams).Set()
                Should -Invoke -CommandName 'Remove-MgBetaPlace' -Exactly 0
            }
        }

        Context -Name 'The places cannot be read' -Fixture {
            BeforeAll {
                $testParams = @{
                    EmailAddress = 'fake@contoso.com'
                    Ensure       = 'Present'
                    Credential   = $Credential
                }

                Mock -CommandName Get-MgBetaPlaceAsRoom -MockWith {
                    return $null
                }

                Mock -CommandName Get-MgBetaPlaceAsRoom -ParameterFilter { $All } -MockWith {
                    throw 'Forbidden'
                }
            }

            It 'Should throw from the Get method' {
                { (New-M365DSCResourceInstance -ResourceName 'PlacesRoom' -Property $testParams).Get() } | Should -Throw -ExpectedMessage '*Forbidden*'
            }

            It 'Should not create the instance from the Set method' {
                { (New-M365DSCResourceInstance -ResourceName 'PlacesRoom' -Property $testParams).Set() } | Should -Throw -ExpectedMessage '*Forbidden*'
                Should -Invoke -CommandName 'New-MgBetaPlace' -Exactly 0
            }
        }

        Context -Name 'Only the section of the parent is specified' -Fixture {
            BeforeAll {
                $testParams = @{
                    EmailAddress  = 'fake@contoso.com'
                    ParentSection = 'AnotherSection'
                    Ensure        = 'Present'
                    Credential    = $Credential
                }

                Mock -CommandName Get-MgBetaPlaceAsSection -ParameterFilter { $All -or $PlaceId -eq 'AnotherSectionId' } -MockWith {
                    return @{
                        '@odata.type' = '#microsoft.graph.section'
                        DisplayName   = 'AnotherSection'
                        Id            = 'AnotherSectionId'
                        ParentId      = 'FakeFloorId'
                    }
                }
            }

            It 'Should use the current building and floor from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'PlacesRoom' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaPlace' -Exactly 1 -ParameterFilter {
                    $BodyParameter.parentId -eq 'AnotherSectionId'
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'PlacesRoom' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-MgBetaPlaceAsRoom'
                Should -Invoke -CommandName 'Get-M365DSCExportContentForResource' -Exactly 1 -ParameterFilter {
                    $Results.ParentSection -eq 'FakeSection' -and $Results.GeoCoordinates -like '*MSFT_MicrosoftGraphOutlookGeoCoordinates*'
                }
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
