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
    -DscResource 'IntuneSecurityBaselineWindows365ForAgents' -GenericStubModule $GenericStubPath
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

            Mock -CommandName New-MgBetaDeviceManagementConfigurationPolicy -MockWith {
            }

            Mock -CommandName Update-IntuneDeviceConfigurationPolicy -MockWith {
            }

            Mock -CommandName Remove-MgBetaDeviceManagementConfigurationPolicy -MockWith {
            }

            Mock -CommandName Get-MgBetaDeviceManagementConfigurationPolicy -MockWith {
                return @{
                    Id                = 'FakeStringValue'
                    Name              = 'FakeStringValue'
                    Description       = 'FakeStringValue'
                    RoleScopeTagIds   = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    settings          = @()
                    TemplateReference = @{
                        TemplateId = '63404a39-a0ac-468c-84f8-6a6461ada7f3_1'
                    }
                }
            }

            Invoke-Command -ScriptBlock $Global:DscHelper.InitializeRoleScopeTagCache

            Mock -CommandName Get-MgBetaDeviceManagementConfigurationPolicySetting -MockWith {
                return @{ Id = '0' }
            }

            Mock -CommandName Export-IntuneSettingCatalogPolicySettings -MockWith {
                return @{
                    AccessFromNetwork                                                                                   = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    AccountLogon_AuditCredentialValidation                                                              = 0
                    AccountLogonLogoff_AuditAccountLockout                                                              = 0
                    AccountLogonLogoff_AuditGroupMembership                                                             = 0
                    AccountLogonLogoff_AuditLogon                                                                       = 0
                    AccountLogonLogoff_AuditOtherLogonLogoffEvents                                                      = 0
                    AccountLogonLogoff_AuditSpecialLogon                                                                = 0
                    AccountManagement_AuditSecurityGroupManagement                                                      = 0
                    AccountManagement_AuditUserAccountManagement                                                        = 0
                    Accounts_LimitLocalAccountUseOfBlankPasswordsToConsoleLogonOnly                                     = 0
                    AddonManagement_RestrictCrashDetection                                                              = 0
                    Advanced_CertificateRevocation                                                                      = 0
                    Advanced_DisableEPMCompat                                                                           = 0
                    Advanced_DownloadSignatures                                                                         = 0
                    Advanced_EnableEnhancedProtectedMode                                                                = 0
                    Advanced_EnableEnhancedProtectedMode64Bit                                                           = 0
                    Advanced_EnableSSL3Fallback                                                                         = 0
                    Advanced_EnableSSL3FallbackOptions                                                                  = '0'
                    Advanced_InvalidSignatureBlock                                                                      = 0
                    Advanced_SetWinInetProtocols                                                                        = 0
                    Advanced_WinInetProtocolOptions                                                                     = '0'
                    AllowArchiveScanning                                                                                = 0
                    AllowBasic_1                                                                                        = 0
                    AllowBasic_2                                                                                        = 0
                    AllowBehaviorMonitoring                                                                             = 0
                    AllowCloudProtection                                                                                = 0
                    AllowDirectMemoryAccess                                                                             = 0
                    AllowEncryptionOracle                                                                               = 0
                    AllowEncryptionOracleDrop                                                                           = '0'
                    AllowFullScanRemovableDriveScanning                                                                 = 0
                    AllowGameDVR                                                                                        = 0
                    AllowIndexingEncryptedStoresOrItems                                                                 = 0
                    AllowIOAVProtection                                                                                 = 0
                    AllowLocalLogOn                                                                                     = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    AllowOnAccessProtection                                                                             = 0
                    AllowProtectedCreds                                                                                 = 0
                    AllowRealtimeMonitoring                                                                             = 0
                    AllowScriptScanning                                                                                 = 0
                    AllowSimpleDevicePassword                                                                           = 0
                    AllowUnencrypted_1                                                                                  = 0
                    AllowUnencrypted_2                                                                                  = 0
                    AllowWindowsInkWorkspace                                                                            = 0
                    AlphanumericDevicePasswordRequired                                                                  = 0
                    AppxRuntimeMicrosoftAccountsOptional                                                                = 0
                    AutomaticRestartSignOn                                                                              = 0
                    Autorun                                                                                             = 0
                    Autorun_Box                                                                                         = '181'
                    BackupFilesAndDirectories                                                                           = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockAbuseOfExploitedVulnerableSignedDrivers                                                        = 'off'
                    BlockAbuseOfExploitedVulnerableSignedDrivers_ASROnlyPerRuleExclusions                               = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockAdobeReaderFromCreatingChildProcesses                                                          = 'off'
                    BlockAdobeReaderFromCreatingChildProcesses_ASROnlyPerRuleExclusions                                 = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockAllOfficeApplicationsFromCreatingChildProcesses                                                = 'off'
                    BlockAllOfficeApplicationsFromCreatingChildProcesses_ASROnlyPerRuleExclusions                       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockCredentialStealingFromWindowsLocalSecurityAuthoritySubsystem                                   = 'off'
                    BlockCredentialStealingFromWindowsLocalSecurityAuthoritySubsystem_ASROnlyPerRuleExclusions          = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockExecutableContentFromEmailClientAndWebmail                                                     = 'off'
                    BlockExecutableContentFromEmailClientAndWebmail_ASROnlyPerRuleExclusions                            = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockExecutableFilesRunningUnlessTheyMeetPrevalenceAgeTrustedListCriterion                          = 'off'
                    BlockExecutableFilesRunningUnlessTheyMeetPrevalenceAgeTrustedListCriterion_ASROnlyPerRuleExclusions = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockExecutionOfPotentiallyObfuscatedScripts                                                        = 'off'
                    BlockExecutionOfPotentiallyObfuscatedScripts_ASROnlyPerRuleExclusions                               = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockJavaScriptOrVBScriptFromLaunchingDownloadedExecutableContent                                   = 'off'
                    BlockJavaScriptOrVBScriptFromLaunchingDownloadedExecutableContent_ASROnlyPerRuleExclusions          = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockOfficeApplicationsFromCreatingExecutableContent                                                = 'off'
                    BlockOfficeApplicationsFromCreatingExecutableContent_ASROnlyPerRuleExclusions                       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockOfficeApplicationsFromInjectingCodeIntoOtherProcesses                                          = 'off'
                    BlockOfficeApplicationsFromInjectingCodeIntoOtherProcesses_ASROnlyPerRuleExclusions                 = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockOfficeCommunicationAppFromCreatingChildProcesses                                               = 'off'
                    BlockOfficeCommunicationAppFromCreatingChildProcesses_ASROnlyPerRuleExclusions                      = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockPersistenceThroughWMIEventSubscription                                                         = 'off'
                    BlockProcessCreationsFromPSExecAndWMICommands                                                       = 'off'
                    BlockProcessCreationsFromPSExecAndWMICommands_ASROnlyPerRuleExclusions                              = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockRebootingMachineInSafeMode                                                                     = 'off'
                    BlockRebootingMachineInSafeMode_ASROnlyPerRuleExclusions                                            = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockUntrustedUnsignedProcessesThatRunFromUSB                                                       = 'off'
                    BlockUntrustedUnsignedProcessesThatRunFromUSB_ASROnlyPerRuleExclusions                              = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockUseOfCopiedOrImpersonatedSystemTools                                                           = 'off'
                    BlockUseOfCopiedOrImpersonatedSystemTools_ASROnlyPerRuleExclusions                                  = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockWebshellCreationForServers                                                                     = 'off'
                    BlockWebshellCreationForServers_ASROnlyPerRuleExclusions                                            = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockWin32APICallsFromOfficeMacros                                                                  = 'off'
                    BlockWin32APICallsFromOfficeMacros_ASROnlyPerRuleExclusions                                         = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    Channel_LogMaxSize_1                                                                                = 0
                    Channel_LogMaxSize_1_Channel_LogMaxSize                                                             = 1024
                    Channel_LogMaxSize_2                                                                                = 0
                    Channel_LogMaxSize_2_Channel_LogMaxSize                                                             = 20480
                    Channel_LogMaxSize_4                                                                                = 0
                    Channel_LogMaxSize_4_Channel_LogMaxSize                                                             = 1024
                    CloudBlockLevel                                                                                     = 0
                    CloudExtendedTimeout                                                                                = 0
                    ConfigureLsaProtectedProcess                                                                        = 0
                    ConfigureSystemGuardLaunch                                                                          = 0
                    CPL_Personalization_NoLockScreenCamera                                                              = 0
                    CPL_Personalization_NoLockScreenSlideshow                                                           = 0
                    CreateGlobalObjects                                                                                 = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    CreatePageFile                                                                                      = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    CSE_NOBACKGROUND10                                                                                  = 0
                    CSE_NOCHANGES10                                                                                     = 0
                    CSE_Registry                                                                                        = 0
                    DebugPrograms                                                                                       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    DefaultPluginsSetting_DefaultPluginsSetting                                                         = '2'
                    DenyAccessFromNetwork                                                                               = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    DenyRemoteDesktopServicesLogOn                                                                      = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    DetailedTracking_AuditPNPActivity                                                                   = 0
                    DetailedTracking_AuditProcessCreation                                                               = 0
                    DeviceEnumerationPolicy                                                                             = 0
                    DeviceInstall_Classes_Deny                                                                          = 0
                    DeviceInstall_Classes_Deny_List                                                                     = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    DeviceInstall_Classes_Deny_Retroactive                                                              = 0
                    DevicePasswordEnabled                                                                               = 0
                    DevicePasswordExpiration                                                                            = 0
                    DevicePasswordHistory                                                                               = 0
                    Disable_Downloading_of_Enclosures                                                                   = 0
                    Disable_Managing_Safety_Filter_IE9                                                                  = 0
                    Disable_Security_Settings_Check                                                                     = 0
                    DisableBlockAtFirstSeen                                                                             = 0
                    DisableIPSourceRouting                                                                              = '0'
                    DisableIPSourceRoutingIPv6                                                                          = '0'
                    DisableLocalAdminMerge                                                                              = 0
                    DisablePerUserActiveXInstall                                                                        = 0
                    DisableRoutinelyTakingAction                                                                        = 0
                    DisableRunAs                                                                                        = 0
                    DisableSafetyFilterOverride                                                                         = 0
                    DisableSafetyFilterOverrideForAppRepUnknown                                                         = 0
                    DisableWebPnPDownload_2                                                                             = 0
                    DisallowDigest                                                                                      = 0
                    DomainProfile_AllowLocalIpsecPolicyMerge                                                            = 'false'
                    DomainProfile_AllowLocalPolicyMerge                                                                 = 'false'
                    DomainProfile_AuthAppsAllowUserPrefMerge                                                            = 'false'
                    DomainProfile_DefaultInboundAction                                                                  = 0
                    DomainProfile_DefaultOutboundAction                                                                 = 0
                    DomainProfile_DisableInboundNotifications                                                           = 'false'
                    DomainProfile_DisableStealthMode                                                                    = 'false'
                    DomainProfile_DisableStealthModeIpsecSecuredPacketExemption                                         = 'false'
                    DomainProfile_DisableUnicastResponsesToMulticastBroadcast                                           = 'false'
                    DomainProfile_EnableFirewall                                                                        = 'false'
                    DomainProfile_EnableLogDroppedPackets                                                               = 'false'
                    DomainProfile_EnableLogIgnoredRules                                                                 = 'false'
                    DomainProfile_EnableLogSuccessConnections                                                           = 'false'
                    DomainProfile_GlobalPortsAllowUserPrefMerge                                                         = 'false'
                    DomainProfile_LogFilePath                                                                           = 'FakeStringValue'
                    DomainProfile_LogMaxFileSize                                                                        = 0
                    DomainProfile_Shielded                                                                              = 'false'
                    edge_SSLVersionMin                                                                                  = 0
                    EnableFileHashComputation                                                                           = 0
                    EnableInsecureGuestLogons                                                                           = 0
                    EnableNetworkProtection                                                                             = 0
                    EnableScriptBlockInvocationLogging                                                                  = 0
                    EnableScriptBlockLogging                                                                            = 0
                    EnableSmartScreen                                                                                   = 0
                    EnableSmartScreenDropdown                                                                           = 'Block'
                    EnableSmartScreenInShell                                                                            = 0
                    EnableVirtualizationBasedSecurity                                                                   = 0
                    EnumerateAdministrators                                                                             = 0
                    hardeneduncpaths_Pol_HardenedPaths                                                                  = 0
                    HideExclusionsFromLocalAdmins                                                                       = 1
                    HypervisorEnforcedCodeIntegrity                                                                     = 0
                    IE9SafetyFilterOptions                                                                              = '0'
                    IESF_PolicyExplorerProcesses_10                                                                     = 0
                    IESF_PolicyExplorerProcesses_11                                                                     = 0
                    IESF_PolicyExplorerProcesses_12                                                                     = 0
                    IESF_PolicyExplorerProcesses_3                                                                      = 0
                    IESF_PolicyExplorerProcesses_5                                                                      = 0
                    IESF_PolicyExplorerProcesses_6                                                                      = 0
                    IESF_PolicyExplorerProcesses_8                                                                      = 0
                    IESF_PolicyExplorerProcesses_9                                                                      = 0
                    ImpersonateClient                                                                                   = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    InteractiveLogon_MachineInactivityLimit                                                             = 0
                    InteractiveLogon_SmartCardRemovalBehavior                                                           = '0'
                    IZ_Partname1200                                                                                     = '65536'
                    IZ_Partname1400                                                                                     = '0'
                    IZ_Partname1402                                                                                     = '0'
                    IZ_Partname1405                                                                                     = '0'
                    IZ_Partname1608                                                                                     = '0'
                    IZ_Partname1803                                                                                     = '0'
                    IZ_Partname2000                                                                                     = '0'
                    IZ_Policy_AllowScriptlets_1                                                                         = 0
                    IZ_Policy_AllowScriptlets_1_IZ_Partname1209                                                         = '0'
                    IZ_Policy_AllowScriptlets_7                                                                         = 0
                    IZ_Policy_AllowScriptlets_7_IZ_Partname1209                                                         = '0'
                    IZ_Policy_LocalPathForUpload_1                                                                      = 0
                    IZ_Policy_LocalPathForUpload_1_IZ_Partname160A                                                      = '0'
                    IZ_Policy_LocalPathForUpload_7                                                                      = 0
                    IZ_Policy_LocalPathForUpload_7_IZ_Partname160A                                                      = '0'
                    IZ_Policy_Phishing_1                                                                                = 0
                    IZ_Policy_Phishing_1_IZ_Partname2301                                                                = '0'
                    IZ_Policy_Phishing_2                                                                                = 0
                    IZ_Policy_Phishing_2_IZ_Partname2301                                                                = '0'
                    IZ_Policy_Phishing_7                                                                                = 0
                    IZ_Policy_Phishing_7_IZ_Partname2301                                                                = '0'
                    IZ_Policy_Phishing_8                                                                                = 0
                    IZ_Policy_Phishing_8_IZ_Partname2301                                                                = '0'
                    IZ_Policy_ScriptStatusBar_1                                                                         = 0
                    IZ_Policy_ScriptStatusBar_1_IZ_Partname2103                                                         = '0'
                    IZ_Policy_ScriptStatusBar_7                                                                         = 0
                    IZ_Policy_ScriptStatusBar_7_IZ_Partname2103                                                         = '0'
                    IZ_Policy_TurnOnProtectedMode_1                                                                     = 0
                    IZ_Policy_TurnOnProtectedMode_1_IZ_Partname2500                                                     = '0'
                    IZ_Policy_TurnOnProtectedMode_7                                                                     = 0
                    IZ_Policy_TurnOnProtectedMode_7_IZ_Partname2500                                                     = '0'
                    IZ_Policy_UnsafeFiles_1                                                                             = 0
                    IZ_Policy_UnsafeFiles_1_IZ_Partname1806                                                             = '0'
                    IZ_Policy_UnsafeFiles_7                                                                             = 0
                    IZ_Policy_UnsafeFiles_7_IZ_Partname1806                                                             = '0'
                    IZ_Policy_WebBrowserControl_1                                                                       = 0
                    IZ_Policy_WebBrowserControl_1_IZ_Partname1206                                                       = '0'
                    IZ_Policy_WebBrowserControl_7                                                                       = 0
                    IZ_Policy_WebBrowserControl_7_IZ_Partname1206                                                       = '0'
                    IZ_Policy_XAML_1                                                                                    = 0
                    IZ_Policy_XAML_1_IZ_Partname2402                                                                    = '0'
                    IZ_Policy_XAML_7                                                                                    = 0
                    IZ_Policy_XAML_7_IZ_Partname2402                                                                    = '0'
                    IZ_PolicyAccessDataSourcesAcrossDomains_1                                                           = 0
                    IZ_PolicyAccessDataSourcesAcrossDomains_1_IZ_Partname1406                                           = '0'
                    IZ_PolicyAccessDataSourcesAcrossDomains_7                                                           = 0
                    IZ_PolicyAccessDataSourcesAcrossDomains_7_IZ_Partname1406                                           = '0'
                    IZ_PolicyActiveScripting_7                                                                          = 0
                    IZ_PolicyAllowMETAREFRESH_7                                                                         = 0
                    IZ_PolicyAllowPasteViaScript_1                                                                      = 0
                    IZ_PolicyAllowPasteViaScript_1_IZ_Partname1407                                                      = '0'
                    IZ_PolicyAllowPasteViaScript_7                                                                      = 0
                    IZ_PolicyAllowPasteViaScript_7_IZ_Partname1407                                                      = '0'
                    IZ_PolicyAllowTDCControl_Both_Internet                                                              = 0
                    IZ_PolicyAllowTDCControl_Both_Internet_IZ_Partname120c                                              = '3'
                    IZ_PolicyAllowTDCControl_Both_Restricted                                                            = 0
                    IZ_PolicyAllowTDCControl_Both_Restricted_IZ_Partname120c                                            = '3'
                    IZ_PolicyAllowVBScript_1                                                                            = 0
                    IZ_PolicyAllowVBScript_1_IZ_Partname140C                                                            = '0'
                    IZ_PolicyAllowVBScript_7                                                                            = 0
                    IZ_PolicyAllowVBScript_7_IZ_Partname140C                                                            = '0'
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_1                                                     = 0
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_1_IZ_Partname270C                                     = '3'
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_3                                                     = 0
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_3_IZ_Partname270C                                     = '3'
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_5                                                     = 0
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_5_IZ_Partname270C                                     = '3'
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_7                                                     = 0
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_7_IZ_Partname270C                                     = '3'
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_9                                                     = 0
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_9_IZ_Partname270C                                     = '3'
                    IZ_PolicyBinaryBehaviors_7                                                                          = 0
                    IZ_PolicyBlockPopupWindows_1                                                                        = 0
                    IZ_PolicyBlockPopupWindows_1_IZ_Partname1809                                                        = '0'
                    IZ_PolicyBlockPopupWindows_7                                                                        = 0
                    IZ_PolicyBlockPopupWindows_7_IZ_Partname1809                                                        = '0'
                    IZ_PolicyDownloadSignedActiveX_1                                                                    = 0
                    IZ_PolicyDownloadSignedActiveX_1_IZ_Partname1001                                                    = '0'
                    IZ_PolicyDownloadSignedActiveX_7                                                                    = 0
                    IZ_PolicyDownloadSignedActiveX_7_IZ_Partname1001                                                    = '0'
                    IZ_PolicyDownloadUnsignedActiveX_1                                                                  = 0
                    IZ_PolicyDownloadUnsignedActiveX_1_IZ_Partname1004                                                  = '0'
                    IZ_PolicyDownloadUnsignedActiveX_7                                                                  = 0
                    IZ_PolicyDownloadUnsignedActiveX_7_IZ_Partname1004                                                  = '0'
                    IZ_PolicyDragDropAcrossDomainsAcrossWindows_Both_Internet                                           = 0
                    IZ_PolicyDragDropAcrossDomainsAcrossWindows_Both_Internet_IZ_Partname2709                           = '0'
                    IZ_PolicyDragDropAcrossDomainsAcrossWindows_Both_Restricted                                         = 0
                    IZ_PolicyDragDropAcrossDomainsAcrossWindows_Both_Restricted_IZ_Partname2709                         = '0'
                    IZ_PolicyDragDropAcrossDomainsWithinWindow_Both_Internet                                            = 0
                    IZ_PolicyDragDropAcrossDomainsWithinWindow_Both_Internet_IZ_Partname2708                            = '0'
                    IZ_PolicyDragDropAcrossDomainsWithinWindow_Both_Restricted                                          = 0
                    IZ_PolicyDragDropAcrossDomainsWithinWindow_Both_Restricted_IZ_Partname2708                          = '0'
                    IZ_PolicyDropOrPasteFiles_1                                                                         = 0
                    IZ_PolicyDropOrPasteFiles_1_IZ_Partname1802                                                         = '0'
                    IZ_PolicyDropOrPasteFiles_7                                                                         = 0
                    IZ_PolicyDropOrPasteFiles_7_IZ_Partname1802                                                         = '0'
                    IZ_PolicyFileDownload_7                                                                             = 0
                    IZ_PolicyJavaPermissions_1                                                                          = 0
                    IZ_PolicyJavaPermissions_1_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_10                                                                         = 0
                    IZ_PolicyJavaPermissions_10_IZ_Partname1C00                                                         = '65536'
                    IZ_PolicyJavaPermissions_3                                                                          = 0
                    IZ_PolicyJavaPermissions_3_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_4                                                                          = 0
                    IZ_PolicyJavaPermissions_4_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_5                                                                          = 0
                    IZ_PolicyJavaPermissions_5_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_6                                                                          = 0
                    IZ_PolicyJavaPermissions_6_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_7                                                                          = 0
                    IZ_PolicyJavaPermissions_7_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_8                                                                          = 0
                    IZ_PolicyJavaPermissions_8_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_9                                                                          = 0
                    IZ_PolicyJavaPermissions_9_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyLaunchAppsAndFilesInIFRAME_1                                                               = 0
                    IZ_PolicyLaunchAppsAndFilesInIFRAME_1_IZ_Partname1804                                               = '0'
                    IZ_PolicyLaunchAppsAndFilesInIFRAME_7                                                               = 0
                    IZ_PolicyLaunchAppsAndFilesInIFRAME_7_IZ_Partname1804                                               = '0'
                    IZ_PolicyLogon_1                                                                                    = 0
                    IZ_PolicyLogon_1_IZ_Partname1A00                                                                    = '196608'
                    IZ_PolicyLogon_7                                                                                    = 0
                    IZ_PolicyLogon_7_IZ_Partname1A00                                                                    = '196608'
                    IZ_PolicyNavigateSubframesAcrossDomains_1                                                           = 0
                    IZ_PolicyNavigateSubframesAcrossDomains_1_IZ_Partname1607                                           = '0'
                    IZ_PolicyNavigateSubframesAcrossDomains_7                                                           = 0
                    IZ_PolicyNavigateSubframesAcrossDomains_7_IZ_Partname1607                                           = '0'
                    IZ_PolicyNotificationBarDownloadURLaction_1                                                         = 0
                    IZ_PolicyNotificationBarDownloadURLaction_1_IZ_Partname2200                                         = '0'
                    IZ_PolicyNotificationBarDownloadURLaction_7                                                         = 0
                    IZ_PolicyNotificationBarDownloadURLaction_7_IZ_Partname2200                                         = '0'
                    IZ_PolicyOnlyAllowApprovedDomainsToUseActiveXWithoutPrompt_Both_Internet                            = 0
                    IZ_PolicyOnlyAllowApprovedDomainsToUseActiveXWithoutPrompt_Both_Internet_IZ_Partname120b            = '3'
                    IZ_PolicyOnlyAllowApprovedDomainsToUseActiveXWithoutPrompt_Both_Restricted                          = 0
                    IZ_PolicyOnlyAllowApprovedDomainsToUseActiveXWithoutPrompt_Both_Restricted_IZ_Partname120b          = '3'
                    IZ_PolicyRunActiveXControls_7                                                                       = 0
                    IZ_PolicyScriptActiveXMarkedSafe_7                                                                  = 0
                    IZ_PolicyScriptActiveXNotMarkedSafe_1                                                               = 0
                    IZ_PolicyScriptActiveXNotMarkedSafe_1_IZ_Partname1201                                               = '0'
                    IZ_PolicyScriptActiveXNotMarkedSafe_3                                                               = 0
                    IZ_PolicyScriptActiveXNotMarkedSafe_3_IZ_Partname1201                                               = '0'
                    IZ_PolicyScriptActiveXNotMarkedSafe_5                                                               = 0
                    IZ_PolicyScriptActiveXNotMarkedSafe_5_IZ_Partname1201                                               = '0'
                    IZ_PolicyScriptActiveXNotMarkedSafe_7                                                               = 0
                    IZ_PolicyScriptActiveXNotMarkedSafe_7_IZ_Partname1201                                               = '0'
                    IZ_PolicyScriptingOfJavaApplets_7                                                                   = 0
                    IZ_PolicySignedFrameworkComponentsURLaction_1                                                       = 0
                    IZ_PolicySignedFrameworkComponentsURLaction_1_IZ_Partname2001                                       = '0'
                    IZ_PolicySignedFrameworkComponentsURLaction_7                                                       = 0
                    IZ_PolicySignedFrameworkComponentsURLaction_7_IZ_Partname2001                                       = '0'
                    IZ_PolicyTurnOnXSSFilter_Both_Internet                                                              = 0
                    IZ_PolicyTurnOnXSSFilter_Both_Internet_IZ_Partname1409                                              = '0'
                    IZ_PolicyTurnOnXSSFilter_Both_Restricted                                                            = 0
                    IZ_PolicyTurnOnXSSFilter_Both_Restricted_IZ_Partname1409                                            = '0'
                    IZ_PolicyUnsignedFrameworkComponentsURLaction_1                                                     = 0
                    IZ_PolicyUnsignedFrameworkComponentsURLaction_1_IZ_Partname2004                                     = '0'
                    IZ_PolicyUnsignedFrameworkComponentsURLaction_7                                                     = 0
                    IZ_PolicyUnsignedFrameworkComponentsURLaction_7_IZ_Partname2004                                     = '0'
                    IZ_PolicyUserdataPersistence_1                                                                      = 0
                    IZ_PolicyUserdataPersistence_1_IZ_Partname1606                                                      = '0'
                    IZ_PolicyUserdataPersistence_7                                                                      = 0
                    IZ_PolicyUserdataPersistence_7_IZ_Partname1606                                                      = '0'
                    IZ_PolicyWarnCertMismatch                                                                           = 0
                    IZ_PolicyWindowsRestrictionsURLaction_1                                                             = 0
                    IZ_PolicyWindowsRestrictionsURLaction_1_IZ_Partname2102                                             = '0'
                    IZ_PolicyWindowsRestrictionsURLaction_7                                                             = 0
                    IZ_PolicyWindowsRestrictionsURLaction_7_IZ_Partname2102                                             = '0'
                    IZ_PolicyZoneElevationURLaction_1                                                                   = 0
                    IZ_PolicyZoneElevationURLaction_1_IZ_Partname2101                                                   = '0'
                    IZ_PolicyZoneElevationURLaction_7                                                                   = 0
                    IZ_PolicyZoneElevationURLaction_7_IZ_Partname2101                                                   = '0'
                    IZ_UNCAsIntranet                                                                                    = 0
                    LetAppsActivateWithVoiceAboveLock                                                                   = 0
                    LoadUnloadDeviceDrivers                                                                             = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    LsaCfgFlags                                                                                         = 0
                    ManageAuditingAndSecurityLog                                                                        = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    ManageVolume                                                                                        = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    MaxDevicePasswordFailedAttempts                                                                     = 0
                    MaxInactivityTimeDeviceLock                                                                         = 0
                    MicrosoftEdge_ContentSettings_DefaultPluginsSetting                                                 = 0
                    MicrosoftNetworkClient_DigitallySignCommunicationsAlways                                            = 1
                    MicrosoftNetworkClient_SendUnencryptedPasswordToThirdPartySMBServers                                = 1
                    MicrosoftNetworkServer_DigitallySignCommunicationsAlways                                            = 1
                    MinDevicePasswordComplexCharacters                                                                  = 1
                    MinDevicePasswordLength                                                                             = 4
                    ModifyFirmwareEnvironment                                                                           = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    MSIAllowUserControlOverInstall                                                                      = 0
                    MSIAlwaysInstallWithElevatedPrivileges                                                              = 0
                    NC_ShowSharedAccessUI                                                                               = 0
                    NetworkAccess_DoNotAllowAnonymousEnumerationOfSAMAccounts                                           = 1
                    NetworkAccess_DoNotAllowAnonymousEnumerationOfSamAccountsAndShares                                  = 1
                    NetworkAccess_RestrictAnonymousAccessToNamedPipesAndShares                                          = 1
                    NetworkAccess_RestrictClientsAllowedToMakeRemoteCallsToSAM                                          = 'FakeStringValue'
                    NetworkSecurity_DoNotStoreLANManagerHashValueOnNextPasswordChange                                   = 1
                    NetworkSecurity_LANManagerAuthenticationLevel                                                       = 0
                    NetworkSecurity_MinimumSessionSecurityForNTLMSSPBasedClients                                        = 0
                    NetworkSecurity_MinimumSessionSecurityForNTLMSSPBasedServers                                        = 0
                    NoAutoplayfornonVolume                                                                              = 0
                    NoAutorun                                                                                           = 0
                    NoAutorun_Dropdown                                                                                  = '1'
                    NoCertError                                                                                         = 0
                    NoDataExecutionPrevention                                                                           = 0
                    NoHeapTerminationOnCorruption                                                                       = 0
                    NotifyMalicious                                                                                     = 0
                    NotifyPasswordReuse                                                                                 = 0
                    NotifyUnsafeApp                                                                                     = 0
                    ObjectAccess_AuditDetailedFileShare                                                                 = 0
                    ObjectAccess_AuditFileShare                                                                         = 0
                    ObjectAccess_AuditOtherObjectAccessEvents                                                           = 0
                    ObjectAccess_AuditRemovableStorage                                                                  = 0
                    OnlyUseAXISForActiveXInstall                                                                        = 0
                    POL_DriverLoadPolicy_Name                                                                           = 0
                    Pol_HardenedPaths                                                                                   = @(
                        @{
                            value = 'FakeStringValue'
                            key   = 'FakeStringValue'
                        }
                    )
                    Pol_MSS_DisableIPSourceRouting                                                                      = 0
                    Pol_MSS_DisableIPSourceRoutingIPv6                                                                  = 0
                    Pol_MSS_EnableICMPRedirect                                                                          = 0
                    Pol_MSS_NoNameReleaseOnDemand                                                                       = 0
                    Pol_SecGuide_0001_SMBv1_Server                                                                      = 0
                    Pol_SecGuide_0002_SMBv1_ClientDriver                                                                = 0
                    Pol_SecGuide_0102_SEHOP                                                                             = 0
                    Pol_SecGuide_0201_LATFP                                                                             = 0
                    Pol_SecGuide_0202_WDigestAuthn                                                                      = 0
                    Pol_SecGuide_SMB1ClientDriver                                                                       = '4'
                    PolicyChange_AuditAuthenticationPolicyChange                                                        = 0
                    PolicyChange_AuditMPSSVCRuleLevelPolicyChange                                                       = 0
                    PolicyChange_AuditOtherPolicyChangeEvents                                                           = 0
                    PolicyChange_AuditPolicyChange                                                                      = 0
                    PreventOverrideForFilesInShell                                                                      = 0
                    PreventSmartScreenPromptOverride                                                                    = 0
                    PrivateProfile_AllowLocalIpsecPolicyMerge                                                           = 'false'
                    PrivateProfile_AllowLocalPolicyMerge                                                                = 'false'
                    PrivateProfile_AuthAppsAllowUserPrefMerge                                                           = 'false'
                    PrivateProfile_DefaultInboundAction                                                                 = 0
                    PrivateProfile_DefaultOutboundAction                                                                = 0
                    PrivateProfile_DisableInboundNotifications                                                          = 'false'
                    PrivateProfile_DisableStealthMode                                                                   = 'false'
                    PrivateProfile_DisableStealthModeIpsecSecuredPacketExemption                                        = 'false'
                    PrivateProfile_DisableUnicastResponsesToMulticastBroadcast                                          = 'false'
                    PrivateProfile_EnableFirewall                                                                       = 'false'
                    PrivateProfile_EnableLogDroppedPackets                                                              = 'false'
                    PrivateProfile_EnableLogIgnoredRules                                                                = 'false'
                    PrivateProfile_EnableLogSuccessConnections                                                          = 'false'
                    PrivateProfile_GlobalPortsAllowUserPrefMerge                                                        = 'false'
                    PrivateProfile_LogFilePath                                                                          = 'FakeStringValue'
                    PrivateProfile_LogMaxFileSize                                                                       = 0
                    PrivateProfile_Shielded                                                                             = 'false'
                    PrivilegeUse_AuditSensitivePrivilegeUse                                                             = 0
                    ProfileSingleProcess                                                                                = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    PUAProtection                                                                                       = 0
                    PublicProfile_AllowLocalIpsecPolicyMerge                                                            = 'false'
                    PublicProfile_AllowLocalPolicyMerge                                                                 = 'false'
                    PublicProfile_AuthAppsAllowUserPrefMerge                                                            = 'false'
                    PublicProfile_DefaultInboundAction                                                                  = 0
                    PublicProfile_DefaultOutboundAction                                                                 = 0
                    PublicProfile_DisableInboundNotifications                                                           = 'false'
                    PublicProfile_DisableStealthMode                                                                    = 'false'
                    PublicProfile_DisableStealthModeIpsecSecuredPacketExemption                                         = 'false'
                    PublicProfile_DisableUnicastResponsesToMulticastBroadcast                                           = 'false'
                    PublicProfile_EnableFirewall                                                                        = 'false'
                    PublicProfile_EnableLogDroppedPackets                                                               = 'false'
                    PublicProfile_EnableLogIgnoredRules                                                                 = 'false'
                    PublicProfile_EnableLogSuccessConnections                                                           = 'false'
                    PublicProfile_GlobalPortsAllowUserPrefMerge                                                         = 'false'
                    PublicProfile_LogFilePath                                                                           = 'FakeStringValue'
                    PublicProfile_LogMaxFileSize                                                                        = 0
                    PublicProfile_Shielded                                                                              = 'false'
                    RA_Solicit                                                                                          = 0
                    RA_Solicit_Control_List                                                                             = '1'
                    RA_Solicit_ExpireUnits_List                                                                         = '0'
                    RA_Solicit_ExpireValue_Edt                                                                          = 1
                    RA_Solicit_Mailto_List                                                                              = '0'
                    RealtimeProtection_DisableScanOnRealtimeEnable                                                      = 0
                    RealTimeScanDirection                                                                               = 0
                    RemoteShutdown                                                                                      = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    RequirePlatformSecurityFeatures                                                                     = 1
                    RestoreFilesAndDirectories                                                                          = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    RpcRestrictRemoteClients                                                                            = 0
                    RpcRestrictRemoteClientsList                                                                        = '0'
                    Scan_DisablePackedExeScanning                                                                       = 0
                    Security_HKLM_only                                                                                  = 0
                    Security_options_edit                                                                               = 0
                    Security_zones_map_edit                                                                             = 0
                    SelectDriverLoadPolicy                                                                              = '8'
                    ServiceEnabled                                                                                      = 0
                    ShellPreventWPWDownload_2                                                                           = 0
                    SmartScreenEnabled                                                                                  = 0
                    SSLVersionMin_SSLVersionMin                                                                         = 'tls1'
                    SubmitSamplesConsent                                                                                = 0
                    System_AuditOtherSystemEvents                                                                       = 0
                    System_AuditSecurityStateChange                                                                     = 0
                    System_AuditSecuritySystemExtension                                                                 = 0
                    System_AuditSystemIntegrity                                                                         = 0
                    TakeOwnership                                                                                       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    TS_CLIENT_DISABLE_PASSWORD_SAVING_2                                                                 = 0
                    TS_CLIENT_DRIVE_M                                                                                   = 0
                    TS_ENCRYPTION_LEVEL                                                                                 = '1'
                    TS_ENCRYPTION_POLICY                                                                                = 0
                    TS_PASSWORD                                                                                         = 0
                    TS_RPC_ENCRYPTION                                                                                   = 0
                    Turn_Off_Multicast                                                                                  = 0
                    UseAdvancedProtectionAgainstRansomware                                                              = 'off'
                    UseAdvancedProtectionAgainstRansomware_ASROnlyPerRuleExclusions                                     = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    UserAccountControl_BehaviorOfTheElevationPromptForAdministrators                                    = 0
                    UserAccountControl_BehaviorOfTheElevationPromptForStandardUsers                                     = 0
                    UserAccountControl_DetectApplicationInstallationsAndPromptForElevation                              = 1
                    UserAccountControl_OnlyElevateUIAccessApplicationsThatAreInstalledInSecureLocations                 = 0
                    UserAccountControl_RunAllAdministratorsInAdminApprovalMode                                          = 0
                    UserAccountControl_UseAdminApprovalMode                                                             = 1
                    UserAccountControl_VirtualizeFileAndRegistryWriteFailuresToPerUserLocations                         = 0
                    VerMgmtDisable                                                                                      = 0
                    VerMgmtDisableRunThisTime                                                                           = 0
                    WCM_BlockNonDomain                                                                                  = 0
                }
            }

            Mock -CommandName Get-M365DSCSettingCatalogTemplate -MockWith {
                return @()
            }

            Mock -CommandName Get-IntuneSettingCatalogPolicySetting -MockWith {
                return @()
            }

            Mock -CommandName Get-M365DSCExportCachedConfigurationPolicies -ModuleName '_Shared' -MockWith {
                return Get-MgBetaDeviceManagementConfigurationPolicy
            }

            Mock -CommandName Get-MgBetaDeviceManagementConfigurationPolicyAssignment -MockWith {
            }

            Mock -CommandName Update-DeviceConfigurationPolicyAssignment -MockWith {
            }

            Mock -CommandName Write-M365DSCHost -MockWith {
            }

            Mock -CommandName Save-M365DSCPartialExport -ModuleName '_Shared' -MockWith {
            }

            Mock -CommandName Update-M365DSCExportAuthenticationResults -MockWith {
                return @{}
            }

            Mock -CommandName Get-M365DSCExportContentForResource -ModuleName '_Shared' -MockWith {
                return "IntuneSecurityBaselineWindows365ForAgents 'TestInstance' {}`r`n"
            }

            $Script:exportedInstance = $null
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The instance should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    AccessFromNetwork                                                                                   = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    AccountLogon_AuditCredentialValidation                                                              = 0
                    AccountLogonLogoff_AuditAccountLockout                                                              = 0
                    AccountLogonLogoff_AuditGroupMembership                                                             = 0
                    AccountLogonLogoff_AuditLogon                                                                       = 0
                    AccountLogonLogoff_AuditOtherLogonLogoffEvents                                                      = 0
                    AccountLogonLogoff_AuditSpecialLogon                                                                = 0
                    AccountManagement_AuditSecurityGroupManagement                                                      = 0
                    AccountManagement_AuditUserAccountManagement                                                        = 0
                    Accounts_LimitLocalAccountUseOfBlankPasswordsToConsoleLogonOnly                                     = 0
                    AddonManagement_RestrictCrashDetection                                                              = 0
                    Advanced_CertificateRevocation                                                                      = 0
                    Advanced_DisableEPMCompat                                                                           = 0
                    Advanced_DownloadSignatures                                                                         = 0
                    Advanced_EnableEnhancedProtectedMode                                                                = 0
                    Advanced_EnableEnhancedProtectedMode64Bit                                                           = 0
                    Advanced_EnableSSL3Fallback                                                                         = 0
                    Advanced_EnableSSL3FallbackOptions                                                                  = '0'
                    Advanced_InvalidSignatureBlock                                                                      = 0
                    Advanced_SetWinInetProtocols                                                                        = 0
                    Advanced_WinInetProtocolOptions                                                                     = '0'
                    AllowArchiveScanning                                                                                = 0
                    AllowBasic_1                                                                                        = 0
                    AllowBasic_2                                                                                        = 0
                    AllowBehaviorMonitoring                                                                             = 0
                    AllowCloudProtection                                                                                = 0
                    AllowDirectMemoryAccess                                                                             = 0
                    AllowEncryptionOracle                                                                               = 0
                    AllowEncryptionOracleDrop                                                                           = '0'
                    AllowFullScanRemovableDriveScanning                                                                 = 0
                    AllowGameDVR                                                                                        = 0
                    AllowIndexingEncryptedStoresOrItems                                                                 = 0
                    AllowIOAVProtection                                                                                 = 0
                    AllowLocalLogOn                                                                                     = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    AllowOnAccessProtection                                                                             = 0
                    AllowProtectedCreds                                                                                 = 0
                    AllowRealtimeMonitoring                                                                             = 0
                    AllowScriptScanning                                                                                 = 0
                    AllowSimpleDevicePassword                                                                           = 0
                    AllowUnencrypted_1                                                                                  = 0
                    AllowUnencrypted_2                                                                                  = 0
                    AllowWindowsInkWorkspace                                                                            = 0
                    AlphanumericDevicePasswordRequired                                                                  = 0
                    AppxRuntimeMicrosoftAccountsOptional                                                                = 0
                    AutomaticRestartSignOn                                                                              = 0
                    Autorun                                                                                             = 0
                    Autorun_Box                                                                                         = '181'
                    BackupFilesAndDirectories                                                                           = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockAbuseOfExploitedVulnerableSignedDrivers                                                        = 'off'
                    BlockAbuseOfExploitedVulnerableSignedDrivers_ASROnlyPerRuleExclusions                               = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockAdobeReaderFromCreatingChildProcesses                                                          = 'off'
                    BlockAdobeReaderFromCreatingChildProcesses_ASROnlyPerRuleExclusions                                 = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockAllOfficeApplicationsFromCreatingChildProcesses                                                = 'off'
                    BlockAllOfficeApplicationsFromCreatingChildProcesses_ASROnlyPerRuleExclusions                       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockCredentialStealingFromWindowsLocalSecurityAuthoritySubsystem                                   = 'off'
                    BlockCredentialStealingFromWindowsLocalSecurityAuthoritySubsystem_ASROnlyPerRuleExclusions          = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockExecutableContentFromEmailClientAndWebmail                                                     = 'off'
                    BlockExecutableContentFromEmailClientAndWebmail_ASROnlyPerRuleExclusions                            = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockExecutableFilesRunningUnlessTheyMeetPrevalenceAgeTrustedListCriterion                          = 'off'
                    BlockExecutableFilesRunningUnlessTheyMeetPrevalenceAgeTrustedListCriterion_ASROnlyPerRuleExclusions = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockExecutionOfPotentiallyObfuscatedScripts                                                        = 'off'
                    BlockExecutionOfPotentiallyObfuscatedScripts_ASROnlyPerRuleExclusions                               = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockJavaScriptOrVBScriptFromLaunchingDownloadedExecutableContent                                   = 'off'
                    BlockJavaScriptOrVBScriptFromLaunchingDownloadedExecutableContent_ASROnlyPerRuleExclusions          = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockOfficeApplicationsFromCreatingExecutableContent                                                = 'off'
                    BlockOfficeApplicationsFromCreatingExecutableContent_ASROnlyPerRuleExclusions                       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockOfficeApplicationsFromInjectingCodeIntoOtherProcesses                                          = 'off'
                    BlockOfficeApplicationsFromInjectingCodeIntoOtherProcesses_ASROnlyPerRuleExclusions                 = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockOfficeCommunicationAppFromCreatingChildProcesses                                               = 'off'
                    BlockOfficeCommunicationAppFromCreatingChildProcesses_ASROnlyPerRuleExclusions                      = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockPersistenceThroughWMIEventSubscription                                                         = 'off'
                    BlockProcessCreationsFromPSExecAndWMICommands                                                       = 'off'
                    BlockProcessCreationsFromPSExecAndWMICommands_ASROnlyPerRuleExclusions                              = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockRebootingMachineInSafeMode                                                                     = 'off'
                    BlockRebootingMachineInSafeMode_ASROnlyPerRuleExclusions                                            = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockUntrustedUnsignedProcessesThatRunFromUSB                                                       = 'off'
                    BlockUntrustedUnsignedProcessesThatRunFromUSB_ASROnlyPerRuleExclusions                              = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockUseOfCopiedOrImpersonatedSystemTools                                                           = 'off'
                    BlockUseOfCopiedOrImpersonatedSystemTools_ASROnlyPerRuleExclusions                                  = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockWebshellCreationForServers                                                                     = 'off'
                    BlockWebshellCreationForServers_ASROnlyPerRuleExclusions                                            = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockWin32APICallsFromOfficeMacros                                                                  = 'off'
                    BlockWin32APICallsFromOfficeMacros_ASROnlyPerRuleExclusions                                         = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    Channel_LogMaxSize_1                                                                                = 0
                    Channel_LogMaxSize_1_Channel_LogMaxSize                                                             = 1024
                    Channel_LogMaxSize_2                                                                                = 0
                    Channel_LogMaxSize_2_Channel_LogMaxSize                                                             = 20480
                    Channel_LogMaxSize_4                                                                                = 0
                    Channel_LogMaxSize_4_Channel_LogMaxSize                                                             = 1024
                    CloudBlockLevel                                                                                     = 0
                    CloudExtendedTimeout                                                                                = 0
                    ConfigureLsaProtectedProcess                                                                        = 0
                    ConfigureSystemGuardLaunch                                                                          = 0
                    CPL_Personalization_NoLockScreenCamera                                                              = 0
                    CPL_Personalization_NoLockScreenSlideshow                                                           = 0
                    CreateGlobalObjects                                                                                 = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    CreatePageFile                                                                                      = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    CSE_NOBACKGROUND10                                                                                  = 0
                    CSE_NOCHANGES10                                                                                     = 0
                    CSE_Registry                                                                                        = 0
                    DebugPrograms                                                                                       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    DefaultPluginsSetting_DefaultPluginsSetting                                                         = '2'
                    DenyAccessFromNetwork                                                                               = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    DenyRemoteDesktopServicesLogOn                                                                      = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    Description                                                                                         = 'FakeStringValue'
                    DetailedTracking_AuditPNPActivity                                                                   = 0
                    DetailedTracking_AuditProcessCreation                                                               = 0
                    DeviceEnumerationPolicy                                                                             = 0
                    DeviceInstall_Classes_Deny                                                                          = 0
                    DeviceInstall_Classes_Deny_List                                                                     = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    DeviceInstall_Classes_Deny_Retroactive                                                              = 0
                    DevicePasswordEnabled                                                                               = 0
                    DevicePasswordExpiration                                                                            = 0
                    DevicePasswordHistory                                                                               = 0
                    Disable_Downloading_of_Enclosures                                                                   = 0
                    Disable_Managing_Safety_Filter_IE9                                                                  = 0
                    Disable_Security_Settings_Check                                                                     = 0
                    DisableBlockAtFirstSeen                                                                             = 0
                    DisableIPSourceRouting                                                                              = '0'
                    DisableIPSourceRoutingIPv6                                                                          = '0'
                    DisableLocalAdminMerge                                                                              = 0
                    DisablePerUserActiveXInstall                                                                        = 0
                    DisableRoutinelyTakingAction                                                                        = 0
                    DisableRunAs                                                                                        = 0
                    DisableSafetyFilterOverride                                                                         = 0
                    DisableSafetyFilterOverrideForAppRepUnknown                                                         = 0
                    DisableWebPnPDownload_2                                                                             = 0
                    DisallowDigest                                                                                      = 0
                    DisplayName                                                                                         = 'FakeStringValue'
                    DomainProfile_AllowLocalIpsecPolicyMerge                                                            = 'false'
                    DomainProfile_AllowLocalPolicyMerge                                                                 = 'false'
                    DomainProfile_AuthAppsAllowUserPrefMerge                                                            = 'false'
                    DomainProfile_DefaultInboundAction                                                                  = 0
                    DomainProfile_DefaultOutboundAction                                                                 = 0
                    DomainProfile_DisableInboundNotifications                                                           = 'false'
                    DomainProfile_DisableStealthMode                                                                    = 'false'
                    DomainProfile_DisableStealthModeIpsecSecuredPacketExemption                                         = 'false'
                    DomainProfile_DisableUnicastResponsesToMulticastBroadcast                                           = 'false'
                    DomainProfile_EnableFirewall                                                                        = 'false'
                    DomainProfile_EnableLogDroppedPackets                                                               = 'false'
                    DomainProfile_EnableLogIgnoredRules                                                                 = 'false'
                    DomainProfile_EnableLogSuccessConnections                                                           = 'false'
                    DomainProfile_GlobalPortsAllowUserPrefMerge                                                         = 'false'
                    DomainProfile_LogFilePath                                                                           = 'FakeStringValue'
                    DomainProfile_LogMaxFileSize                                                                        = 0
                    DomainProfile_Shielded                                                                              = 'false'
                    Edge_SSLVersionMin                                                                                  = 0
                    EnableFileHashComputation                                                                           = 0
                    EnableInsecureGuestLogons                                                                           = 0
                    EnableNetworkProtection                                                                             = 0
                    EnableScriptBlockInvocationLogging                                                                  = 0
                    EnableScriptBlockLogging                                                                            = 0
                    EnableSmartScreen                                                                                   = 0
                    EnableSmartScreenDropdown                                                                           = 'Block'
                    EnableSmartScreenInShell                                                                            = 0
                    EnableVirtualizationBasedSecurity                                                                   = 0
                    EnumerateAdministrators                                                                             = 0
                    Hardeneduncpaths_Pol_HardenedPaths                                                                  = 0
                    HideExclusionsFromLocalAdmins                                                                       = 1
                    HypervisorEnforcedCodeIntegrity                                                                     = 0
                    Id                                                                                                  = 'FakeStringValue'
                    IE9SafetyFilterOptions                                                                              = '0'
                    IESF_PolicyExplorerProcesses_10                                                                     = 0
                    IESF_PolicyExplorerProcesses_11                                                                     = 0
                    IESF_PolicyExplorerProcesses_12                                                                     = 0
                    IESF_PolicyExplorerProcesses_3                                                                      = 0
                    IESF_PolicyExplorerProcesses_5                                                                      = 0
                    IESF_PolicyExplorerProcesses_6                                                                      = 0
                    IESF_PolicyExplorerProcesses_8                                                                      = 0
                    IESF_PolicyExplorerProcesses_9                                                                      = 0
                    ImpersonateClient                                                                                   = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    InteractiveLogon_MachineInactivityLimit                                                             = 0
                    InteractiveLogon_SmartCardRemovalBehavior                                                           = '0'
                    IZ_Partname1200                                                                                     = '65536'
                    IZ_Partname1400                                                                                     = '0'
                    IZ_Partname1402                                                                                     = '0'
                    IZ_Partname1405                                                                                     = '0'
                    IZ_Partname1608                                                                                     = '0'
                    IZ_Partname1803                                                                                     = '0'
                    IZ_Partname2000                                                                                     = '0'
                    IZ_Policy_AllowScriptlets_1                                                                         = 0
                    IZ_Policy_AllowScriptlets_1_IZ_Partname1209                                                         = '0'
                    IZ_Policy_AllowScriptlets_7                                                                         = 0
                    IZ_Policy_AllowScriptlets_7_IZ_Partname1209                                                         = '0'
                    IZ_Policy_LocalPathForUpload_1                                                                      = 0
                    IZ_Policy_LocalPathForUpload_1_IZ_Partname160A                                                      = '0'
                    IZ_Policy_LocalPathForUpload_7                                                                      = 0
                    IZ_Policy_LocalPathForUpload_7_IZ_Partname160A                                                      = '0'
                    IZ_Policy_Phishing_1                                                                                = 0
                    IZ_Policy_Phishing_1_IZ_Partname2301                                                                = '0'
                    IZ_Policy_Phishing_2                                                                                = 0
                    IZ_Policy_Phishing_2_IZ_Partname2301                                                                = '0'
                    IZ_Policy_Phishing_7                                                                                = 0
                    IZ_Policy_Phishing_7_IZ_Partname2301                                                                = '0'
                    IZ_Policy_Phishing_8                                                                                = 0
                    IZ_Policy_Phishing_8_IZ_Partname2301                                                                = '0'
                    IZ_Policy_ScriptStatusBar_1                                                                         = 0
                    IZ_Policy_ScriptStatusBar_1_IZ_Partname2103                                                         = '0'
                    IZ_Policy_ScriptStatusBar_7                                                                         = 0
                    IZ_Policy_ScriptStatusBar_7_IZ_Partname2103                                                         = '0'
                    IZ_Policy_TurnOnProtectedMode_1                                                                     = 0
                    IZ_Policy_TurnOnProtectedMode_1_IZ_Partname2500                                                     = '0'
                    IZ_Policy_TurnOnProtectedMode_7                                                                     = 0
                    IZ_Policy_TurnOnProtectedMode_7_IZ_Partname2500                                                     = '0'
                    IZ_Policy_UnsafeFiles_1                                                                             = 0
                    IZ_Policy_UnsafeFiles_1_IZ_Partname1806                                                             = '0'
                    IZ_Policy_UnsafeFiles_7                                                                             = 0
                    IZ_Policy_UnsafeFiles_7_IZ_Partname1806                                                             = '0'
                    IZ_Policy_WebBrowserControl_1                                                                       = 0
                    IZ_Policy_WebBrowserControl_1_IZ_Partname1206                                                       = '0'
                    IZ_Policy_WebBrowserControl_7                                                                       = 0
                    IZ_Policy_WebBrowserControl_7_IZ_Partname1206                                                       = '0'
                    IZ_Policy_XAML_1                                                                                    = 0
                    IZ_Policy_XAML_1_IZ_Partname2402                                                                    = '0'
                    IZ_Policy_XAML_7                                                                                    = 0
                    IZ_Policy_XAML_7_IZ_Partname2402                                                                    = '0'
                    IZ_PolicyAccessDataSourcesAcrossDomains_1                                                           = 0
                    IZ_PolicyAccessDataSourcesAcrossDomains_1_IZ_Partname1406                                           = '0'
                    IZ_PolicyAccessDataSourcesAcrossDomains_7                                                           = 0
                    IZ_PolicyAccessDataSourcesAcrossDomains_7_IZ_Partname1406                                           = '0'
                    IZ_PolicyActiveScripting_7                                                                          = 0
                    IZ_PolicyAllowMETAREFRESH_7                                                                         = 0
                    IZ_PolicyAllowPasteViaScript_1                                                                      = 0
                    IZ_PolicyAllowPasteViaScript_1_IZ_Partname1407                                                      = '0'
                    IZ_PolicyAllowPasteViaScript_7                                                                      = 0
                    IZ_PolicyAllowPasteViaScript_7_IZ_Partname1407                                                      = '0'
                    IZ_PolicyAllowTDCControl_Both_Internet                                                              = 0
                    IZ_PolicyAllowTDCControl_Both_Internet_IZ_Partname120c                                              = '3'
                    IZ_PolicyAllowTDCControl_Both_Restricted                                                            = 0
                    IZ_PolicyAllowTDCControl_Both_Restricted_IZ_Partname120c                                            = '3'
                    IZ_PolicyAllowVBScript_1                                                                            = 0
                    IZ_PolicyAllowVBScript_1_IZ_Partname140C                                                            = '0'
                    IZ_PolicyAllowVBScript_7                                                                            = 0
                    IZ_PolicyAllowVBScript_7_IZ_Partname140C                                                            = '0'
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_1                                                     = 0
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_1_IZ_Partname270C                                     = '3'
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_3                                                     = 0
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_3_IZ_Partname270C                                     = '3'
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_5                                                     = 0
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_5_IZ_Partname270C                                     = '3'
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_7                                                     = 0
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_7_IZ_Partname270C                                     = '3'
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_9                                                     = 0
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_9_IZ_Partname270C                                     = '3'
                    IZ_PolicyBinaryBehaviors_7                                                                          = 0
                    IZ_PolicyBlockPopupWindows_1                                                                        = 0
                    IZ_PolicyBlockPopupWindows_1_IZ_Partname1809                                                        = '0'
                    IZ_PolicyBlockPopupWindows_7                                                                        = 0
                    IZ_PolicyBlockPopupWindows_7_IZ_Partname1809                                                        = '0'
                    IZ_PolicyDownloadSignedActiveX_1                                                                    = 0
                    IZ_PolicyDownloadSignedActiveX_1_IZ_Partname1001                                                    = '0'
                    IZ_PolicyDownloadSignedActiveX_7                                                                    = 0
                    IZ_PolicyDownloadSignedActiveX_7_IZ_Partname1001                                                    = '0'
                    IZ_PolicyDownloadUnsignedActiveX_1                                                                  = 0
                    IZ_PolicyDownloadUnsignedActiveX_1_IZ_Partname1004                                                  = '0'
                    IZ_PolicyDownloadUnsignedActiveX_7                                                                  = 0
                    IZ_PolicyDownloadUnsignedActiveX_7_IZ_Partname1004                                                  = '0'
                    IZ_PolicyDragDropAcrossDomainsAcrossWindows_Both_Internet                                           = 0
                    IZ_PolicyDragDropAcrossDomainsAcrossWindows_Both_Internet_IZ_Partname2709                           = '0'
                    IZ_PolicyDragDropAcrossDomainsAcrossWindows_Both_Restricted                                         = 0
                    IZ_PolicyDragDropAcrossDomainsAcrossWindows_Both_Restricted_IZ_Partname2709                         = '0'
                    IZ_PolicyDragDropAcrossDomainsWithinWindow_Both_Internet                                            = 0
                    IZ_PolicyDragDropAcrossDomainsWithinWindow_Both_Internet_IZ_Partname2708                            = '0'
                    IZ_PolicyDragDropAcrossDomainsWithinWindow_Both_Restricted                                          = 0
                    IZ_PolicyDragDropAcrossDomainsWithinWindow_Both_Restricted_IZ_Partname2708                          = '0'
                    IZ_PolicyDropOrPasteFiles_1                                                                         = 0
                    IZ_PolicyDropOrPasteFiles_1_IZ_Partname1802                                                         = '0'
                    IZ_PolicyDropOrPasteFiles_7                                                                         = 0
                    IZ_PolicyDropOrPasteFiles_7_IZ_Partname1802                                                         = '0'
                    IZ_PolicyFileDownload_7                                                                             = 0
                    IZ_PolicyJavaPermissions_1                                                                          = 0
                    IZ_PolicyJavaPermissions_1_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_10                                                                         = 0
                    IZ_PolicyJavaPermissions_10_IZ_Partname1C00                                                         = '65536'
                    IZ_PolicyJavaPermissions_3                                                                          = 0
                    IZ_PolicyJavaPermissions_3_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_4                                                                          = 0
                    IZ_PolicyJavaPermissions_4_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_5                                                                          = 0
                    IZ_PolicyJavaPermissions_5_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_6                                                                          = 0
                    IZ_PolicyJavaPermissions_6_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_7                                                                          = 0
                    IZ_PolicyJavaPermissions_7_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_8                                                                          = 0
                    IZ_PolicyJavaPermissions_8_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_9                                                                          = 0
                    IZ_PolicyJavaPermissions_9_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyLaunchAppsAndFilesInIFRAME_1                                                               = 0
                    IZ_PolicyLaunchAppsAndFilesInIFRAME_1_IZ_Partname1804                                               = '0'
                    IZ_PolicyLaunchAppsAndFilesInIFRAME_7                                                               = 0
                    IZ_PolicyLaunchAppsAndFilesInIFRAME_7_IZ_Partname1804                                               = '0'
                    IZ_PolicyLogon_1                                                                                    = 0
                    IZ_PolicyLogon_1_IZ_Partname1A00                                                                    = '196608'
                    IZ_PolicyLogon_7                                                                                    = 0
                    IZ_PolicyLogon_7_IZ_Partname1A00                                                                    = '196608'
                    IZ_PolicyNavigateSubframesAcrossDomains_1                                                           = 0
                    IZ_PolicyNavigateSubframesAcrossDomains_1_IZ_Partname1607                                           = '0'
                    IZ_PolicyNavigateSubframesAcrossDomains_7                                                           = 0
                    IZ_PolicyNavigateSubframesAcrossDomains_7_IZ_Partname1607                                           = '0'
                    IZ_PolicyNotificationBarDownloadURLaction_1                                                         = 0
                    IZ_PolicyNotificationBarDownloadURLaction_1_IZ_Partname2200                                         = '0'
                    IZ_PolicyNotificationBarDownloadURLaction_7                                                         = 0
                    IZ_PolicyNotificationBarDownloadURLaction_7_IZ_Partname2200                                         = '0'
                    IZ_PolicyOnlyAllowApprovedDomainsToUseActiveXWithoutPrompt_Both_Internet                            = 0
                    IZ_PolicyOnlyAllowApprovedDomainsToUseActiveXWithoutPrompt_Both_Internet_IZ_Partname120b            = '3'
                    IZ_PolicyOnlyAllowApprovedDomainsToUseActiveXWithoutPrompt_Both_Restricted                          = 0
                    IZ_PolicyOnlyAllowApprovedDomainsToUseActiveXWithoutPrompt_Both_Restricted_IZ_Partname120b          = '3'
                    IZ_PolicyRunActiveXControls_7                                                                       = 0
                    IZ_PolicyScriptActiveXMarkedSafe_7                                                                  = 0
                    IZ_PolicyScriptActiveXNotMarkedSafe_1                                                               = 0
                    IZ_PolicyScriptActiveXNotMarkedSafe_1_IZ_Partname1201                                               = '0'
                    IZ_PolicyScriptActiveXNotMarkedSafe_3                                                               = 0
                    IZ_PolicyScriptActiveXNotMarkedSafe_3_IZ_Partname1201                                               = '0'
                    IZ_PolicyScriptActiveXNotMarkedSafe_5                                                               = 0
                    IZ_PolicyScriptActiveXNotMarkedSafe_5_IZ_Partname1201                                               = '0'
                    IZ_PolicyScriptActiveXNotMarkedSafe_7                                                               = 0
                    IZ_PolicyScriptActiveXNotMarkedSafe_7_IZ_Partname1201                                               = '0'
                    IZ_PolicyScriptingOfJavaApplets_7                                                                   = 0
                    IZ_PolicySignedFrameworkComponentsURLaction_1                                                       = 0
                    IZ_PolicySignedFrameworkComponentsURLaction_1_IZ_Partname2001                                       = '0'
                    IZ_PolicySignedFrameworkComponentsURLaction_7                                                       = 0
                    IZ_PolicySignedFrameworkComponentsURLaction_7_IZ_Partname2001                                       = '0'
                    IZ_PolicyTurnOnXSSFilter_Both_Internet                                                              = 0
                    IZ_PolicyTurnOnXSSFilter_Both_Internet_IZ_Partname1409                                              = '0'
                    IZ_PolicyTurnOnXSSFilter_Both_Restricted                                                            = 0
                    IZ_PolicyTurnOnXSSFilter_Both_Restricted_IZ_Partname1409                                            = '0'
                    IZ_PolicyUnsignedFrameworkComponentsURLaction_1                                                     = 0
                    IZ_PolicyUnsignedFrameworkComponentsURLaction_1_IZ_Partname2004                                     = '0'
                    IZ_PolicyUnsignedFrameworkComponentsURLaction_7                                                     = 0
                    IZ_PolicyUnsignedFrameworkComponentsURLaction_7_IZ_Partname2004                                     = '0'
                    IZ_PolicyUserdataPersistence_1                                                                      = 0
                    IZ_PolicyUserdataPersistence_1_IZ_Partname1606                                                      = '0'
                    IZ_PolicyUserdataPersistence_7                                                                      = 0
                    IZ_PolicyUserdataPersistence_7_IZ_Partname1606                                                      = '0'
                    IZ_PolicyWarnCertMismatch                                                                           = 0
                    IZ_PolicyWindowsRestrictionsURLaction_1                                                             = 0
                    IZ_PolicyWindowsRestrictionsURLaction_1_IZ_Partname2102                                             = '0'
                    IZ_PolicyWindowsRestrictionsURLaction_7                                                             = 0
                    IZ_PolicyWindowsRestrictionsURLaction_7_IZ_Partname2102                                             = '0'
                    IZ_PolicyZoneElevationURLaction_1                                                                   = 0
                    IZ_PolicyZoneElevationURLaction_1_IZ_Partname2101                                                   = '0'
                    IZ_PolicyZoneElevationURLaction_7                                                                   = 0
                    IZ_PolicyZoneElevationURLaction_7_IZ_Partname2101                                                   = '0'
                    IZ_UNCAsIntranet                                                                                    = 0
                    LetAppsActivateWithVoiceAboveLock                                                                   = 0
                    LoadUnloadDeviceDrivers                                                                             = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    LsaCfgFlags                                                                                         = 0
                    ManageAuditingAndSecurityLog                                                                        = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    ManageVolume                                                                                        = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    MaxDevicePasswordFailedAttempts                                                                     = 0
                    MaxInactivityTimeDeviceLock                                                                         = 0
                    MicrosoftEdge_ContentSettings_DefaultPluginsSetting                                                 = 0
                    MicrosoftNetworkClient_DigitallySignCommunicationsAlways                                            = 1
                    MicrosoftNetworkClient_SendUnencryptedPasswordToThirdPartySMBServers                                = 1
                    MicrosoftNetworkServer_DigitallySignCommunicationsAlways                                            = 1
                    MinDevicePasswordComplexCharacters                                                                  = 1
                    MinDevicePasswordLength                                                                             = 4
                    ModifyFirmwareEnvironment                                                                           = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    MSIAllowUserControlOverInstall                                                                      = 0
                    MSIAlwaysInstallWithElevatedPrivileges                                                              = 0
                    NC_ShowSharedAccessUI                                                                               = 0
                    NetworkAccess_DoNotAllowAnonymousEnumerationOfSAMAccounts                                           = 1
                    NetworkAccess_DoNotAllowAnonymousEnumerationOfSamAccountsAndShares                                  = 1
                    NetworkAccess_RestrictAnonymousAccessToNamedPipesAndShares                                          = 1
                    NetworkAccess_RestrictClientsAllowedToMakeRemoteCallsToSAM                                          = 'FakeStringValue'
                    NetworkSecurity_DoNotStoreLANManagerHashValueOnNextPasswordChange                                   = 1
                    NetworkSecurity_LANManagerAuthenticationLevel                                                       = 0
                    NetworkSecurity_MinimumSessionSecurityForNTLMSSPBasedClients                                        = 0
                    NetworkSecurity_MinimumSessionSecurityForNTLMSSPBasedServers                                        = 0
                    NoAutoplayfornonVolume                                                                              = 0
                    NoAutorun                                                                                           = 0
                    NoAutorun_Dropdown                                                                                  = '1'
                    NoCertError                                                                                         = 0
                    NoDataExecutionPrevention                                                                           = 0
                    NoHeapTerminationOnCorruption                                                                       = 0
                    NotifyMalicious                                                                                     = 0
                    NotifyPasswordReuse                                                                                 = 0
                    NotifyUnsafeApp                                                                                     = 0
                    ObjectAccess_AuditDetailedFileShare                                                                 = 0
                    ObjectAccess_AuditFileShare                                                                         = 0
                    ObjectAccess_AuditOtherObjectAccessEvents                                                           = 0
                    ObjectAccess_AuditRemovableStorage                                                                  = 0
                    OnlyUseAXISForActiveXInstall                                                                        = 0
                    POL_DriverLoadPolicy_Name                                                                           = 0
                    Pol_HardenedPaths                                                                                   = @{
                        Key   = 'FakeStringValue'
                        Value = 'FakeStringValue'
                    }
                    Pol_MSS_DisableIPSourceRouting                                                                      = 0
                    Pol_MSS_DisableIPSourceRoutingIPv6                                                                  = 0
                    Pol_MSS_EnableICMPRedirect                                                                          = 0
                    Pol_MSS_NoNameReleaseOnDemand                                                                       = 0
                    Pol_SecGuide_0001_SMBv1_Server                                                                      = 0
                    Pol_SecGuide_0002_SMBv1_ClientDriver                                                                = 0
                    Pol_SecGuide_0102_SEHOP                                                                             = 0
                    Pol_SecGuide_0201_LATFP                                                                             = 0
                    Pol_SecGuide_0202_WDigestAuthn                                                                      = 0
                    Pol_SecGuide_SMB1ClientDriver                                                                       = '4'
                    PolicyChange_AuditAuthenticationPolicyChange                                                        = 0
                    PolicyChange_AuditMPSSVCRuleLevelPolicyChange                                                       = 0
                    PolicyChange_AuditOtherPolicyChangeEvents                                                           = 0
                    PolicyChange_AuditPolicyChange                                                                      = 0
                    PreventOverrideForFilesInShell                                                                      = 0
                    PreventSmartScreenPromptOverride                                                                    = 0
                    PrivateProfile_AllowLocalIpsecPolicyMerge                                                           = 'false'
                    PrivateProfile_AllowLocalPolicyMerge                                                                = 'false'
                    PrivateProfile_AuthAppsAllowUserPrefMerge                                                           = 'false'
                    PrivateProfile_DefaultInboundAction                                                                 = 0
                    PrivateProfile_DefaultOutboundAction                                                                = 0
                    PrivateProfile_DisableInboundNotifications                                                          = 'false'
                    PrivateProfile_DisableStealthMode                                                                   = 'false'
                    PrivateProfile_DisableStealthModeIpsecSecuredPacketExemption                                        = 'false'
                    PrivateProfile_DisableUnicastResponsesToMulticastBroadcast                                          = 'false'
                    PrivateProfile_EnableFirewall                                                                       = 'false'
                    PrivateProfile_EnableLogDroppedPackets                                                              = 'false'
                    PrivateProfile_EnableLogIgnoredRules                                                                = 'false'
                    PrivateProfile_EnableLogSuccessConnections                                                          = 'false'
                    PrivateProfile_GlobalPortsAllowUserPrefMerge                                                        = 'false'
                    PrivateProfile_LogFilePath                                                                          = 'FakeStringValue'
                    PrivateProfile_LogMaxFileSize                                                                       = 0
                    PrivateProfile_Shielded                                                                             = 'false'
                    PrivilegeUse_AuditSensitivePrivilegeUse                                                             = 0
                    ProfileSingleProcess                                                                                = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    PUAProtection                                                                                       = 0
                    PublicProfile_AllowLocalIpsecPolicyMerge                                                            = 'false'
                    PublicProfile_AllowLocalPolicyMerge                                                                 = 'false'
                    PublicProfile_AuthAppsAllowUserPrefMerge                                                            = 'false'
                    PublicProfile_DefaultInboundAction                                                                  = 0
                    PublicProfile_DefaultOutboundAction                                                                 = 0
                    PublicProfile_DisableInboundNotifications                                                           = 'false'
                    PublicProfile_DisableStealthMode                                                                    = 'false'
                    PublicProfile_DisableStealthModeIpsecSecuredPacketExemption                                         = 'false'
                    PublicProfile_DisableUnicastResponsesToMulticastBroadcast                                           = 'false'
                    PublicProfile_EnableFirewall                                                                        = 'false'
                    PublicProfile_EnableLogDroppedPackets                                                               = 'false'
                    PublicProfile_EnableLogIgnoredRules                                                                 = 'false'
                    PublicProfile_EnableLogSuccessConnections                                                           = 'false'
                    PublicProfile_GlobalPortsAllowUserPrefMerge                                                         = 'false'
                    PublicProfile_LogFilePath                                                                           = 'FakeStringValue'
                    PublicProfile_LogMaxFileSize                                                                        = 0
                    PublicProfile_Shielded                                                                              = 'false'
                    RA_Solicit                                                                                          = 0
                    RA_Solicit_Control_List                                                                             = '1'
                    RA_Solicit_ExpireUnits_List                                                                         = '0'
                    RA_Solicit_ExpireValue_Edt                                                                          = 1
                    RA_Solicit_Mailto_List                                                                              = '0'
                    RealtimeProtection_DisableScanOnRealtimeEnable                                                      = 0
                    RealTimeScanDirection                                                                               = 0
                    RemoteShutdown                                                                                      = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    RequirePlatformSecurityFeatures                                                                     = 1
                    RestoreFilesAndDirectories                                                                          = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    RoleScopeTagIds                                                                                     = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    RpcRestrictRemoteClients                                                                            = 0
                    RpcRestrictRemoteClientsList                                                                        = '0'
                    Scan_DisablePackedExeScanning                                                                       = 0
                    Security_HKLM_only                                                                                  = 0
                    Security_options_edit                                                                               = 0
                    Security_zones_map_edit                                                                             = 0
                    SelectDriverLoadPolicy                                                                              = '8'
                    ServiceEnabled                                                                                      = 0
                    ShellPreventWPWDownload_2                                                                           = 0
                    SmartScreenEnabled                                                                                  = 0
                    SSLVersionMin_SSLVersionMin                                                                         = 'tls1'
                    SubmitSamplesConsent                                                                                = 0
                    System_AuditOtherSystemEvents                                                                       = 0
                    System_AuditSecurityStateChange                                                                     = 0
                    System_AuditSecuritySystemExtension                                                                 = 0
                    System_AuditSystemIntegrity                                                                         = 0
                    TakeOwnership                                                                                       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    TS_CLIENT_DISABLE_PASSWORD_SAVING_2                                                                 = 0
                    TS_CLIENT_DRIVE_M                                                                                   = 0
                    TS_ENCRYPTION_LEVEL                                                                                 = '1'
                    TS_ENCRYPTION_POLICY                                                                                = 0
                    TS_PASSWORD                                                                                         = 0
                    TS_RPC_ENCRYPTION                                                                                   = 0
                    Turn_Off_Multicast                                                                                  = 0
                    UseAdvancedProtectionAgainstRansomware                                                              = 'off'
                    UseAdvancedProtectionAgainstRansomware_ASROnlyPerRuleExclusions                                     = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    UserAccountControl_BehaviorOfTheElevationPromptForAdministrators                                    = 0
                    UserAccountControl_BehaviorOfTheElevationPromptForStandardUsers                                     = 0
                    UserAccountControl_DetectApplicationInstallationsAndPromptForElevation                              = 1
                    UserAccountControl_OnlyElevateUIAccessApplicationsThatAreInstalledInSecureLocations                 = 0
                    UserAccountControl_RunAllAdministratorsInAdminApprovalMode                                          = 0
                    UserAccountControl_UseAdminApprovalMode                                                             = 1
                    UserAccountControl_VirtualizeFileAndRegistryWriteFailuresToPerUserLocations                         = 0
                    VerMgmtDisable                                                                                      = 0
                    VerMgmtDisableRunThisTime                                                                           = 0
                    WCM_BlockNonDomain                                                                                  = 0
                    Ensure                                                                                              = 'Present'
                    Credential                                                                                          = $Credential
                }

                Mock -CommandName Get-MgBetaDeviceManagementConfigurationPolicy -MockWith {
                    return $null
                }
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneSecurityBaselineWindows365ForAgents' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementConfigurationPolicy'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneSecurityBaselineWindows365ForAgents' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneSecurityBaselineWindows365ForAgents' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgBetaDeviceManagementConfigurationPolicy' -Exactly 1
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
                ((New-M365DSCResourceInstance -ResourceName 'IntuneSecurityBaselineWindows365ForAgents' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementConfigurationPolicy'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneSecurityBaselineWindows365ForAgents' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneSecurityBaselineWindows365ForAgents' -Property $testParams).Set()
                Should -Invoke -CommandName 'Remove-MgBetaDeviceManagementConfigurationPolicy' -Exactly 1
            }
        }

        Context -Name 'The instance exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    AccessFromNetwork                                                                                   = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    AccountLogon_AuditCredentialValidation                                                              = 0
                    AccountLogonLogoff_AuditAccountLockout                                                              = 0
                    AccountLogonLogoff_AuditGroupMembership                                                             = 0
                    AccountLogonLogoff_AuditLogon                                                                       = 0
                    AccountLogonLogoff_AuditOtherLogonLogoffEvents                                                      = 0
                    AccountLogonLogoff_AuditSpecialLogon                                                                = 0
                    AccountManagement_AuditSecurityGroupManagement                                                      = 0
                    AccountManagement_AuditUserAccountManagement                                                        = 0
                    Accounts_LimitLocalAccountUseOfBlankPasswordsToConsoleLogonOnly                                     = 0
                    AddonManagement_RestrictCrashDetection                                                              = 0
                    Advanced_CertificateRevocation                                                                      = 0
                    Advanced_DisableEPMCompat                                                                           = 0
                    Advanced_DownloadSignatures                                                                         = 0
                    Advanced_EnableEnhancedProtectedMode                                                                = 0
                    Advanced_EnableEnhancedProtectedMode64Bit                                                           = 0
                    Advanced_EnableSSL3Fallback                                                                         = 0
                    Advanced_EnableSSL3FallbackOptions                                                                  = '0'
                    Advanced_InvalidSignatureBlock                                                                      = 0
                    Advanced_SetWinInetProtocols                                                                        = 0
                    Advanced_WinInetProtocolOptions                                                                     = '0'
                    AllowArchiveScanning                                                                                = 0
                    AllowBasic_1                                                                                        = 0
                    AllowBasic_2                                                                                        = 0
                    AllowBehaviorMonitoring                                                                             = 0
                    AllowCloudProtection                                                                                = 0
                    AllowDirectMemoryAccess                                                                             = 0
                    AllowEncryptionOracle                                                                               = 0
                    AllowEncryptionOracleDrop                                                                           = '0'
                    AllowFullScanRemovableDriveScanning                                                                 = 0
                    AllowGameDVR                                                                                        = 0
                    AllowIndexingEncryptedStoresOrItems                                                                 = 0
                    AllowIOAVProtection                                                                                 = 0
                    AllowLocalLogOn                                                                                     = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    AllowOnAccessProtection                                                                             = 0
                    AllowProtectedCreds                                                                                 = 0
                    AllowRealtimeMonitoring                                                                             = 0
                    AllowScriptScanning                                                                                 = 0
                    AllowSimpleDevicePassword                                                                           = 0
                    AllowUnencrypted_1                                                                                  = 0
                    AllowUnencrypted_2                                                                                  = 0
                    AllowWindowsInkWorkspace                                                                            = 0
                    AlphanumericDevicePasswordRequired                                                                  = 0
                    AppxRuntimeMicrosoftAccountsOptional                                                                = 0
                    AutomaticRestartSignOn                                                                              = 0
                    Autorun                                                                                             = 0
                    Autorun_Box                                                                                         = '181'
                    BackupFilesAndDirectories                                                                           = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockAbuseOfExploitedVulnerableSignedDrivers                                                        = 'off'
                    BlockAbuseOfExploitedVulnerableSignedDrivers_ASROnlyPerRuleExclusions                               = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockAdobeReaderFromCreatingChildProcesses                                                          = 'off'
                    BlockAdobeReaderFromCreatingChildProcesses_ASROnlyPerRuleExclusions                                 = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockAllOfficeApplicationsFromCreatingChildProcesses                                                = 'off'
                    BlockAllOfficeApplicationsFromCreatingChildProcesses_ASROnlyPerRuleExclusions                       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockCredentialStealingFromWindowsLocalSecurityAuthoritySubsystem                                   = 'off'
                    BlockCredentialStealingFromWindowsLocalSecurityAuthoritySubsystem_ASROnlyPerRuleExclusions          = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockExecutableContentFromEmailClientAndWebmail                                                     = 'off'
                    BlockExecutableContentFromEmailClientAndWebmail_ASROnlyPerRuleExclusions                            = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockExecutableFilesRunningUnlessTheyMeetPrevalenceAgeTrustedListCriterion                          = 'off'
                    BlockExecutableFilesRunningUnlessTheyMeetPrevalenceAgeTrustedListCriterion_ASROnlyPerRuleExclusions = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockExecutionOfPotentiallyObfuscatedScripts                                                        = 'off'
                    BlockExecutionOfPotentiallyObfuscatedScripts_ASROnlyPerRuleExclusions                               = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockJavaScriptOrVBScriptFromLaunchingDownloadedExecutableContent                                   = 'off'
                    BlockJavaScriptOrVBScriptFromLaunchingDownloadedExecutableContent_ASROnlyPerRuleExclusions          = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockOfficeApplicationsFromCreatingExecutableContent                                                = 'off'
                    BlockOfficeApplicationsFromCreatingExecutableContent_ASROnlyPerRuleExclusions                       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockOfficeApplicationsFromInjectingCodeIntoOtherProcesses                                          = 'off'
                    BlockOfficeApplicationsFromInjectingCodeIntoOtherProcesses_ASROnlyPerRuleExclusions                 = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockOfficeCommunicationAppFromCreatingChildProcesses                                               = 'off'
                    BlockOfficeCommunicationAppFromCreatingChildProcesses_ASROnlyPerRuleExclusions                      = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockPersistenceThroughWMIEventSubscription                                                         = 'off'
                    BlockProcessCreationsFromPSExecAndWMICommands                                                       = 'off'
                    BlockProcessCreationsFromPSExecAndWMICommands_ASROnlyPerRuleExclusions                              = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockRebootingMachineInSafeMode                                                                     = 'off'
                    BlockRebootingMachineInSafeMode_ASROnlyPerRuleExclusions                                            = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockUntrustedUnsignedProcessesThatRunFromUSB                                                       = 'off'
                    BlockUntrustedUnsignedProcessesThatRunFromUSB_ASROnlyPerRuleExclusions                              = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockUseOfCopiedOrImpersonatedSystemTools                                                           = 'off'
                    BlockUseOfCopiedOrImpersonatedSystemTools_ASROnlyPerRuleExclusions                                  = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockWebshellCreationForServers                                                                     = 'off'
                    BlockWebshellCreationForServers_ASROnlyPerRuleExclusions                                            = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockWin32APICallsFromOfficeMacros                                                                  = 'off'
                    BlockWin32APICallsFromOfficeMacros_ASROnlyPerRuleExclusions                                         = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    Channel_LogMaxSize_1                                                                                = 0
                    Channel_LogMaxSize_1_Channel_LogMaxSize                                                             = 1024
                    Channel_LogMaxSize_2                                                                                = 0
                    Channel_LogMaxSize_2_Channel_LogMaxSize                                                             = 20480
                    Channel_LogMaxSize_4                                                                                = 0
                    Channel_LogMaxSize_4_Channel_LogMaxSize                                                             = 1024
                    CloudBlockLevel                                                                                     = 0
                    CloudExtendedTimeout                                                                                = 0
                    ConfigureLsaProtectedProcess                                                                        = 0
                    ConfigureSystemGuardLaunch                                                                          = 0
                    CPL_Personalization_NoLockScreenCamera                                                              = 0
                    CPL_Personalization_NoLockScreenSlideshow                                                           = 0
                    CreateGlobalObjects                                                                                 = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    CreatePageFile                                                                                      = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    CSE_NOBACKGROUND10                                                                                  = 0
                    CSE_NOCHANGES10                                                                                     = 0
                    CSE_Registry                                                                                        = 0
                    DebugPrograms                                                                                       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    DefaultPluginsSetting_DefaultPluginsSetting                                                         = '2'
                    DenyAccessFromNetwork                                                                               = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    DenyRemoteDesktopServicesLogOn                                                                      = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    Description                                                                                         = 'FakeStringValue'
                    DetailedTracking_AuditPNPActivity                                                                   = 0
                    DetailedTracking_AuditProcessCreation                                                               = 0
                    DeviceEnumerationPolicy                                                                             = 0
                    DeviceInstall_Classes_Deny                                                                          = 0
                    DeviceInstall_Classes_Deny_List                                                                     = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    DeviceInstall_Classes_Deny_Retroactive                                                              = 0
                    DevicePasswordEnabled                                                                               = 0
                    DevicePasswordExpiration                                                                            = 0
                    DevicePasswordHistory                                                                               = 0
                    Disable_Downloading_of_Enclosures                                                                   = 0
                    Disable_Managing_Safety_Filter_IE9                                                                  = 0
                    Disable_Security_Settings_Check                                                                     = 0
                    DisableBlockAtFirstSeen                                                                             = 0
                    DisableIPSourceRouting                                                                              = '0'
                    DisableIPSourceRoutingIPv6                                                                          = '0'
                    DisableLocalAdminMerge                                                                              = 0
                    DisablePerUserActiveXInstall                                                                        = 0
                    DisableRoutinelyTakingAction                                                                        = 0
                    DisableRunAs                                                                                        = 0
                    DisableSafetyFilterOverride                                                                         = 0
                    DisableSafetyFilterOverrideForAppRepUnknown                                                         = 0
                    DisableWebPnPDownload_2                                                                             = 0
                    DisallowDigest                                                                                      = 0
                    DisplayName                                                                                         = 'FakeStringValue'
                    DomainProfile_AllowLocalIpsecPolicyMerge                                                            = 'false'
                    DomainProfile_AllowLocalPolicyMerge                                                                 = 'false'
                    DomainProfile_AuthAppsAllowUserPrefMerge                                                            = 'false'
                    DomainProfile_DefaultInboundAction                                                                  = 0
                    DomainProfile_DefaultOutboundAction                                                                 = 0
                    DomainProfile_DisableInboundNotifications                                                           = 'false'
                    DomainProfile_DisableStealthMode                                                                    = 'false'
                    DomainProfile_DisableStealthModeIpsecSecuredPacketExemption                                         = 'false'
                    DomainProfile_DisableUnicastResponsesToMulticastBroadcast                                           = 'false'
                    DomainProfile_EnableFirewall                                                                        = 'false'
                    DomainProfile_EnableLogDroppedPackets                                                               = 'false'
                    DomainProfile_EnableLogIgnoredRules                                                                 = 'false'
                    DomainProfile_EnableLogSuccessConnections                                                           = 'false'
                    DomainProfile_GlobalPortsAllowUserPrefMerge                                                         = 'false'
                    DomainProfile_LogFilePath                                                                           = 'FakeStringValue'
                    DomainProfile_LogMaxFileSize                                                                        = 0
                    DomainProfile_Shielded                                                                              = 'false'
                    Edge_SSLVersionMin                                                                                  = 0
                    EnableFileHashComputation                                                                           = 0
                    EnableInsecureGuestLogons                                                                           = 0
                    EnableNetworkProtection                                                                             = 0
                    EnableScriptBlockInvocationLogging                                                                  = 0
                    EnableScriptBlockLogging                                                                            = 0
                    EnableSmartScreen                                                                                   = 0
                    EnableSmartScreenDropdown                                                                           = 'Block'
                    EnableSmartScreenInShell                                                                            = 0
                    EnableVirtualizationBasedSecurity                                                                   = 0
                    EnumerateAdministrators                                                                             = 0
                    Hardeneduncpaths_Pol_HardenedPaths                                                                  = 0
                    HideExclusionsFromLocalAdmins                                                                       = 1
                    HypervisorEnforcedCodeIntegrity                                                                     = 0
                    Id                                                                                                  = 'FakeStringValue'
                    IE9SafetyFilterOptions                                                                              = '0'
                    IESF_PolicyExplorerProcesses_10                                                                     = 0
                    IESF_PolicyExplorerProcesses_11                                                                     = 0
                    IESF_PolicyExplorerProcesses_12                                                                     = 0
                    IESF_PolicyExplorerProcesses_3                                                                      = 0
                    IESF_PolicyExplorerProcesses_5                                                                      = 0
                    IESF_PolicyExplorerProcesses_6                                                                      = 0
                    IESF_PolicyExplorerProcesses_8                                                                      = 0
                    IESF_PolicyExplorerProcesses_9                                                                      = 0
                    ImpersonateClient                                                                                   = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    InteractiveLogon_MachineInactivityLimit                                                             = 0
                    InteractiveLogon_SmartCardRemovalBehavior                                                           = '0'
                    IZ_Partname1200                                                                                     = '65536'
                    IZ_Partname1400                                                                                     = '0'
                    IZ_Partname1402                                                                                     = '0'
                    IZ_Partname1405                                                                                     = '0'
                    IZ_Partname1608                                                                                     = '0'
                    IZ_Partname1803                                                                                     = '0'
                    IZ_Partname2000                                                                                     = '0'
                    IZ_Policy_AllowScriptlets_1                                                                         = 0
                    IZ_Policy_AllowScriptlets_1_IZ_Partname1209                                                         = '0'
                    IZ_Policy_AllowScriptlets_7                                                                         = 0
                    IZ_Policy_AllowScriptlets_7_IZ_Partname1209                                                         = '0'
                    IZ_Policy_LocalPathForUpload_1                                                                      = 0
                    IZ_Policy_LocalPathForUpload_1_IZ_Partname160A                                                      = '0'
                    IZ_Policy_LocalPathForUpload_7                                                                      = 0
                    IZ_Policy_LocalPathForUpload_7_IZ_Partname160A                                                      = '0'
                    IZ_Policy_Phishing_1                                                                                = 0
                    IZ_Policy_Phishing_1_IZ_Partname2301                                                                = '0'
                    IZ_Policy_Phishing_2                                                                                = 0
                    IZ_Policy_Phishing_2_IZ_Partname2301                                                                = '0'
                    IZ_Policy_Phishing_7                                                                                = 0
                    IZ_Policy_Phishing_7_IZ_Partname2301                                                                = '0'
                    IZ_Policy_Phishing_8                                                                                = 0
                    IZ_Policy_Phishing_8_IZ_Partname2301                                                                = '0'
                    IZ_Policy_ScriptStatusBar_1                                                                         = 0
                    IZ_Policy_ScriptStatusBar_1_IZ_Partname2103                                                         = '0'
                    IZ_Policy_ScriptStatusBar_7                                                                         = 0
                    IZ_Policy_ScriptStatusBar_7_IZ_Partname2103                                                         = '0'
                    IZ_Policy_TurnOnProtectedMode_1                                                                     = 0
                    IZ_Policy_TurnOnProtectedMode_1_IZ_Partname2500                                                     = '0'
                    IZ_Policy_TurnOnProtectedMode_7                                                                     = 0
                    IZ_Policy_TurnOnProtectedMode_7_IZ_Partname2500                                                     = '0'
                    IZ_Policy_UnsafeFiles_1                                                                             = 0
                    IZ_Policy_UnsafeFiles_1_IZ_Partname1806                                                             = '0'
                    IZ_Policy_UnsafeFiles_7                                                                             = 0
                    IZ_Policy_UnsafeFiles_7_IZ_Partname1806                                                             = '0'
                    IZ_Policy_WebBrowserControl_1                                                                       = 0
                    IZ_Policy_WebBrowserControl_1_IZ_Partname1206                                                       = '0'
                    IZ_Policy_WebBrowserControl_7                                                                       = 0
                    IZ_Policy_WebBrowserControl_7_IZ_Partname1206                                                       = '0'
                    IZ_Policy_XAML_1                                                                                    = 0
                    IZ_Policy_XAML_1_IZ_Partname2402                                                                    = '0'
                    IZ_Policy_XAML_7                                                                                    = 0
                    IZ_Policy_XAML_7_IZ_Partname2402                                                                    = '0'
                    IZ_PolicyAccessDataSourcesAcrossDomains_1                                                           = 0
                    IZ_PolicyAccessDataSourcesAcrossDomains_1_IZ_Partname1406                                           = '0'
                    IZ_PolicyAccessDataSourcesAcrossDomains_7                                                           = 0
                    IZ_PolicyAccessDataSourcesAcrossDomains_7_IZ_Partname1406                                           = '0'
                    IZ_PolicyActiveScripting_7                                                                          = 0
                    IZ_PolicyAllowMETAREFRESH_7                                                                         = 0
                    IZ_PolicyAllowPasteViaScript_1                                                                      = 0
                    IZ_PolicyAllowPasteViaScript_1_IZ_Partname1407                                                      = '0'
                    IZ_PolicyAllowPasteViaScript_7                                                                      = 0
                    IZ_PolicyAllowPasteViaScript_7_IZ_Partname1407                                                      = '0'
                    IZ_PolicyAllowTDCControl_Both_Internet                                                              = 0
                    IZ_PolicyAllowTDCControl_Both_Internet_IZ_Partname120c                                              = '3'
                    IZ_PolicyAllowTDCControl_Both_Restricted                                                            = 0
                    IZ_PolicyAllowTDCControl_Both_Restricted_IZ_Partname120c                                            = '3'
                    IZ_PolicyAllowVBScript_1                                                                            = 0
                    IZ_PolicyAllowVBScript_1_IZ_Partname140C                                                            = '0'
                    IZ_PolicyAllowVBScript_7                                                                            = 0
                    IZ_PolicyAllowVBScript_7_IZ_Partname140C                                                            = '0'
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_1                                                     = 0
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_1_IZ_Partname270C                                     = '3'
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_3                                                     = 0
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_3_IZ_Partname270C                                     = '3'
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_5                                                     = 0
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_5_IZ_Partname270C                                     = '3'
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_7                                                     = 0
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_7_IZ_Partname270C                                     = '3'
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_9                                                     = 0
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_9_IZ_Partname270C                                     = '3'
                    IZ_PolicyBinaryBehaviors_7                                                                          = 0
                    IZ_PolicyBlockPopupWindows_1                                                                        = 0
                    IZ_PolicyBlockPopupWindows_1_IZ_Partname1809                                                        = '0'
                    IZ_PolicyBlockPopupWindows_7                                                                        = 0
                    IZ_PolicyBlockPopupWindows_7_IZ_Partname1809                                                        = '0'
                    IZ_PolicyDownloadSignedActiveX_1                                                                    = 0
                    IZ_PolicyDownloadSignedActiveX_1_IZ_Partname1001                                                    = '0'
                    IZ_PolicyDownloadSignedActiveX_7                                                                    = 0
                    IZ_PolicyDownloadSignedActiveX_7_IZ_Partname1001                                                    = '0'
                    IZ_PolicyDownloadUnsignedActiveX_1                                                                  = 0
                    IZ_PolicyDownloadUnsignedActiveX_1_IZ_Partname1004                                                  = '0'
                    IZ_PolicyDownloadUnsignedActiveX_7                                                                  = 0
                    IZ_PolicyDownloadUnsignedActiveX_7_IZ_Partname1004                                                  = '0'
                    IZ_PolicyDragDropAcrossDomainsAcrossWindows_Both_Internet                                           = 0
                    IZ_PolicyDragDropAcrossDomainsAcrossWindows_Both_Internet_IZ_Partname2709                           = '0'
                    IZ_PolicyDragDropAcrossDomainsAcrossWindows_Both_Restricted                                         = 0
                    IZ_PolicyDragDropAcrossDomainsAcrossWindows_Both_Restricted_IZ_Partname2709                         = '0'
                    IZ_PolicyDragDropAcrossDomainsWithinWindow_Both_Internet                                            = 0
                    IZ_PolicyDragDropAcrossDomainsWithinWindow_Both_Internet_IZ_Partname2708                            = '0'
                    IZ_PolicyDragDropAcrossDomainsWithinWindow_Both_Restricted                                          = 0
                    IZ_PolicyDragDropAcrossDomainsWithinWindow_Both_Restricted_IZ_Partname2708                          = '0'
                    IZ_PolicyDropOrPasteFiles_1                                                                         = 0
                    IZ_PolicyDropOrPasteFiles_1_IZ_Partname1802                                                         = '0'
                    IZ_PolicyDropOrPasteFiles_7                                                                         = 0
                    IZ_PolicyDropOrPasteFiles_7_IZ_Partname1802                                                         = '0'
                    IZ_PolicyFileDownload_7                                                                             = 0
                    IZ_PolicyJavaPermissions_1                                                                          = 0
                    IZ_PolicyJavaPermissions_1_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_10                                                                         = 0
                    IZ_PolicyJavaPermissions_10_IZ_Partname1C00                                                         = '65536'
                    IZ_PolicyJavaPermissions_3                                                                          = 0
                    IZ_PolicyJavaPermissions_3_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_4                                                                          = 0
                    IZ_PolicyJavaPermissions_4_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_5                                                                          = 0
                    IZ_PolicyJavaPermissions_5_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_6                                                                          = 0
                    IZ_PolicyJavaPermissions_6_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_7                                                                          = 0
                    IZ_PolicyJavaPermissions_7_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_8                                                                          = 0
                    IZ_PolicyJavaPermissions_8_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_9                                                                          = 0
                    IZ_PolicyJavaPermissions_9_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyLaunchAppsAndFilesInIFRAME_1                                                               = 0
                    IZ_PolicyLaunchAppsAndFilesInIFRAME_1_IZ_Partname1804                                               = '0'
                    IZ_PolicyLaunchAppsAndFilesInIFRAME_7                                                               = 0
                    IZ_PolicyLaunchAppsAndFilesInIFRAME_7_IZ_Partname1804                                               = '0'
                    IZ_PolicyLogon_1                                                                                    = 0
                    IZ_PolicyLogon_1_IZ_Partname1A00                                                                    = '196608'
                    IZ_PolicyLogon_7                                                                                    = 0
                    IZ_PolicyLogon_7_IZ_Partname1A00                                                                    = '196608'
                    IZ_PolicyNavigateSubframesAcrossDomains_1                                                           = 0
                    IZ_PolicyNavigateSubframesAcrossDomains_1_IZ_Partname1607                                           = '0'
                    IZ_PolicyNavigateSubframesAcrossDomains_7                                                           = 0
                    IZ_PolicyNavigateSubframesAcrossDomains_7_IZ_Partname1607                                           = '0'
                    IZ_PolicyNotificationBarDownloadURLaction_1                                                         = 0
                    IZ_PolicyNotificationBarDownloadURLaction_1_IZ_Partname2200                                         = '0'
                    IZ_PolicyNotificationBarDownloadURLaction_7                                                         = 0
                    IZ_PolicyNotificationBarDownloadURLaction_7_IZ_Partname2200                                         = '0'
                    IZ_PolicyOnlyAllowApprovedDomainsToUseActiveXWithoutPrompt_Both_Internet                            = 0
                    IZ_PolicyOnlyAllowApprovedDomainsToUseActiveXWithoutPrompt_Both_Internet_IZ_Partname120b            = '3'
                    IZ_PolicyOnlyAllowApprovedDomainsToUseActiveXWithoutPrompt_Both_Restricted                          = 0
                    IZ_PolicyOnlyAllowApprovedDomainsToUseActiveXWithoutPrompt_Both_Restricted_IZ_Partname120b          = '3'
                    IZ_PolicyRunActiveXControls_7                                                                       = 0
                    IZ_PolicyScriptActiveXMarkedSafe_7                                                                  = 0
                    IZ_PolicyScriptActiveXNotMarkedSafe_1                                                               = 0
                    IZ_PolicyScriptActiveXNotMarkedSafe_1_IZ_Partname1201                                               = '0'
                    IZ_PolicyScriptActiveXNotMarkedSafe_3                                                               = 0
                    IZ_PolicyScriptActiveXNotMarkedSafe_3_IZ_Partname1201                                               = '0'
                    IZ_PolicyScriptActiveXNotMarkedSafe_5                                                               = 0
                    IZ_PolicyScriptActiveXNotMarkedSafe_5_IZ_Partname1201                                               = '0'
                    IZ_PolicyScriptActiveXNotMarkedSafe_7                                                               = 0
                    IZ_PolicyScriptActiveXNotMarkedSafe_7_IZ_Partname1201                                               = '0'
                    IZ_PolicyScriptingOfJavaApplets_7                                                                   = 0
                    IZ_PolicySignedFrameworkComponentsURLaction_1                                                       = 0
                    IZ_PolicySignedFrameworkComponentsURLaction_1_IZ_Partname2001                                       = '0'
                    IZ_PolicySignedFrameworkComponentsURLaction_7                                                       = 0
                    IZ_PolicySignedFrameworkComponentsURLaction_7_IZ_Partname2001                                       = '0'
                    IZ_PolicyTurnOnXSSFilter_Both_Internet                                                              = 0
                    IZ_PolicyTurnOnXSSFilter_Both_Internet_IZ_Partname1409                                              = '0'
                    IZ_PolicyTurnOnXSSFilter_Both_Restricted                                                            = 0
                    IZ_PolicyTurnOnXSSFilter_Both_Restricted_IZ_Partname1409                                            = '0'
                    IZ_PolicyUnsignedFrameworkComponentsURLaction_1                                                     = 0
                    IZ_PolicyUnsignedFrameworkComponentsURLaction_1_IZ_Partname2004                                     = '0'
                    IZ_PolicyUnsignedFrameworkComponentsURLaction_7                                                     = 0
                    IZ_PolicyUnsignedFrameworkComponentsURLaction_7_IZ_Partname2004                                     = '0'
                    IZ_PolicyUserdataPersistence_1                                                                      = 0
                    IZ_PolicyUserdataPersistence_1_IZ_Partname1606                                                      = '0'
                    IZ_PolicyUserdataPersistence_7                                                                      = 0
                    IZ_PolicyUserdataPersistence_7_IZ_Partname1606                                                      = '0'
                    IZ_PolicyWarnCertMismatch                                                                           = 0
                    IZ_PolicyWindowsRestrictionsURLaction_1                                                             = 0
                    IZ_PolicyWindowsRestrictionsURLaction_1_IZ_Partname2102                                             = '0'
                    IZ_PolicyWindowsRestrictionsURLaction_7                                                             = 0
                    IZ_PolicyWindowsRestrictionsURLaction_7_IZ_Partname2102                                             = '0'
                    IZ_PolicyZoneElevationURLaction_1                                                                   = 0
                    IZ_PolicyZoneElevationURLaction_1_IZ_Partname2101                                                   = '0'
                    IZ_PolicyZoneElevationURLaction_7                                                                   = 0
                    IZ_PolicyZoneElevationURLaction_7_IZ_Partname2101                                                   = '0'
                    IZ_UNCAsIntranet                                                                                    = 0
                    LetAppsActivateWithVoiceAboveLock                                                                   = 0
                    LoadUnloadDeviceDrivers                                                                             = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    LsaCfgFlags                                                                                         = 0
                    ManageAuditingAndSecurityLog                                                                        = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    ManageVolume                                                                                        = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    MaxDevicePasswordFailedAttempts                                                                     = 0
                    MaxInactivityTimeDeviceLock                                                                         = 0
                    MicrosoftEdge_ContentSettings_DefaultPluginsSetting                                                 = 0
                    MicrosoftNetworkClient_DigitallySignCommunicationsAlways                                            = 1
                    MicrosoftNetworkClient_SendUnencryptedPasswordToThirdPartySMBServers                                = 1
                    MicrosoftNetworkServer_DigitallySignCommunicationsAlways                                            = 1
                    MinDevicePasswordComplexCharacters                                                                  = 1
                    MinDevicePasswordLength                                                                             = 4
                    ModifyFirmwareEnvironment                                                                           = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    MSIAllowUserControlOverInstall                                                                      = 0
                    MSIAlwaysInstallWithElevatedPrivileges                                                              = 0
                    NC_ShowSharedAccessUI                                                                               = 0
                    NetworkAccess_DoNotAllowAnonymousEnumerationOfSAMAccounts                                           = 1
                    NetworkAccess_DoNotAllowAnonymousEnumerationOfSamAccountsAndShares                                  = 1
                    NetworkAccess_RestrictAnonymousAccessToNamedPipesAndShares                                          = 1
                    NetworkAccess_RestrictClientsAllowedToMakeRemoteCallsToSAM                                          = 'FakeStringValue'
                    NetworkSecurity_DoNotStoreLANManagerHashValueOnNextPasswordChange                                   = 1
                    NetworkSecurity_LANManagerAuthenticationLevel                                                       = 0
                    NetworkSecurity_MinimumSessionSecurityForNTLMSSPBasedClients                                        = 0
                    NetworkSecurity_MinimumSessionSecurityForNTLMSSPBasedServers                                        = 0
                    NoAutoplayfornonVolume                                                                              = 0
                    NoAutorun                                                                                           = 0
                    NoAutorun_Dropdown                                                                                  = '1'
                    NoCertError                                                                                         = 0
                    NoDataExecutionPrevention                                                                           = 0
                    NoHeapTerminationOnCorruption                                                                       = 0
                    NotifyMalicious                                                                                     = 0
                    NotifyPasswordReuse                                                                                 = 0
                    NotifyUnsafeApp                                                                                     = 0
                    ObjectAccess_AuditDetailedFileShare                                                                 = 0
                    ObjectAccess_AuditFileShare                                                                         = 0
                    ObjectAccess_AuditOtherObjectAccessEvents                                                           = 0
                    ObjectAccess_AuditRemovableStorage                                                                  = 0
                    OnlyUseAXISForActiveXInstall                                                                        = 0
                    POL_DriverLoadPolicy_Name                                                                           = 0
                    Pol_HardenedPaths                                                                                   = @{
                        Key   = 'FakeStringValue'
                        Value = 'FakeStringValue'
                    }
                    Pol_MSS_DisableIPSourceRouting                                                                      = 0
                    Pol_MSS_DisableIPSourceRoutingIPv6                                                                  = 0
                    Pol_MSS_EnableICMPRedirect                                                                          = 0
                    Pol_MSS_NoNameReleaseOnDemand                                                                       = 0
                    Pol_SecGuide_0001_SMBv1_Server                                                                      = 0
                    Pol_SecGuide_0002_SMBv1_ClientDriver                                                                = 0
                    Pol_SecGuide_0102_SEHOP                                                                             = 0
                    Pol_SecGuide_0201_LATFP                                                                             = 0
                    Pol_SecGuide_0202_WDigestAuthn                                                                      = 0
                    Pol_SecGuide_SMB1ClientDriver                                                                       = '4'
                    PolicyChange_AuditAuthenticationPolicyChange                                                        = 0
                    PolicyChange_AuditMPSSVCRuleLevelPolicyChange                                                       = 0
                    PolicyChange_AuditOtherPolicyChangeEvents                                                           = 0
                    PolicyChange_AuditPolicyChange                                                                      = 0
                    PreventOverrideForFilesInShell                                                                      = 0
                    PreventSmartScreenPromptOverride                                                                    = 0
                    PrivateProfile_AllowLocalIpsecPolicyMerge                                                           = 'false'
                    PrivateProfile_AllowLocalPolicyMerge                                                                = 'false'
                    PrivateProfile_AuthAppsAllowUserPrefMerge                                                           = 'false'
                    PrivateProfile_DefaultInboundAction                                                                 = 0
                    PrivateProfile_DefaultOutboundAction                                                                = 0
                    PrivateProfile_DisableInboundNotifications                                                          = 'false'
                    PrivateProfile_DisableStealthMode                                                                   = 'false'
                    PrivateProfile_DisableStealthModeIpsecSecuredPacketExemption                                        = 'false'
                    PrivateProfile_DisableUnicastResponsesToMulticastBroadcast                                          = 'false'
                    PrivateProfile_EnableFirewall                                                                       = 'false'
                    PrivateProfile_EnableLogDroppedPackets                                                              = 'false'
                    PrivateProfile_EnableLogIgnoredRules                                                                = 'false'
                    PrivateProfile_EnableLogSuccessConnections                                                          = 'false'
                    PrivateProfile_GlobalPortsAllowUserPrefMerge                                                        = 'false'
                    PrivateProfile_LogFilePath                                                                          = 'FakeStringValue'
                    PrivateProfile_LogMaxFileSize                                                                       = 0
                    PrivateProfile_Shielded                                                                             = 'false'
                    PrivilegeUse_AuditSensitivePrivilegeUse                                                             = 0
                    ProfileSingleProcess                                                                                = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    PUAProtection                                                                                       = 0
                    PublicProfile_AllowLocalIpsecPolicyMerge                                                            = 'false'
                    PublicProfile_AllowLocalPolicyMerge                                                                 = 'false'
                    PublicProfile_AuthAppsAllowUserPrefMerge                                                            = 'false'
                    PublicProfile_DefaultInboundAction                                                                  = 0
                    PublicProfile_DefaultOutboundAction                                                                 = 0
                    PublicProfile_DisableInboundNotifications                                                           = 'false'
                    PublicProfile_DisableStealthMode                                                                    = 'false'
                    PublicProfile_DisableStealthModeIpsecSecuredPacketExemption                                         = 'false'
                    PublicProfile_DisableUnicastResponsesToMulticastBroadcast                                           = 'false'
                    PublicProfile_EnableFirewall                                                                        = 'false'
                    PublicProfile_EnableLogDroppedPackets                                                               = 'false'
                    PublicProfile_EnableLogIgnoredRules                                                                 = 'false'
                    PublicProfile_EnableLogSuccessConnections                                                           = 'false'
                    PublicProfile_GlobalPortsAllowUserPrefMerge                                                         = 'false'
                    PublicProfile_LogFilePath                                                                           = 'FakeStringValue'
                    PublicProfile_LogMaxFileSize                                                                        = 0
                    PublicProfile_Shielded                                                                              = 'false'
                    RA_Solicit                                                                                          = 0
                    RA_Solicit_Control_List                                                                             = '1'
                    RA_Solicit_ExpireUnits_List                                                                         = '0'
                    RA_Solicit_ExpireValue_Edt                                                                          = 1
                    RA_Solicit_Mailto_List                                                                              = '0'
                    RealtimeProtection_DisableScanOnRealtimeEnable                                                      = 0
                    RealTimeScanDirection                                                                               = 0
                    RemoteShutdown                                                                                      = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    RequirePlatformSecurityFeatures                                                                     = 1
                    RestoreFilesAndDirectories                                                                          = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    RoleScopeTagIds                                                                                     = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    RpcRestrictRemoteClients                                                                            = 0
                    RpcRestrictRemoteClientsList                                                                        = '0'
                    Scan_DisablePackedExeScanning                                                                       = 0
                    Security_HKLM_only                                                                                  = 0
                    Security_options_edit                                                                               = 0
                    Security_zones_map_edit                                                                             = 0
                    SelectDriverLoadPolicy                                                                              = '8'
                    ServiceEnabled                                                                                      = 0
                    ShellPreventWPWDownload_2                                                                           = 0
                    SmartScreenEnabled                                                                                  = 0
                    SSLVersionMin_SSLVersionMin                                                                         = 'tls1'
                    SubmitSamplesConsent                                                                                = 0
                    System_AuditOtherSystemEvents                                                                       = 0
                    System_AuditSecurityStateChange                                                                     = 0
                    System_AuditSecuritySystemExtension                                                                 = 0
                    System_AuditSystemIntegrity                                                                         = 0
                    TakeOwnership                                                                                       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    TS_CLIENT_DISABLE_PASSWORD_SAVING_2                                                                 = 0
                    TS_CLIENT_DRIVE_M                                                                                   = 0
                    TS_ENCRYPTION_LEVEL                                                                                 = '1'
                    TS_ENCRYPTION_POLICY                                                                                = 0
                    TS_PASSWORD                                                                                         = 0
                    TS_RPC_ENCRYPTION                                                                                   = 0
                    Turn_Off_Multicast                                                                                  = 0
                    UseAdvancedProtectionAgainstRansomware                                                              = 'off'
                    UseAdvancedProtectionAgainstRansomware_ASROnlyPerRuleExclusions                                     = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    UserAccountControl_BehaviorOfTheElevationPromptForAdministrators                                    = 0
                    UserAccountControl_BehaviorOfTheElevationPromptForStandardUsers                                     = 0
                    UserAccountControl_DetectApplicationInstallationsAndPromptForElevation                              = 1
                    UserAccountControl_OnlyElevateUIAccessApplicationsThatAreInstalledInSecureLocations                 = 0
                    UserAccountControl_RunAllAdministratorsInAdminApprovalMode                                          = 0
                    UserAccountControl_UseAdminApprovalMode                                                             = 1
                    UserAccountControl_VirtualizeFileAndRegistryWriteFailuresToPerUserLocations                         = 0
                    VerMgmtDisable                                                                                      = 0
                    VerMgmtDisableRunThisTime                                                                           = 0
                    WCM_BlockNonDomain                                                                                  = 0
                    Ensure                                                                                              = 'Present'
                    Credential                                                                                          = $Credential
                }
            }

            It 'Should return the expected values from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'IntuneSecurityBaselineWindows365ForAgents' -Property $testParams).Get().ToHashtable()
                $result.Ensure | Should -Be 'Present'
                $result.AccessFromNetwork | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.AccountLogon_AuditCredentialValidation | Should -Be 0
                $result.AccountLogonLogoff_AuditAccountLockout | Should -Be 0
                $result.AccountLogonLogoff_AuditGroupMembership | Should -Be 0
                $result.AccountLogonLogoff_AuditLogon | Should -Be 0
                $result.AccountLogonLogoff_AuditOtherLogonLogoffEvents | Should -Be 0
                $result.AccountLogonLogoff_AuditSpecialLogon | Should -Be 0
                $result.AccountManagement_AuditSecurityGroupManagement | Should -Be 0
                $result.AccountManagement_AuditUserAccountManagement | Should -Be 0
                $result.Accounts_LimitLocalAccountUseOfBlankPasswordsToConsoleLogonOnly | Should -Be 0
                $result.AddonManagement_RestrictCrashDetection | Should -Be 0
                $result.Advanced_CertificateRevocation | Should -Be 0
                $result.Advanced_DisableEPMCompat | Should -Be 0
                $result.Advanced_DownloadSignatures | Should -Be 0
                $result.Advanced_EnableEnhancedProtectedMode | Should -Be 0
                $result.Advanced_EnableEnhancedProtectedMode64Bit | Should -Be 0
                $result.Advanced_EnableSSL3Fallback | Should -Be 0
                $result.Advanced_EnableSSL3FallbackOptions | Should -Be '0'
                $result.Advanced_InvalidSignatureBlock | Should -Be 0
                $result.Advanced_SetWinInetProtocols | Should -Be 0
                $result.Advanced_WinInetProtocolOptions | Should -Be '0'
                $result.AllowArchiveScanning | Should -Be 0
                $result.AllowBasic_1 | Should -Be 0
                $result.AllowBasic_2 | Should -Be 0
                $result.AllowBehaviorMonitoring | Should -Be 0
                $result.AllowCloudProtection | Should -Be 0
                $result.AllowDirectMemoryAccess | Should -Be 0
                $result.AllowEncryptionOracle | Should -Be 0
                $result.AllowEncryptionOracleDrop | Should -Be '0'
                $result.AllowFullScanRemovableDriveScanning | Should -Be 0
                $result.AllowGameDVR | Should -Be 0
                $result.AllowIndexingEncryptedStoresOrItems | Should -Be 0
                $result.AllowIOAVProtection | Should -Be 0
                $result.AllowLocalLogOn | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.AllowOnAccessProtection | Should -Be 0
                $result.AllowProtectedCreds | Should -Be 0
                $result.AllowRealtimeMonitoring | Should -Be 0
                $result.AllowScriptScanning | Should -Be 0
                $result.AllowSimpleDevicePassword | Should -Be 0
                $result.AllowUnencrypted_1 | Should -Be 0
                $result.AllowUnencrypted_2 | Should -Be 0
                $result.AllowWindowsInkWorkspace | Should -Be 0
                $result.AlphanumericDevicePasswordRequired | Should -Be 0
                $result.AppxRuntimeMicrosoftAccountsOptional | Should -Be 0
                $result.AutomaticRestartSignOn | Should -Be 0
                $result.Autorun | Should -Be 0
                $result.Autorun_Box | Should -Be '181'
                $result.BackupFilesAndDirectories | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.BlockAbuseOfExploitedVulnerableSignedDrivers | Should -Be 'off'
                $result.BlockAbuseOfExploitedVulnerableSignedDrivers_ASROnlyPerRuleExclusions | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.BlockAdobeReaderFromCreatingChildProcesses | Should -Be 'off'
                $result.BlockAdobeReaderFromCreatingChildProcesses_ASROnlyPerRuleExclusions | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.BlockAllOfficeApplicationsFromCreatingChildProcesses | Should -Be 'off'
                $result.BlockAllOfficeApplicationsFromCreatingChildProcesses_ASROnlyPerRuleExclusions | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.BlockCredentialStealingFromWindowsLocalSecurityAuthoritySubsystem | Should -Be 'off'
                $result.BlockCredentialStealingFromWindowsLocalSecurityAuthoritySubsystem_ASROnlyPerRuleExclusions | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.BlockExecutableContentFromEmailClientAndWebmail | Should -Be 'off'
                $result.BlockExecutableContentFromEmailClientAndWebmail_ASROnlyPerRuleExclusions | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.BlockExecutableFilesRunningUnlessTheyMeetPrevalenceAgeTrustedListCriterion | Should -Be 'off'
                $result.BlockExecutableFilesRunningUnlessTheyMeetPrevalenceAgeTrustedListCriterion_ASROnlyPerRuleExclusions | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.BlockExecutionOfPotentiallyObfuscatedScripts | Should -Be 'off'
                $result.BlockExecutionOfPotentiallyObfuscatedScripts_ASROnlyPerRuleExclusions | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.BlockJavaScriptOrVBScriptFromLaunchingDownloadedExecutableContent | Should -Be 'off'
                $result.BlockJavaScriptOrVBScriptFromLaunchingDownloadedExecutableContent_ASROnlyPerRuleExclusions | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.BlockOfficeApplicationsFromCreatingExecutableContent | Should -Be 'off'
                $result.BlockOfficeApplicationsFromCreatingExecutableContent_ASROnlyPerRuleExclusions | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.BlockOfficeApplicationsFromInjectingCodeIntoOtherProcesses | Should -Be 'off'
                $result.BlockOfficeApplicationsFromInjectingCodeIntoOtherProcesses_ASROnlyPerRuleExclusions | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.BlockOfficeCommunicationAppFromCreatingChildProcesses | Should -Be 'off'
                $result.BlockOfficeCommunicationAppFromCreatingChildProcesses_ASROnlyPerRuleExclusions | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.BlockPersistenceThroughWMIEventSubscription | Should -Be 'off'
                $result.BlockProcessCreationsFromPSExecAndWMICommands | Should -Be 'off'
                $result.BlockProcessCreationsFromPSExecAndWMICommands_ASROnlyPerRuleExclusions | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.BlockRebootingMachineInSafeMode | Should -Be 'off'
                $result.BlockRebootingMachineInSafeMode_ASROnlyPerRuleExclusions | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.BlockUntrustedUnsignedProcessesThatRunFromUSB | Should -Be 'off'
                $result.BlockUntrustedUnsignedProcessesThatRunFromUSB_ASROnlyPerRuleExclusions | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.BlockUseOfCopiedOrImpersonatedSystemTools | Should -Be 'off'
                $result.BlockUseOfCopiedOrImpersonatedSystemTools_ASROnlyPerRuleExclusions | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.BlockWebshellCreationForServers | Should -Be 'off'
                $result.BlockWebshellCreationForServers_ASROnlyPerRuleExclusions | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.BlockWin32APICallsFromOfficeMacros | Should -Be 'off'
                $result.BlockWin32APICallsFromOfficeMacros_ASROnlyPerRuleExclusions | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.Channel_LogMaxSize_1 | Should -Be 0
                $result.Channel_LogMaxSize_1_Channel_LogMaxSize | Should -Be 1024
                $result.Channel_LogMaxSize_2 | Should -Be 0
                $result.Channel_LogMaxSize_2_Channel_LogMaxSize | Should -Be 20480
                $result.Channel_LogMaxSize_4 | Should -Be 0
                $result.Channel_LogMaxSize_4_Channel_LogMaxSize | Should -Be 1024
                $result.CloudBlockLevel | Should -Be 0
                $result.CloudExtendedTimeout | Should -Be 0
                $result.ConfigureLsaProtectedProcess | Should -Be 0
                $result.ConfigureSystemGuardLaunch | Should -Be 0
                $result.CPL_Personalization_NoLockScreenCamera | Should -Be 0
                $result.CPL_Personalization_NoLockScreenSlideshow | Should -Be 0
                $result.CreateGlobalObjects | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.CreatePageFile | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.CSE_NOBACKGROUND10 | Should -Be 0
                $result.CSE_NOCHANGES10 | Should -Be 0
                $result.CSE_Registry | Should -Be 0
                $result.DebugPrograms | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.DefaultPluginsSetting_DefaultPluginsSetting | Should -Be '2'
                $result.DenyAccessFromNetwork | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.DenyRemoteDesktopServicesLogOn | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.Description | Should -Be 'FakeStringValue'
                $result.DetailedTracking_AuditPNPActivity | Should -Be 0
                $result.DetailedTracking_AuditProcessCreation | Should -Be 0
                $result.DeviceEnumerationPolicy | Should -Be 0
                $result.DeviceInstall_Classes_Deny | Should -Be 0
                $result.DeviceInstall_Classes_Deny_List | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.DeviceInstall_Classes_Deny_Retroactive | Should -Be 0
                $result.DevicePasswordEnabled | Should -Be 0
                $result.DevicePasswordExpiration | Should -Be 0
                $result.DevicePasswordHistory | Should -Be 0
                $result.Disable_Downloading_of_Enclosures | Should -Be 0
                $result.Disable_Managing_Safety_Filter_IE9 | Should -Be 0
                $result.Disable_Security_Settings_Check | Should -Be 0
                $result.DisableBlockAtFirstSeen | Should -Be 0
                $result.DisableIPSourceRouting | Should -Be '0'
                $result.DisableIPSourceRoutingIPv6 | Should -Be '0'
                $result.DisableLocalAdminMerge | Should -Be 0
                $result.DisablePerUserActiveXInstall | Should -Be 0
                $result.DisableRoutinelyTakingAction | Should -Be 0
                $result.DisableRunAs | Should -Be 0
                $result.DisableSafetyFilterOverride | Should -Be 0
                $result.DisableSafetyFilterOverrideForAppRepUnknown | Should -Be 0
                $result.DisableWebPnPDownload_2 | Should -Be 0
                $result.DisallowDigest | Should -Be 0
                $result.DisplayName | Should -Be 'FakeStringValue'
                $result.DomainProfile_AllowLocalIpsecPolicyMerge | Should -Be 'false'
                $result.DomainProfile_AllowLocalPolicyMerge | Should -Be 'false'
                $result.DomainProfile_AuthAppsAllowUserPrefMerge | Should -Be 'false'
                $result.DomainProfile_DefaultInboundAction | Should -Be 0
                $result.DomainProfile_DefaultOutboundAction | Should -Be 0
                $result.DomainProfile_DisableInboundNotifications | Should -Be 'false'
                $result.DomainProfile_DisableStealthMode | Should -Be 'false'
                $result.DomainProfile_DisableStealthModeIpsecSecuredPacketExemption | Should -Be 'false'
                $result.DomainProfile_DisableUnicastResponsesToMulticastBroadcast | Should -Be 'false'
                $result.DomainProfile_EnableFirewall | Should -Be 'false'
                $result.DomainProfile_EnableLogDroppedPackets | Should -Be 'false'
                $result.DomainProfile_EnableLogIgnoredRules | Should -Be 'false'
                $result.DomainProfile_EnableLogSuccessConnections | Should -Be 'false'
                $result.DomainProfile_GlobalPortsAllowUserPrefMerge | Should -Be 'false'
                $result.DomainProfile_LogFilePath | Should -Be 'FakeStringValue'
                $result.DomainProfile_LogMaxFileSize | Should -Be 0
                $result.DomainProfile_Shielded | Should -Be 'false'
                $result.Edge_SSLVersionMin | Should -Be 0
                $result.EnableFileHashComputation | Should -Be 0
                $result.EnableInsecureGuestLogons | Should -Be 0
                $result.EnableNetworkProtection | Should -Be 0
                $result.EnableScriptBlockInvocationLogging | Should -Be 0
                $result.EnableScriptBlockLogging | Should -Be 0
                $result.EnableSmartScreen | Should -Be 0
                $result.EnableSmartScreenDropdown | Should -Be 'Block'
                $result.EnableSmartScreenInShell | Should -Be 0
                $result.EnableVirtualizationBasedSecurity | Should -Be 0
                $result.EnumerateAdministrators | Should -Be 0
                $result.Hardeneduncpaths_Pol_HardenedPaths | Should -Be 0
                $result.HideExclusionsFromLocalAdmins | Should -Be 1
                $result.HypervisorEnforcedCodeIntegrity | Should -Be 0
                $result.Id | Should -Be 'FakeStringValue'
                $result.IE9SafetyFilterOptions | Should -Be '0'
                $result.IESF_PolicyExplorerProcesses_10 | Should -Be 0
                $result.IESF_PolicyExplorerProcesses_11 | Should -Be 0
                $result.IESF_PolicyExplorerProcesses_12 | Should -Be 0
                $result.IESF_PolicyExplorerProcesses_3 | Should -Be 0
                $result.IESF_PolicyExplorerProcesses_5 | Should -Be 0
                $result.IESF_PolicyExplorerProcesses_6 | Should -Be 0
                $result.IESF_PolicyExplorerProcesses_8 | Should -Be 0
                $result.IESF_PolicyExplorerProcesses_9 | Should -Be 0
                $result.ImpersonateClient | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.InteractiveLogon_MachineInactivityLimit | Should -Be 0
                $result.InteractiveLogon_SmartCardRemovalBehavior | Should -Be '0'
                $result.IZ_Partname1200 | Should -Be '65536'
                $result.IZ_Partname1400 | Should -Be '0'
                $result.IZ_Partname1402 | Should -Be '0'
                $result.IZ_Partname1405 | Should -Be '0'
                $result.IZ_Partname1608 | Should -Be '0'
                $result.IZ_Partname1803 | Should -Be '0'
                $result.IZ_Partname2000 | Should -Be '0'
                $result.IZ_Policy_AllowScriptlets_1 | Should -Be 0
                $result.IZ_Policy_AllowScriptlets_1_IZ_Partname1209 | Should -Be '0'
                $result.IZ_Policy_AllowScriptlets_7 | Should -Be 0
                $result.IZ_Policy_AllowScriptlets_7_IZ_Partname1209 | Should -Be '0'
                $result.IZ_Policy_LocalPathForUpload_1 | Should -Be 0
                $result.IZ_Policy_LocalPathForUpload_1_IZ_Partname160A | Should -Be '0'
                $result.IZ_Policy_LocalPathForUpload_7 | Should -Be 0
                $result.IZ_Policy_LocalPathForUpload_7_IZ_Partname160A | Should -Be '0'
                $result.IZ_Policy_Phishing_1 | Should -Be 0
                $result.IZ_Policy_Phishing_1_IZ_Partname2301 | Should -Be '0'
                $result.IZ_Policy_Phishing_2 | Should -Be 0
                $result.IZ_Policy_Phishing_2_IZ_Partname2301 | Should -Be '0'
                $result.IZ_Policy_Phishing_7 | Should -Be 0
                $result.IZ_Policy_Phishing_7_IZ_Partname2301 | Should -Be '0'
                $result.IZ_Policy_Phishing_8 | Should -Be 0
                $result.IZ_Policy_Phishing_8_IZ_Partname2301 | Should -Be '0'
                $result.IZ_Policy_ScriptStatusBar_1 | Should -Be 0
                $result.IZ_Policy_ScriptStatusBar_1_IZ_Partname2103 | Should -Be '0'
                $result.IZ_Policy_ScriptStatusBar_7 | Should -Be 0
                $result.IZ_Policy_ScriptStatusBar_7_IZ_Partname2103 | Should -Be '0'
                $result.IZ_Policy_TurnOnProtectedMode_1 | Should -Be 0
                $result.IZ_Policy_TurnOnProtectedMode_1_IZ_Partname2500 | Should -Be '0'
                $result.IZ_Policy_TurnOnProtectedMode_7 | Should -Be 0
                $result.IZ_Policy_TurnOnProtectedMode_7_IZ_Partname2500 | Should -Be '0'
                $result.IZ_Policy_UnsafeFiles_1 | Should -Be 0
                $result.IZ_Policy_UnsafeFiles_1_IZ_Partname1806 | Should -Be '0'
                $result.IZ_Policy_UnsafeFiles_7 | Should -Be 0
                $result.IZ_Policy_UnsafeFiles_7_IZ_Partname1806 | Should -Be '0'
                $result.IZ_Policy_WebBrowserControl_1 | Should -Be 0
                $result.IZ_Policy_WebBrowserControl_1_IZ_Partname1206 | Should -Be '0'
                $result.IZ_Policy_WebBrowserControl_7 | Should -Be 0
                $result.IZ_Policy_WebBrowserControl_7_IZ_Partname1206 | Should -Be '0'
                $result.IZ_Policy_XAML_1 | Should -Be 0
                $result.IZ_Policy_XAML_1_IZ_Partname2402 | Should -Be '0'
                $result.IZ_Policy_XAML_7 | Should -Be 0
                $result.IZ_Policy_XAML_7_IZ_Partname2402 | Should -Be '0'
                $result.IZ_PolicyAccessDataSourcesAcrossDomains_1 | Should -Be 0
                $result.IZ_PolicyAccessDataSourcesAcrossDomains_1_IZ_Partname1406 | Should -Be '0'
                $result.IZ_PolicyAccessDataSourcesAcrossDomains_7 | Should -Be 0
                $result.IZ_PolicyAccessDataSourcesAcrossDomains_7_IZ_Partname1406 | Should -Be '0'
                $result.IZ_PolicyActiveScripting_7 | Should -Be 0
                $result.IZ_PolicyAllowMETAREFRESH_7 | Should -Be 0
                $result.IZ_PolicyAllowPasteViaScript_1 | Should -Be 0
                $result.IZ_PolicyAllowPasteViaScript_1_IZ_Partname1407 | Should -Be '0'
                $result.IZ_PolicyAllowPasteViaScript_7 | Should -Be 0
                $result.IZ_PolicyAllowPasteViaScript_7_IZ_Partname1407 | Should -Be '0'
                $result.IZ_PolicyAllowTDCControl_Both_Internet | Should -Be 0
                $result.IZ_PolicyAllowTDCControl_Both_Internet_IZ_Partname120c | Should -Be '3'
                $result.IZ_PolicyAllowTDCControl_Both_Restricted | Should -Be 0
                $result.IZ_PolicyAllowTDCControl_Both_Restricted_IZ_Partname120c | Should -Be '3'
                $result.IZ_PolicyAllowVBScript_1 | Should -Be 0
                $result.IZ_PolicyAllowVBScript_1_IZ_Partname140C | Should -Be '0'
                $result.IZ_PolicyAllowVBScript_7 | Should -Be 0
                $result.IZ_PolicyAllowVBScript_7_IZ_Partname140C | Should -Be '0'
                $result.IZ_PolicyAntiMalwareCheckingOfActiveXControls_1 | Should -Be 0
                $result.IZ_PolicyAntiMalwareCheckingOfActiveXControls_1_IZ_Partname270C | Should -Be '3'
                $result.IZ_PolicyAntiMalwareCheckingOfActiveXControls_3 | Should -Be 0
                $result.IZ_PolicyAntiMalwareCheckingOfActiveXControls_3_IZ_Partname270C | Should -Be '3'
                $result.IZ_PolicyAntiMalwareCheckingOfActiveXControls_5 | Should -Be 0
                $result.IZ_PolicyAntiMalwareCheckingOfActiveXControls_5_IZ_Partname270C | Should -Be '3'
                $result.IZ_PolicyAntiMalwareCheckingOfActiveXControls_7 | Should -Be 0
                $result.IZ_PolicyAntiMalwareCheckingOfActiveXControls_7_IZ_Partname270C | Should -Be '3'
                $result.IZ_PolicyAntiMalwareCheckingOfActiveXControls_9 | Should -Be 0
                $result.IZ_PolicyAntiMalwareCheckingOfActiveXControls_9_IZ_Partname270C | Should -Be '3'
                $result.IZ_PolicyBinaryBehaviors_7 | Should -Be 0
                $result.IZ_PolicyBlockPopupWindows_1 | Should -Be 0
                $result.IZ_PolicyBlockPopupWindows_1_IZ_Partname1809 | Should -Be '0'
                $result.IZ_PolicyBlockPopupWindows_7 | Should -Be 0
                $result.IZ_PolicyBlockPopupWindows_7_IZ_Partname1809 | Should -Be '0'
                $result.IZ_PolicyDownloadSignedActiveX_1 | Should -Be 0
                $result.IZ_PolicyDownloadSignedActiveX_1_IZ_Partname1001 | Should -Be '0'
                $result.IZ_PolicyDownloadSignedActiveX_7 | Should -Be 0
                $result.IZ_PolicyDownloadSignedActiveX_7_IZ_Partname1001 | Should -Be '0'
                $result.IZ_PolicyDownloadUnsignedActiveX_1 | Should -Be 0
                $result.IZ_PolicyDownloadUnsignedActiveX_1_IZ_Partname1004 | Should -Be '0'
                $result.IZ_PolicyDownloadUnsignedActiveX_7 | Should -Be 0
                $result.IZ_PolicyDownloadUnsignedActiveX_7_IZ_Partname1004 | Should -Be '0'
                $result.IZ_PolicyDragDropAcrossDomainsAcrossWindows_Both_Internet | Should -Be 0
                $result.IZ_PolicyDragDropAcrossDomainsAcrossWindows_Both_Internet_IZ_Partname2709 | Should -Be '0'
                $result.IZ_PolicyDragDropAcrossDomainsAcrossWindows_Both_Restricted | Should -Be 0
                $result.IZ_PolicyDragDropAcrossDomainsAcrossWindows_Both_Restricted_IZ_Partname2709 | Should -Be '0'
                $result.IZ_PolicyDragDropAcrossDomainsWithinWindow_Both_Internet | Should -Be 0
                $result.IZ_PolicyDragDropAcrossDomainsWithinWindow_Both_Internet_IZ_Partname2708 | Should -Be '0'
                $result.IZ_PolicyDragDropAcrossDomainsWithinWindow_Both_Restricted | Should -Be 0
                $result.IZ_PolicyDragDropAcrossDomainsWithinWindow_Both_Restricted_IZ_Partname2708 | Should -Be '0'
                $result.IZ_PolicyDropOrPasteFiles_1 | Should -Be 0
                $result.IZ_PolicyDropOrPasteFiles_1_IZ_Partname1802 | Should -Be '0'
                $result.IZ_PolicyDropOrPasteFiles_7 | Should -Be 0
                $result.IZ_PolicyDropOrPasteFiles_7_IZ_Partname1802 | Should -Be '0'
                $result.IZ_PolicyFileDownload_7 | Should -Be 0
                $result.IZ_PolicyJavaPermissions_1 | Should -Be 0
                $result.IZ_PolicyJavaPermissions_1_IZ_Partname1C00 | Should -Be '65536'
                $result.IZ_PolicyJavaPermissions_10 | Should -Be 0
                $result.IZ_PolicyJavaPermissions_10_IZ_Partname1C00 | Should -Be '65536'
                $result.IZ_PolicyJavaPermissions_3 | Should -Be 0
                $result.IZ_PolicyJavaPermissions_3_IZ_Partname1C00 | Should -Be '65536'
                $result.IZ_PolicyJavaPermissions_4 | Should -Be 0
                $result.IZ_PolicyJavaPermissions_4_IZ_Partname1C00 | Should -Be '65536'
                $result.IZ_PolicyJavaPermissions_5 | Should -Be 0
                $result.IZ_PolicyJavaPermissions_5_IZ_Partname1C00 | Should -Be '65536'
                $result.IZ_PolicyJavaPermissions_6 | Should -Be 0
                $result.IZ_PolicyJavaPermissions_6_IZ_Partname1C00 | Should -Be '65536'
                $result.IZ_PolicyJavaPermissions_7 | Should -Be 0
                $result.IZ_PolicyJavaPermissions_7_IZ_Partname1C00 | Should -Be '65536'
                $result.IZ_PolicyJavaPermissions_8 | Should -Be 0
                $result.IZ_PolicyJavaPermissions_8_IZ_Partname1C00 | Should -Be '65536'
                $result.IZ_PolicyJavaPermissions_9 | Should -Be 0
                $result.IZ_PolicyJavaPermissions_9_IZ_Partname1C00 | Should -Be '65536'
                $result.IZ_PolicyLaunchAppsAndFilesInIFRAME_1 | Should -Be 0
                $result.IZ_PolicyLaunchAppsAndFilesInIFRAME_1_IZ_Partname1804 | Should -Be '0'
                $result.IZ_PolicyLaunchAppsAndFilesInIFRAME_7 | Should -Be 0
                $result.IZ_PolicyLaunchAppsAndFilesInIFRAME_7_IZ_Partname1804 | Should -Be '0'
                $result.IZ_PolicyLogon_1 | Should -Be 0
                $result.IZ_PolicyLogon_1_IZ_Partname1A00 | Should -Be '196608'
                $result.IZ_PolicyLogon_7 | Should -Be 0
                $result.IZ_PolicyLogon_7_IZ_Partname1A00 | Should -Be '196608'
                $result.IZ_PolicyNavigateSubframesAcrossDomains_1 | Should -Be 0
                $result.IZ_PolicyNavigateSubframesAcrossDomains_1_IZ_Partname1607 | Should -Be '0'
                $result.IZ_PolicyNavigateSubframesAcrossDomains_7 | Should -Be 0
                $result.IZ_PolicyNavigateSubframesAcrossDomains_7_IZ_Partname1607 | Should -Be '0'
                $result.IZ_PolicyNotificationBarDownloadURLaction_1 | Should -Be 0
                $result.IZ_PolicyNotificationBarDownloadURLaction_1_IZ_Partname2200 | Should -Be '0'
                $result.IZ_PolicyNotificationBarDownloadURLaction_7 | Should -Be 0
                $result.IZ_PolicyNotificationBarDownloadURLaction_7_IZ_Partname2200 | Should -Be '0'
                $result.IZ_PolicyOnlyAllowApprovedDomainsToUseActiveXWithoutPrompt_Both_Internet | Should -Be 0
                $result.IZ_PolicyOnlyAllowApprovedDomainsToUseActiveXWithoutPrompt_Both_Internet_IZ_Partname120b | Should -Be '3'
                $result.IZ_PolicyOnlyAllowApprovedDomainsToUseActiveXWithoutPrompt_Both_Restricted | Should -Be 0
                $result.IZ_PolicyOnlyAllowApprovedDomainsToUseActiveXWithoutPrompt_Both_Restricted_IZ_Partname120b | Should -Be '3'
                $result.IZ_PolicyRunActiveXControls_7 | Should -Be 0
                $result.IZ_PolicyScriptActiveXMarkedSafe_7 | Should -Be 0
                $result.IZ_PolicyScriptActiveXNotMarkedSafe_1 | Should -Be 0
                $result.IZ_PolicyScriptActiveXNotMarkedSafe_1_IZ_Partname1201 | Should -Be '0'
                $result.IZ_PolicyScriptActiveXNotMarkedSafe_3 | Should -Be 0
                $result.IZ_PolicyScriptActiveXNotMarkedSafe_3_IZ_Partname1201 | Should -Be '0'
                $result.IZ_PolicyScriptActiveXNotMarkedSafe_5 | Should -Be 0
                $result.IZ_PolicyScriptActiveXNotMarkedSafe_5_IZ_Partname1201 | Should -Be '0'
                $result.IZ_PolicyScriptActiveXNotMarkedSafe_7 | Should -Be 0
                $result.IZ_PolicyScriptActiveXNotMarkedSafe_7_IZ_Partname1201 | Should -Be '0'
                $result.IZ_PolicyScriptingOfJavaApplets_7 | Should -Be 0
                $result.IZ_PolicySignedFrameworkComponentsURLaction_1 | Should -Be 0
                $result.IZ_PolicySignedFrameworkComponentsURLaction_1_IZ_Partname2001 | Should -Be '0'
                $result.IZ_PolicySignedFrameworkComponentsURLaction_7 | Should -Be 0
                $result.IZ_PolicySignedFrameworkComponentsURLaction_7_IZ_Partname2001 | Should -Be '0'
                $result.IZ_PolicyTurnOnXSSFilter_Both_Internet | Should -Be 0
                $result.IZ_PolicyTurnOnXSSFilter_Both_Internet_IZ_Partname1409 | Should -Be '0'
                $result.IZ_PolicyTurnOnXSSFilter_Both_Restricted | Should -Be 0
                $result.IZ_PolicyTurnOnXSSFilter_Both_Restricted_IZ_Partname1409 | Should -Be '0'
                $result.IZ_PolicyUnsignedFrameworkComponentsURLaction_1 | Should -Be 0
                $result.IZ_PolicyUnsignedFrameworkComponentsURLaction_1_IZ_Partname2004 | Should -Be '0'
                $result.IZ_PolicyUnsignedFrameworkComponentsURLaction_7 | Should -Be 0
                $result.IZ_PolicyUnsignedFrameworkComponentsURLaction_7_IZ_Partname2004 | Should -Be '0'
                $result.IZ_PolicyUserdataPersistence_1 | Should -Be 0
                $result.IZ_PolicyUserdataPersistence_1_IZ_Partname1606 | Should -Be '0'
                $result.IZ_PolicyUserdataPersistence_7 | Should -Be 0
                $result.IZ_PolicyUserdataPersistence_7_IZ_Partname1606 | Should -Be '0'
                $result.IZ_PolicyWarnCertMismatch | Should -Be 0
                $result.IZ_PolicyWindowsRestrictionsURLaction_1 | Should -Be 0
                $result.IZ_PolicyWindowsRestrictionsURLaction_1_IZ_Partname2102 | Should -Be '0'
                $result.IZ_PolicyWindowsRestrictionsURLaction_7 | Should -Be 0
                $result.IZ_PolicyWindowsRestrictionsURLaction_7_IZ_Partname2102 | Should -Be '0'
                $result.IZ_PolicyZoneElevationURLaction_1 | Should -Be 0
                $result.IZ_PolicyZoneElevationURLaction_1_IZ_Partname2101 | Should -Be '0'
                $result.IZ_PolicyZoneElevationURLaction_7 | Should -Be 0
                $result.IZ_PolicyZoneElevationURLaction_7_IZ_Partname2101 | Should -Be '0'
                $result.IZ_UNCAsIntranet | Should -Be 0
                $result.LetAppsActivateWithVoiceAboveLock | Should -Be 0
                $result.LoadUnloadDeviceDrivers | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.LsaCfgFlags | Should -Be 0
                $result.ManageAuditingAndSecurityLog | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.ManageVolume | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.MaxDevicePasswordFailedAttempts | Should -Be 0
                $result.MaxInactivityTimeDeviceLock | Should -Be 0
                $result.MicrosoftEdge_ContentSettings_DefaultPluginsSetting | Should -Be 0
                $result.MicrosoftNetworkClient_DigitallySignCommunicationsAlways | Should -Be 1
                $result.MicrosoftNetworkClient_SendUnencryptedPasswordToThirdPartySMBServers | Should -Be 1
                $result.MicrosoftNetworkServer_DigitallySignCommunicationsAlways | Should -Be 1
                $result.MinDevicePasswordComplexCharacters | Should -Be 1
                $result.MinDevicePasswordLength | Should -Be 4
                $result.ModifyFirmwareEnvironment | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.MSIAllowUserControlOverInstall | Should -Be 0
                $result.MSIAlwaysInstallWithElevatedPrivileges | Should -Be 0
                $result.NC_ShowSharedAccessUI | Should -Be 0
                $result.NetworkAccess_DoNotAllowAnonymousEnumerationOfSAMAccounts | Should -Be 1
                $result.NetworkAccess_DoNotAllowAnonymousEnumerationOfSamAccountsAndShares | Should -Be 1
                $result.NetworkAccess_RestrictAnonymousAccessToNamedPipesAndShares | Should -Be 1
                $result.NetworkAccess_RestrictClientsAllowedToMakeRemoteCallsToSAM | Should -Be 'FakeStringValue'
                $result.NetworkSecurity_DoNotStoreLANManagerHashValueOnNextPasswordChange | Should -Be 1
                $result.NetworkSecurity_LANManagerAuthenticationLevel | Should -Be 0
                $result.NetworkSecurity_MinimumSessionSecurityForNTLMSSPBasedClients | Should -Be 0
                $result.NetworkSecurity_MinimumSessionSecurityForNTLMSSPBasedServers | Should -Be 0
                $result.NoAutoplayfornonVolume | Should -Be 0
                $result.NoAutorun | Should -Be 0
                $result.NoAutorun_Dropdown | Should -Be '1'
                $result.NoCertError | Should -Be 0
                $result.NoDataExecutionPrevention | Should -Be 0
                $result.NoHeapTerminationOnCorruption | Should -Be 0
                $result.NotifyMalicious | Should -Be 0
                $result.NotifyPasswordReuse | Should -Be 0
                $result.NotifyUnsafeApp | Should -Be 0
                $result.ObjectAccess_AuditDetailedFileShare | Should -Be 0
                $result.ObjectAccess_AuditFileShare | Should -Be 0
                $result.ObjectAccess_AuditOtherObjectAccessEvents | Should -Be 0
                $result.ObjectAccess_AuditRemovableStorage | Should -Be 0
                $result.OnlyUseAXISForActiveXInstall | Should -Be 0
                $result.POL_DriverLoadPolicy_Name | Should -Be 0
                $result.Pol_MSS_DisableIPSourceRouting | Should -Be 0
                $result.Pol_MSS_DisableIPSourceRoutingIPv6 | Should -Be 0
                $result.Pol_MSS_EnableICMPRedirect | Should -Be 0
                $result.Pol_MSS_NoNameReleaseOnDemand | Should -Be 0
                $result.Pol_SecGuide_0001_SMBv1_Server | Should -Be 0
                $result.Pol_SecGuide_0002_SMBv1_ClientDriver | Should -Be 0
                $result.Pol_SecGuide_0102_SEHOP | Should -Be 0
                $result.Pol_SecGuide_0201_LATFP | Should -Be 0
                $result.Pol_SecGuide_0202_WDigestAuthn | Should -Be 0
                $result.Pol_SecGuide_SMB1ClientDriver | Should -Be '4'
                $result.PolicyChange_AuditAuthenticationPolicyChange | Should -Be 0
                $result.PolicyChange_AuditMPSSVCRuleLevelPolicyChange | Should -Be 0
                $result.PolicyChange_AuditOtherPolicyChangeEvents | Should -Be 0
                $result.PolicyChange_AuditPolicyChange | Should -Be 0
                $result.PreventOverrideForFilesInShell | Should -Be 0
                $result.PreventSmartScreenPromptOverride | Should -Be 0
                $result.PrivateProfile_AllowLocalIpsecPolicyMerge | Should -Be 'false'
                $result.PrivateProfile_AllowLocalPolicyMerge | Should -Be 'false'
                $result.PrivateProfile_AuthAppsAllowUserPrefMerge | Should -Be 'false'
                $result.PrivateProfile_DefaultInboundAction | Should -Be 0
                $result.PrivateProfile_DefaultOutboundAction | Should -Be 0
                $result.PrivateProfile_DisableInboundNotifications | Should -Be 'false'
                $result.PrivateProfile_DisableStealthMode | Should -Be 'false'
                $result.PrivateProfile_DisableStealthModeIpsecSecuredPacketExemption | Should -Be 'false'
                $result.PrivateProfile_DisableUnicastResponsesToMulticastBroadcast | Should -Be 'false'
                $result.PrivateProfile_EnableFirewall | Should -Be 'false'
                $result.PrivateProfile_EnableLogDroppedPackets | Should -Be 'false'
                $result.PrivateProfile_EnableLogIgnoredRules | Should -Be 'false'
                $result.PrivateProfile_EnableLogSuccessConnections | Should -Be 'false'
                $result.PrivateProfile_GlobalPortsAllowUserPrefMerge | Should -Be 'false'
                $result.PrivateProfile_LogFilePath | Should -Be 'FakeStringValue'
                $result.PrivateProfile_LogMaxFileSize | Should -Be 0
                $result.PrivateProfile_Shielded | Should -Be 'false'
                $result.PrivilegeUse_AuditSensitivePrivilegeUse | Should -Be 0
                $result.ProfileSingleProcess | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.PUAProtection | Should -Be 0
                $result.PublicProfile_AllowLocalIpsecPolicyMerge | Should -Be 'false'
                $result.PublicProfile_AllowLocalPolicyMerge | Should -Be 'false'
                $result.PublicProfile_AuthAppsAllowUserPrefMerge | Should -Be 'false'
                $result.PublicProfile_DefaultInboundAction | Should -Be 0
                $result.PublicProfile_DefaultOutboundAction | Should -Be 0
                $result.PublicProfile_DisableInboundNotifications | Should -Be 'false'
                $result.PublicProfile_DisableStealthMode | Should -Be 'false'
                $result.PublicProfile_DisableStealthModeIpsecSecuredPacketExemption | Should -Be 'false'
                $result.PublicProfile_DisableUnicastResponsesToMulticastBroadcast | Should -Be 'false'
                $result.PublicProfile_EnableFirewall | Should -Be 'false'
                $result.PublicProfile_EnableLogDroppedPackets | Should -Be 'false'
                $result.PublicProfile_EnableLogIgnoredRules | Should -Be 'false'
                $result.PublicProfile_EnableLogSuccessConnections | Should -Be 'false'
                $result.PublicProfile_GlobalPortsAllowUserPrefMerge | Should -Be 'false'
                $result.PublicProfile_LogFilePath | Should -Be 'FakeStringValue'
                $result.PublicProfile_LogMaxFileSize | Should -Be 0
                $result.PublicProfile_Shielded | Should -Be 'false'
                $result.RA_Solicit | Should -Be 0
                $result.RA_Solicit_Control_List | Should -Be '1'
                $result.RA_Solicit_ExpireUnits_List | Should -Be '0'
                $result.RA_Solicit_ExpireValue_Edt | Should -Be 1
                $result.RA_Solicit_Mailto_List | Should -Be '0'
                $result.RealtimeProtection_DisableScanOnRealtimeEnable | Should -Be 0
                $result.RealTimeScanDirection | Should -Be 0
                $result.RemoteShutdown | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.RequirePlatformSecurityFeatures | Should -Be 1
                $result.RestoreFilesAndDirectories | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.RoleScopeTagIds | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.RpcRestrictRemoteClients | Should -Be 0
                $result.RpcRestrictRemoteClientsList | Should -Be '0'
                $result.Scan_DisablePackedExeScanning | Should -Be 0
                $result.Security_HKLM_only | Should -Be 0
                $result.Security_options_edit | Should -Be 0
                $result.Security_zones_map_edit | Should -Be 0
                $result.SelectDriverLoadPolicy | Should -Be '8'
                $result.ServiceEnabled | Should -Be 0
                $result.ShellPreventWPWDownload_2 | Should -Be 0
                $result.SmartScreenEnabled | Should -Be 0
                $result.SSLVersionMin_SSLVersionMin | Should -Be 'tls1'
                $result.SubmitSamplesConsent | Should -Be 0
                $result.System_AuditOtherSystemEvents | Should -Be 0
                $result.System_AuditSecurityStateChange | Should -Be 0
                $result.System_AuditSecuritySystemExtension | Should -Be 0
                $result.System_AuditSystemIntegrity | Should -Be 0
                $result.TakeOwnership | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.TS_CLIENT_DISABLE_PASSWORD_SAVING_2 | Should -Be 0
                $result.TS_CLIENT_DRIVE_M | Should -Be 0
                $result.TS_ENCRYPTION_LEVEL | Should -Be '1'
                $result.TS_ENCRYPTION_POLICY | Should -Be 0
                $result.TS_PASSWORD | Should -Be 0
                $result.TS_RPC_ENCRYPTION | Should -Be 0
                $result.Turn_Off_Multicast | Should -Be 0
                $result.UseAdvancedProtectionAgainstRansomware | Should -Be 'off'
                $result.UseAdvancedProtectionAgainstRansomware_ASROnlyPerRuleExclusions | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.UserAccountControl_BehaviorOfTheElevationPromptForAdministrators | Should -Be 0
                $result.UserAccountControl_BehaviorOfTheElevationPromptForStandardUsers | Should -Be 0
                $result.UserAccountControl_DetectApplicationInstallationsAndPromptForElevation | Should -Be 1
                $result.UserAccountControl_OnlyElevateUIAccessApplicationsThatAreInstalledInSecureLocations | Should -Be 0
                $result.UserAccountControl_RunAllAdministratorsInAdminApprovalMode | Should -Be 0
                $result.UserAccountControl_UseAdminApprovalMode | Should -Be 1
                $result.UserAccountControl_VirtualizeFileAndRegistryWriteFailuresToPerUserLocations | Should -Be 0
                $result.VerMgmtDisable | Should -Be 0
                $result.VerMgmtDisableRunThisTime | Should -Be 0
                $result.WCM_BlockNonDomain | Should -Be 0
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementConfigurationPolicy'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneSecurityBaselineWindows365ForAgents' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The instance exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    AccessFromNetwork                                                                                   = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    AccountLogon_AuditCredentialValidation                                                              = 0
                    AccountLogonLogoff_AuditAccountLockout                                                              = 0
                    AccountLogonLogoff_AuditGroupMembership                                                             = 0
                    AccountLogonLogoff_AuditLogon                                                                       = 0
                    AccountLogonLogoff_AuditOtherLogonLogoffEvents                                                      = 0
                    AccountLogonLogoff_AuditSpecialLogon                                                                = 0
                    AccountManagement_AuditSecurityGroupManagement                                                      = 0
                    AccountManagement_AuditUserAccountManagement                                                        = 0
                    Accounts_LimitLocalAccountUseOfBlankPasswordsToConsoleLogonOnly                                     = 0
                    AddonManagement_RestrictCrashDetection                                                              = 0
                    Advanced_CertificateRevocation                                                                      = 0
                    Advanced_DisableEPMCompat                                                                           = 0
                    Advanced_DownloadSignatures                                                                         = 0
                    Advanced_EnableEnhancedProtectedMode                                                                = 0
                    Advanced_EnableEnhancedProtectedMode64Bit                                                           = 0
                    Advanced_EnableSSL3Fallback                                                                         = 0
                    Advanced_EnableSSL3FallbackOptions                                                                  = '0'
                    Advanced_InvalidSignatureBlock                                                                      = 0
                    Advanced_SetWinInetProtocols                                                                        = 0
                    Advanced_WinInetProtocolOptions                                                                     = '0'
                    AllowArchiveScanning                                                                                = 0
                    AllowBasic_1                                                                                        = 0
                    AllowBasic_2                                                                                        = 0
                    AllowBehaviorMonitoring                                                                             = 0
                    AllowCloudProtection                                                                                = 0
                    AllowDirectMemoryAccess                                                                             = 0
                    AllowEncryptionOracle                                                                               = 0
                    AllowEncryptionOracleDrop                                                                           = '0'
                    AllowFullScanRemovableDriveScanning                                                                 = 0
                    AllowGameDVR                                                                                        = 0
                    AllowIndexingEncryptedStoresOrItems                                                                 = 0
                    AllowIOAVProtection                                                                                 = 0
                    AllowLocalLogOn                                                                                     = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    AllowOnAccessProtection                                                                             = 0
                    AllowProtectedCreds                                                                                 = 0
                    AllowRealtimeMonitoring                                                                             = 0
                    AllowScriptScanning                                                                                 = 0
                    AllowSimpleDevicePassword                                                                           = 0
                    AllowUnencrypted_1                                                                                  = 0
                    AllowUnencrypted_2                                                                                  = 0
                    AllowWindowsInkWorkspace                                                                            = 0
                    AlphanumericDevicePasswordRequired                                                                  = 0
                    AppxRuntimeMicrosoftAccountsOptional                                                                = 0
                    AutomaticRestartSignOn                                                                              = 0
                    Autorun                                                                                             = 0
                    Autorun_Box                                                                                         = '181'
                    BackupFilesAndDirectories                                                                           = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockAbuseOfExploitedVulnerableSignedDrivers                                                        = 'off'
                    BlockAbuseOfExploitedVulnerableSignedDrivers_ASROnlyPerRuleExclusions                               = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockAdobeReaderFromCreatingChildProcesses                                                          = 'off'
                    BlockAdobeReaderFromCreatingChildProcesses_ASROnlyPerRuleExclusions                                 = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockAllOfficeApplicationsFromCreatingChildProcesses                                                = 'off'
                    BlockAllOfficeApplicationsFromCreatingChildProcesses_ASROnlyPerRuleExclusions                       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockCredentialStealingFromWindowsLocalSecurityAuthoritySubsystem                                   = 'off'
                    BlockCredentialStealingFromWindowsLocalSecurityAuthoritySubsystem_ASROnlyPerRuleExclusions          = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockExecutableContentFromEmailClientAndWebmail                                                     = 'off'
                    BlockExecutableContentFromEmailClientAndWebmail_ASROnlyPerRuleExclusions                            = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockExecutableFilesRunningUnlessTheyMeetPrevalenceAgeTrustedListCriterion                          = 'off'
                    BlockExecutableFilesRunningUnlessTheyMeetPrevalenceAgeTrustedListCriterion_ASROnlyPerRuleExclusions = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockExecutionOfPotentiallyObfuscatedScripts                                                        = 'off'
                    BlockExecutionOfPotentiallyObfuscatedScripts_ASROnlyPerRuleExclusions                               = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockJavaScriptOrVBScriptFromLaunchingDownloadedExecutableContent                                   = 'off'
                    BlockJavaScriptOrVBScriptFromLaunchingDownloadedExecutableContent_ASROnlyPerRuleExclusions          = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockOfficeApplicationsFromCreatingExecutableContent                                                = 'off'
                    BlockOfficeApplicationsFromCreatingExecutableContent_ASROnlyPerRuleExclusions                       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockOfficeApplicationsFromInjectingCodeIntoOtherProcesses                                          = 'off'
                    BlockOfficeApplicationsFromInjectingCodeIntoOtherProcesses_ASROnlyPerRuleExclusions                 = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockOfficeCommunicationAppFromCreatingChildProcesses                                               = 'off'
                    BlockOfficeCommunicationAppFromCreatingChildProcesses_ASROnlyPerRuleExclusions                      = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockPersistenceThroughWMIEventSubscription                                                         = 'off'
                    BlockProcessCreationsFromPSExecAndWMICommands                                                       = 'off'
                    BlockProcessCreationsFromPSExecAndWMICommands_ASROnlyPerRuleExclusions                              = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockRebootingMachineInSafeMode                                                                     = 'off'
                    BlockRebootingMachineInSafeMode_ASROnlyPerRuleExclusions                                            = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockUntrustedUnsignedProcessesThatRunFromUSB                                                       = 'off'
                    BlockUntrustedUnsignedProcessesThatRunFromUSB_ASROnlyPerRuleExclusions                              = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockUseOfCopiedOrImpersonatedSystemTools                                                           = 'off'
                    BlockUseOfCopiedOrImpersonatedSystemTools_ASROnlyPerRuleExclusions                                  = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockWebshellCreationForServers                                                                     = 'off'
                    BlockWebshellCreationForServers_ASROnlyPerRuleExclusions                                            = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    BlockWin32APICallsFromOfficeMacros                                                                  = 'off'
                    BlockWin32APICallsFromOfficeMacros_ASROnlyPerRuleExclusions                                         = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    Channel_LogMaxSize_1                                                                                = 0
                    Channel_LogMaxSize_1_Channel_LogMaxSize                                                             = 1024
                    Channel_LogMaxSize_2                                                                                = 0
                    Channel_LogMaxSize_2_Channel_LogMaxSize                                                             = 20480
                    Channel_LogMaxSize_4                                                                                = 0
                    Channel_LogMaxSize_4_Channel_LogMaxSize                                                             = 1024
                    CloudBlockLevel                                                                                     = 0
                    CloudExtendedTimeout                                                                                = 0
                    ConfigureLsaProtectedProcess                                                                        = 0
                    ConfigureSystemGuardLaunch                                                                          = 0
                    CPL_Personalization_NoLockScreenCamera                                                              = 0
                    CPL_Personalization_NoLockScreenSlideshow                                                           = 0
                    CreateGlobalObjects                                                                                 = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    CreatePageFile                                                                                      = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    CSE_NOBACKGROUND10                                                                                  = 0
                    CSE_NOCHANGES10                                                                                     = 0
                    CSE_Registry                                                                                        = 0
                    DebugPrograms                                                                                       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    DefaultPluginsSetting_DefaultPluginsSetting                                                         = '2'
                    DenyAccessFromNetwork                                                                               = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    DenyRemoteDesktopServicesLogOn                                                                      = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    Description                                                                                         = 'FakeStringValueDrift' # Updated property
                    DetailedTracking_AuditPNPActivity                                                                   = 0
                    DetailedTracking_AuditProcessCreation                                                               = 0
                    DeviceEnumerationPolicy                                                                             = 0
                    DeviceInstall_Classes_Deny                                                                          = 0
                    DeviceInstall_Classes_Deny_List                                                                     = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    DeviceInstall_Classes_Deny_Retroactive                                                              = 0
                    DevicePasswordEnabled                                                                               = 0
                    DevicePasswordExpiration                                                                            = 0
                    DevicePasswordHistory                                                                               = 0
                    Disable_Downloading_of_Enclosures                                                                   = 0
                    Disable_Managing_Safety_Filter_IE9                                                                  = 0
                    Disable_Security_Settings_Check                                                                     = 0
                    DisableBlockAtFirstSeen                                                                             = 0
                    DisableIPSourceRouting                                                                              = '0'
                    DisableIPSourceRoutingIPv6                                                                          = '0'
                    DisableLocalAdminMerge                                                                              = 0
                    DisablePerUserActiveXInstall                                                                        = 0
                    DisableRoutinelyTakingAction                                                                        = 0
                    DisableRunAs                                                                                        = 0
                    DisableSafetyFilterOverride                                                                         = 0
                    DisableSafetyFilterOverrideForAppRepUnknown                                                         = 0
                    DisableWebPnPDownload_2                                                                             = 0
                    DisallowDigest                                                                                      = 0
                    DisplayName                                                                                         = 'FakeStringValue'
                    DomainProfile_AllowLocalIpsecPolicyMerge                                                            = 'false'
                    DomainProfile_AllowLocalPolicyMerge                                                                 = 'false'
                    DomainProfile_AuthAppsAllowUserPrefMerge                                                            = 'false'
                    DomainProfile_DefaultInboundAction                                                                  = 0
                    DomainProfile_DefaultOutboundAction                                                                 = 0
                    DomainProfile_DisableInboundNotifications                                                           = 'false'
                    DomainProfile_DisableStealthMode                                                                    = 'false'
                    DomainProfile_DisableStealthModeIpsecSecuredPacketExemption                                         = 'false'
                    DomainProfile_DisableUnicastResponsesToMulticastBroadcast                                           = 'false'
                    DomainProfile_EnableFirewall                                                                        = 'false'
                    DomainProfile_EnableLogDroppedPackets                                                               = 'false'
                    DomainProfile_EnableLogIgnoredRules                                                                 = 'false'
                    DomainProfile_EnableLogSuccessConnections                                                           = 'false'
                    DomainProfile_GlobalPortsAllowUserPrefMerge                                                         = 'false'
                    DomainProfile_LogFilePath                                                                           = 'FakeStringValue'
                    DomainProfile_LogMaxFileSize                                                                        = 0
                    DomainProfile_Shielded                                                                              = 'false'
                    Edge_SSLVersionMin                                                                                  = 0
                    EnableFileHashComputation                                                                           = 0
                    EnableInsecureGuestLogons                                                                           = 0
                    EnableNetworkProtection                                                                             = 0
                    EnableScriptBlockInvocationLogging                                                                  = 0
                    EnableScriptBlockLogging                                                                            = 0
                    EnableSmartScreen                                                                                   = 0
                    EnableSmartScreenDropdown                                                                           = 'Block'
                    EnableSmartScreenInShell                                                                            = 0
                    EnableVirtualizationBasedSecurity                                                                   = 0
                    EnumerateAdministrators                                                                             = 0
                    Hardeneduncpaths_Pol_HardenedPaths                                                                  = 0
                    HideExclusionsFromLocalAdmins                                                                       = 1
                    HypervisorEnforcedCodeIntegrity                                                                     = 0
                    Id                                                                                                  = 'FakeStringValue'
                    IE9SafetyFilterOptions                                                                              = '0'
                    IESF_PolicyExplorerProcesses_10                                                                     = 0
                    IESF_PolicyExplorerProcesses_11                                                                     = 0
                    IESF_PolicyExplorerProcesses_12                                                                     = 0
                    IESF_PolicyExplorerProcesses_3                                                                      = 0
                    IESF_PolicyExplorerProcesses_5                                                                      = 0
                    IESF_PolicyExplorerProcesses_6                                                                      = 0
                    IESF_PolicyExplorerProcesses_8                                                                      = 0
                    IESF_PolicyExplorerProcesses_9                                                                      = 0
                    ImpersonateClient                                                                                   = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    InteractiveLogon_MachineInactivityLimit                                                             = 0
                    InteractiveLogon_SmartCardRemovalBehavior                                                           = '0'
                    IZ_Partname1200                                                                                     = '65536'
                    IZ_Partname1400                                                                                     = '0'
                    IZ_Partname1402                                                                                     = '0'
                    IZ_Partname1405                                                                                     = '0'
                    IZ_Partname1608                                                                                     = '0'
                    IZ_Partname1803                                                                                     = '0'
                    IZ_Partname2000                                                                                     = '0'
                    IZ_Policy_AllowScriptlets_1                                                                         = 0
                    IZ_Policy_AllowScriptlets_1_IZ_Partname1209                                                         = '0'
                    IZ_Policy_AllowScriptlets_7                                                                         = 0
                    IZ_Policy_AllowScriptlets_7_IZ_Partname1209                                                         = '0'
                    IZ_Policy_LocalPathForUpload_1                                                                      = 0
                    IZ_Policy_LocalPathForUpload_1_IZ_Partname160A                                                      = '0'
                    IZ_Policy_LocalPathForUpload_7                                                                      = 0
                    IZ_Policy_LocalPathForUpload_7_IZ_Partname160A                                                      = '0'
                    IZ_Policy_Phishing_1                                                                                = 0
                    IZ_Policy_Phishing_1_IZ_Partname2301                                                                = '0'
                    IZ_Policy_Phishing_2                                                                                = 0
                    IZ_Policy_Phishing_2_IZ_Partname2301                                                                = '0'
                    IZ_Policy_Phishing_7                                                                                = 0
                    IZ_Policy_Phishing_7_IZ_Partname2301                                                                = '0'
                    IZ_Policy_Phishing_8                                                                                = 0
                    IZ_Policy_Phishing_8_IZ_Partname2301                                                                = '0'
                    IZ_Policy_ScriptStatusBar_1                                                                         = 0
                    IZ_Policy_ScriptStatusBar_1_IZ_Partname2103                                                         = '0'
                    IZ_Policy_ScriptStatusBar_7                                                                         = 0
                    IZ_Policy_ScriptStatusBar_7_IZ_Partname2103                                                         = '0'
                    IZ_Policy_TurnOnProtectedMode_1                                                                     = 0
                    IZ_Policy_TurnOnProtectedMode_1_IZ_Partname2500                                                     = '0'
                    IZ_Policy_TurnOnProtectedMode_7                                                                     = 0
                    IZ_Policy_TurnOnProtectedMode_7_IZ_Partname2500                                                     = '0'
                    IZ_Policy_UnsafeFiles_1                                                                             = 0
                    IZ_Policy_UnsafeFiles_1_IZ_Partname1806                                                             = '0'
                    IZ_Policy_UnsafeFiles_7                                                                             = 0
                    IZ_Policy_UnsafeFiles_7_IZ_Partname1806                                                             = '0'
                    IZ_Policy_WebBrowserControl_1                                                                       = 0
                    IZ_Policy_WebBrowserControl_1_IZ_Partname1206                                                       = '0'
                    IZ_Policy_WebBrowserControl_7                                                                       = 0
                    IZ_Policy_WebBrowserControl_7_IZ_Partname1206                                                       = '0'
                    IZ_Policy_XAML_1                                                                                    = 0
                    IZ_Policy_XAML_1_IZ_Partname2402                                                                    = '0'
                    IZ_Policy_XAML_7                                                                                    = 0
                    IZ_Policy_XAML_7_IZ_Partname2402                                                                    = '0'
                    IZ_PolicyAccessDataSourcesAcrossDomains_1                                                           = 0
                    IZ_PolicyAccessDataSourcesAcrossDomains_1_IZ_Partname1406                                           = '0'
                    IZ_PolicyAccessDataSourcesAcrossDomains_7                                                           = 0
                    IZ_PolicyAccessDataSourcesAcrossDomains_7_IZ_Partname1406                                           = '0'
                    IZ_PolicyActiveScripting_7                                                                          = 0
                    IZ_PolicyAllowMETAREFRESH_7                                                                         = 0
                    IZ_PolicyAllowPasteViaScript_1                                                                      = 0
                    IZ_PolicyAllowPasteViaScript_1_IZ_Partname1407                                                      = '0'
                    IZ_PolicyAllowPasteViaScript_7                                                                      = 0
                    IZ_PolicyAllowPasteViaScript_7_IZ_Partname1407                                                      = '0'
                    IZ_PolicyAllowTDCControl_Both_Internet                                                              = 0
                    IZ_PolicyAllowTDCControl_Both_Internet_IZ_Partname120c                                              = '3'
                    IZ_PolicyAllowTDCControl_Both_Restricted                                                            = 0
                    IZ_PolicyAllowTDCControl_Both_Restricted_IZ_Partname120c                                            = '3'
                    IZ_PolicyAllowVBScript_1                                                                            = 0
                    IZ_PolicyAllowVBScript_1_IZ_Partname140C                                                            = '0'
                    IZ_PolicyAllowVBScript_7                                                                            = 0
                    IZ_PolicyAllowVBScript_7_IZ_Partname140C                                                            = '0'
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_1                                                     = 0
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_1_IZ_Partname270C                                     = '3'
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_3                                                     = 0
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_3_IZ_Partname270C                                     = '3'
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_5                                                     = 0
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_5_IZ_Partname270C                                     = '3'
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_7                                                     = 0
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_7_IZ_Partname270C                                     = '3'
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_9                                                     = 0
                    IZ_PolicyAntiMalwareCheckingOfActiveXControls_9_IZ_Partname270C                                     = '3'
                    IZ_PolicyBinaryBehaviors_7                                                                          = 0
                    IZ_PolicyBlockPopupWindows_1                                                                        = 0
                    IZ_PolicyBlockPopupWindows_1_IZ_Partname1809                                                        = '0'
                    IZ_PolicyBlockPopupWindows_7                                                                        = 0
                    IZ_PolicyBlockPopupWindows_7_IZ_Partname1809                                                        = '0'
                    IZ_PolicyDownloadSignedActiveX_1                                                                    = 0
                    IZ_PolicyDownloadSignedActiveX_1_IZ_Partname1001                                                    = '0'
                    IZ_PolicyDownloadSignedActiveX_7                                                                    = 0
                    IZ_PolicyDownloadSignedActiveX_7_IZ_Partname1001                                                    = '0'
                    IZ_PolicyDownloadUnsignedActiveX_1                                                                  = 0
                    IZ_PolicyDownloadUnsignedActiveX_1_IZ_Partname1004                                                  = '0'
                    IZ_PolicyDownloadUnsignedActiveX_7                                                                  = 0
                    IZ_PolicyDownloadUnsignedActiveX_7_IZ_Partname1004                                                  = '0'
                    IZ_PolicyDragDropAcrossDomainsAcrossWindows_Both_Internet                                           = 0
                    IZ_PolicyDragDropAcrossDomainsAcrossWindows_Both_Internet_IZ_Partname2709                           = '0'
                    IZ_PolicyDragDropAcrossDomainsAcrossWindows_Both_Restricted                                         = 0
                    IZ_PolicyDragDropAcrossDomainsAcrossWindows_Both_Restricted_IZ_Partname2709                         = '0'
                    IZ_PolicyDragDropAcrossDomainsWithinWindow_Both_Internet                                            = 0
                    IZ_PolicyDragDropAcrossDomainsWithinWindow_Both_Internet_IZ_Partname2708                            = '0'
                    IZ_PolicyDragDropAcrossDomainsWithinWindow_Both_Restricted                                          = 0
                    IZ_PolicyDragDropAcrossDomainsWithinWindow_Both_Restricted_IZ_Partname2708                          = '0'
                    IZ_PolicyDropOrPasteFiles_1                                                                         = 0
                    IZ_PolicyDropOrPasteFiles_1_IZ_Partname1802                                                         = '0'
                    IZ_PolicyDropOrPasteFiles_7                                                                         = 0
                    IZ_PolicyDropOrPasteFiles_7_IZ_Partname1802                                                         = '0'
                    IZ_PolicyFileDownload_7                                                                             = 0
                    IZ_PolicyJavaPermissions_1                                                                          = 0
                    IZ_PolicyJavaPermissions_1_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_10                                                                         = 0
                    IZ_PolicyJavaPermissions_10_IZ_Partname1C00                                                         = '65536'
                    IZ_PolicyJavaPermissions_3                                                                          = 0
                    IZ_PolicyJavaPermissions_3_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_4                                                                          = 0
                    IZ_PolicyJavaPermissions_4_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_5                                                                          = 0
                    IZ_PolicyJavaPermissions_5_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_6                                                                          = 0
                    IZ_PolicyJavaPermissions_6_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_7                                                                          = 0
                    IZ_PolicyJavaPermissions_7_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_8                                                                          = 0
                    IZ_PolicyJavaPermissions_8_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyJavaPermissions_9                                                                          = 0
                    IZ_PolicyJavaPermissions_9_IZ_Partname1C00                                                          = '65536'
                    IZ_PolicyLaunchAppsAndFilesInIFRAME_1                                                               = 0
                    IZ_PolicyLaunchAppsAndFilesInIFRAME_1_IZ_Partname1804                                               = '0'
                    IZ_PolicyLaunchAppsAndFilesInIFRAME_7                                                               = 0
                    IZ_PolicyLaunchAppsAndFilesInIFRAME_7_IZ_Partname1804                                               = '0'
                    IZ_PolicyLogon_1                                                                                    = 0
                    IZ_PolicyLogon_1_IZ_Partname1A00                                                                    = '196608'
                    IZ_PolicyLogon_7                                                                                    = 0
                    IZ_PolicyLogon_7_IZ_Partname1A00                                                                    = '196608'
                    IZ_PolicyNavigateSubframesAcrossDomains_1                                                           = 0
                    IZ_PolicyNavigateSubframesAcrossDomains_1_IZ_Partname1607                                           = '0'
                    IZ_PolicyNavigateSubframesAcrossDomains_7                                                           = 0
                    IZ_PolicyNavigateSubframesAcrossDomains_7_IZ_Partname1607                                           = '0'
                    IZ_PolicyNotificationBarDownloadURLaction_1                                                         = 0
                    IZ_PolicyNotificationBarDownloadURLaction_1_IZ_Partname2200                                         = '0'
                    IZ_PolicyNotificationBarDownloadURLaction_7                                                         = 0
                    IZ_PolicyNotificationBarDownloadURLaction_7_IZ_Partname2200                                         = '0'
                    IZ_PolicyOnlyAllowApprovedDomainsToUseActiveXWithoutPrompt_Both_Internet                            = 0
                    IZ_PolicyOnlyAllowApprovedDomainsToUseActiveXWithoutPrompt_Both_Internet_IZ_Partname120b            = '3'
                    IZ_PolicyOnlyAllowApprovedDomainsToUseActiveXWithoutPrompt_Both_Restricted                          = 0
                    IZ_PolicyOnlyAllowApprovedDomainsToUseActiveXWithoutPrompt_Both_Restricted_IZ_Partname120b          = '3'
                    IZ_PolicyRunActiveXControls_7                                                                       = 0
                    IZ_PolicyScriptActiveXMarkedSafe_7                                                                  = 0
                    IZ_PolicyScriptActiveXNotMarkedSafe_1                                                               = 0
                    IZ_PolicyScriptActiveXNotMarkedSafe_1_IZ_Partname1201                                               = '0'
                    IZ_PolicyScriptActiveXNotMarkedSafe_3                                                               = 0
                    IZ_PolicyScriptActiveXNotMarkedSafe_3_IZ_Partname1201                                               = '0'
                    IZ_PolicyScriptActiveXNotMarkedSafe_5                                                               = 0
                    IZ_PolicyScriptActiveXNotMarkedSafe_5_IZ_Partname1201                                               = '0'
                    IZ_PolicyScriptActiveXNotMarkedSafe_7                                                               = 0
                    IZ_PolicyScriptActiveXNotMarkedSafe_7_IZ_Partname1201                                               = '0'
                    IZ_PolicyScriptingOfJavaApplets_7                                                                   = 0
                    IZ_PolicySignedFrameworkComponentsURLaction_1                                                       = 0
                    IZ_PolicySignedFrameworkComponentsURLaction_1_IZ_Partname2001                                       = '0'
                    IZ_PolicySignedFrameworkComponentsURLaction_7                                                       = 0
                    IZ_PolicySignedFrameworkComponentsURLaction_7_IZ_Partname2001                                       = '0'
                    IZ_PolicyTurnOnXSSFilter_Both_Internet                                                              = 0
                    IZ_PolicyTurnOnXSSFilter_Both_Internet_IZ_Partname1409                                              = '0'
                    IZ_PolicyTurnOnXSSFilter_Both_Restricted                                                            = 0
                    IZ_PolicyTurnOnXSSFilter_Both_Restricted_IZ_Partname1409                                            = '0'
                    IZ_PolicyUnsignedFrameworkComponentsURLaction_1                                                     = 0
                    IZ_PolicyUnsignedFrameworkComponentsURLaction_1_IZ_Partname2004                                     = '0'
                    IZ_PolicyUnsignedFrameworkComponentsURLaction_7                                                     = 0
                    IZ_PolicyUnsignedFrameworkComponentsURLaction_7_IZ_Partname2004                                     = '0'
                    IZ_PolicyUserdataPersistence_1                                                                      = 0
                    IZ_PolicyUserdataPersistence_1_IZ_Partname1606                                                      = '0'
                    IZ_PolicyUserdataPersistence_7                                                                      = 0
                    IZ_PolicyUserdataPersistence_7_IZ_Partname1606                                                      = '0'
                    IZ_PolicyWarnCertMismatch                                                                           = 0
                    IZ_PolicyWindowsRestrictionsURLaction_1                                                             = 0
                    IZ_PolicyWindowsRestrictionsURLaction_1_IZ_Partname2102                                             = '0'
                    IZ_PolicyWindowsRestrictionsURLaction_7                                                             = 0
                    IZ_PolicyWindowsRestrictionsURLaction_7_IZ_Partname2102                                             = '0'
                    IZ_PolicyZoneElevationURLaction_1                                                                   = 0
                    IZ_PolicyZoneElevationURLaction_1_IZ_Partname2101                                                   = '0'
                    IZ_PolicyZoneElevationURLaction_7                                                                   = 0
                    IZ_PolicyZoneElevationURLaction_7_IZ_Partname2101                                                   = '0'
                    IZ_UNCAsIntranet                                                                                    = 0
                    LetAppsActivateWithVoiceAboveLock                                                                   = 0
                    LoadUnloadDeviceDrivers                                                                             = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    LsaCfgFlags                                                                                         = 0
                    ManageAuditingAndSecurityLog                                                                        = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    ManageVolume                                                                                        = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    MaxDevicePasswordFailedAttempts                                                                     = 0
                    MaxInactivityTimeDeviceLock                                                                         = 0
                    MicrosoftEdge_ContentSettings_DefaultPluginsSetting                                                 = 0
                    MicrosoftNetworkClient_DigitallySignCommunicationsAlways                                            = 1
                    MicrosoftNetworkClient_SendUnencryptedPasswordToThirdPartySMBServers                                = 1
                    MicrosoftNetworkServer_DigitallySignCommunicationsAlways                                            = 1
                    MinDevicePasswordComplexCharacters                                                                  = 1
                    MinDevicePasswordLength                                                                             = 4
                    ModifyFirmwareEnvironment                                                                           = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    MSIAllowUserControlOverInstall                                                                      = 0
                    MSIAlwaysInstallWithElevatedPrivileges                                                              = 0
                    NC_ShowSharedAccessUI                                                                               = 0
                    NetworkAccess_DoNotAllowAnonymousEnumerationOfSAMAccounts                                           = 1
                    NetworkAccess_DoNotAllowAnonymousEnumerationOfSamAccountsAndShares                                  = 1
                    NetworkAccess_RestrictAnonymousAccessToNamedPipesAndShares                                          = 1
                    NetworkAccess_RestrictClientsAllowedToMakeRemoteCallsToSAM                                          = 'FakeStringValue'
                    NetworkSecurity_DoNotStoreLANManagerHashValueOnNextPasswordChange                                   = 1
                    NetworkSecurity_LANManagerAuthenticationLevel                                                       = 0
                    NetworkSecurity_MinimumSessionSecurityForNTLMSSPBasedClients                                        = 0
                    NetworkSecurity_MinimumSessionSecurityForNTLMSSPBasedServers                                        = 0
                    NoAutoplayfornonVolume                                                                              = 0
                    NoAutorun                                                                                           = 0
                    NoAutorun_Dropdown                                                                                  = '1'
                    NoCertError                                                                                         = 0
                    NoDataExecutionPrevention                                                                           = 0
                    NoHeapTerminationOnCorruption                                                                       = 0
                    NotifyMalicious                                                                                     = 0
                    NotifyPasswordReuse                                                                                 = 0
                    NotifyUnsafeApp                                                                                     = 0
                    ObjectAccess_AuditDetailedFileShare                                                                 = 0
                    ObjectAccess_AuditFileShare                                                                         = 0
                    ObjectAccess_AuditOtherObjectAccessEvents                                                           = 0
                    ObjectAccess_AuditRemovableStorage                                                                  = 0
                    OnlyUseAXISForActiveXInstall                                                                        = 0
                    POL_DriverLoadPolicy_Name                                                                           = 0
                    Pol_HardenedPaths                                                                                   = @{
                        Key   = 'FakeStringValue'
                        Value = 'FakeStringValue'
                    }
                    Pol_MSS_DisableIPSourceRouting                                                                      = 0
                    Pol_MSS_DisableIPSourceRoutingIPv6                                                                  = 0
                    Pol_MSS_EnableICMPRedirect                                                                          = 0
                    Pol_MSS_NoNameReleaseOnDemand                                                                       = 0
                    Pol_SecGuide_0001_SMBv1_Server                                                                      = 0
                    Pol_SecGuide_0002_SMBv1_ClientDriver                                                                = 0
                    Pol_SecGuide_0102_SEHOP                                                                             = 0
                    Pol_SecGuide_0201_LATFP                                                                             = 0
                    Pol_SecGuide_0202_WDigestAuthn                                                                      = 0
                    Pol_SecGuide_SMB1ClientDriver                                                                       = '4'
                    PolicyChange_AuditAuthenticationPolicyChange                                                        = 0
                    PolicyChange_AuditMPSSVCRuleLevelPolicyChange                                                       = 0
                    PolicyChange_AuditOtherPolicyChangeEvents                                                           = 0
                    PolicyChange_AuditPolicyChange                                                                      = 0
                    PreventOverrideForFilesInShell                                                                      = 0
                    PreventSmartScreenPromptOverride                                                                    = 0
                    PrivateProfile_AllowLocalIpsecPolicyMerge                                                           = 'false'
                    PrivateProfile_AllowLocalPolicyMerge                                                                = 'false'
                    PrivateProfile_AuthAppsAllowUserPrefMerge                                                           = 'false'
                    PrivateProfile_DefaultInboundAction                                                                 = 0
                    PrivateProfile_DefaultOutboundAction                                                                = 0
                    PrivateProfile_DisableInboundNotifications                                                          = 'false'
                    PrivateProfile_DisableStealthMode                                                                   = 'false'
                    PrivateProfile_DisableStealthModeIpsecSecuredPacketExemption                                        = 'false'
                    PrivateProfile_DisableUnicastResponsesToMulticastBroadcast                                          = 'false'
                    PrivateProfile_EnableFirewall                                                                       = 'false'
                    PrivateProfile_EnableLogDroppedPackets                                                              = 'false'
                    PrivateProfile_EnableLogIgnoredRules                                                                = 'false'
                    PrivateProfile_EnableLogSuccessConnections                                                          = 'false'
                    PrivateProfile_GlobalPortsAllowUserPrefMerge                                                        = 'false'
                    PrivateProfile_LogFilePath                                                                          = 'FakeStringValue'
                    PrivateProfile_LogMaxFileSize                                                                       = 0
                    PrivateProfile_Shielded                                                                             = 'false'
                    PrivilegeUse_AuditSensitivePrivilegeUse                                                             = 0
                    ProfileSingleProcess                                                                                = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    PUAProtection                                                                                       = 0
                    PublicProfile_AllowLocalIpsecPolicyMerge                                                            = 'false'
                    PublicProfile_AllowLocalPolicyMerge                                                                 = 'false'
                    PublicProfile_AuthAppsAllowUserPrefMerge                                                            = 'false'
                    PublicProfile_DefaultInboundAction                                                                  = 0
                    PublicProfile_DefaultOutboundAction                                                                 = 0
                    PublicProfile_DisableInboundNotifications                                                           = 'false'
                    PublicProfile_DisableStealthMode                                                                    = 'false'
                    PublicProfile_DisableStealthModeIpsecSecuredPacketExemption                                         = 'false'
                    PublicProfile_DisableUnicastResponsesToMulticastBroadcast                                           = 'false'
                    PublicProfile_EnableFirewall                                                                        = 'false'
                    PublicProfile_EnableLogDroppedPackets                                                               = 'false'
                    PublicProfile_EnableLogIgnoredRules                                                                 = 'false'
                    PublicProfile_EnableLogSuccessConnections                                                           = 'false'
                    PublicProfile_GlobalPortsAllowUserPrefMerge                                                         = 'false'
                    PublicProfile_LogFilePath                                                                           = 'FakeStringValue'
                    PublicProfile_LogMaxFileSize                                                                        = 0
                    PublicProfile_Shielded                                                                              = 'false'
                    RA_Solicit                                                                                          = 0
                    RA_Solicit_Control_List                                                                             = '1'
                    RA_Solicit_ExpireUnits_List                                                                         = '0'
                    RA_Solicit_ExpireValue_Edt                                                                          = 1
                    RA_Solicit_Mailto_List                                                                              = '0'
                    RealtimeProtection_DisableScanOnRealtimeEnable                                                      = 0
                    RealTimeScanDirection                                                                               = 0
                    RemoteShutdown                                                                                      = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    RequirePlatformSecurityFeatures                                                                     = 1
                    RestoreFilesAndDirectories                                                                          = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    RoleScopeTagIds                                                                                     = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    RpcRestrictRemoteClients                                                                            = 0
                    RpcRestrictRemoteClientsList                                                                        = '0'
                    Scan_DisablePackedExeScanning                                                                       = 0
                    Security_HKLM_only                                                                                  = 0
                    Security_options_edit                                                                               = 0
                    Security_zones_map_edit                                                                             = 0
                    SelectDriverLoadPolicy                                                                              = '8'
                    ServiceEnabled                                                                                      = 0
                    ShellPreventWPWDownload_2                                                                           = 0
                    SmartScreenEnabled                                                                                  = 0
                    SSLVersionMin_SSLVersionMin                                                                         = 'tls1'
                    SubmitSamplesConsent                                                                                = 0
                    System_AuditOtherSystemEvents                                                                       = 0
                    System_AuditSecurityStateChange                                                                     = 0
                    System_AuditSecuritySystemExtension                                                                 = 0
                    System_AuditSystemIntegrity                                                                         = 0
                    TakeOwnership                                                                                       = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    TS_CLIENT_DISABLE_PASSWORD_SAVING_2                                                                 = 0
                    TS_CLIENT_DRIVE_M                                                                                   = 0
                    TS_ENCRYPTION_LEVEL                                                                                 = '1'
                    TS_ENCRYPTION_POLICY                                                                                = 0
                    TS_PASSWORD                                                                                         = 0
                    TS_RPC_ENCRYPTION                                                                                   = 0
                    Turn_Off_Multicast                                                                                  = 0
                    UseAdvancedProtectionAgainstRansomware                                                              = 'off'
                    UseAdvancedProtectionAgainstRansomware_ASROnlyPerRuleExclusions                                     = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    UserAccountControl_BehaviorOfTheElevationPromptForAdministrators                                    = 0
                    UserAccountControl_BehaviorOfTheElevationPromptForStandardUsers                                     = 0
                    UserAccountControl_DetectApplicationInstallationsAndPromptForElevation                              = 1
                    UserAccountControl_OnlyElevateUIAccessApplicationsThatAreInstalledInSecureLocations                 = 0
                    UserAccountControl_RunAllAdministratorsInAdminApprovalMode                                          = 0
                    UserAccountControl_UseAdminApprovalMode                                                             = 1
                    UserAccountControl_VirtualizeFileAndRegistryWriteFailuresToPerUserLocations                         = 0
                    VerMgmtDisable                                                                                      = 0
                    VerMgmtDisableRunThisTime                                                                           = 0
                    WCM_BlockNonDomain                                                                                  = 0
                    Ensure                                                                                              = 'Present'
                    Credential                                                                                          = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneSecurityBaselineWindows365ForAgents' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementConfigurationPolicy'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneSecurityBaselineWindows365ForAgents' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneSecurityBaselineWindows365ForAgents' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-IntuneDeviceConfigurationPolicy' -Exactly 1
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'IntuneSecurityBaselineWindows365ForAgents' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementConfigurationPolicy'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
