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
    -DscResource 'IntuneMicrosoftTunnelConfiguration' -GenericStubModule $GenericStubPath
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

            Mock -CommandName New-MgBetaDeviceManagementMicrosoftTunnelConfiguration -MockWith {
            }

            Mock -CommandName Update-MgBetaDeviceManagementMicrosoftTunnelConfiguration -MockWith {
            }

            Mock -CommandName Remove-MgBetaDeviceManagementMicrosoftTunnelConfiguration -MockWith {
            }

            Mock -CommandName Get-MgBetaDeviceManagementMicrosoftTunnelConfiguration -MockWith {
                return @{
                    AdvancedSettings      = @(
                        @{
                            name  = 'FakeStringValue'
                            value = 'FakeStringValue'
                        }
                    )
                    DefaultDomainSuffix   = 'FakeStringValue'
                    Description           = 'FakeStringValue'
                    DisableUdpConnections = $true
                    DisplayName           = 'FakeStringValue'
                    DnsServers            = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    Id                    = 'FakeStringValue'
                    ListenPort            = 25
                    Network               = 'FakeStringValue'
                    RoleScopeTagIds       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    RouteExcludes         = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    RouteIncludes         = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    SplitDNS              = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                }
            }

            Invoke-Command -ScriptBlock $Global:DscHelper.InitializeRoleScopeTagCache

            Mock -CommandName Write-M365DSCHost -MockWith {
            }

            Mock -CommandName Save-M365DSCPartialExport -MockWith {
            }

            Mock -CommandName Update-M365DSCExportAuthenticationResults -MockWith {
                return @{}
            }

            Mock -CommandName Get-M365DSCExportContentForResource -MockWith {
                return "IntuneMicrosoftTunnelConfiguration 'TestInstance' {}`r`n"
            }

            $Script:exportedInstance = $null
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The instance should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    AdvancedSettings      = @{
                        Name  = 'FakeStringValue'
                        Value = 'FakeStringValue'
                    }
                    DefaultDomainSuffix   = 'FakeStringValue'
                    Description           = 'FakeStringValue'
                    DisableUdpConnections = $true
                    DisplayName           = 'FakeStringValue'
                    DnsServers            = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    Id                    = 'FakeStringValue'
                    ListenPort            = 25
                    Network               = 'FakeStringValue'
                    RoleScopeTagIds       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    RouteExcludes         = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    RouteIncludes         = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    SplitDNS              = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    Ensure                = 'Present'
                    Credential            = $Credential
                }

                Mock -CommandName Get-MgBetaDeviceManagementMicrosoftTunnelConfiguration -MockWith {
                    return $null
                }
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneMicrosoftTunnelConfiguration' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementMicrosoftTunnelConfiguration'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneMicrosoftTunnelConfiguration' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the instance without advanced settings from the Set method' {
                $testParams.Remove('AdvancedSettings')
                (New-M365DSCResourceInstance -ResourceName 'IntuneMicrosoftTunnelConfiguration' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgBetaDeviceManagementMicrosoftTunnelConfiguration' -Exactly 1 -ParameterFilter {
                    $BodyParameter.ContainsKey('advancedSettings') -and $BodyParameter.advancedSettings.Count -eq 0
                }
            }

            It 'Should create the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneMicrosoftTunnelConfiguration' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgBetaDeviceManagementMicrosoftTunnelConfiguration' -Exactly 1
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
                ((New-M365DSCResourceInstance -ResourceName 'IntuneMicrosoftTunnelConfiguration' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementMicrosoftTunnelConfiguration'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneMicrosoftTunnelConfiguration' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneMicrosoftTunnelConfiguration' -Property $testParams).Set()
                Should -Invoke -CommandName 'Remove-MgBetaDeviceManagementMicrosoftTunnelConfiguration' -Exactly 1
            }
        }

        Context -Name 'The instance exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    AdvancedSettings      = @{
                        Name  = 'FakeStringValue'
                        Value = 'FakeStringValue'
                    }
                    DefaultDomainSuffix   = 'FakeStringValue'
                    Description           = 'FakeStringValue'
                    DisableUdpConnections = $true
                    DisplayName           = 'FakeStringValue'
                    DnsServers            = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    Id                    = 'FakeStringValue'
                    ListenPort            = 25
                    Network               = 'FakeStringValue'
                    RoleScopeTagIds       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    RouteExcludes         = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    RouteIncludes         = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    SplitDNS              = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    Ensure                = 'Present'
                    Credential            = $Credential
                }
            }

            It 'Should return the expected values from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'IntuneMicrosoftTunnelConfiguration' -Property $testParams).Get().ToHashtable()
                $result.Ensure | Should -Be 'Present'
                $result.DefaultDomainSuffix | Should -Be 'FakeStringValue'
                $result.Description | Should -Be 'FakeStringValue'
                $result.DisableUdpConnections | Should -Be $true
                $result.DisplayName | Should -Be 'FakeStringValue'
                $result.DnsServers | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.Id | Should -Be 'FakeStringValue'
                $result.ListenPort | Should -Be 25
                $result.Network | Should -Be 'FakeStringValue'
                $result.RoleScopeTagIds | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.RouteExcludes | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.RouteIncludes | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.SplitDNS | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementMicrosoftTunnelConfiguration'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneMicrosoftTunnelConfiguration' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The instance exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    AdvancedSettings      = @{
                        Name  = 'FakeStringValue'
                        Value = 'FakeStringValue'
                    }
                    DefaultDomainSuffix   = 'FakeStringValueDrift' # Updated property
                    Description           = 'FakeStringValue'
                    DisableUdpConnections = $true
                    DisplayName           = 'FakeStringValue'
                    DnsServers            = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    Id                    = 'FakeStringValue'
                    ListenPort            = 25
                    Network               = 'FakeStringValue'
                    RoleScopeTagIds       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    RouteExcludes         = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    RouteIncludes         = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    SplitDNS              = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    Ensure                = 'Present'
                    Credential            = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneMicrosoftTunnelConfiguration' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementMicrosoftTunnelConfiguration'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneMicrosoftTunnelConfiguration' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneMicrosoftTunnelConfiguration' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaDeviceManagementMicrosoftTunnelConfiguration' -Exactly 1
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'IntuneMicrosoftTunnelConfiguration' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementMicrosoftTunnelConfiguration'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
