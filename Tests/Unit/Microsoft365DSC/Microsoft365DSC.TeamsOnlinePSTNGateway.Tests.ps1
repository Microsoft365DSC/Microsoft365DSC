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
    -DscResource 'TeamsOnlinePSTNGateway' -GenericStubModule $GenericStubPath

Describe -Name $Global:DscHelper.DescribeHeader -Fixture {
    InModuleScope -ModuleName $Global:DscHelper.ModuleName -ScriptBlock {
        Invoke-Command -ScriptBlock $Global:DscHelper.InitializeScript -NoNewScope

        BeforeAll {
            $secpasswd = ConvertTo-SecureString ((New-Guid).ToString()) -AsPlainText -Force
            $Credential = New-Object System.Management.Automation.PSCredential ('tenantadmin@onmicrosoft.com', $secpasswd)

            $Global:PartialExportFileName = 'c:\TestPath'

            Mock -ModuleName M365DSCUtil -CommandName Confirm-M365DSCDependencies -MockWith {
            }

            Mock -CommandName Save-M365DSCPartialExport -MockWith {
            }

            Mock -CommandName New-M365DSCConnection -ModuleName '_Shared' -MockWith {
                return 'Credentials'
            }

            Mock -CommandName Get-CsOnlinePSTNGateway -MockWith {
                return @{
                    Identity                            = 'M365DSC-TestPolicy'
                    BypassMode                          = 'None'
                    Description                         = 'Contoso description'
                    Enabled                             = $true
                    FailoverResponseCodes               = 'Contoso failover response codes'
                    FailoverTimeSeconds                 = 1
                    ForwardCallHistory                  = $true
                    ForwardPai                          = $true
                    GatewayLbrEnabledUserOverride       = $true
                    GatewaySiteId                       = 'Contoso gateway site id'
                    GatewaySiteLbrEnabled               = $true
                    InboundPstnNumberTranslationRules   = @('StripCountryCode')
                    InboundTeamsNumberTranslationRules  = @('StripCountryCode')
                    InviteWithReplaces                  = 'ForceSupported'
                    IPAddressVersion                    = 'IPv4'
                    MaxConcurrentSessions               = 1
                    MediaBypass                         = $true
                    MediaRelayRoutingLocationOverride   = 'Contoso media relay routing location override'
                    OutboundPstnNumberTranslationRules  = @('StripCountryCode')
                    OutboundTeamsNumberTranslationRules = @('StripCountryCode')
                    PidfLoSupported                     = $true
                    ProxySbc                            = 'Contoso proxy sbc'
                    SendSipOptions                      = $true
                    SipSignalingPort                    = 1
                }
            }

            Mock -CommandName Set-CsOnlinePSTNGateway -MockWith {
            }

            Mock -CommandName New-CsOnlinePSTNGateway -MockWith {
            }

            Mock -CommandName Remove-CsOnlinePSTNGateway -MockWith {
            }

            Mock -CommandName Write-M365DSCHost -MockWith {
            }
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        Context -Name 'When the instance does not exist but should' -Fixture {
            BeforeAll {
                $testParams = @{
                    Identity                            = 'M365DSC-TestPolicy'
                    BypassMode                          = 'None'
                    Description                         = 'Contoso description'
                    Enabled                             = $true
                    FailoverResponseCodes               = 'Contoso failover response codes'
                    FailoverTimeSeconds                 = 1
                    ForwardCallHistory                  = $true
                    ForwardPai                          = $true
                    GatewayLbrEnabledUserOverride       = $true
                    GatewaySiteId                       = 'Contoso gateway site id'
                    GatewaySiteLbrEnabled               = $true
                    InboundPstnNumberTranslationRules   = @('StripCountryCode')
                    InboundTeamsNumberTranslationRules  = @('StripCountryCode')
                    InviteWithReplaces                  = 'ForceSupported'
                    IPAddressVersion                    = 'IPv4'
                    MaxConcurrentSessions               = 1
                    MediaBypass                         = $true
                    MediaRelayRoutingLocationOverride   = 'Contoso media relay routing location override'
                    OutboundPstnNumberTranslationRules  = @('StripCountryCode')
                    OutboundTeamsNumberTranslationRules = @('StripCountryCode')
                    PidfLoSupported                     = $true
                    ProxySbc                            = 'Contoso proxy sbc'
                    SendSipOptions                      = $true
                    SipSignalingPort                    = 1
                    Ensure                              = 'Present'
                    Credential                          = $Credential
                }

                Mock -CommandName Get-CsOnlinePSTNGateway -MockWith {
                    return $null
                }
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'TeamsOnlinePSTNGateway' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsOnlinePSTNGateway' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsOnlinePSTNGateway' -Property $testParams).Set()
                Should -Invoke -CommandName New-CsOnlinePSTNGateway -Exactly 1
            }
        }

        Context -Name 'When the instance exists and is not in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Identity                            = 'M365DSC-TestPolicy'
                    BypassMode                          = 'Always' # Drift
                    Description                         = 'Contoso description'
                    Enabled                             = $true
                    FailoverResponseCodes               = 'Contoso failover response codes'
                    FailoverTimeSeconds                 = 1
                    ForwardCallHistory                  = $true
                    ForwardPai                          = $true
                    GatewayLbrEnabledUserOverride       = $true
                    GatewaySiteId                       = 'Contoso gateway site id'
                    GatewaySiteLbrEnabled               = $true
                    InboundPstnNumberTranslationRules   = @('StripCountryCode')
                    InboundTeamsNumberTranslationRules  = @('StripCountryCode')
                    InviteWithReplaces                  = 'ForceSupported'
                    IPAddressVersion                    = 'IPv4'
                    MaxConcurrentSessions               = 1
                    MediaBypass                         = $true
                    MediaRelayRoutingLocationOverride   = 'Contoso media relay routing location override'
                    OutboundPstnNumberTranslationRules  = @('StripCountryCode')
                    OutboundTeamsNumberTranslationRules = @('StripCountryCode')
                    PidfLoSupported                     = $true
                    ProxySbc                            = 'Contoso proxy sbc'
                    SendSipOptions                      = $true
                    SipSignalingPort                    = 1
                    Ensure                              = 'Present'
                    Credential                          = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'TeamsOnlinePSTNGateway' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsOnlinePSTNGateway' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsOnlinePSTNGateway' -Property $testParams).Set()
                Should -Invoke -CommandName Set-CsOnlinePSTNGateway -Exactly 1
            }
        }

        Context -Name 'When the instance exists and is in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Identity                            = 'M365DSC-TestPolicy'
                    BypassMode                          = 'None'
                    Description                         = 'Contoso description'
                    Enabled                             = $true
                    FailoverResponseCodes               = 'Contoso failover response codes'
                    FailoverTimeSeconds                 = 1
                    ForwardCallHistory                  = $true
                    ForwardPai                          = $true
                    GatewayLbrEnabledUserOverride       = $true
                    GatewaySiteId                       = 'Contoso gateway site id'
                    GatewaySiteLbrEnabled               = $true
                    InboundPstnNumberTranslationRules   = @('StripCountryCode')
                    InboundTeamsNumberTranslationRules  = @('StripCountryCode')
                    InviteWithReplaces                  = 'ForceSupported'
                    IPAddressVersion                    = 'IPv4'
                    MaxConcurrentSessions               = 1
                    MediaBypass                         = $true
                    MediaRelayRoutingLocationOverride   = 'Contoso media relay routing location override'
                    OutboundPstnNumberTranslationRules  = @('StripCountryCode')
                    OutboundTeamsNumberTranslationRules = @('StripCountryCode')
                    PidfLoSupported                     = $true
                    ProxySbc                            = 'Contoso proxy sbc'
                    SendSipOptions                      = $true
                    SipSignalingPort                    = 1
                    Ensure                              = 'Present'
                    Credential                          = $Credential
                }
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsOnlinePSTNGateway' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'When the instance exists but should not' -Fixture {
            BeforeAll {
                $testParams = @{
                    Identity                            = 'M365DSC-TestPolicy'
                    BypassMode                          = 'None'
                    Description                         = 'Contoso description'
                    Enabled                             = $true
                    FailoverResponseCodes               = 'Contoso failover response codes'
                    FailoverTimeSeconds                 = 1
                    ForwardCallHistory                  = $true
                    ForwardPai                          = $true
                    GatewayLbrEnabledUserOverride       = $true
                    GatewaySiteId                       = 'Contoso gateway site id'
                    GatewaySiteLbrEnabled               = $true
                    InboundPstnNumberTranslationRules   = @('StripCountryCode')
                    InboundTeamsNumberTranslationRules  = @('StripCountryCode')
                    InviteWithReplaces                  = 'ForceSupported'
                    IPAddressVersion                    = 'IPv4'
                    MaxConcurrentSessions               = 1
                    MediaBypass                         = $true
                    MediaRelayRoutingLocationOverride   = 'Contoso media relay routing location override'
                    OutboundPstnNumberTranslationRules  = @('StripCountryCode')
                    OutboundTeamsNumberTranslationRules = @('StripCountryCode')
                    PidfLoSupported                     = $true
                    ProxySbc                            = 'Contoso proxy sbc'
                    SendSipOptions                      = $true
                    SipSignalingPort                    = 1
                    Ensure                              = 'Absent'
                    Credential                          = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsOnlinePSTNGateway' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsOnlinePSTNGateway' -Property $testParams).Set()
                Should -Invoke -CommandName Remove-CsOnlinePSTNGateway -Exactly 1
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'TeamsOnlinePSTNGateway' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
