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
    -DscResource 'IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwnerBasic' -GenericStubModule $GenericStubPath
Describe -Name $Global:DscHelper.DescribeHeader -Fixture {
    InModuleScope -ModuleName $Global:DscHelper.ModuleName -ScriptBlock {
        Invoke-Command -ScriptBlock $Global:DscHelper.InitializeScript -NoNewScope
        BeforeAll {

            $secpasswd = ConvertTo-SecureString (New-Guid | Out-String) -AsPlainText -Force
            $Credential = New-Object System.Management.Automation.PSCredential ('tenantadmin@onmicrosoft.com', $secpasswd)

            Mock -ModuleName M365DSCUtil -CommandName Confirm-M365DSCDependencies -MockWith {
            }

            Mock -CommandName Get-PSSession -MockWith {
            }

            Mock -CommandName Remove-PSSession -MockWith {
            }

            Mock -CommandName Update-MgBetaDeviceManagementDeviceConfiguration -MockWith {
            }

            Mock -CommandName New-MgBetaDeviceManagementDeviceConfiguration -MockWith {
            }

            Mock -CommandName Remove-MgBetaDeviceManagementDeviceConfiguration -MockWith {
            }
            Mock -CommandName Update-DeviceConfigurationPolicyAssignment -MockWith {
            }
            Mock -CommandName New-M365DSCConnection -ModuleName '_Shared' -MockWith {
                return 'Credentials'
            }

            Mock -CommandName Get-M365DSCExportCachedCollection -MockWith {
                return Get-MgBetaDeviceManagementDeviceConfiguration
            }
            Mock -CommandName Get-MgBetaDeviceManagementDeviceConfiguration -MockWith {
                return @{
                    '@odata.type'                  = '#microsoft.graph.androidDeviceOwnerWiFiConfiguration'
                    MacAddressRandomizationMode    = 'automatic'
                    NetworkName                    = 'FakeStringValue'
                    PreSharedKey                   = 'FakeStringValue'
                    PreSharedKeyIsSet              = $True
                    WiFiSecurityType               = 'open'
                    ConnectAutomatically           = $True
                    ConnectWhenNetworkNameIsHidden = $True
                    ProxyAutomaticConfigurationUrl = 'FakeStringValue'
                    ProxyExclusionList             = 'FakeStringValue'
                    ProxyManualAddress             = 'FakeStringValue'
                    ProxyManualPort                = 25
                    ProxySettings                  = 'automatic'
                    Ssid                           = 'FakeStringValue'
                    Description                    = 'FakeStringValue'
                    DisplayName                    = 'FakeStringValue'
                    Id                             = 'FakeStringValue'
                }
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }
            $Script:exportedInstances =$null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwnerBasic should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    ConnectAutomatically           = $True
                    ConnectWhenNetworkNameIsHidden = $True
                    Description                    = 'FakeStringValue'
                    DisplayName                    = 'FakeStringValue'
                    Id                             = 'FakeStringValue'
                    MacAddressRandomizationMode    = 'automatic'
                    NetworkName                    = 'FakeStringValue'
                    PreSharedKey                   = 'FakeStringValue'
                    PreSharedKeyIsSet              = $True
                    ProxyAutomaticConfigurationUrl = 'FakeStringValue'
                    ProxyExclusionList             = 'FakeStringValue'
                    ProxyManualAddress             = 'FakeStringValue'
                    ProxyManualPort                = 25
                    ProxySettings                  = 'automatic'
                    Ssid                           = 'FakeStringValue'
                    WiFiSecurityType               = 'open'
                    Ensure                         = 'Present'
                    Credential                     = $Credential
                }

                Mock -CommandName Get-MgBetaDeviceManagementDeviceConfiguration -MockWith {
                    return $null
                }
            }
            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwnerBasic' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
                Should -Invoke -CommandName Get-MgBetaDeviceManagementDeviceConfiguration -Exactly 2 -ParameterFilter {
                    $Filter -like "*and not isof('microsoft.graph.androidDeviceOwnerEnterpriseWiFiConfiguration')"
                }
            }
            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwnerBasic' -Property $testParams).Test() | Should -Be $false
            }
            It 'Should create the policy from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwnerBasic' -Property $testParams).Set()
                Should -Invoke -CommandName New-MgBetaDeviceManagementDeviceConfiguration -Exactly 1 -ParameterFilter {
                    $BodyParameter.'@odata.type' -eq '#microsoft.graph.androidDeviceOwnerWiFiConfiguration'
                }
            }
        }

        Context -Name 'The IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwnerBasic exists but it SHOULD NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    ConnectAutomatically           = $True
                    ConnectWhenNetworkNameIsHidden = $True
                    Description                    = 'FakeStringValue'
                    DisplayName                    = 'FakeStringValue'
                    Id                             = 'FakeStringValue'
                    MacAddressRandomizationMode    = 'automatic'
                    NetworkName                    = 'FakeStringValue'
                    PreSharedKey                   = 'FakeStringValue'
                    PreSharedKeyIsSet              = $True
                    ProxyAutomaticConfigurationUrl = 'FakeStringValue'
                    ProxyExclusionList             = 'FakeStringValue'
                    ProxyManualAddress             = 'FakeStringValue'
                    ProxyManualPort                = 25
                    ProxySettings                  = 'automatic'
                    Ssid                           = 'FakeStringValue'
                    WiFiSecurityType               = 'open'
                    Ensure                         = 'Absent'
                    Credential                     = $Credential
                }
            }

            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwnerBasic' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwnerBasic' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the policy from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwnerBasic' -Property $testParams).Set()
                Should -Invoke -CommandName Remove-MgBetaDeviceManagementDeviceConfiguration -Exactly 1
            }
        }

        Context -Name 'The IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwnerBasic Exists and Values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    ConnectAutomatically           = $True
                    ConnectWhenNetworkNameIsHidden = $True
                    Description                    = 'FakeStringValue'
                    DisplayName                    = 'FakeStringValue'
                    Id                             = 'FakeStringValue'
                    MacAddressRandomizationMode    = 'automatic'
                    NetworkName                    = 'FakeStringValue'
                    PreSharedKey                   = 'UpdatedFakeStringValue'
                    PreSharedKeyIsSet              = $True
                    ProxyAutomaticConfigurationUrl = 'FakeStringValue'
                    ProxyExclusionList             = 'FakeStringValue'
                    ProxyManualAddress             = 'FakeStringValue'
                    ProxyManualPort                = 25
                    ProxySettings                  = 'automatic'
                    Ssid                           = 'FakeStringValue'
                    WiFiSecurityType               = 'open'
                    Ensure                         = 'Present'
                    Credential                     = $Credential
                }
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwnerBasic' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwnerBasic exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    ConnectAutomatically           = $False # Updated property
                    ConnectWhenNetworkNameIsHidden = $True
                    Description                    = 'FakeStringValue'
                    DisplayName                    = 'FakeStringValue'
                    Id                             = 'FakeStringValue'
                    MacAddressRandomizationMode    = 'automatic'
                    NetworkName                    = 'FakeStringValue'
                    PreSharedKey                   = 'FakeStringValue'
                    PreSharedKeyIsSet              = $True
                    ProxySettings                  = 'none' # Updated property
                    Ssid                           = 'FakeStringValue'
                    WiFiSecurityType               = 'open'
                    Ensure                         = 'Present'
                    Credential                     = $Credential
                }
            }

            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwnerBasic' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwnerBasic' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should call the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwnerBasic' -Property $testParams).Set()
                Should -Invoke -CommandName Update-MgBetaDeviceManagementDeviceConfiguration -Exactly 1 -ParameterFilter {
                    $BodyParameter.Keys -contains 'proxyManualAddress' -and
                    $null -eq $BodyParameter.proxyManualAddress -and
                    $null -eq $BodyParameter.proxyAutomaticConfigurationUrl
                }
            }
        }

        Context -Name 'ReverseDSC Tests' -Fixture {
            BeforeAll {
                $Global:PartialExportFileName = "$(New-Guid).partial.ps1"
                $testParams = @{
                    Credential = $Credential
                }
            }

            It 'Should Reverse Engineer resource from the Export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwnerBasic' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName Get-M365DSCExportCachedCollection -Exactly 1 -ParameterFilter {
                    $ODataType -eq 'microsoft.graph.androidDeviceOwnerWiFiConfiguration' -and
                    $ExcludeODataType -eq 'microsoft.graph.androidDeviceOwnerEnterpriseWiFiConfiguration'
                }
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
