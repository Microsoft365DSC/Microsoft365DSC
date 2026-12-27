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
    -DscResource 'SPOTenantSettings' -GenericStubModule $GenericStubPath

Describe -Name $Global:DscHelper.DescribeHeader -Fixture {
    InModuleScope -ModuleName $Global:DscHelper.ModuleName -ScriptBlock {
        Invoke-Command -ScriptBlock $Global:DscHelper.InitializeScript -NoNewScope

        BeforeAll {
            $secpasswd = ConvertTo-SecureString (New-Guid | Out-String) -AsPlainText -Force
            $Credential = New-Object System.Management.Automation.PSCredential ('tenantadmin@onmicrosoft.com', $secpasswd)

            Mock -ModuleName M365DSCUtil -CommandName Confirm-M365DSCDependencies -MockWith {
            }

            Mock -CommandName Get-MSCloudLoginConnectionProfile -MockWith {
            }

            Mock -CommandName New-M365DSCConnection -ModuleName '_Shared' -MockWith {
                return 'Credentials'
            }

            Mock -CommandName Update-MgAdminSharepointSetting -MockWith {
                return $null
            }

            Mock -CommandName Invoke-PnPSPRestMethod -MockWith {
                return $null
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }
            $Script:exportedInstances =$null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'SPO Tenant settings are not configured' -Fixture {
            BeforeAll {
                $testParams = @{
                    IsSingleInstance                                   = 'Yes'
                    Credential                                         = $Credential
                    MinCompatibilityLevel                              = 16
                    MaxCompatibilityLevel                              = 16
                    SearchResolveExactEmailOrUPN                       = $false
                    OfficeClientADALDisabled                           = $false
                    LegacyAuthProtocolsEnabled                         = $true
                    SignInAccelerationDomain                           = ''
                    UsePersistentCookiesForExplorerView                = $false
                    PublicCdnEnabled                                   = $false
                    PublicCdnAllowedFileTypes                          = 'CSS,EOT,GIF,ICO,JPEG,JPG,JS,MAP,PNG,SVG,TTF,WOFF'
                    UseFindPeopleInPeoplePicker                        = $false
                    NotificationsInSharePointEnabled                   = $true
                    OwnerAnonymousNotification                         = $true
                    ApplyAppEnforcedRestrictionsToAdHocRecipients      = $true
                    FilePickerExternalImageSearchEnabled               = $true
                    HideDefaultThemes                                  = $false
                    EnableSensitivityLabelForOneNote                   = $true
                    EnableSensitivityLabelForVideoFiles                = $true
                    TenantDefaultTimeZone                              = "(UTC-05:00) Eastern Time (US and Canada)"
                    DisableSharePointStoreAccess                       = $true
                    DisableSpfxTopBottomPlaceholdersInElevatedContent  = $true
                    DisableTeamsMeetingRecordingDeletedNotification    = $true
                    FilePreviewAllowedDomainList                       = @('contoso.com', 'fabrikam.com')
                    IsFilePreviewDomainRestrictionEnabled              = $true
                    IsSharePointAddInsDisabled                         = $true
                    MassDeleteNotificationDisabledForSPO               = $true
                    SiteOwnersCanAccessMissingContent                  = $false
                    StopAlerts                                         = $true
                    AIBuilderEnabled                                   = $true
                    AllowClassicPublishingSiteCreation                 = $true
                    AllowEveryoneExceptExternalUsersClaimInPrivateSite = $true
                    AllowOverrideForBlockUserInfoVisibility            = $true
                    AllowSensitivityLabelOnRecords                     = $true
                    BlockUserInfoVisibilityInOneDrive                  = 'ApplyToAllUsers'
                    BlockUserInfoVisibilityInSharePoint                = 'ApplyToAllUsers'
                    CommentsOnFilesDisabled                            = $true
                    CommentsOnListItemsDisabled                        = $true
                    DisableBackToClassic                               = $true
                    EnableAutoNewsDigest                               = $true
                    EnableSiteArchive                                  = $true
                    ESignatureEnabled                                  = $true
                    ExtendPermissionsToUnprotectedFiles                = $true
                    LabelMismatchEmailHelpLink                         = 'https://contoso.com/labels'
                    SelfServiceSiteCreationDisabled                    = $true
                    ViewInFileExplorerEnabled                          = $true
                }

                Mock -CommandName Invoke-PnPSPRestMethod -MockWith {
                    return @{
                        SharePointAddInsDisabled = $false
                    }
                }

                Mock -CommandName Set-PnPTenant -MockWith {
                    return @{
                        CompatibilityRange                            = '16,16'
                        SearchResolveExactEmailOrUPN                  = $false
                        OfficeClientADALDisabled                      = $false
                        LegacyAuthProtocolsEnabled                    = $true
                        SignInAccelerationDomain                      = ''
                        UsePersistentCookiesForExplorerView           = $false
                        PublicCdnEnabled                              = $false
                        PublicCdnAllowedFileTypes                     = 'CSS,EOT,GIF,ICO,JPEG,JPG,JS,MAP,PNG,SVG,TTF,WOFF'
                        UseFindPeopleInPeoplePicker                   = $false
                        NotificationsInSharePointEnabled              = $true
                        OwnerAnonymousNotification                    = $true
                        ApplyAppEnforcedRestrictionsToAdHocRecipients = $true
                        FilePickerExternalImageSearchEnabled          = $true
                        HideDefaultThemes                             = $true
                    }
                }

                Mock -CommandName Get-PnPTenant -MockWith {
                    return @{
                        CompatibilityRange                                 = '16,16'
                        SearchResolveExactEmailOrUPN                       = $false
                        OfficeClientADALDisabled                           = $false
                        LegacyAuthProtocolsEnabled                         = $true
                        SignInAccelerationDomain                           = ''
                        UsePersistentCookiesForExplorerView                = $false
                        PublicCdnEnabled                                   = $false
                        PublicCdnAllowedFileTypes                          = 'CSS,EOT,GIF,ICO,JPEG,JPG,JS,MAP,PNG,SVG,TTF,WOFF'
                        UseFindPeopleInPeoplePicker                        = $false
                        NotificationsInSharePointEnabled                   = $true
                        OwnerAnonymousNotification                         = $true
                        ApplyAppEnforcedRestrictionsToAdHocRecipients      = $true
                        FilePickerExternalImageSearchEnabled               = $true
                        HideDefaultThemes                                  = $true
                        EnableSensitivityLabelForOneNote                   = $false
                        EnableSensitivityLabelForVideoFiles                = $false
                        DisableSharePointStoreAccess                       = $false
                        DisableSpfxTopBottomPlaceholdersInElevatedContent  = $false
                        DisableTeamsMeetingRecordingDeletedNotification    = $false
                        FilePreviewAllowedDomainList                       = 'contoso.com'
                        IsFilePreviewDomainRestrictionEnabled              = $false
                        MassDeleteNotificationDisabledForSPO               = $false
                        SiteOwnersCanAccessMissingContent                  = $true
                        StopAlerts                                         = $false
                        AIBuilderEnabled                                   = $false
                        AllowClassicPublishingSiteCreation                 = $false
                        AllowEveryoneExceptExternalUsersClaimInPrivateSite = $false
                        AllowOverrideForBlockUserInfoVisibility            = $false
                        AllowSensitivityLabelOnRecords                     = $false
                        BlockUserInfoVisibilityInOneDrive                  = 'ApplyToNoUsers'
                        BlockUserInfoVisibilityInSharePoint                = 'ApplyToNoUsers'
                        CommentsOnFilesDisabled                            = $false
                        CommentsOnListItemsDisabled                        = $false
                        DisableBackToClassic                               = $false
                        EnableAutoNewsDigest                               = $false
                        EnableSiteArchive                                  = $false
                        ESignatureEnabled                                  = $false
                        ExtendPermissionsToUnprotectedFiles                = $false
                        LabelMismatchEmailHelpLink                         = ''
                        SelfServiceSiteCreationDisabled                    = $false
                        ViewInFileExplorerEnabled                          = $false
                    }
                }

                Mock -CommandName Get-MgAdminSharepointSetting -MockWith {
                    return @{
                        DefaultTimeZone = "(UTC-05:00) Eastern Time (US and Canada)"
                    }
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'SPOTenantSettings' -Property $testParams).Test() | Should -Be $false
            }

            It 'Sets the tenant AccessControl settings in Set method' {
                (New-M365DSCResourceInstance -ResourceName 'SPOTenantSettings' -Property $testParams).Set()
                Should -Invoke -CommandName Set-PnPTenant -Times 1 -Exactly -ParameterFilter {
                    $FilePreviewAllowedDomainList -eq 'contoso.com,fabrikam.com' -and
                    $DisableSpfxTopBottomPlaceholdersInElevatedContent -eq $true -and
                    $DisableTeamsMeetingRecordingDeletedNotification -eq $true -and
                    $IsSharePointAddInsDisabled -eq $true -and
                    $SiteOwnersCanAccessMissingContent -eq $false -and
                    $CommentsOnFilesDisabled -eq $true -and
                    $EnableSiteArchive -eq $true -and
                    $BlockUserInfoVisibilityInSharePoint -eq 'ApplyToAllUsers' -and
                    $LabelMismatchEmailHelpLink -eq 'https://contoso.com/labels'
                }
            }

            It 'Keeps the ConditionalAccessPolicy of the tenant' {
                (New-M365DSCResourceInstance -ResourceName 'SPOTenantSettings' -Property ($testParams + @{ AllowEditing = $true })).Set()
                Should -Invoke -CommandName Set-PnPTenant -Times 1 -Exactly
                Should -Invoke -CommandName Set-PnPTenant -Times 0 -Exactly -ParameterFilter { $PSBoundParameters.ContainsKey('AllowEditing') }
            }

            It 'Applies the other settings when a feature is not available' {
                Mock -CommandName Write-Warning -MockWith { }
                Mock -CommandName Set-PnPTenant -ParameterFilter { $KnowledgeAgentEnabled -eq $true } -MockWith {
                    throw 'This feature is no longer available.'
                }

                (New-M365DSCResourceInstance -ResourceName 'SPOTenantSettings' -Property ($testParams + @{ KnowledgeAgentEnabled = $true })).Set()
                Should -Invoke -CommandName Set-PnPTenant -Times 2 -Exactly
                Should -Invoke -CommandName Write-Warning -Times 1 -Exactly
            }
        }

        Context -Name 'SPO Tenant settings using invalid TenantDefaultTimezone' -Fixture {
            BeforeAll {
                $testParams = @{
                    IsSingleInstance                              = 'Yes'
                    Credential                                    = $Credential
                    MinCompatibilityLevel                         = 16
                    MaxCompatibilityLevel                         = 16
                    SearchResolveExactEmailOrUPN                  = $false
                    OfficeClientADALDisabled                      = $false
                    LegacyAuthProtocolsEnabled                    = $true
                    SignInAccelerationDomain                      = ''
                    UsePersistentCookiesForExplorerView           = $false
                    PublicCdnEnabled                              = $false
                    PublicCdnAllowedFileTypes                     = 'CSS,EOT,GIF,ICO,JPEG,JPG,JS,MAP,PNG,SVG,TTF,WOFF'
                    UseFindPeopleInPeoplePicker                   = $false
                    NotificationsInSharePointEnabled              = $true
                    OwnerAnonymousNotification                    = $true
                    ApplyAppEnforcedRestrictionsToAdHocRecipients = $true
                    FilePickerExternalImageSearchEnabled          = $true
                    HideDefaultThemes                             = $false
                    EnableSensitivityLabelForOneNote              = $true
                    EnableSensitivityLabelForVideoFiles           = $true
                    TenantDefaultTimeZone                         = "(UT-05:00)"
                }

                Mock -CommandName Set-PnPTenant -MockWith {
                    return @{
                        CompatibilityRange                            = '16,16'
                        SearchResolveExactEmailOrUPN                  = $false
                        OfficeClientADALDisabled                      = $false
                        LegacyAuthProtocolsEnabled                    = $true
                        SignInAccelerationDomain                      = ''
                        UsePersistentCookiesForExplorerView           = $false
                        PublicCdnEnabled                              = $false
                        PublicCdnAllowedFileTypes                     = 'CSS,EOT,GIF,ICO,JPEG,JPG,JS,MAP,PNG,SVG,TTF,WOFF'
                        UseFindPeopleInPeoplePicker                   = $false
                        NotificationsInSharePointEnabled              = $true
                        OwnerAnonymousNotification                    = $true
                        ApplyAppEnforcedRestrictionsToAdHocRecipients = $true
                        FilePickerExternalImageSearchEnabled          = $true
                        HideDefaultThemes                             = $true
                    }
                }

                Mock -CommandName Get-PnPTenant -MockWith {
                    return @{
                        CompatibilityRange                            = '16,16'
                        SearchResolveExactEmailOrUPN                  = $false
                        OfficeClientADALDisabled                      = $false
                        LegacyAuthProtocolsEnabled                    = $true
                        SignInAccelerationDomain                      = ''
                        UsePersistentCookiesForExplorerView           = $false
                        PublicCdnEnabled                              = $false
                        PublicCdnAllowedFileTypes                     = 'CSS,EOT,GIF,ICO,JPEG,JPG,JS,MAP,PNG,SVG,TTF,WOFF'
                        UseFindPeopleInPeoplePicker                   = $false
                        NotificationsInSharePointEnabled              = $true
                        OwnerAnonymousNotification                    = $true
                        ApplyAppEnforcedRestrictionsToAdHocRecipients = $true
                        FilePickerExternalImageSearchEnabled          = $true
                        HideDefaultThemes                             = $true
                        EnableSensitivityLabelForOneNote              = $true
                        EnableSensitivityLabelForVideoFiles           = $true
                    }
                }

                Mock -CommandName Get-MgAdminSharepointSetting -MockWith {
                    return @{
                        DefaultTimeZone                               = "(UTC-05:00) Eastern Time (US and Canada)"
                    }
                }

                Mock -CommandName Update-MgAdminSharepointSetting -MockWith {
                    throw "Invalid TenantDefaultTimezone '(UT-05:00)'"
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'SPOTenantSettings' -Property $testParams).Test() | Should -Be $false
            }

            It 'Sets the tenant AccessControl settings in Set method should throw' {
                {(New-M365DSCResourceInstance -ResourceName 'SPOTenantSettings' -Property $testParams).Set()} | Should -Throw
            }
        }

        Context -Name 'ReverseDSC Tests' -Fixture {
            BeforeAll {
                $Global:CurrentModeIsExport = $true
                $Global:PartialExportFileName = "$(New-Guid).partial.ps1"
                $testParams = @{
                    Credential = $Credential
                }

                Mock -CommandName Get-PnPTenant -MockWith {
                    return @{
                        CompatibilityRange                            = '16,16'
                        SearchResolveExactEmailOrUPN                  = $false
                        OfficeClientADALDisabled                      = $false
                        LegacyAuthProtocolsEnabled                    = $true
                        SignInAccelerationDomain                      = ''
                        UsePersistentCookiesForExplorerView           = $false
                        PublicCdnEnabled                              = $false
                        PublicCdnAllowedFileTypes                     = 'CSS,EOT,GIF,ICO,JPEG,JPG,JS,MAP,PNG,SVG,TTF,WOFF'
                        UseFindPeopleInPeoplePicker                   = $false
                        NotificationsInSharePointEnabled              = $true
                        OwnerAnonymousNotification                    = $true
                        ApplyAppEnforcedRestrictionsToAdHocRecipients = $true
                        FilePickerExternalImageSearchEnabled          = $true
                        HideDefaultThemes                             = $false
                        EnableSensitivityLabelForOneNote              = $true
                        EnableSensitivityLabelForVideoFiles           = $true
                        FilePreviewAllowedDomainList                  = 'contoso.com fabrikam.com'
                        SiteOwnersCanAccessMissingContent             = $true
                    }
                }

                Mock -CommandName Invoke-PnPSPRestMethod -MockWith {
                    return @{
                        SharePointAddInsDisabled = $true
                    }
                }

                Mock -CommandName Get-MgAdminSharepointSetting -MockWith {
                    return @{
                        DefaultTimeZone                               = "(UTC-05:00) Eastern Time (US and Canada)"
                    }
                }
            }

            It 'Should Reverse Engineer resource from the Export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'SPOTenantSettings' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                $result | Should -Match 'FilePreviewAllowedDomainList\s+= @\("contoso\.com","fabrikam\.com"\)'
                $result | Should -Match 'IsSharePointAddInsDisabled\s+= \$True'
            }
        }
    }#inmodulescope
}#describe

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
