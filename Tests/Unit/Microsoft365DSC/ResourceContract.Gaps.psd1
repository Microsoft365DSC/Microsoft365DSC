<#
    Lists what the contract test does not check for a resource yet.

    A list of names leaves out these properties, '*' leaves out the whole check.
    Remove an entry when the resource or its data in ResourceContract.psd1 is corrected.
#>
@{
    AADAdministrativeUnit = @{
        Get     = '*'
        Present = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    AADAgreement = @{
        Get    = 'FileData'
        Create = 'FileData'
        Update = @('FileData', 'FileName', 'IsPerDeviceAcceptanceRequired', 'Language', 'UserReacceptRequiredFrequency')
        Export = @('FileData', 'FileName', 'Language')
    }
    AADApplication = @{
        Get    = '*'
        Absent = '*'
        Create = '*'
        Update = '*'
        Remove = '*'
        Export = @('EnableAccessTokenIssuance', 'EnableIdTokenIssuance', 'Homepage', 'KnownClientApplications', 'Logo', 'LogoutURL', 'ObjectId', 'Owners', 'PublicClientRedirectUris', 'ReplyURLs', 'TokenIssuancePolicy', 'TokenLifetimePolicy')
    }
    AADApplicationFederatedIdentityCredential = @{
        Get      = 'ApplicationDisplayName'
        Create   = 'ApplicationDisplayName'
        Update   = @('ApplicationDisplayName', 'Name')
        Export   = '*'
    }
    AADAppManagementPolicyAssignment = @{
        Create   = 'TargetType'
        Update   = '*'
        SetError = '*'
    }
    AADAttributeSet = @{
        Remove = '*'
    }
    AADAuthenticationContextClassReference = @{
        Update = 'Id'
    }
    AADAuthenticationFlowPolicy = @{
        Get    = 'SelfServiceSignUpEnabled'
        Update = @('Description', 'DisplayName', 'Id', 'SelfServiceSignUpEnabled')
        Export = 'SelfServiceSignUpEnabled'
    }
    AADAuthenticationMethodPolicy = @{
        Export = @('IsSingleInstance', 'ReconfirmationInDays')
    }
    AADAuthenticationMethodPolicyAuthenticator = @{
        Get     = '*'
        Present = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    AADAuthenticationMethodPolicyExternal = @{
        Update = 'DisplayName'
    }
    AADAuthenticationRequirement = @{
        Update = 'PerUserMfaState'
        Export = 'UserPrincipalName'
    }
    AADAuthorizationPolicy = @{
        Get     = '*'
        Present = '*'
        Absent  = '*'
        Create  = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    AADConditionalAccessPolicy = @{
        Get    = '*'
        Create = '*'
        Update = '*'
        Export = '*'
    }
    AADCrossTenantAccessPolicy = @{
        Create = @('AllowedCloudEndpoints', 'DisplayName')
        Remove = '*'
    }
    AADCrossTenantAccessPolicyConfigurationDefault = @{
        Create = 'BlockServiceProviderOutboundAccess'
        Remove = '*'
    }
    AADCrossTenantAccessPolicyConfigurationPartner = @{
        Get    = 'PartnerTenantId'
        Export = 'PartnerTenantId'
    }
    AADCrossTenantIdentitySyncPolicyPartner = @{
        Get    = @('CrossTenantAccessPolicyConfigurationPartnerTenantId', 'IsRoleEnabledGroupSyncAllowed', 'IsSyncAllowed')
        Create = 'IsRoleEnabledGroupSyncAllowed'
        Update = 'IsRoleEnabledGroupSyncAllowed'
        Export = @('CrossTenantAccessPolicyConfigurationPartnerTenantId', 'IsRoleEnabledGroupSyncAllowed', 'IsSyncAllowed')
    }
    AADCustomAuthenticationExtension = @{
        Get    = @('AuthenticationConfigurationResourceId', 'AuthenticationConfigurationType', 'ClientConfigurationMaximumRetries', 'ClientConfigurationTimeoutInMilliseconds', 'CustomAuthenticationExtensionType')
        Create = @('ClientConfigurationMaximumRetries', 'ClientConfigurationTimeoutInMilliseconds')
        Update = @('ClientConfigurationMaximumRetries', 'ClientConfigurationTimeoutInMilliseconds')
        Export = @('AuthenticationConfigurationResourceId', 'AuthenticationConfigurationType', 'ClientConfigurationMaximumRetries', 'ClientConfigurationTimeoutInMilliseconds', 'CustomAuthenticationExtensionType')
    }
    AADCustomSecurityAttributeDefinition = @{
        Update = @('AttributeSet', 'IsCollection', 'IsSearchable', 'Name', 'Type', 'UsePreDefinedValuesOnly')
    }
    AADDeviceRegistrationPolicy = @{
        Get    = @('AzureADAllowedToJoin', 'AzureADAllowedToJoinGroups', 'AzureADAllowedToJoinUsers', 'AzureADJoinIsAdminConfigurable', 'AzureAdJoinLocalAdminsRegisteringGroups', 'AzureAdJoinLocalAdminsRegisteringUsers', 'LocalAdminPasswordIsEnabled', 'LocalAdminsEnableGlobalAdmins')
        Update = @('AzureADAllowedToJoin', 'AzureADAllowedToJoinGroups', 'AzureADAllowedToJoinUsers', 'AzureADJoinIsAdminConfigurable', 'AzureAdJoinLocalAdminsRegisteringGroups', 'AzureAdJoinLocalAdminsRegisteringMode', 'AzureAdJoinLocalAdminsRegisteringUsers', 'LocalAdminPasswordIsEnabled', 'LocalAdminsEnableGlobalAdmins')
        Export = @('AzureADAllowedToJoin', 'AzureADAllowedToJoinGroups', 'AzureADAllowedToJoinUsers', 'AzureADJoinIsAdminConfigurable', 'AzureAdJoinLocalAdminsRegisteringGroups', 'AzureAdJoinLocalAdminsRegisteringUsers', 'LocalAdminPasswordIsEnabled', 'LocalAdminsEnableGlobalAdmins')
    }
    AADDomain = @{
        Create = @('AvailabilityStatus', 'IsAdminManaged', 'IsDefault', 'IsRoot', 'IsVerified')
        Update = @('AvailabilityStatus', 'IsAdminManaged', 'IsRoot', 'IsVerified')
    }
    AADDomainFederation = @{
        Create   = '*'
        Update   = '*'
        SetError = '*'
        Export   = '*'
    }
    AADEntitlementManagementAccessPackage = @{
        Get    = @('AccessPackagesIncompatibleWith', 'CatalogId', 'IncompatibleAccessPackages', 'IncompatibleGroups')
        Create = 'AccessPackagesIncompatibleWith'
        Update = @('AccessPackagesIncompatibleWith', 'CatalogId')
        Export = @('AccessPackagesIncompatibleWith', 'CatalogId', 'IncompatibleAccessPackages', 'IncompatibleGroups')
    }
    AADEntitlementManagementAccessPackageAssignmentPolicy = @{
        Create = '*'
        Update = 'AccessPackageId'
    }
    AADEntitlementManagementAccessPackageCatalog = @{
        Export = @('CatalogStatus', 'CatalogType', 'Description', 'DisplayName', 'Id', 'IsExternallyVisible')
    }
    AADEntitlementManagementAccessPackageCatalogResource = @{
        Get    = 'CatalogId'
        Create = @('AddedBy', 'AddedOn', 'IsPendingOnboarding')
        Update = @('AddedBy', 'AddedOn', 'CatalogId', 'IsPendingOnboarding')
        Export = 'CatalogId'
    }
    AADEntitlementManagementConnectedOrganization = @{
        Get    = @('ExternalSponsors', 'InternalSponsors')
        Create = @('ExternalSponsors', 'InternalSponsors')
        Update = @('ExternalSponsors', 'InternalSponsors')
        Export = @('ExternalSponsors', 'InternalSponsors')
    }
    AADEntitlementManagementRoleAssignment = @{
        Get    = 'Principal'
        Create = '*'
        Update = '*'
        Remove = '*'
        Export = @('Principal', 'RoleDefinition')
    }
    AADExternalIdUserFlow = @{
        Update = 'Applications'
    }
    AADFeatureRolloutPolicy = @{
        Update = @('Feature', 'IsAppliedToOrganization')
    }
    AADFederationConfiguration = @{
        Get    = 'Domains'
        Export = 'Domains'
    }
    AADFilteringPolicyRule = @{
        Present = '*'
        Create  = @('Name', 'Policy', 'RuleType')
        Update  = @('Id', 'Name', 'Policy', 'RuleType')
        Remove  = '*'
        Export  = 'Policy'
    }
    AADGroup = @{
        Get    = @('AdministrativeUnits', 'AssignedToRole', 'GroupAsMembers', 'GroupLifecyclePolicySelectedEnabled', 'MemberOf', 'Members', 'Owners')
        Create = '*'
        Update = '*'
        Export = @('AdministrativeUnits', 'AssignedToRole', 'GroupAsMembers', 'GroupLifecyclePolicySelectedEnabled', 'MemberOf', 'Members', 'Owners')
    }
    AADGroupAssignmentSchedule = @{
        Create = @('GroupDisplayName', 'Principal', 'PrincipalType')
        Update = @('GroupDisplayName', 'Principal', 'PrincipalType')
        Export = @('AccessId', 'GroupDisplayName', 'Principal', 'PrincipalType')
    }
    AADGroupEligibilitySchedule = @{
        Get     = '*'
        Present = '*'
        Create  = '*'
        Update  = '*'
        Remove  = '*'
        Export  = @('AccessId', 'GroupDisplayName', 'GroupId', 'Id', 'MemberType', 'Principal', 'PrincipalType')
    }
    AADGroupEligibilityScheduleSettings = @{
        Get    = 'RuleType'
        Update = @('GroupDisplayName', 'PIMGroupRole')
        Export = @('GroupDisplayName', 'Id', 'PIMGroupRole', 'RuleType')
    }
    AADGroupLifecyclePolicy = @{
        ExportError = '*'
    }
    AADGroupsNamingPolicy = @{
        Present = '*'
        Create  = @('CustomBlockedWordsList', 'PrefixSuffixNamingRequirement')
        Update  = @('CustomBlockedWordsList', 'PrefixSuffixNamingRequirement')
        Remove  = '*'
        Export  = @('CustomBlockedWordsList', 'IsSingleInstance', 'PrefixSuffixNamingRequirement')
    }
    AADGroupsSettings = @{
        Present = '*'
        Create  = @('AllowGuestsToAccessGroups', 'AllowGuestsToBeGroupOwner', 'AllowToAddGuests', 'EnableGroupCreation', 'EnableMIPLabels', 'GroupCreationAllowedGroupName', 'GuestUsageGuidelinesUrl', 'NewUnifiedGroupWritebackDefault', 'UsageGuidelinesUrl')
        Update  = @('AllowGuestsToAccessGroups', 'AllowGuestsToBeGroupOwner', 'AllowToAddGuests', 'EnableGroupCreation', 'EnableMIPLabels', 'GroupCreationAllowedGroupName', 'GuestUsageGuidelinesUrl', 'NewUnifiedGroupWritebackDefault', 'UsageGuidelinesUrl')
        Remove  = '*'
        Export  = @('AllowGuestsToAccessGroups', 'AllowGuestsToBeGroupOwner', 'AllowToAddGuests', 'EnableGroupCreation', 'EnableMIPLabels', 'GroupCreationAllowedGroupName', 'GuestUsageGuidelinesUrl', 'NewUnifiedGroupWritebackDefault', 'UsageGuidelinesUrl')
    }
    AADIdentityAPIConnector = @{
        Update = '*'
    }
    AADIdentityB2XUserFlow = @{
        Get    = 'IdentityProviders'
        Export = 'IdentityProviders'
    }
    AADIdentityGovernanceLifecycleWorkflow = @{
        Get    = 'AdministrationScopeTargets'
        Export = 'AdministrationScopeTargets'
    }
    AADLifecycleWorkflowSettings = @{
        Get    = @('SenderDomain', 'UseCompanyBranding')
        Export = @('SenderDomain', 'UseCompanyBranding')
    }
    AADMutualTlsOauthConfiguration = @{
        Update = 'TlsClientAuthParameter'
    }
    AADNamedLocationPolicy = @{
        Get    = @('IpRanges', 'OdataType')
        Create = @('CountriesAndRegions', 'CountryLookupMethod', 'IncludeUnknownCountriesAndRegions', 'IpRanges', 'IsTrusted', 'OdataType', 'ServiceTags')
        Update = @('CountriesAndRegions', 'CountryLookupMethod', 'IncludeUnknownCountriesAndRegions', 'IpRanges', 'IsTrusted', 'OdataType', 'ServiceTags')
        Export = @('IpRanges', 'OdataType')
    }
    AADNetworkAccessForwardingPolicy = @{
        Update   = 'Name'
        SetError = '*'
    }
    AADNetworkAccessForwardingProfile = @{
        Update = 'Name'
    }
    AADOrganizationalBranding = @{
        Get    = 'CustomCSS'
        Create = '*'
        Update = '*'
        Export = 'CustomCSS'
    }
    AADOrganizationCertificateBasedAuthConfiguration = @{
        Get     = '*'
        Present = '*'
        Absent  = '*'
        Create  = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    AADPasswordRuleSettings = @{
        Present = '*'
        Create  = @('BannedPasswordCheckOnPremisesMode', 'BannedPasswordList', 'EnableBannedPasswordCheck', 'EnableBannedPasswordCheckOnPremises', 'LockoutDurationInSeconds', 'LockoutThreshold')
        Update  = @('BannedPasswordCheckOnPremisesMode', 'BannedPasswordList', 'EnableBannedPasswordCheck', 'EnableBannedPasswordCheckOnPremises', 'LockoutDurationInSeconds', 'LockoutThreshold')
        Remove  = '*'
        Export  = @('BannedPasswordCheckOnPremisesMode', 'BannedPasswordList', 'EnableBannedPasswordCheck', 'EnableBannedPasswordCheckOnPremises', 'LockoutDurationInSeconds', 'LockoutThreshold')
    }
    AADPermissionGrantPolicy = @{
        Update   = @('Description', 'DisplayName', 'Id', 'IncludeAllPreApprovedApplications', 'ResourceScopeType')
        SetError = '*'
    }
    AADPIMGroupSetting = @{
        Get      = '*'
        Present  = '*'
        Absent   = '*'
        Create   = '*'
        Update   = '*'
        Remove   = '*'
        SetError = '*'
        Export   = '*'
    }
    AADPublicKeyInfrastructureCertificateBasedAuthConfiguration = @{
        Update   = @('DisplayName', 'Id')
        SetError = '*'
    }
    AADRemoteNetwork = @{
        Get    = 'ForwardingProfiles'
        Create = '*'
        Update = '*'
        Remove = '*'
        Export = 'ForwardingProfiles'
    }
    AADRoleAssignmentScheduleRequest = @{
        Get    = 'Justification'
        Create = '*'
        Update = @('Principal', 'PrincipalType', 'RoleDefinition')
        Remove = '*'
        Export = '*'
    }
    AADRoleEligibilityScheduleRequest = @{
        Get    = 'Justification'
        Absent = '*'
        Create = '*'
        Update = @('Justification', 'Principal', 'PrincipalType', 'RoleDefinition')
        Export = '*'
    }
    AADRoleManagementAlertConfiguration = @{
        Get    = @('Duration', 'GlobalAdminCountThreshold', 'IsEnabled', 'PercentageOfGlobalAdminsOutOfRolesThreshold', 'SequentialActivationCounterThreshold', 'TimeIntervalBetweenActivations')
        Update = '*'
        Export = '*'
    }
    AADRoleManagementPolicyRule = @{
        Get    = @('PolicyId', 'RuleType')
        Update = @('PolicyId', 'RoleDisplayName')
        Export = '*'
    }
    AADRoleSetting = @{
        Get      = '*'
        Present  = '*'
        Absent   = '*'
        Create   = '*'
        Update   = '*'
        Remove   = '*'
        SetError = '*'
        Export   = '*'
    }
    AADSecurityDefaults = @{
        Update = 'Description'
    }
    AADServicePrincipal = @{
        Get    = '*'
        Absent = '*'
        Create = @('AppId', 'ClaimsMappingPolicy', 'HomeRealmDiscoveryPolicy', 'LogoutUrl', 'ReplyUrls')
        Update = @('AppId', 'ClaimsMappingPolicy', 'HomeRealmDiscoveryPolicy', 'LogoutUrl', 'ReplyUrls')
        Export = @('AppId', 'ClaimsMappingPolicy', 'HomeRealmDiscoveryPolicy', 'ObjectID', 'Owners')
    }
    AADSocialIdentityProvider = @{
        Get    = 'ClientId'
        Update = 'IdentityProviderType'
        Export = 'ClientId'
    }
    AADTokenIssuancePolicy = @{
        Get     = '*'
        Present = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    AADTokenLifetimePolicy = @{
    }
    AADUser = @{
        Get    = @('AdministrativeUnits', 'LicenseAssignment', 'Manager', 'MemberOf', 'PhoneNumber', 'Roles', 'Sponsors')
        Create = @('AdministrativeUnits', 'LicenseAssignment', 'Manager', 'MemberOf', 'Roles', 'Sponsors')
        Update = @('AdministrativeUnits', 'LicenseAssignment', 'Roles')
        Export = @('AdministrativeUnits', 'LicenseAssignment', 'Manager', 'MemberOf', 'PhoneNumber', 'Roles', 'Sponsors')
    }
    AADUserFlowAttribute = @{
        Update = @('DataType', 'DisplayName')
    }
    AADVerifiedIdAuthority = @{
        Get     = '*'
        Present = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    AADVerifiedIdAuthorityContract = @{
        Get     = '*'
        Present = '*'
        Create  = @('authorityId', 'linkedDomainUrl')
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    ADOOrganizationOwner = @{
        Get    = 'Owner'
        Update = '*'
        Export = @('OrganizationName', 'Owner')
    }
    ADOPermissionGroup = @{
        Get     = '*'
        Present = '*'
        Create  = @('Descriptor', 'Level', 'Members', 'PrincipalName')
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    ADOPermissionGroupSettings = @{
        Get    = '*'
        Update = '*'
        Export = '*'
    }
    ADOSecurityPolicy = @{
        Get    = @('AllowAnonymousAccess', 'DisallowAadGuestUserAccess', 'DisallowOAuthAuthentication', 'DisallowSecureShell', 'EnforceAADConditionalAccess', 'LogAuditEvents')
        Update = @('AllowAnonymousAccess', 'AllowRequestAccessToken', 'AllowTeamAdminsInvitationsAccessToken', 'ArtifactsExternalPackageProtectionToken', 'DisallowAadGuestUserAccess', 'DisallowOAuthAuthentication', 'DisallowSecureShell', 'EnforceAADConditionalAccess', 'LogAuditEvents')
        Export = @('AllowAnonymousAccess', 'DisallowAadGuestUserAccess', 'DisallowOAuthAuthentication', 'DisallowSecureShell', 'EnforceAADConditionalAccess', 'LogAuditEvents', 'OrganizationName')
    }
    AzureBillingAccountPolicy = @{
        Create = @('Name', 'SubscriptionId')
        Update = @('Name', 'SubscriptionId')
        Export = @('BillingAccount', 'MarketplacePurchases', 'Name', 'ReservationPurchases', 'SavingsPlanPurchases', 'SubscriptionId')
    }
    AzureBillingAccountsAssociatedTenant = @{
        Present = '*'
        Create  = '*'
        Update  = '*'
        Remove  = '*'
        Export  = @('AssociatedTenantId', 'BillingAccount', 'BillingManagementState', 'DisplayName', 'ProvisioningManagementState', 'SubscriptionId')
    }
    AzureBillingAccountScheduledAction = @{
        Present = '*'
        Create  = 'SubscriptionId'
        Update  = 'SubscriptionId'
        Remove  = '*'
        Export  = @('BillingAccount', 'DisplayName', 'NotificationEmail', 'Status', 'SubscriptionId', 'View')
    }
    AzureBillingAccountsRoleAssignment = @{
        Present = '*'
        Create  = '*'
        Update  = '*'
        Remove  = '*'
        Export  = @('BillingAccount', 'PrincipalName', 'PrincipalTenantId', 'PrincipalType', 'RoleDefinition', 'SubscriptionId')
    }
    AzureDiagnosticSettings = @{
        Get    = @('EventHubAuthorizationRuleId', 'EventHubName', 'ServiceBusRuleId', 'StorageAccountId', 'WorkspaceId')
        Create = '*'
        Update = '*'
        Remove = '*'
        Export = @('EventHubAuthorizationRuleId', 'EventHubName', 'ServiceBusRuleId', 'StorageAccountId', 'SubscriptionId', 'WorkspaceId')
    }
    AzureDiagnosticSettingsCustomSecurityAttribute = @{
        Get    = @('EventHubAuthorizationRuleId', 'EventHubName', 'ServiceBusRuleId', 'StorageAccountId', 'WorkspaceId')
        Create = '*'
        Update = '*'
        Remove = '*'
        Export = @('EventHubAuthorizationRuleId', 'EventHubName', 'ServiceBusRuleId', 'StorageAccountId', 'SubscriptionId', 'WorkspaceId')
    }
    AzurePolicyAssignment = @{
        Absent = '*'
        Get    = @('IdentityId', 'IdentityType')
        Create = '*'
        Update = @('IdentityId', 'IdentityType', 'Metadata', 'Parameters', 'SubscriptionId')
        Export = '*'
    }
    AzurePolicyDefinition = @{
        Absent = '*'
        Create = @('Metadata', 'Parameters', 'PolicyRule', 'SubscriptionId')
        Update = @('Metadata', 'Parameters', 'PolicyRule', 'SubscriptionId')
        Export = '*'
    }
    AzurePolicyExemption = @{
        Absent = '*'
        Create = '*'
        Update = @('Metadata', 'SubscriptionId')
        Export = '*'
    }
    AzurePolicySetDefinition = @{
        Absent = '*'
        Create = @('Metadata', 'Parameters', 'PolicyDefinitions', 'SubscriptionId')
        Update = @('Metadata', 'Parameters', 'PolicyDefinitions', 'SubscriptionId')
        Export = '*'
    }
    AzureRoleAssignmentScheduleRequest = @{
        Present = '*'
        Create  = '*'
        Update  = @('AppScopeId', 'Id', 'Justification', 'Principal', 'PrincipalType', 'RoleDefinition', 'SubscriptionId')
        Remove  = '*'
        Export  = '*'
    }
    AzureRoleDefinition = @{
        Present = '*'
        Create  = 'SubscriptionId'
        Update  = @('Id', 'SubscriptionId')
        Remove  = '*'
        Export  = @('CustomRoleName', 'SubscriptionId')
    }
    AzureRoleEligibilityScheduleRequest = @{
        Present = '*'
        Create  = '*'
        Update  = @('AppScopeId', 'Id', 'Justification', 'Principal', 'PrincipalType', 'RoleDefinition', 'SubscriptionId')
        Remove  = '*'
        Export  = '*'
    }
    AzureRoleEligibilityScheduleSettings = @{
        Get      = '*'
        Update   = '*'
        SetError = '*'
        Export   = '*'
    }
    AzureSecurityContact = @{
        Absent = '*'
        Export = '*'
    }
    AzureSubscription = @{
        Create = 'Status'
        Update = @('DisplayName', 'InvoiceSectionId', 'Status')
        Export = @('DisplayName', 'Id', 'InvoiceSectionId', 'Status')
    }
    AzureSubscriptionDiagnosticSettings = @{
        Absent = '*'
        Get    = 'CategoryGroups'
        Create = '*'
        Update = '*'
        Export = '*'
    }
    AzureVerifiedIdFaceCheck = @{
        Get    = 'VerifiedIdAuthorityLocation'
        Create = 'FaceCheckEnabled'
        Update = 'FaceCheckEnabled'
        Export = '*'
    }
    CommerceSelfServicePurchase = @{
        Absent = '*'
        Create = 'ProductName'
        Update = 'ProductName'
        Remove = '*'
        Export = @('PolicyValue', 'ProductId', 'ProductName')
    }
    DefenderDeviceAuthenticatedScanDefinition = @{
        Get    = 'Name'
        Export = 'Name'
    }
    DefenderSubscriptionPlan = @{
        Absent = '*'
        Create = '*'
        Update = 'SubscriptionName'
        Remove = '*'
        Export = 'PlanName'
    }
    EXOAcceptedDomain = @{
        Create = '*'
        Update = '*'
        Remove = '*'
    }
    EXOActiveSyncDeviceAccessRule = @{
        Create = 'Identity'
        Update = @('Characteristic', 'QueryString')
    }
    EXOActiveSyncMailboxPolicy = @{
        Create = 'Identity'
        Export = 'Identity'
    }
    EXOAddressList = @{
        Create = '*'
        Update = '*'
    }
    EXOAntiPhishRule = @{
        Update = 'Enabled'
    }
    EXOApplicationAccessPolicy = @{
        Get    = 'PolicyScopeGroupId'
        Create = 'Identity'
        Export = 'PolicyScopeGroupId'
    }
    EXOATPBuiltInProtectionRule = @{
        Get    = 'Comments'
        Export = 'Comments'
    }
    EXOAtpProtectionPolicyRule = @{
        Create = 'Identity'
        Update = '*'
    }
    EXOAuthenticationPolicyAssignment = @{
        Present = '*'
        Remove  = '*'
        Export  = @('AuthenticationPolicyName', 'UserName')
    }
    EXOAvailabilityAddressSpace = @{
        Create = 'Identity'
        Update = 'Identity'
    }
    EXOCalendarProcessing = @{
        Get    = @('BookInPolicy', 'RequestInPolicy', 'RequestOutOfPolicy', 'ResourceDelegates')
        Create = @('AddNewRequestsTentatively', 'BookingType', 'ProcessExternalMeetingMessages')
        Update = @('AddNewRequestsTentatively', 'BookingType', 'ProcessExternalMeetingMessages')
        Export = @('BookInPolicy', 'Identity', 'RequestInPolicy', 'RequestOutOfPolicy', 'ResourceDelegates')
    }
    EXOCASMailboxPlan = @{
        Create = '*'
        Update = 'DisplayName'
    }
    EXODataAtRestEncryptionPolicy = @{
        Create = 'Identity'
        Update = @('AzureKeyIDs', 'Name')
        Remove = '*'
    }
    EXODataAtRestEncryptionPolicyAssignment = @{
        Get    = 'DataEncryptionPolicy'
        Export = 'DataEncryptionPolicy'
    }
    EXODataClassification = @{
        Get    = @('IsDefault', 'Locale')
        Create = @('Description', 'Fingerprints', 'Identity', 'IsDefault', 'Locale', 'Name')
        Update = 'Locale'
        Export = 'Locale'
    }
    EXODataEncryptionPolicy = @{
        Create = @('Identity', 'PermanentDataPurgeContact', 'PermanentDataPurgeReason')
        Update = 'AzureKeyIDs'
        Remove = '*'
    }
    EXODistributionGroup = @{
        Get     = '*'
        Present = '*'
        Create  = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    EXODkimSigningConfig = @{
        Get    = 'KeySize'
        Update = 'KeySize'
        Export = 'KeySize'
    }
    EXODnssecForVerifiedDomain = @{
        Update   = @('DnssecFeatureStatus', 'DomainName')
        SetError = '*'
    }
    EXODynamicDistributionGroup = @{
        Get         = @('AcceptMessagesOnlyFrom', 'AcceptMessagesOnlyFromDLMembers', 'BypassModerationFromSendersOrMembers', 'GrantSendOnBehalfTo', 'ManagedBy', 'ModeratedBy', 'RejectMessagesFrom', 'RejectMessagesFromDLMembers', 'RejectMessagesFromSendersOrMembers')
        Create      = '*'
        Update      = '*'
        Export      = @('AcceptMessagesOnlyFrom', 'AcceptMessagesOnlyFromDLMembers', 'BypassModerationFromSendersOrMembers', 'GrantSendOnBehalfTo', 'ManagedBy', 'ModeratedBy', 'RejectMessagesFrom', 'RejectMessagesFromDLMembers', 'RejectMessagesFromSendersOrMembers')
    }
    EXOEmailAddressPolicy = @{
        Create = 'EnabledPrimarySMTPAddressTemplate'
        Update = @('EnabledPrimarySMTPAddressTemplate', 'ManagedByFilter')
    }
    EXOEmailTenantSettings = @{
        Update = '*'
    }
    EXOEOPProtectionPolicyRule = @{
        Present     = '*'
        GetError    = '*'
        Create      = @('Comments', 'ExceptIfRecipientDomainIs', 'ExceptIfSentTo', 'ExceptIfSentToMemberOf', 'Identity', 'Name', 'Priority', 'RecipientDomainIs', 'SentTo', 'SentToMemberOf', 'State')
        Update      = @('Comments', 'ExceptIfRecipientDomainIs', 'ExceptIfSentTo', 'ExceptIfSentToMemberOf', 'Identity', 'Name', 'Priority', 'RecipientDomainIs', 'SentTo', 'SentToMemberOf', 'State')
        Remove      = '*'
        SetError    = '*'
        Export      = @('Comments', 'ExceptIfRecipientDomainIs', 'ExceptIfSentTo', 'ExceptIfSentToMemberOf', 'Identity', 'Name', 'Priority', 'RecipientDomainIs', 'SentTo', 'SentToMemberOf', 'State')
        ExportError = '*'
    }
    EXOExternalInOutlook = @{
        Create = @('AllowList', 'Enabled', 'Identity')
        Remove = '*'
    }
    EXOFocusedInbox = @{
        Export = 'Identity'
    }
    EXOGlobalAddressList = @{
        Create = '*'
        Update = '*'
    }
    EXOGroupSettings = @{
        Get    = @('AcceptMessagesOnlyFromSendersOrMembers', 'GrantSendOnBehalfTo', 'Language', 'ModeratedBy', 'RejectMessagesFromSendersOrMembers')
        Update = @('AcceptMessagesOnlyFromSendersOrMembers', 'DisplayName', 'EmailAddresses', 'GrantSendOnBehalfTo', 'Language', 'ModeratedBy', 'RejectMessagesFromSendersOrMembers', 'WelcomeMessageEnabled')
        Export = @('AcceptMessagesOnlyFromSendersOrMembers', 'GrantSendOnBehalfTo', 'Language', 'ModeratedBy', 'RejectMessagesFromSendersOrMembers')
    }
    EXOHostedContentFilterPolicy = @{
        Get    = 'MakeDefault'
        Create = 'IntraOrgFilterState'
        Update = 'IntraOrgFilterState'
        Export = 'MakeDefault'
    }
    EXOHostedContentFilterRule = @{
        Create = '*'
        Update = @('Enabled', 'HostedContentFilterPolicy')
    }
    EXOHostedOutboundSpamFilterRule = @{
        Get    = 'Enabled'
        Create = '*'
        Update = @('Enabled', 'HostedOutboundSpamFilterPolicy')
        Export = 'Enabled'
    }
    EXOIntraOrganizationConnector = @{
        Get = 'DiscoveryEndpoint'
    }
    EXOIRMConfiguration = @{
        Get    = 'LicensingLocation'
        Export = 'LicensingLocation'
    }
    EXOJournalRule = @{
        Get    = 'RuleScope'
        Create = 'RuleScope'
        Update = @('Enabled', 'RuleScope')
        Export = 'RuleScope'
    }
    EXOMailboxAutoReplyConfiguration = @{
        Get    = @('EndTime', 'Identity', 'Owner', 'StartTime')
        Create = @('EndTime', 'Owner', 'StartTime')
        Update = @('EndTime', 'Owner', 'StartTime')
        Export = @('EndTime', 'Identity', 'Owner', 'StartTime')
    }
    EXOMailboxCalendarConfiguration = @{
        Export = 'Identity'
    }
    EXOMailboxCalendarFolder = @{
        Get    = 'Identity'
        Export = 'Identity'
    }
    EXOMailboxFolderPermission = @{
        Get     = '*'
        Present = '*'
        Create  = 'Identity'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    EXOMailboxIRMAccess = @{
        Update   = @('AccessLevel', 'Identity', 'User')
        SetError = '*'
        Export   = 'Identity'
    }
    EXOMailboxPermission = @{
        Get      = 'Identity'
        Update   = @('AccessRights', 'Deny', 'Identity', 'InheritanceType', 'Owner', 'User')
        Remove   = '*'
        SetError = '*'
        Export   = '*'
    }
    EXOMailboxPlan = @{
        Create = '*'
        Update = 'DisplayName'
    }
    EXOMailboxSettings = @{
        Get    = @('AcceptMessagesOnlyFromSendersOrMembers', 'BypassModerationFromSendersOrMembers', 'EmailAddresses', 'ForwardingAddress', 'GrantSendOnBehalfTo', 'Locale', 'ModeratedBy', 'RejectMessagesFromSendersOrMembers')
        Absent = '*'
        Create = '*'
        Update = '*'
        Remove = '*'
        Export = '*'
    }
    EXOMailContact = @{
        Get    = @('AcceptMessagesOnlyFromSendersOrMembers', 'GrantSendOnBehalfTo', 'Manager')
        Update = '*'
        Export = @('AcceptMessagesOnlyFromSendersOrMembers', 'GrantSendOnBehalfTo', 'Manager')
    }
    EXOMailUser = @{
        Get    = @('AcceptMessagesOnlyFromSendersOrMembers', 'GrantSendOnBehalfTo', 'ModeratedBy')
        Create = '*'
        Export = @('AcceptMessagesOnlyFromSendersOrMembers', 'GrantSendOnBehalfTo', 'ModeratedBy')
    }
    EXOMalwareFilterPolicy = @{
        Get    = 'MakeDefault'
        Export = 'MakeDefault'
    }
    EXOMalwareFilterRule = @{
        Get    = 'Enabled'
        Update = @('Enabled', 'MalwareFilterPolicy')
        Export = 'Enabled'
    }
    EXOManagementRoleAssignment = @{
        Get    = @('App', 'CustomRecipientWriteScope', 'ExclusiveRecipientWriteScope', 'Policy', 'RecipientAdministrativeUnitScope', 'RecipientOrganizationalUnitScope', 'RecipientRelativeWriteScope', 'SecurityGroup', 'User')
        Create = @('CustomRecipientWriteScope', 'RecipientAdministrativeUnitScope')
        Update = @('CustomRecipientWriteScope', 'RecipientAdministrativeUnitScope')
        Export = @('App', 'CustomRecipientWriteScope', 'CustomResourceScope', 'ExclusiveRecipientWriteScope', 'Name', 'Policy', 'RecipientAdministrativeUnitScope', 'RecipientOrganizationalUnitScope', 'RecipientRelativeWriteScope', 'Role', 'SecurityGroup', 'User')
    }
    EXOManagementRoleEntry = @{
        Create   = '*'
        Update   = @('Identity', 'Parameters', 'Type')
        Remove   = '*'
        SetError = '*'
    }
    EXOManagementScope = @{
        Get    = 'RecipientRestrictionFilter'
        Create = 'Identity'
        Update = 'Exclusive'
        Export = 'RecipientRestrictionFilter'
    }
    EXOMessageClassification = @{
        Create = 'Identity'
    }
    EXOMigration = @{
        Get     = '*'
        Present = '*'
        Create  = @('AddUsers', 'MigrationUsers', 'MoveOptions', 'Status', 'Update')
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    EXOMigrationEndpoint = @{
        Create = '*'
        Update = '*'
    }
    EXOOfflineAddressBook = @{
        Create = 'ConfiguredAttributes'
    }
    EXOOMEConfiguration = @{
        Get    = 'ExternalMailExpiryInDays'
        Create = '*'
        Export = 'ExternalMailExpiryInDays'
    }
    EXOOnPremisesOrganization = @{
        Update = 'OrganizationGuid'
    }
    EXOOrganizationConfig = @{
        Get    = '*'
        Update = '*'
        Export = '*'
    }
    EXOOwaMailboxPolicy = @{
        Create = '*'
        Update = '*'
    }
    EXOPartnerApplication = @{
        Update = 'ApplicationIdentifier'
    }
    EXOPhishSimOverrideRule = @{
        Present     = '*'
        GetError    = '*'
        Create      = @('Comment', 'Domains', 'SenderIpRanges')
        Update      = @('Comment', 'Domains', 'SenderIpRanges')
        Remove      = '*'
        SetError    = '*'
        Export      = @('Comment', 'Domains', 'IsSingleInstance', 'SenderIpRanges')
        ExportError = '*'
    }
    EXOPlace = @{
        Get    = 'ParentType'
        Create = @('DisplayName', 'ParentType')
        Update = @('DisplayName', 'ParentType')
        Export = 'ParentType'
    }
    EXOQuarantinePolicy = @{
        Get    = @('CustomDisclaimer', 'EndUserQuarantinePermissionsValue', 'EndUserSpamNotificationCustomFromAddress', 'EndUserSpamNotificationFrequency', 'EndUserSpamNotificationFrequencyInDays', 'EsnCustomSubject')
        Create = 'QuarantinePolicyType'
        Update = 'QuarantinePolicyType'
        Export = @('CustomDisclaimer', 'EndUserQuarantinePermissionsValue', 'EndUserSpamNotificationCustomFromAddress', 'EndUserSpamNotificationFrequency', 'EndUserSpamNotificationFrequencyInDays', 'EsnCustomSubject', 'Identity')
    }
    EXORemoteDomain = @{
        Update = 'DomainName'
    }
    EXORetentionPolicy = @{
        Create = 'Identity'
    }
    EXORetentionPolicyTag = @{
        Get     = '*'
        Present = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    EXORoleAssignmentPolicy = @{
        Get    = 'Roles'
        Update = '*'
        Export = 'Roles'
    }
    EXORoleGroup = @{
        Get    = 'Members'
        Update = @('Description', 'ManagedBy', 'Roles')
        Export = 'Members'
    }
    EXOSafeAttachmentRule = @{
        Get    = 'Enabled'
        Update = @('Enabled', 'SafeAttachmentPolicy')
        Export = 'Enabled'
    }
    EXOSafeLinksPolicy = @{
        Get    = 'UseTranslatedNotificationText'
        Export = 'UseTranslatedNotificationText'
    }
    EXOSafeLinksRule = @{
        Get    = 'Enabled'
        Update = @('Enabled', 'SafeLinksPolicy')
        Export = 'Enabled'
    }
    EXOSecOpsOverrideRule = @{
        Present     = '*'
        GetError    = '*'
        Create      = @('Comment', 'SentTo')
        Update      = @('Comment', 'SentTo')
        Remove      = '*'
        SetError    = '*'
        Export      = @('Comment', 'IsSingleInstance', 'SentTo')
        ExportError = '*'
    }
    EXOServicePrincipal = @{
        Get    = @('AppName', 'Identity')
        Create = @('AppId', 'AppName', 'DisplayName', 'Identity')
        Update = @('AppId', 'AppName', 'Identity')
        Export = @('AppName', 'Identity')
    }
    EXOSharedMailbox = @{
        Create = 'Identity'
        Update = @('Alias', 'AuditEnabled', 'EmailAddresses', 'Identity', 'MessageCopyForSendOnBehalfEnabled', 'MessageCopyForSentAsEnabled', 'PrimarySMTPAddress')
        Export = @('Alias', 'AuditEnabled', 'DisplayName', 'EmailAddresses', 'Identity', 'MessageCopyForSendOnBehalfEnabled', 'MessageCopyForSentAsEnabled', 'PrimarySMTPAddress')
    }
    EXOSmtpDaneInbound = @{
        Present  = '*'
        Create   = 'DomainName'
        Update   = 'DomainName'
        Remove   = '*'
        SetError = '*'
        Export   = 'DomainName'
    }
    EXOSweepRule = @{
        Get    = @('DestinationFolder', 'Mailbox', 'SenderName', 'SourceFolder')
        Export = @('Mailbox', 'SenderName')
    }
    EXOTenantAllowBlockListItems = @{
        Create = 'Action'
        Update = 'Action'
    }
    EXOTenantAllowBlockListSpoofItems = @{
        Create = 'Identity'
        Update = @('SendingInfrastructure', 'SpoofedUser', 'SpoofType')
    }
    EXOTransportConfig = @{
        Get    = 'ExternalDsnDefaultLanguage'
        Update = @('ExternalDsnDefaultLanguage', 'InternalDsnDefaultLanguage')
        Export = 'ExternalDsnDefaultLanguage'
    }
    EXOTransportRule = @{
        Get    = 'Enabled'
        Update = '*'
        Export = 'Enabled'
    }
    FabricAdminTenantSettings = @{
        SetError = '*'
    }
    IntuneAccountProtectionLocalAdministratorPasswordSolutionPolicy = @{
        Get    = 'Identity'
        Create = 'Identity'
        Update = 'Identity'
        Export = 'Identity'
    }
    IntuneAccountProtectionLocalUserGroupMembershipPolicy = @{
        Get    = 'Identity'
        Create = 'Identity'
        Update = 'Identity'
        Export = 'Identity'
    }
    IntuneAndroidManagedStoreAppConfiguration = @{
        Get    = 'targetedMobileApps'
        Create = '*'
        Update = 'targetedMobileApps'
        Export = 'targetedMobileApps'
    }
    IntuneAntivirusPolicyWindows10SettingCatalog = @{
        Get     = '*'
        Present = '*'
        Create  = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    IntuneAppConfigurationDevicePolicy = @{
        Get    = 'TargetedMobileApps'
        Create = '*'
        Update = '*'
        Remove = '*'
        Export = 'TargetedMobileApps'
    }
    IntuneAppConfigurationPolicy = @{
        Create = @('appGroupType', 'targetedAppManagementLevels')
        Update = @('appGroupType', 'targetedAppManagementLevels')
    }
    IntuneAppleMDMPushNotificationCertificate = @{
        Get    = 'DataSharingConsentGranted'
        Create = 'DataSharingConsentGranted'
        Update = 'DataSharingConsentGranted'
        Export = 'DataSharingConsentGranted'
    }
    IntuneAppProtectionPolicyAndroid = @{
        Get    = @('ApprovedKeyboards', 'Apps', 'ExemptedAppPackages')
        Create = 'Apps'
        Update = 'Apps'
        Export = @('ApprovedKeyboards', 'Apps', 'ExemptedAppPackages')
    }
    IntuneAppProtectionPolicyiOS = @{
        Get    = @('Apps', 'ExemptedAppProtocols')
        Export = '*'
    }
    IntuneAppProtectionPolicyWindows10 = @{
        Get    = 'Apps'
        Export = 'Apps'
    }
    IntuneAttackSurfaceReductionRulesPolicyWindows10ConfigManager = @{
        Get    = 'Identity'
        Create = 'Identity'
        Update = 'Identity'
        Export = 'Identity'
    }
    IntuneAzureNetworkConnectionWindows365 = @{
        Get    = 'AdDomainPassword'
        Create = '*'
        Update = 'SubscriptionName'
        Export = 'AdDomainPassword'
    }
    IntuneCloudCertificationAuthority = @{
        Create = '*'
        Update = @('CertificateKeySize', 'CertificationAuthorityIssuerId', 'CertificationAuthorityStatus', 'CloudCertificationAuthorityHashingAlgorithm', 'CloudCertificationAuthorityType', 'CommonName', 'CountryName', 'ExtendedKeyUsages', 'LocalityName', 'OrganizationName', 'OrganizationUnit', 'StateName', 'ValidityPeriodInYears')
    }
    IntuneCloudProvisioningPolicyWindows365 = @{
        Update = 'ProvisioningType'
    }
    IntuneDerivedCredential = @{
        Update   = @('DisplayName', 'HelpUrl', 'Id', 'Issuer', 'NotificationType', 'RenewalThresholdPercentage')
        SetError = '*'
    }
    IntuneDeviceAndAppManagementAssignmentFilter = @{
        Update = 'Platform'
    }
    IntuneDeviceCoManagementAuthority = @{
        Create = 'Priority'
        Update = 'Priority'
    }
    IntuneDeviceComplianceNotificationMessageTemplate = @{
        Update = '*'
    }
    IntuneDeviceComplianceScriptLinux = @{
        Get    = 'DiscoveryScript'
        Absent = '*'
        Create = 'DiscoveryScript'
        Update = 'DiscoveryScript'
        Export = 'DiscoveryScript'
    }
    IntuneDeviceComplianceScriptWindows10 = @{
        Absent = '*'
        Create = 'DetectionScriptContent'
        Update = 'DetectionScriptContent'
    }
    IntuneDeviceConfigurationAdministrativeTemplatePolicyWindows10 = @{
        Get    = 'PolicyConfigurationIngestionType'
        Export = 'PolicyConfigurationIngestionType'
    }
    IntuneDeviceConfigurationBiosPolicyWindows10 = @{
        Update = 'HardwareConfigurationFormat'
    }
    IntuneDeviceConfigurationCustomAttributeMacOS = @{
        Update = @('CustomAttributeType', 'DisplayName')
    }
    IntuneDeviceConfigurationDefenderOnboardingPolicyWindows10 = @{
        Create = 'AdvancedThreatProtectionOnboardingBlob'
        Update = 'AdvancedThreatProtectionOnboardingBlob'
    }
    IntuneDeviceConfigurationEndpointProtectionPolicyWindows10 = @{
        Get     = '*'
        Present = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    IntuneDeviceConfigurationPkcsCertificatePolicyAndroidDeviceOwner = @{
        Get    = 'RootCertificate'
        Update = 'RootCertificate'
        Export = 'RootCertificate'
    }
    IntuneDeviceConfigurationPkcsCertificatePolicyAndroidOpenSource = @{
        Get    = 'RootCertificate'
        Update = 'RootCertificate'
        Export = 'RootCertificate'
    }
    IntuneDeviceConfigurationPkcsCertificatePolicyAndroidWork = @{
        Get    = 'RootCertificate'
        Update = 'RootCertificate'
        Export = 'RootCertificate'
    }
    IntuneDeviceConfigurationPlatformScriptMacOS = @{
        Get     = '*'
        Present = '*'
        Create  = 'ExecutionFrequency'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    IntuneDeviceConfigurationPolicyWindows10 = @{
        Get     = '*'
        Present = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    IntuneDeviceConfigurationSCEPCertificatePolicyAndroidDeviceOwner = @{
        Get    = 'RootCertificate'
        Update = 'RootCertificate'
        Export = 'RootCertificate'
    }
    IntuneDeviceConfigurationSCEPCertificatePolicyAndroidOpenSource = @{
        Get    = 'RootCertificate'
        Update = 'RootCertificate'
        Export = 'RootCertificate'
    }
    IntuneDeviceConfigurationSCEPCertificatePolicyAndroidWork = @{
        Get    = 'RootCertificate'
        Update = 'RootCertificate'
        Export = 'RootCertificate'
    }
    IntuneDeviceConfigurationSCEPCertificatePolicyIOS = @{
        Get    = 'RootCertificate'
        Update = 'RootCertificate'
        Export = 'RootCertificate'
    }
    IntuneDeviceConfigurationSCEPCertificatePolicyMacOS = @{
        Get    = 'RootCertificate'
        Update = 'RootCertificate'
        Export = 'RootCertificate'
    }
    IntuneDeviceConfigurationSCEPCertificatePolicyWindows10 = @{
        Get    = @('RootCertificateDisplayName', 'RootCertificateId')
        Create = 'RootCertificateDisplayName'
        Update = @('RootCertificateDisplayName', 'RootCertificateId')
        Export = @('RootCertificateDisplayName', 'RootCertificateId')
    }
    IntuneDeviceConfigurationSharedMultiDevicePolicyWindows10 = @{
        Get     = '*'
        Present = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    IntuneDeviceConfigurationVpnPolicyWindows10 = @{
        Get    = 'IdentityCertificate'
        Update = 'IdentityCertificate'
        Export = 'IdentityCertificate'
    }
    IntuneDeviceConfigurationWindowsTeamPolicyWindows10 = @{
        Get     = '*'
        Present = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    IntuneDeviceConfigurationWiredNetworkPolicyMacOS = @{
        Get    = @('IdentityCertificateForClientAuthentication', 'RootCertificateForServerValidation')
        Update = @('IdentityCertificateForClientAuthentication', 'RootCertificateForServerValidation')
        Export = @('IdentityCertificateForClientAuthentication', 'RootCertificateForServerValidation')
    }
    IntuneDeviceConfigurationWiredNetworkPolicyWindows10 = @{
        Get    = @('IdentityCertificateForClientAuthenticationDisplayName', 'IdentityCertificateForClientAuthenticationId', 'RootCertificateForClientValidationDisplayName', 'RootCertificateForClientValidationId', 'RootCertificatesForServerValidationDisplayNames', 'RootCertificatesForServerValidationIds', 'SecondaryIdentityCertificateForClientAuthenticationDisplayName', 'SecondaryIdentityCertificateForClientAuthenticationId', 'SecondaryRootCertificateForClientValidationDisplayName', 'SecondaryRootCertificateForClientValidationId')
        Create = @('IdentityCertificateForClientAuthenticationDisplayName', 'RootCertificateForClientValidationDisplayName', 'RootCertificatesForServerValidationDisplayNames', 'SecondaryIdentityCertificateForClientAuthenticationDisplayName', 'SecondaryRootCertificateForClientValidationDisplayName')
        Update = @('IdentityCertificateForClientAuthenticationDisplayName', 'IdentityCertificateForClientAuthenticationId', 'RootCertificateForClientValidationDisplayName', 'RootCertificateForClientValidationId', 'RootCertificatesForServerValidationDisplayNames', 'RootCertificatesForServerValidationIds', 'SecondaryIdentityCertificateForClientAuthenticationDisplayName', 'SecondaryIdentityCertificateForClientAuthenticationId', 'SecondaryRootCertificateForClientValidationDisplayName', 'SecondaryRootCertificateForClientValidationId')
        Export = @('IdentityCertificateForClientAuthenticationDisplayName', 'IdentityCertificateForClientAuthenticationId', 'RootCertificateForClientValidationDisplayName', 'RootCertificateForClientValidationId', 'RootCertificatesForServerValidationDisplayNames', 'RootCertificatesForServerValidationIds', 'SecondaryIdentityCertificateForClientAuthenticationDisplayName', 'SecondaryIdentityCertificateForClientAuthenticationId', 'SecondaryRootCertificateForClientValidationDisplayName', 'SecondaryRootCertificateForClientValidationId')
    }
    IntuneDeviceControlPolicySetting = @{
        Get     = '*'
        Present = '*'
        Absent  = '*'
        Create  = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    IntuneDeviceEnrollmentLimitRestriction = @{
        Create = 'Priority'
        Update = 'Priority'
    }
    IntuneDeviceEnrollmentNotification = @{
        Create = '*'
        Update = @('PlatformType', 'Priority')
    }
    IntuneDeviceEnrollmentPlatformRestriction = @{
        Create = '*'
        Update = 'Priority'
    }
    IntuneDeviceEnrollmentScopeConfigurationMam = @{
        Get    = 'IncludedGroups'
        Update = 'IncludedGroups'
        Export = 'IncludedGroups'
    }
    IntuneDeviceEnrollmentScopeConfigurationMdm = @{
        Get    = 'IncludedGroups'
        Update = 'IncludedGroups'
        Export = 'IncludedGroups'
    }
    IntuneDeviceEnrollmentStatusPageWindows10 = @{
        Get    = 'SelectedMobileAppNames'
        Create = @('AllowDeviceResetOnInstallFailure', 'AllowDeviceUseOnInstallFailure', 'Priority', 'SelectedMobileAppIds', 'SelectedMobileAppNames')
        Update = @('AllowDeviceResetOnInstallFailure', 'AllowDeviceUseOnInstallFailure', 'Priority', 'SelectedMobileAppIds', 'SelectedMobileAppNames')
        Export = 'SelectedMobileAppNames'
    }
    IntuneDeviceFeaturesConfigurationPolicyIOS = @{
        Get    = @('IdentityCertificateForClientAuthentication', 'SingleSignOnExtensionPkinitCertificate')
        Update = @('IdentityCertificateForClientAuthentication', 'SingleSignOnExtensionPkinitCertificate')
        Export = @('IdentityCertificateForClientAuthentication', 'SingleSignOnExtensionPkinitCertificate')
    }
    IntuneDeviceFeaturesConfigurationPolicyMacOS = @{
        Get    = 'SingleSignOnExtensionPkinitCertificate'
        Update = 'SingleSignOnExtensionPkinitCertificate'
        Export = 'SingleSignOnExtensionPkinitCertificate'
    }
    IntuneDeviceManagementAndroidDeviceOwnerEnrollmentProfile = @{
        Get    = 'TokenExpirationDateTime'
        Create = 'TokenExpirationDateTime'
        Update = 'TokenExpirationDateTime'
    }
    IntuneDeviceManagementEnrollmentAndroidGooglePlay = @{
        Get      = '*'
        Present  = '*'
        Create   = @('AndroidDeviceOwnerFullyManagedEnrollmentEnabled', 'BindStatus', 'DeviceOwnerManagementEnabled', 'EnrollmentTarget', 'ManagedGooglePlayInitialScopeTagIds', 'OwnerOrganizationName', 'OwnerUserPrincipalName', 'TargetGroups')
        Update   = @('AndroidDeviceOwnerFullyManagedEnrollmentEnabled', 'BindStatus', 'DeviceOwnerManagementEnabled', 'EnrollmentTarget', 'Id', 'ManagedGooglePlayInitialScopeTagIds', 'OwnerOrganizationName', 'OwnerUserPrincipalName', 'TargetGroups')
        Remove   = '*'
        SetError = '*'
        Export   = '*'
    }
    IntuneDeviceRemediation = @{
        Create = 'IsGlobalScript'
        Update = @('Description', 'DetectionScriptContent', 'DeviceHealthScriptType', 'DisplayName', 'EnforceSignatureCheck', 'IsGlobalScript', 'Publisher', 'RemediationScriptContent')
        Remove = '*'
    }
    IntuneDiagnosticSettings = @{
        Get    = @('EventHubAuthorizationRuleId', 'EventHubName', 'ServiceBusRuleId', 'StorageAccountId', 'WorkspaceId')
        Create = '*'
        Update = '*'
        Remove = '*'
        Export = @('EventHubAuthorizationRuleId', 'EventHubName', 'ServiceBusRuleId', 'StorageAccountId', 'WorkspaceId')
    }
    IntuneEndpointDetectionAndResponsePolicyWindows10 = @{
        Get    = 'Identity'
        Create = '*'
        Update = '*'
        Remove = '*'
        Export = 'Identity'
    }
    IntuneEpmCertificatePolicySetting = @{
        Get    = 'CertificateFile'
        Absent = '*'
        Export = 'CertificateFile'
    }
    IntuneExploitProtectionPolicyWindows10SettingCatalog = @{
        Get    = 'Identity'
        Create = 'Identity'
        Update = 'Identity'
        Export = 'Identity'
    }
    IntuneFirewallPolicySetting = @{
        Absent = '*'
    }
    IntuneManagedInstallerPolicyWindows10 = @{
        Get     = '*'
        Present = '*'
        Create  = 'IsIntuneManagedInstaller'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    IntuneMobileAppsAutoUpdateCatalogAppWindows10 = @{
        Update = 'MobileAppCatalogPackageBranchId'
    }
    IntuneMobileAppsBuiltInStoreApp = @{
        Get     = '*'
        Present = '*'
        Create  = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    IntuneMobileAppsBundleMacOS = @{
        Get     = '*'
        Present = '*'
        Create  = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    IntuneMobileAppsLobAppAndroid = @{
        Create = '*'
        Update = 'TargetedPlatforms'
    }
    IntuneMobileAppsLobAppiOS = @{
        Create = '*'
        Update = 'AppleDeviceAppDeliveryProtocolType'
    }
    IntuneMobileAppsLobAppMsiWindows10 = @{
        Create = '*'
    }
    IntuneMobileAppsLobAppWindows10 = @{
        Create = '*'
    }
    IntuneMobileAppsMacOSLobApp = @{
        Create = '*'
    }
    IntuneMobileAppsManagedGooglePlayApp = @{
        Create = '*'
        Update = @('DisplayName', 'PackageId')
        Export = @('DisplayName', 'Id', 'PackageId', 'RoleScopeTagIds')
    }
    IntuneMobileAppsMicrosoftEdge = @{
        Get     = '*'
        Present = '*'
        Absent  = '*'
        Create  = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    IntuneMobileAppsMicrosoftStoreAppWindows10 = @{
        Create = '*'
        Update = 'PackageIdentifier'
    }
    IntuneMobileAppsStoreApp = @{
        Get     = '*'
        Present = '*'
        Create  = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    IntuneMobileAppsSystemAppAndroid = @{
        Update = 'AppIdentifier'
    }
    IntuneMobileAppsWebLink = @{
        Get     = '*'
        Present = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    IntuneMobileAppsWin32AppWindows10 = @{
        Create = '*'
    }
    IntuneMobileAppsWin32CatalogAppWindows10 = @{
        Update = 'MobileAppCatalogPackageId'
    }
    IntuneMobileAppsWindowsOfficeSuiteApp = @{
        Update = @('AutoAcceptEula', 'InstallProgressDisplayLevel', 'LocalesToInstall', 'OfficePlatformArchitecture', 'OfficeSuiteAppDefaultFileFormat', 'ProductIds', 'ShouldUninstallOlderVersionsOfOffice', 'TargetVersion', 'UpdateChannel', 'UpdateVersion', 'UseSharedComputerActivation')
    }
    IntuneMobileThreatDefenseConnector = @{
        Create = 'DisplayName'
        Update = 'DisplayName'
    }
    IntuneRoleAssignment = @{
        Get    = @('MembersDisplayNames', 'ResourceScopesDisplayNames', 'RoleDefinition', 'RoleDefinitionDisplayName')
        Create = '*'
        Update = @('RoleDefinition', 'RoleDefinitionDisplayName', 'ScopeType')
        Export = @('MembersDisplayNames', 'ResourceScopesDisplayNames', 'RoleDefinition', 'RoleDefinitionDisplayName')
    }
    IntuneRoleAssignmentWindows365 = @{
        Get     = '*'
        Present = '*'
        Create  = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    IntuneRoleDefinition = @{
        Create = @('IsBuiltIn', 'RoleScopeTagIds')
        Update = @('IsBuiltIn', 'RoleScopeTagIds')
    }
    IntuneRoleScopeTag = @{
        Export = @('Description', 'DisplayName', 'Id')
    }
    IntuneSecurityBaselineMicrosoft365AppsForEnterprise = @{
        Update = '*'
    }
    IntuneSecurityBaselineMicrosoftEdge = @{
        Update = '*'
    }
    IntuneSecurityBaselineWindows10 = @{
        Update = '*'
    }
    IntuneSettingCatalogASRRulesPolicyWindows10 = @{
        Get    = 'Identity'
        Create = 'Identity'
        Update = 'Identity'
        Export = 'Identity'
    }
    IntuneVPNConfigurationPolicyAndroidDeviceOwner = @{
        Get    = 'identityCertificate'
        Update = 'identityCertificate'
        Export = 'identityCertificate'
    }
    IntuneVPNConfigurationPolicyAndroidWork = @{
        Get    = 'identityCertificate'
        Update = 'identityCertificate'
        Export = 'identityCertificate'
    }
    IntuneVPNConfigurationPolicyIOS = @{
        Get    = @('identityCertificate', 'version')
        Update = 'identityCertificate'
        Export = @('identityCertificate', 'version')
    }
    IntuneVPNConfigurationPolicyMacOS = @{
        Get    = 'IdentityCertificate'
        Update = 'IdentityCertificate'
        Export = 'IdentityCertificate'
    }
    IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwner = @{
        Get    = @('IdentityCertificateForClientAuthentication', 'RootCertificateForServerValidation')
        Update = @('IdentityCertificateForClientAuthentication', 'RootCertificateForServerValidation')
        Export = @('IdentityCertificateForClientAuthentication', 'RootCertificateForServerValidation')
    }
    IntuneWifiConfigurationPolicyIOS = @{
        Get    = 'ForcePreSharedKeyUpdate'
        Create = '*'
        Update = '*'
        Remove = '*'
        Export = 'ForcePreSharedKeyUpdate'
    }
    IntuneWifiConfigurationPolicyWindows10 = @{
        Get    = 'ForcePreSharedKeyUpdate'
        Create = '*'
        Update = '*'
        Remove = '*'
        Export = 'ForcePreSharedKeyUpdate'
    }
    IntuneWifiEnterpriseConfigurationPolicyWindows10 = @{
        Get    = @('IdentityCertificateForClientAuthentication', 'RootCertificateForClientValidation', 'RootCertificatesForServerValidation')
        Update = @('IdentityCertificateForClientAuthentication', 'RootCertificateForClientValidation', 'RootCertificatesForServerValidation')
        Export = @('IdentityCertificateForClientAuthentication', 'RootCertificateForClientValidation', 'RootCertificatesForServerValidation')
    }
    IntuneWindowsAutopilotDeploymentProfileAzureADJoined = @{
        Update = 'DeviceType'
    }
    IntuneWindowsDataProcessingSettings = @{
        Update = 'HasValidWindowsLicense'
    }
    IntuneWindowsHelloForBusinessGlobalPolicy = @{
        Get = '*'
    }
    IntuneWindowsUpdateForBusinessDriverUpdateProfileWindows10 = @{
        Update = 'ApprovalType'
    }
    IntuneWindowsUpdateForBusinessFeatureUpdateProfileWindows10 = @{
        Update = 'InstallLatestWindows10OnWindows11IneligibleDevice'
    }
    IntuneWindowsUpdateForBusinessHotpatchProfileWindows10 = @{
        Absent = '*'
    }
    IntuneWindowsUpdateForBusinessRingUpdateProfileWindows10 = @{
        Get     = '*'
        Present = '*'
        Create  = @('FeatureUpdatesWillBeRolledBack', 'QualityUpdatesWillBeRolledBack')
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    M365DSCGraphAPIRuleEvaluation = @{
        Get         = @('AfterRuleCountQuery', 'APIUrl', 'InstanceIdentifier', 'InstancesProperty', 'RuleDefinition', 'RuleName')
        GetError    = '*'
        Update      = @('AfterRuleCountQuery', 'APIUrl', 'InstanceIdentifier', 'InstancesProperty', 'RuleDefinition', 'RuleName')
        SetError    = '*'
        Export      = @('AfterRuleCountQuery', 'APIUrl', 'InstanceIdentifier', 'InstancesProperty', 'RuleDefinition', 'RuleName')
        ExportError = '*'
    }
    M365DSCRuleEvaluation = @{
        Get         = @('AfterRuleCountQuery', 'ResourceTypeName', 'RuleDefinition', 'RuleName')
        GetError    = '*'
        Update      = @('AfterRuleCountQuery', 'ResourceTypeName', 'RuleDefinition', 'RuleName')
        SetError    = '*'
        Export      = @('AfterRuleCountQuery', 'ResourceTypeName', 'RuleDefinition', 'RuleName')
        ExportError = '*'
    }
    O365AdminAuditLogConfig = @{
        Update = 'UnifiedAuditLogIngestionEnabled'
    }
    O365AgentSettings = @{
        Get      = '*'
        SetError = '*'
        Export   = '*'
    }
    O365BrowserSiteList = @{
        Create = 'Status'
        Update = 'Status'
    }
    O365CopilotSettings = @{
        Get    = '*'
        Update = '*'
        Export = '*'
    }
    O365Group = @{
        Get    = @('ManagedBy', 'Members')
        Update = '*'
        Export = @('ManagedBy', 'Members')
    }
    O365OrgCustomizationSetting = @{
        Update   = 'State'
        SetError = '*'
        Export   = @('IsSingleInstance', 'State')
    }
    O365OrgSettings = @{
        Get    = '*'
        Update = '*'
        Export = '*'
    }
    O365PeopleSettings = @{
        Get    = @('IsNamePronunciationEnabledInOrganization', 'IsPronounsEnabledInOrganization', 'PhotoUpdateAllowedRoles', 'PhotoUpdateSource', 'PrioritizedProfileSources')
        Update = @('IsNamePronunciationEnabledInOrganization', 'IsPronounsEnabledInOrganization', 'PhotoUpdateAllowedRoles', 'PhotoUpdateSource', 'PrioritizedProfileSources')
        Export = @('IsNamePronunciationEnabledInOrganization', 'IsPronounsEnabledInOrganization', 'PhotoUpdateAllowedRoles', 'PhotoUpdateSource', 'PrioritizedProfileSources')
    }
    O365SearchAndIntelligenceConfigurations = @{
        Get    = '*'
        Update = '*'
        Export = '*'
    }
    ODSettings = @{
        Get    = '*'
        Update = '*'
        Export = '*'
    }
    PlacesBuilding = @{
        Create = '*'
    }
    PlacesDesk = @{
        Present = '*'
        Create  = '*'
        Update  = '*'
        Remove  = '*'
        Export  = @('Building', 'Floor', 'Section')
    }
    PlacesFloor = @{
        Get    = 'Building'
        Create = '*'
        Update = '*'
        Export = 'Building'
    }
    PlacesRoom = @{
        Get    = @('ParentBuilding', 'ParentFloor', 'ParentSection')
        Create = '*'
        Update = '*'
        Export = @('ParentBuilding', 'ParentFloor', 'ParentSection')
    }
    PlacesSection = @{
        Get    = @('Building', 'Floor')
        Create = '*'
        Update = '*'
        Export = @('Building', 'Floor')
    }
    PlacesTenantSettings = @{
        Get    = @('EnableBuildings', 'EnablePlacesWebApp', 'PlacesFinderEnabled', 'SpaceAnalyticsBuildingsList', 'SpaceAnalyticsEnabled', 'WorkplaceWifiNetworkSSIDList')
        Update = '*'
        Export = @('EnableBuildings', 'EnablePlacesWebApp', 'PlacesFinderEnabled', 'SpaceAnalyticsBuildingsList', 'SpaceAnalyticsEnabled', 'WorkplaceWifiNetworkSSIDList')
    }
    PlacesWorkspace = @{
        Get    = @('ParentBuilding', 'ParentFloor', 'ParentSection')
        Create = '*'
        Update = '*'
        Export = @('ParentBuilding', 'ParentFloor', 'ParentSection')
    }
    PlannerBucket = @{
        Update = 'PlanId'
        Export = 'PlanId'
    }
    PlannerPlan = @{
        Get    = 'OwnerGroup'
        Create = '*'
        Update = 'OwnerGroup'
        Export = 'OwnerGroup'
    }
    PlannerTask = @{
        Get    = @('Assignments', 'Categories')
        Create = @('Assignments', 'Categories')
        Update = @('Assignments', 'Categories', 'PlanId')
        Export = @('Assignments', 'Categories', 'PlanId')
    }
    PPAdminDLPPolicy = @{
        Present = '*'
        Create  = @('Environments', 'PolicyName')
        Update  = @('Environments', 'PolicyName')
        Remove  = '*'
        Export  = @('DisplayName', 'Environments', 'FilterType', 'PolicyName')
    }
    PPDLPPolicyConnectorConfigurations = @{
        Present = '*'
        Create  = 'PolicyName'
        Update  = 'PolicyName'
        Export  = @('PolicyName', 'PPTenantId')
    }
    PPPowerAppPolicyUrlPatterns = @{
        Present = '*'
        Create  = 'PolicyName'
        Update  = 'PolicyName'
        Export  = @('PolicyName', 'PPTenantId')
    }
    PPPowerAppsEnvironment = @{
        Present = '*'
        Create  = @('CurrencyName', 'LanguageName', 'ProvisionDatabase')
        Update  = @('CurrencyName', 'LanguageName', 'ProvisionDatabase')
        Remove  = '*'
        Export  = @('CurrencyName', 'DisplayName', 'EnvironmentSKU', 'EnvironmentType', 'LanguageName', 'ProvisionDatabase')
    }
    PPTenantIsolationSettings = @{
        Get    = '*'
        Update = 'Enabled'
        Export = '*'
    }
    PPTenantSettings = @{
        Get         = '*'
        GetError    = '*'
        Export      = '*'
        ExportError = '*'
    }
    SCAdaptiveScope = @{
        Create = '*'
        Update = '*'
        Export = 'AdministrativeUnit'
    }
    SCAppRetentionCompliancePolicy = @{
        Get    = @('AdaptiveScopeLocation', 'ExchangeLocation', 'ExchangeLocationException', 'ModernGroupLocation', 'ModernGroupLocationException')
        Create = '*'
        Update = '*'
        Remove = '*'
        Export = @('AdaptiveScopeLocation', 'ExchangeLocation', 'ExchangeLocationException', 'ModernGroupLocation', 'ModernGroupLocationException')
    }
    SCAppRetentionComplianceRule = @{
        Get    = 'Policy'
        Create = @('Comment', 'ExpirationDateOption', 'Name', 'Policy', 'RetentionComplianceAction', 'RetentionDuration', 'RetentionDurationDisplayHint')
        Update = '*'
        Remove = '*'
        Export = 'Policy'
    }
    SCAuditConfigurationPolicy = @{
        Update   = 'Workload'
        SetError = '*'
    }
    SCAutoSensitivityLabelPolicy = @{
        Get    = @('AddOneDriveLocationException', 'AddSharePointLocationException', 'ExchangeLocation', 'OneDriveLocation', 'OneDriveLocationException', 'RemoveOneDriveLocationException', 'RemoveSharePointLocationException', 'SharePointLocation', 'SharePointLocationException')
        Create = @('AddExchangeLocation', 'AddOneDriveLocation', 'AddOneDriveLocationException', 'AddSharePointLocation', 'AddSharePointLocationException', 'Mode', 'RemoveExchangeLocation', 'RemoveOneDriveLocation', 'RemoveOneDriveLocationException', 'RemoveSharePointLocation', 'RemoveSharePointLocationException')
        Update = @('ExchangeLocation', 'Mode', 'OneDriveLocation', 'OneDriveLocationException', 'SharePointLocation', 'SharePointLocationException')
        Export = @('AddOneDriveLocationException', 'AddSharePointLocationException', 'ExchangeLocation', 'OneDriveLocation', 'OneDriveLocationException', 'RemoveOneDriveLocationException', 'RemoveSharePointLocationException', 'SharePointLocation', 'SharePointLocationException')
    }
    SCAutoSensitivityLabelRule = @{
        Get    = 'Policy'
        Export = @('Policy', 'Workload')
    }
    SCCaseHoldPolicy = @{
        Get    = @('ExchangeLocation', 'PublicFolderLocation', 'SharePointLocation')
        Update = 'Case'
        Export = @('Case', 'ExchangeLocation', 'PublicFolderLocation', 'SharePointLocation')
    }
    SCCaseHoldRule = @{
        Update = 'Policy'
        Export = 'Policy'
    }
    SCComplianceCase = @{
        Create   = 'Status'
        Update   = @('Description', 'Name', 'Status')
        SetError = '*'
    }
    SCComplianceSearchAction = @{
        Present = '*'
        Create  = @('Action', 'ActionScope')
        Update  = @('Action', 'ActionScope')
        Remove  = '*'
        Export  = @('ActionScope', 'EnableDedupe', 'FileTypeExclusionsForUnindexedItems', 'IncludeSharePointDocumentVersions', 'PurgeType', 'RetryOnError')
    }
    SCComplianceTag = @{
        Update = @('IsRecordLabel', 'Regulatory', 'RetentionAction', 'RetentionType')
    }
    SCDeviceConditionalAccessRule = @{
        Present = '*'
        Create  = @('Name', 'TargetGroups')
        Update  = @('Name', 'TargetGroups')
        Remove  = '*'
        Export  = @('Policy', 'TargetGroups')
    }
    SCDeviceConfigurationRule = @{
        Present = '*'
        Create  = 'Name'
        Update  = 'Name'
        Remove  = '*'
        Export  = '*'
    }
    SCDLPCompliancePolicy = @{
        Get     = '*'
        Present = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    SCDLPComplianceRule = @{
        Get     = '*'
        Present = '*'
        Create  = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    SCDLPKeywordDictionary = @{
        Get     = '*'
        Present = '*'
        Create  = 'Keywords'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    SCDLPSensitiveInformationType = @{
        Get     = '*'
        Present = '*'
        Create  = @('FileData', 'Identity', 'Locale')
        Update  = '*'
        Remove  = '*'
        Export  = @('Description', 'FileData', 'Identity', 'Locale', 'Name')
    }
    SCDLPSensitiveInformationTypeRulePackage = @{
        Get    = @('Name', 'XmlFileData')
        Create = @('Identity', 'Name', 'XmlFileData')
        Update = @('Identity', 'Name', 'XmlFileData')
        Export = @('Name', 'XmlFileData')
    }
    SCFilePlanPropertyAuthority = @{
        Present = '*'
        Remove  = '*'
        Export  = 'Name'
    }
    SCFilePlanPropertyCategory = @{
        Present = '*'
        Remove  = '*'
        Export  = 'Name'
    }
    SCFilePlanPropertyDepartment = @{
        Present = '*'
        Remove  = '*'
        Export  = 'Name'
    }
    SCFilePlanPropertyReferenceId = @{
        Present = '*'
        Remove  = '*'
        Export  = 'Name'
    }
    SCFilePlanPropertySubCategory = @{
        Present = '*'
        Remove  = '*'
        Export  = @('Category', 'Name')
    }
    SCInsiderRiskEntityList = @{
        Get    = '*'
        Create = '*'
        Update = '*'
        Export = '*'
    }
    SCInsiderRiskPolicy = @{
        Get    = '*'
        Create = '*'
        Update = '*'
        Remove = '*'
        Export = '*'
    }
    SCLabelPolicy = @{
        Get     = '*'
        Present = '*'
        Absent  = '*'
        Create  = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    SCPolicyConfig = @{
        Get    = '*'
        Update = '*'
        Export = '*'
    }
    SCProtectionAlert = @{
        Create = 'NotificationCulture'
        Update = @('NotificationCulture', 'ThreatType')
    }
    SCRetentionCompliancePolicy = @{
        Get    = '*'
        Create = '*'
        Update = '*'
        Remove = '*'
        Export = '*'
    }
    SCRetentionComplianceRule = @{
        Get      = 'Policy'
        Create   = @('ApplyComplianceTag', 'Comment', 'ContentMatchQuery', 'ExcludedItemClasses', 'ExpirationDateOption', 'Name', 'RetentionComplianceAction', 'RetentionDuration', 'RetentionDurationDisplayHint')
        Update   = @('ApplyComplianceTag', 'Comment', 'ContentMatchQuery', 'ExcludedItemClasses', 'ExpirationDateOption', 'Name', 'Policy', 'PublishComplianceTag', 'RetentionComplianceAction', 'RetentionDuration', 'RetentionDurationDisplayHint')
        SetError = '*'
        Export   = @('Comment', 'ContentMatchQuery', 'ExcludedItemClasses', 'Policy', 'RetentionComplianceAction', 'RetentionDuration', 'RetentionDurationDisplayHint')
    }
    SCRoleGroup = @{
        Update = 'Roles'
    }
    SCRoleGroupMember = @{
        Get     = '*'
        Present = '*'
        Create  = @('Description', 'Members', 'Name')
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    SCSensitivityLabel = @{
        Get    = '*'
        Create = '*'
        Update = '*'
        Remove = '*'
        Export = '*'
    }
    SentinelAlertRule = @{
        Get    = 'Id'
        Absent = '*'
        Create = '*'
        Update = '*'
        Export = '*'
    }
    SentinelSetting = @{
        Get    = @('AnomaliesIsEnabled', 'EntityAnalyticsIsEnabled', 'EyesOnIsEnabled', 'UebaDataSource')
        Update = '*'
        Export = '*'
    }
    SentinelThreatIntelligenceIndicator = @{
        Get    = @('Id', 'KillChainPhases')
        Absent = '*'
        Update = 'Id'
        Export = '*'
    }
    SentinelWatchlist = @{
        Present = '*'
        Create  = 'Name'
        Update  = @('Id', 'Name')
        Export  = '*'
    }
    SHSpaceGroup = @{
        Present = '*'
        Create  = '*'
        Update  = 'SpaceName'
        Remove  = '*'
        Export  = 'SpaceName'
    }
    SHSpaceUser = @{
        Present = '*'
        Create  = 'SpaceName'
        Update  = 'SpaceName'
        Remove  = '*'
        Export  = 'SpaceName'
    }
    SPOAccessControlSettings = @{
        Get    = @('DelegateRestrictedAccessControlManagement', 'DelegateRestrictedContentDiscoverabilityManagement')
        Update = '*'
        Export = @('DelegateRestrictedAccessControlManagement', 'DelegateRestrictedContentDiscoverabilityManagement')
    }
    SPOApp = @{
        Get    = @('Identity', 'Publish')
        Create = @('Identity', 'Publish')
        Update = @('Identity', 'Publish')
        Export = '*'
    }
    SPOHomeSite = @{
        Get = 'Url'
    }
    SPOHubSite = @{
        Get    = @('AllowedToJoin', 'LogoUrl', 'ParentHubSiteUrl')
        Create = '*'
        Update = '*'
        Export = @('AllowedToJoin', 'LogoUrl', 'ParentHubSiteUrl', 'Url')
    }
    SPOOrgAssetsLibrary = @{
        Present = '*'
        Create  = '*'
        Update  = '*'
        Remove  = '*'
        Export  = @('CdnType', 'LibraryUrl', 'ThumbnailUrl')
    }
    SPOPropertyBag = @{
        Create = 'Url'
        Update = 'Url'
    }
    SPORetentionLabelsSettings = @{
        Update   = @('AdvancedRecordVersioningDisabled', 'AllowFilesWithKeepLabelToBeDeletedODB', 'AllowFilesWithKeepLabelToBeDeletedSPO', 'MetadataEditBlockingEnabled')
        SetError = '*'
    }
    SPOSearchManagedProperty = @{
        Get     = '*'
        Present = '*'
        Create  = '*'
        Update  = '*'
        Export  = '*'
    }
    SPOSearchResultSource = @{
        Get     = '*'
        Present = '*'
        Create  = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    SPOSharingSettings = @{
        Get    = @('DefaultLinkPermission', 'MySiteSharingCapability')
        Update = '*'
        Export = @('DefaultLinkPermission', 'MySiteSharingCapability')
    }
    SPOSite = @{
        Get    = @('AuthenticationContextName', 'DisableFlows', 'EnableAutoExpirationVersionTrim', 'ExpireVersionsAfterDays', 'HubUrl', 'MajorVersionLimit', 'RestrictedToRegion', 'StorageMaximumLevel', 'StorageWarningLevel', 'TimeZoneId')
        Create = '*'
        Update = '*'
        Export = @('AuthenticationContextName', 'DisableFlows', 'EnableAutoExpirationVersionTrim', 'ExpireVersionsAfterDays', 'HubUrl', 'MajorVersionLimit', 'RestrictedToRegion', 'StorageMaximumLevel', 'StorageWarningLevel', 'TimeZoneId')
    }
    SPOSiteAuditSettings = @{
        Update = @('AuditFlags', 'Url')
    }
    SPOSiteDesign = @{
        Get    = 'SiteScriptNames'
        Create = '*'
        Update = '*'
        Export = 'SiteScriptNames'
    }
    SPOSiteDesignRights = @{
        Get     = '*'
        Present = '*'
        Create  = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    SPOSiteGroup = @{
        Get    = @('Identity', 'Owner', 'PermissionLevels')
        Create = 'Url'
        Update = 'Url'
        Export = @('Identity', 'Owner', 'PermissionLevels')
    }
    SPOSiteScript = @{
        Get    = 'Identity'
        Create = 'Identity'
        Update = 'Identity'
        Export = 'Identity'
    }
    SPOStorageEntity = @{
        Create = '*'
        Update = @('EntityScope', 'SiteUrl')
        Export = @('EntityScope', 'SiteUrl')
    }
    SPOTenantCdnEnabled = @{
        Get    = 'Enable'
        Absent = '*'
        Remove = '*'
        Export = 'Enable'
    }
    SPOTenantCdnPolicy = @{
        Get    = '*'
        Update = '*'
        Export = '*'
    }
    SPOTenantSettings = @{
        Get    = '*'
        Update = '*'
        Export = '*'
    }
    SPOTheme = @{
        Get     = '*'
        Present = '*'
        Create  = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    SPOUserProfileProperty = @{
        Present  = '*'
        Create   = 'UserName'
        Update   = 'UserName'
        Remove   = '*'
        SetError = '*'
        Export   = 'UserName'
    }
    TeamsApplicationInstance = @{
        Get    = 'ResourceAccountType'
        Create = 'ResourceAccountType'
        Update = '*'
        Remove = '*'
        Export = 'ResourceAccountType'
    }
    TeamsAppPermissionPolicy = @{
        Get    = @('DefaultCatalogApps', 'GlobalCatalogApps', 'PrivateCatalogApps')
        Create = '*'
        Update = '*'
        Remove = '*'
        Export = @('DefaultCatalogApps', 'GlobalCatalogApps', 'PrivateCatalogApps')
    }
    TeamsAppSetupPolicy = @{
        Get    = @('AppPresetList', 'AppPresetMeetingList', 'PinnedAppBarApps', 'PinnedCallingBarApps', 'PinnedMessageBarApps')
        Create = '*'
        Update = '*'
        Remove = '*'
        Export = @('AppPresetList', 'AppPresetMeetingList', 'PinnedAppBarApps', 'PinnedCallingBarApps', 'PinnedMessageBarApps')
    }
    TeamsAutoAttendant = @{
        Get    = @('ApplicationInstances', 'AuthorizedUsers', 'EnableMainlineAttendant', 'EnableVoiceResponse', 'ExclusionScopeGroupIds', 'HideAuthorizedUsers', 'InclusionScopeGroupIds')
        Create = '*'
        Update = '*'
        Export = @('ApplicationInstances', 'AuthorizedUsers', 'EnableMainlineAttendant', 'EnableVoiceResponse', 'ExclusionScopeGroupIds', 'HideAuthorizedUsers', 'InclusionScopeGroupIds')
    }
    TeamsCallQueue = @{
        Get    = @('AuthorizedUsers', 'CallbackEmailNotificationTarget', 'HideAuthorizedUsers', 'MusicOnHoldAudioFileId', 'NoAgentActionTarget', 'OverflowActionTarget', 'TimeoutActionTarget', 'Users', 'WelcomeMusicAudioFileId')
        Create = '*'
        Update = '*'
        Export = @('AuthorizedUsers', 'CallbackEmailNotificationTarget', 'HideAuthorizedUsers', 'MusicOnHoldAudioFileId', 'NoAgentActionTarget', 'OverflowActionTarget', 'TimeoutActionTarget', 'Users', 'WelcomeMusicAudioFileId')
    }
    TeamsChannel = @{
        Get    = 'TeamName'
        Create = @('GroupID', 'NewDisplayName', 'TeamName')
        Update = @('GroupID', 'TeamName')
        Export = @('NewDisplayName', 'TeamName')
    }
    TeamsChannelTab = @{
        Get     = '*'
        Present = '*'
        Absent  = '*'
        Create  = '*'
        Update  = '*'
        Remove  = '*'
        Export  = @('ChannelName', 'TeamId', 'TeamName', 'TeamsApp')
    }
    TeamsDialInConferencingTenantSettings = @{
        Update   = '*'
        SetError = '*'
    }
    TeamsEmergencyCallingPolicy = @{
        Get     = '*'
        Present = '*'
        Absent  = '*'
        Create  = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    TeamsFederationConfiguration = @{
        Get    = @('AllowedDomains', 'AllowedTrialTenantDomains', 'BlockedDomains')
        Export = @('AllowedDomains', 'AllowedTrialTenantDomains', 'BlockedDomains')
    }
    TeamsFilesPolicy = @{
        Create = '*'
        Update = '*'
    }
    TeamsGroupPolicyAssignment = @{
        Get     = 'GroupId'
        Present = '*'
        Create  = '*'
        Update  = '*'
        Export  = @('GroupDisplayName', 'GroupId', 'PolicyName', 'PolicyType', 'Priority')
    }
    TeamsGuestCallingConfiguration = @{
        Update   = 'AllowPrivateCalling'
        SetError = '*'
    }
    TeamsInboundBlockedNumberPattern = @{
        Create = '*'
        Update = '*'
    }
    TeamsM365App = @{
        Get         = @('AssignmentType', 'Groups', 'Users')
        Update      = @('AssignmentType', 'Groups', 'Users')
        Export      = @('AssignmentType', 'Groups', 'Users')
        ExportError = '*'
    }
    TeamsMeetingBroadcastConfiguration = @{
        Get    = 'SdnProviderName'
        Export = @('SdnApiToken', 'SdnProviderName')
    }
    TeamsMeetingPolicy = @{
        Create = '*'
        Update = '*'
    }
    TeamsMessagingConfiguration = @{
        Get    = 'FileTypeBlockList'
        Export = 'FileTypeBlockList'
    }
    TeamsMessagingPolicy = @{
        Create = '*'
        Update = '*'
    }
    TeamsOnlineSchedule = @{
        Get    = 'Complement'
        Create = 'Type'
        Export = 'Complement'
    }
    TeamsOnlineVoicemailUserSettings = @{
        Export = 'Identity'
    }
    TeamsOnlineVoiceUser = @{
        Get    = 'TelephoneNumber'
        Create = '*'
        Export = @('Identity', 'TelephoneNumber')
    }
    TeamsPstnUsage = @{
        Update   = 'Usage'
        SetError = '*'
    }
    TeamsTeam = @{
        Get    = 'Owner'
        Create = 'GroupID'
        Update = 'Owner'
        Export = 'Owner'
    }
    TeamsTemplatesPolicy = @{
        Get    = 'HiddenTemplates'
        Export = 'HiddenTemplates'
    }
    TeamsUpdateManagementPolicy = @{
        Get     = '*'
        Present = '*'
        Create  = '*'
        Update  = '*'
        Remove  = '*'
        Export  = '*'
    }
    TeamsUpgradePolicy = @{
        Get    = 'Users'
        Update = 'MigrateMeetingsToTeams'
        Export = @('MigrateMeetingsToTeams', 'Users')
    }
    TeamsUser = @{
        Present  = '*'
        GetError = '*'
        Create   = 'TeamName'
        Update   = 'TeamName'
        Remove   = '*'
        Export   = 'TeamName'
    }
    TeamsUserCallingSettings = @{
        Update   = '*'
        Remove   = '*'
        SetError = '*'
        Export   = 'Identity'
    }
    TeamsUserPolicyAssignment = @{
        Get      = '*'
        Update   = '*'
        SetError = '*'
        Export   = '*'
    }
    VivaEngagementRoleMember = @{
        Get    = '*'
        Update = '*'
        Export = @('Members', 'Role')
    }
}
