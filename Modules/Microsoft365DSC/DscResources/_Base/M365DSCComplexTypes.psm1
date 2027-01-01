class MSFT_AADCrossTenantAccessPolicyAppServiceConnectSetting
{
    [DscProperty()]
    [System.ComponentModel.Description('Defines the target applications that are allowed for inbound app service connect across tenant boundaries.')]
    [MSFT_AADCrossTenantAccessPolicyTargetConfiguration] $Applications
}

class MSFT_AADCrossTenantAccessPolicyAutomaticUserConsentSettings
{
    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether you want to automatically trust Inbound invitations.')]
    [System.Nullable[System.Boolean]] $InboundAllowed

    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether you want to automatically trust Outbound invitations.')]
    [System.Nullable[System.Boolean]] $OutboundAllowed
}

class MSFT_AADCrossTenantAccessPolicyB2BSetting
{
    [DscProperty()]
    [System.ComponentModel.Description('The list of applications targeted with your cross-tenant access policy.')]
    [MSFT_AADCrossTenantAccessPolicyTargetConfiguration] $Applications

    [DscProperty()]
    [System.ComponentModel.Description('The list of users and groups targeted with your cross-tenant access policy.')]
    [MSFT_AADCrossTenantAccessPolicyTargetConfiguration] $UsersAndGroups
}

class MSFT_AADCrossTenantAccessPolicyInboundTrust
{
    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether compliant devices from external Azure AD organizations are trusted.')]
    [System.Nullable[System.Boolean]] $IsCompliantDeviceAccepted

    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether hybrid Azure AD joined devices from external Azure AD organizations are trusted.')]
    [System.Nullable[System.Boolean]] $IsHybridAzureADJoinedDeviceAccepted

    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether MFA from external Azure AD organizations is trusted.')]
    [System.Nullable[System.Boolean]] $IsMfaAccepted
}

class MSFT_AADCrossTenantAccessPolicyM365CollaborationInboundSetting
{
    [DscProperty()]
    [System.ComponentModel.Description('Defines the target users from other organizations who are allowed inbound Microsoft 365 collaboration with your organization.')]
    [MSFT_AADCrossTenantAccessPolicyTargetConfiguration] $Users
}

class MSFT_AADCrossTenantAccessPolicyM365CollaborationOutboundSetting
{
    [DscProperty()]
    [System.ComponentModel.Description('Defines the target users and groups in your organization who are allowed outbound Microsoft 365 collaboration with external organizations.')]
    [MSFT_AADCrossTenantAccessPolicyTargetConfiguration] $UsersAndGroups
}

class MSFT_AADCrossTenantAccessPolicyTarget
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Defines the target for cross-tenant access policy settings and can have one of the following values: The unique identifier of the user, group, or application, AllUsers, AllApplications - Refers to any Microsoft cloud application, Office365 - Includes the applications mentioned as part of the Office 365 suite.')]
    [System.String] $Target

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The type of resource that you want to target. The possible values are: user, group, application, unknownFutureValue.')]
    [ValidateSet('user', 'group', 'application', 'unknownFutureValue')]
    [System.String] $TargetType
}

class MSFT_AADCrossTenantAccessPolicyTargetConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Defines whether access is allowed or blocked. The possible values are: allowed, blocked, unknownFutureValue.')]
    [ValidateSet('allowed', 'blocked', 'unknownFutureValue')]
    [System.String] $AccessType

    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether to target users, groups, or applications with this rule.')]
    [MSFT_AADCrossTenantAccessPolicyTarget[]] $Targets
}

class MSFT_AADCrossTenantAccessPolicyTenantRestrictions
{
    [DscProperty()]
    [System.ComponentModel.Description('The list of applications targeted with your cross-tenant access policy.')]
    [MSFT_AADCrossTenantAccessPolicyTargetConfiguration] $Applications

    [DscProperty()]
    [System.ComponentModel.Description('Defines the rule for filtering devices and whether devices satisfying the rule should be allowed or blocked. This property isn''t supported on the server side yet.')]
    [MSFT_AADDevicesFilter] $Devices

    [DscProperty()]
    [System.ComponentModel.Description('The list of users and groups targeted with your cross-tenant access policy.')]
    [MSFT_AADCrossTenantAccessPolicyTargetConfiguration] $UsersAndGroups
}

class MSFT_AADDevicesFilter
{
    [DscProperty()]
    [System.ComponentModel.Description('Determines whether devices that satisfy the rule should be allowed or blocked. The possible values are: allowed, blocked.')]
    [ValidateSet('allowed', 'blocked')]
    [System.String] $Mode

    [DscProperty()]
    [System.ComponentModel.Description('Defines the rule to filter the devices. For example, ''device.deviceAttribute2 -eq ''PrivilegedAccessWorkstation''.')]
    [System.String] $Rule
}

class MSFT_AADRoleManagementPolicyApprovalRule
{
    [DscProperty()]
    [System.ComponentModel.Description('Settings for approval requirements.')]
    [MSFT_AADRoleManagementPolicyApprovalSettings] $setting
}

class MSFT_AADRoleManagementPolicyApprovalSettings
{
    [DscProperty()]
    [System.ComponentModel.Description('One of SingleStage, Serial, Parallel, NoApproval (default). NoApproval is used when isApprovalRequired is false.')]
    [System.String] $approvalMode

    [DscProperty()]
    [System.ComponentModel.Description('If approval is required, the one or two elements of this collection define each of the stages of approval. An empty array if no approval is required.')]
    [MSFT_AADRoleManagementPolicyApprovalStage[]] $approvalStages

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether approval is required for requests in this policy.')]
    [System.Nullable[System.Boolean]] $isApprovalRequired

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether approval is required for a user to extend their assignment.')]
    [System.Nullable[System.Boolean]] $isApprovalRequiredForExtension

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the requestor is required to supply a justification in their request.')]
    [System.Nullable[System.Boolean]] $isRequestorJustificationRequired
}

class MSFT_AADRoleManagementPolicyApprovalStage
{
    [DscProperty()]
    [System.ComponentModel.Description('The number of days that a request can be pending a response before it is automatically denied.')]
    [System.Nullable[System.UInt32]] $approvalStageTimeOutInDays

    [DscProperty()]
    [System.ComponentModel.Description('The time a request can be pending a response from a primary approver before it can be escalated to the escalation approvers.')]
    [System.Nullable[System.UInt32]] $escalationTimeInMinutes

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the approver must provide justification for their reponse.')]
    [System.Nullable[System.Boolean]] $isApproverJustificationRequired

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether escalation if enabled.')]
    [System.Nullable[System.Boolean]] $isEscalationEnabled

    [DscProperty()]
    [System.ComponentModel.Description('The escalation approvers for this stage when the primary approvers don''t respond.')]
    [MSFT_AADRoleManagementPolicySubjectSet[]] $escalationApprovers

    [DscProperty()]
    [System.ComponentModel.Description('The primary approvers of this stage.')]
    [MSFT_AADRoleManagementPolicySubjectSet[]] $primaryApprovers
}

class MSFT_AADRoleManagementPolicyAuthenticationContextRule
{
    [DscProperty()]
    [System.ComponentModel.Description('Indicates if the authentication context rule is enabled.')]
    [System.Nullable[System.Boolean]] $isEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Claim value associated with the rule.')]
    [System.String] $claimValue
}

class MSFT_AADRoleManagementPolicyEnablementRule
{
    [DscProperty()]
    [System.ComponentModel.Description('List of enabled rules.')]
    [System.String[]] $enabledRules
}

class MSFT_AADRoleManagementPolicyExpirationRule
{
    [DscProperty()]
    [System.ComponentModel.Description('Specifies if expiration is required.')]
    [System.Nullable[System.Boolean]] $isExpirationRequired

    [DscProperty()]
    [System.ComponentModel.Description('The maximum duration for the expiration.')]
    [System.String] $maximumDuration
}

class MSFT_AADRoleManagementPolicyNotificationRule
{
    [DscProperty()]
    [System.ComponentModel.Description('Notification type for the rule.')]
    [System.String] $notificationType

    [DscProperty()]
    [System.ComponentModel.Description('Type of the recipient for the notification.')]
    [System.String] $recipientType

    [DscProperty()]
    [System.ComponentModel.Description('Level of the notification.')]
    [System.String] $notificationLevel

    [DscProperty()]
    [System.ComponentModel.Description('Indicates if default recipients are enabled.')]
    [System.Nullable[System.Boolean]] $isDefaultRecipientsEnabled

    [DscProperty()]
    [System.ComponentModel.Description('List of notification recipients.')]
    [System.String[]] $notificationRecipients
}

class MSFT_AADRoleManagementPolicySubjectSet
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The type of the subject set.')]
    [System.String] $odataType

    [DscProperty()]
    [System.ComponentModel.Description('The user principal name of the user or the display name of the group. An object identifier is accepted as well.')]
    [System.String] $id
}

class MSFT_appListItem
{
    [DscProperty()]
    [System.ComponentModel.Description('The application name.')]
    [System.String] $name

    [DscProperty()]
    [System.ComponentModel.Description('The publisher of the application.')]
    [System.String] $publisher

    [DscProperty()]
    [System.ComponentModel.Description('The Store URL of the application.')]
    [System.String] $appStoreUrl

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The application or bundle identifier of the application.')]
    [System.String] $appId
}

class MSFT_AzureDiagnosticSettingsCategory
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name of the category.')]
    [System.String] $Category

    [DscProperty()]
    [System.ComponentModel.Description('Is the log category enabled or not.')]
    [System.Nullable[System.Boolean]] $enabled
}

class MSFT_AzurePolicyResourceSelector
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The name of the resource selector.')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('The list of the selector expressions.')]
    [MSFT_AzurePolicySelector[]] $Selectors
}

class MSFT_AzurePolicySelector
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The selector kind.')]
    [ValidateSet('policyDefinitionReferenceId', 'resourceLocation', 'resourceType', 'resourceWithoutLocation')]
    [System.String] $Kind

    [DscProperty()]
    [System.ComponentModel.Description('The list of values to filter in.')]
    [System.String[]] $In

    [DscProperty()]
    [System.ComponentModel.Description('The list of values to filter out.')]
    [System.String[]] $NotIn
}

class MSFT_customData
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Key for the custom data entry.')]
    [System.String] $key

    [DscProperty()]
    [System.ComponentModel.Description('Value for the custom data entry.')]
    [System.String] $value
}

class MSFT_customKeyValueData
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name for the custom data entry.')]
    [System.String] $name

    [DscProperty()]
    [System.ComponentModel.Description('Value for the custom data entry.')]
    [System.String] $value
}

class MSFT_DeviceManagementApplicabilityRuleDeviceMode
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name for object')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('Applicability rule for device mode')]
    [ValidateSet('standardConfiguration', 'sModeConfiguration')]
    [System.String] $DeviceMode

    [DscProperty()]
    [System.ComponentModel.Description('Applicability Rule type')]
    [ValidateSet('include', 'exclude')]
    [System.String] $RuleType
}

class MSFT_DeviceManagementApplicabilityRuleOsEdition
{
    [DscProperty()]
    [System.ComponentModel.Description('Name for object')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('Applicability rule OS edition type')]
    [System.String[]] $OsEditionTypes

    [DscProperty()]
    [System.ComponentModel.Description('Applicability Rule type')]
    [ValidateSet('include', 'exclude')]
    [System.String] $RuleType
}

class MSFT_DeviceManagementApplicabilityRuleOsVersion
{
    [DscProperty()]
    [System.ComponentModel.Description('Name for object')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('Min OS version for Applicability Rule')]
    [System.String] $MinOSVersion

    [DscProperty()]
    [System.ComponentModel.Description('Max OS version for Applicability Rule')]
    [System.String] $MaxOSVersion

    [DscProperty()]
    [System.ComponentModel.Description('Applicability Rule type')]
    [ValidateSet('include', 'exclude')]
    [System.String] $RuleType
}

class MSFT_DeviceManagementConfigurationPolicyAssignments
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The type of the target assignment.')]
    [ValidateSet('#microsoft.graph.cloudPcManagementGroupAssignmentTarget', '#microsoft.graph.groupAssignmentTarget', '#microsoft.graph.allLicensedUsersAssignmentTarget', '#microsoft.graph.allDevicesAssignmentTarget', '#microsoft.graph.exclusionGroupAssignmentTarget', '#microsoft.graph.configurationManagerCollectionAssignmentTarget')]
    [System.String] $dataType

    [DscProperty()]
    [System.ComponentModel.Description('The type of filter of the target assignment i.e. Exclude or Include. Possible values are:none, include, exclude.')]
    [ValidateSet('none', 'include', 'exclude')]
    [System.String] $deviceAndAppManagementAssignmentFilterType

    [DscProperty()]
    [System.ComponentModel.Description('The Id of the filter for the target assignment.')]
    [System.String] $deviceAndAppManagementAssignmentFilterId

    [DscProperty()]
    [System.ComponentModel.Description('The display name of the filter for the target assignment.')]
    [System.String] $deviceAndAppManagementAssignmentFilterDisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The group Id that is the target of the assignment.')]
    [System.String] $groupId

    [DscProperty()]
    [System.ComponentModel.Description('The group Display Name that is the target of the assignment.')]
    [System.String] $groupDisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The collection Id that is the target of the assignment.(ConfigMgr)')]
    [System.String] $collectionId
}

class MSFT_DeviceManagementMimeContent
{
    [DscProperty()]
    [System.ComponentModel.Description('Indicates the type of content mime.')]
    [System.String] $Type

    [DscProperty()]
    [System.ComponentModel.Description('The Base64 encoded string content.')]
    [System.String] $Value
}

class MSFT_DeviceManagementMobileAppAssignment
{
    [DscProperty()]
    [System.ComponentModel.Description('The type of the target assignment.')]
    [ValidateSet('#microsoft.graph.groupAssignmentTarget', '#microsoft.graph.allLicensedUsersAssignmentTarget', '#microsoft.graph.allDevicesAssignmentTarget', '#microsoft.graph.exclusionGroupAssignmentTarget', '#microsoft.graph.mobileAppAssignment')]
    [System.String] $dataType

    [DscProperty()]
    [System.ComponentModel.Description('The Id of the filter for the target assignment.')]
    [System.String] $deviceAndAppManagementAssignmentFilterId

    [DscProperty()]
    [System.ComponentModel.Description('The display name of the filter for the target assignment.')]
    [System.String] $deviceAndAppManagementAssignmentFilterDisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The type of filter of the target assignment i.e. Exclude or Include. Possible values are: none, include, exclude.')]
    [ValidateSet('none', 'include', 'exclude')]
    [System.String] $deviceAndAppManagementAssignmentFilterType

    [DscProperty()]
    [System.ComponentModel.Description('The group Id that is the target of the assignment.')]
    [System.String] $groupId

    [DscProperty()]
    [System.ComponentModel.Description('The group Display Name that is the target of the assignment.')]
    [System.String] $groupDisplayName

    [DscProperty()]
    [System.ComponentModel.Description('Possible values for the install intent chosen by the admin.')]
    [ValidateSet('available', 'required', 'uninstall', 'availableWithoutEnrollment')]
    [System.String] $intent
}

class MSFT_DeviceManagementMobileAppAssignmentSettings
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The odata type of the assignment type.')]
    [ValidateSet('#microsoft.graph.androidManagedStoreAppAssignmentSettings', '#microsoft.graph.iosStoreAppAssignmentSettings', '#microsoft.graph.iosLobAppAssignmentSettings', '#microsoft.graph.macOsLobAppAssignmentSettings', '#microsoft.graph.win32CatalogAppAssignmentSettings', '#microsoft.graph.win32LobAppAssignmentSettings', '#microsoft.graph.winGetAppAssignmentSettings', '#microsoft.graph.windowsAutoUpdateCatalogAppAssignmentSettings', '#microsoft.graph.windowsUniversalAppXAppAssignmentSettings')]
    [System.String] $odataType
}

class MSFT_DeviceManagementMobileAppCategory
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The name of the app category.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for an entity. Read-only.')]
    [System.String] $Id
}

class MSFT_DeviceManagementNotificationMessageTemplate
{
    [DscProperty()]
    [System.ComponentModel.Description('If this is the default message template.')]
    [System.Nullable[System.Boolean]] $IsDefault

    [DscProperty()]
    [System.ComponentModel.Description('The locale of the message template.')]
    [ValidateSet('ar-sa', 'bg-bg', 'cs-cz', 'da-dk', 'de-de', 'el-gr', 'en-gb', 'en-us', 'es-es', 'es-mx', 'et-ee', 'fi-fi', 'fr-ca', 'fr-fr', 'he-il', 'hr-hr', 'hu-hu', 'it-it', 'ja-jp', 'ko-kr', 'lt-lt', 'lv-lv', 'nb-no', 'nl-nl', 'pl-pl', 'pt-br', 'pt-pt', 'ro-ro', 'sk-sk', 'sl-si', 'ru-ru', 'sr-Latn-rs', 'sv-se', 'th-th', 'tr-tr', 'uk-ua', 'zh-cn', 'zh-tw')]
    [System.String] $Locale

    [DscProperty()]
    [System.ComponentModel.Description('The body of the message template')]
    [System.String] $MessageTemplate

    [DscProperty()]
    [System.ComponentModel.Description('The subject of the message template.')]
    [System.String] $Subject
}

class MSFT_M365CapabilityBase
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The name or identifier of the capability. Key.')]
    [ValidateSet('anonymousCalendarSharingFreeBusyDetail', 'anonymousCalendarSharingFreeBusyReviewer', 'anonymousCalendarSharingFreeBusySimple', 'crossTenantCalendarAvailabilityBasic', 'crossTenantCalendarAvailabilityLimitedDetails', 'crossTenantCalendarSharingFreeBusyDetail', 'crossTenantCalendarSharingFreeBusyReviewer', 'crossTenantCalendarSharingFreeBusySimple', 'crossTenantMailTipsAll', 'crossTenantMailTipsLimited', 'crossTenantMigration', 'crossTenantOpenProfileCard', 'crossTenantPlacesDeskBooking', 'crossTenantPlacesRoomBooking')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('The inbound access settings for the capability.')]
    [MSFT_M365CapabilityInboundAccess] $InboundAccess
}

class MSFT_M365CapabilityInboundAccess
{
    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether this capability should be allowed or blocked for inbound access.')]
    [System.Nullable[System.Boolean]] $IsAllowed

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the included and excluded resource scopes for the capability.')]
    [MSFT_M365CapabilityResourceScopes] $ResourceScopes
}

class MSFT_M365CapabilityResourceScope
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The ID of the resource to modify. The value is either All, to apply the capability to all resources of the type specified by resourceType (all users or all groups), or the name or GUID of a specific user or group.')]
    [System.String] $ResourceIdentifier

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The type of resource. The possible values are: none, group, user.')]
    [ValidateSet('none', 'group', 'user')]
    [System.String] $ResourceType
}

class MSFT_M365CapabilityResourceScopes
{
    [DscProperty()]
    [System.ComponentModel.Description('Resources to include in the scope.')]
    [MSFT_M365CapabilityResourceScope[]] $Included

    [DscProperty()]
    [System.ComponentModel.Description('Resources to exclude from the scope. If a resource appears in both included and excluded, the excluded property takes precedence.')]
    [MSFT_M365CapabilityResourceScope[]] $Excluded
}

class MSFT_MicrosoftGraphaccessPackageAnswerChoice
{
    [DscProperty()]
    [System.ComponentModel.Description('The actual value of the selected choice. This is typically a string value which is understandable by applications. Required.')]
    [System.String] $ActualValue

    [DscProperty()]
    [System.ComponentModel.Description('The localized display values shown to the requestor and approvers. Required.')]
    [MSFT_MicrosoftGraphaccessPackageLocalizedContent] $displayValue
}

class MSFT_MicrosoftGraphaccessPackageLocalizedContent
{
    [DscProperty()]
    [System.ComponentModel.Description('The fallback string, which is used when a requested localization is not available. Required.')]
    [System.String] $DefaultText

    [DscProperty()]
    [System.ComponentModel.Description('Content represented in a format for a specific locale.')]
    [MSFT_MicrosoftGraphaccessPackageLocalizedText[]] $LocalizedTexts
}

class MSFT_MicrosoftGraphaccessPackageLocalizedText
{
    [DscProperty()]
    [System.ComponentModel.Description('The text in the specific language. Required.')]
    [System.String] $Text

    [DscProperty()]
    [System.ComponentModel.Description('The ISO code for the intended language. Required.')]
    [System.String] $LanguageCode
}

class MSFT_MicrosoftGraphAndroidDeviceOwnerSilentCertificateAccess
{
    [DscProperty()]
    [System.ComponentModel.Description('Package ID that has the pre-granted access to the certificate.')]
    [System.String] $PackageId
}

class MSFT_MicrosoftGraphapplistitem
{
    [DscProperty()]
    [System.ComponentModel.Description('odatatype of the item.')]
    [ValidateSet('#microsoft.graph.appleAppListItem')]
    [System.String] $odataType

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Kiosk mode managed app id')]
    [System.String] $appId

    [DscProperty()]
    [System.ComponentModel.Description('Define the app store URL.')]
    [System.String] $appStoreUrl

    [DscProperty()]
    [System.ComponentModel.Description('Define the name of the app.')]
    [System.String] $name

    [DscProperty()]
    [System.ComponentModel.Description('Define the publisher of the app.')]
    [System.String] $publisher
}

class MSFT_MicrosoftGraphAppManagementPolicyActorExemptions
{
    [DscProperty()]
    [System.ComponentModel.Description('The collection of customSecurityAttributeExemption to exempt from the policy enforcement. Limit of 5.')]
    [MSFT_MicrosoftGraphCustomSecurityAttributeStringValueExemption[]] $CustomSecurityAttributes
}

class MSFT_MicrosoftGraphAudienceRestriction
{
    [DscProperty()]
    [System.ComponentModel.Description('Collection of custom security attribute exemptions. If an actor user or service principal has the custom security attribute defined in this section, they''re exempted from the restriction. This means that calls the user or service principal makes to create or update apps are exempt from this policy enforcement.')]
    [MSFT_MicrosoftGraphAppManagementPolicyActorExemptions] $ExcludeActors

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the date from which the policy restriction applies to newly created applications. For existing applications, the enforcement date can be retroactively applied.')]
    [System.String] $RestrictForAppsCreatedAfterDateTime

    [DscProperty()]
    [System.ComponentModel.Description('String value that indicates if the restriction is evaluated. The possible values are: enabled, disabled, audit. If enabled, the restriction is evaluated and enforced. If disabled, the restriction isn''t evaluated or enforced. If audit, the restriction is evaluated but not enforced.')]
    [ValidateSet('enabled', 'disabled', 'audit')]
    [System.String] $State
}

class MSFT_MicrosoftGraphAudiencesConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Setting to allow or disallow creation of apps with multitenant signInAudience.')]
    [MSFT_MicrosoftGraphAudienceRestriction] $AzureAdMultipleOrgs

    [DscProperty()]
    [System.ComponentModel.Description('Setting to allow or disallow creation of apps with personal Microsoft account signInAudience.')]
    [MSFT_MicrosoftGraphAudienceRestriction] $PersonalMicrosoftAccount
}

class MSFT_MicrosoftGraphCustomSecurityAttributeStringValueExemption
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The type of the entity.')]
    [ValidateSet('#microsoft.graph.customSecurityAttributeStringValueExemption')]
    [System.String] $odataType

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Unique identifier with combination of the custom security attribute set name and attribute name (AttributeSetName_AttributeName).')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('The possible values are: equals. If equals, the customSecurityAttributeExemption value is compared to match the custom security attribute value for the exemption to be applied. The comparison is case sensitive.')]
    [ValidateSet('equals')]
    [System.String] $Operator

    [DscProperty()]
    [System.ComponentModel.Description('Value representing custom security attribute value to compare against while evaluating the exemption.')]
    [System.String] $Value
}

class MSFT_MicrosoftGraphcustomSubjectAlternativeName
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Custom SAN Name')]
    [System.String] $Name

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Custom SAN Type. Possible values are: none, emailAddress, userPrincipalName, customAzureADAttribute, domainNameService, universalResourceIdentifier.')]
    [ValidateSet('none', 'emailAddress', 'userPrincipalName', 'customAzureADAttribute', 'domainNameService', 'universalResourceIdentifier')]
    [System.String] $SanType
}

class MSFT_MicrosoftGraphdefenderDetectedMalwareActions
{
    [DscProperty()]
    [System.ComponentModel.Description('Indicates a Defender action to take for high severity Malware threat detected. Possible values are: deviceDefault, clean, quarantine, remove, allow, userDefined, block.')]
    [ValidateSet('deviceDefault', 'clean', 'quarantine', 'remove', 'allow', 'userDefined', 'block')]
    [System.String] $HighSeverity

    [DscProperty()]
    [System.ComponentModel.Description('Indicates a Defender action to take for low severity Malware threat detected. Possible values are: deviceDefault, clean, quarantine, remove, allow, userDefined, block.')]
    [ValidateSet('deviceDefault', 'clean', 'quarantine', 'remove', 'allow', 'userDefined', 'block')]
    [System.String] $LowSeverity

    [DscProperty()]
    [System.ComponentModel.Description('Indicates a Defender action to take for moderate severity Malware threat detected. Possible values are: deviceDefault, clean, quarantine, remove, allow, userDefined, block.')]
    [ValidateSet('deviceDefault', 'clean', 'quarantine', 'remove', 'allow', 'userDefined', 'block')]
    [System.String] $ModerateSeverity

    [DscProperty()]
    [System.ComponentModel.Description('Indicates a Defender action to take for severe severity Malware threat detected. Possible values are: deviceDefault, clean, quarantine, remove, allow, userDefined, block.')]
    [ValidateSet('deviceDefault', 'clean', 'quarantine', 'remove', 'allow', 'userDefined', 'block')]
    [System.String] $SevereSeverity
}

class MSFT_MicrosoftGraphDeviceCompliancePolicyScript
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Device compliance script name.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('Rules content of the custom settings.')]
    [System.String] $RulesContent
}

class MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue
{
    [DscProperty()]
    [System.ComponentModel.Description('Child settings.')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance[]] $Children

    [DscProperty()]
    [System.ComponentModel.Description('Choice setting value: an OptionDefinition ItemId.')]
    [System.String] $Value

    [DscProperty()]
    [System.ComponentModel.Description('Setting value template reference')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationSettingValueTemplateReference] $SettingValueTemplateReference

    [DscProperty()]
    [System.ComponentModel.Description('The type of the entity.')]
    [ValidateSet('#microsoft.graph.deviceManagementConfigurationChoiceSettingValue', '#microsoft.graph.deviceManagementConfigurationGroupSettingValue', '#microsoft.graph.deviceManagementConfigurationSimpleSettingValue')]
    [System.String] $odataType
}

class MSFT_MicrosoftGraphDeviceManagementConfigurationGroupSettingValue
{
    [DscProperty()]
    [System.ComponentModel.Description('Collection of child setting instances contained within this GroupSetting')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance[]] $Children

    [DscProperty()]
    [System.ComponentModel.Description('Setting value template reference')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationSettingValueTemplateReference] $SettingValueTemplateReference

    [DscProperty()]
    [System.ComponentModel.Description('Choice setting value: an OptionDefinition ItemId.')]
    [System.String] $Value

    [DscProperty()]
    [System.ComponentModel.Description('The type of the entity.')]
    [ValidateSet('#microsoft.graph.deviceManagementConfigurationChoiceSettingValue', '#microsoft.graph.deviceManagementConfigurationGroupSettingValue', '#microsoft.graph.deviceManagementConfigurationSimpleSettingValue')]
    [System.String] $odataType
}

class MSFT_MicrosoftGraphdeviceManagementConfigurationSetting
{
    [DscProperty()]
    [System.ComponentModel.Description('Setting Instance')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance] $SettingInstance

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for an entity. Read-only.')]
    [System.String] $Id
}

class MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance
{
    [DscProperty()]
    [System.ComponentModel.Description('Setting Definition Id')]
    [System.String] $SettingDefinitionId

    [DscProperty()]
    [System.ComponentModel.Description('Setting Instance Template Reference')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstanceTemplateReference] $SettingInstanceTemplateReference

    [DscProperty()]
    [System.ComponentModel.Description('Choice setting collection value')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue[]] $ChoiceSettingCollectionValue

    [DscProperty()]
    [System.ComponentModel.Description('Choice setting value')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue] $ChoiceSettingValue

    [DscProperty()]
    [System.ComponentModel.Description('A collection of GroupSetting values')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationGroupSettingValue[]] $GroupSettingCollectionValue

    [DscProperty()]
    [System.ComponentModel.Description('GroupSetting value')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationGroupSettingValue] $GroupSettingValue

    [DscProperty()]
    [System.ComponentModel.Description('Simple setting collection instance value')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationSimpleSettingValue[]] $SimpleSettingCollectionValue

    [DscProperty()]
    [System.ComponentModel.Description('Simple setting instance value')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationSimpleSettingValue] $SimpleSettingValue

    [DscProperty()]
    [System.ComponentModel.Description('The type of the entity.')]
    [ValidateSet('#microsoft.graph.deviceManagementConfigurationChoiceSettingCollectionInstance', '#microsoft.graph.deviceManagementConfigurationChoiceSettingInstance', '#microsoft.graph.deviceManagementConfigurationGroupSettingCollectionInstance', '#microsoft.graph.deviceManagementConfigurationGroupSettingInstance', '#microsoft.graph.deviceManagementConfigurationSettingGroupCollectionInstance', '#microsoft.graph.deviceManagementConfigurationSettingGroupInstance', '#microsoft.graph.deviceManagementConfigurationSimpleSettingCollectionInstance', '#microsoft.graph.deviceManagementConfigurationSimpleSettingInstance')]
    [System.String] $odataType
}

class MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstanceTemplateReference
{
    [DscProperty()]
    [System.ComponentModel.Description('Setting instance template id')]
    [System.String] $SettingInstanceTemplateId
}

class MSFT_MicrosoftGraphDeviceManagementConfigurationSettingValueTemplateReference
{
    [DscProperty()]
    [System.ComponentModel.Description('Setting value template id')]
    [System.String] $settingValueTemplateId

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether to update policy setting value to match template setting default value')]
    [System.Nullable[System.Boolean]] $useTemplateDefault
}

class MSFT_MicrosoftGraphDeviceManagementConfigurationSimpleSettingValue
{
    [DscProperty()]
    [System.ComponentModel.Description('Value of the integer setting.')]
    [System.Nullable[System.UInt32]] $IntValue

    [DscProperty()]
    [System.ComponentModel.Description('Value of the string setting.')]
    [System.String] $StringValue

    [DscProperty()]
    [System.ComponentModel.Description('Gets or sets a value indicating the encryption state of the Value property. Possible values are: invalid, notEncrypted, encryptedValueToken.')]
    [ValidateSet('invalid', 'notEncrypted', 'encryptedValueToken')]
    [System.String] $ValueState

    [DscProperty()]
    [System.ComponentModel.Description('The type of the entity.')]
    [ValidateSet('#microsoft.graph.deviceManagementConfigurationIntegerSettingValue', '#microsoft.graph.deviceManagementConfigurationStringSettingValue', '#microsoft.graph.deviceManagementConfigurationSecretSettingValue')]
    [System.String] $odataType

    [DscProperty()]
    [System.ComponentModel.Description('Setting value template reference')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationSettingValueTemplateReference] $SettingValueTemplateReference

    [DscProperty()]
    [System.ComponentModel.Description('Child settings.')]
    [MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance[]] $Children
}

class MSFT_MicrosoftGraphExpirationPattern
{
    [DscProperty()]
    [System.ComponentModel.Description('The requestor''s desired duration of access represented in ISO 8601 format for durations. For example, PT3H refers to three hours.  If specified in a request, endDateTime should not be present and the type property should be set to afterDuration.')]
    [System.String] $Duration

    [DscProperty()]
    [System.ComponentModel.Description('Timestamp of date and time information using ISO 8601 format and is always in UTC time. For example, midnight UTC on Jan 1, 2014 is 2014-01-01T00:00:00Z.')]
    [System.String] $EndDateTime

    [DscProperty()]
    [System.ComponentModel.Description('The requestor''s desired expiration pattern type. The possible values are: notSpecified, noExpiration, afterDateTime, afterDuration.')]
    [ValidateSet('notSpecified', 'noExpiration', 'afterDateTime', 'afterDuration')]
    [System.String] $Type
}

class MSFT_MicrosoftGraphextendedKeyUsage
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Extended Key Usage Name')]
    [System.String] $Name

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Extended Key Usage Object Identifier')]
    [System.String] $ObjectIdentifier
}

class MSFT_MicrosoftGraphForeignServicePrincipalCredentialAdditionRestriction
{
    [DscProperty()]
    [System.ComponentModel.Description('Custom security attribute conditions that exempt calling users or service principals from this restriction when they add credentials to a target service principal. Exemptions apply only to the restriction instance that declares them.')]
    [MSFT_MicrosoftGraphAppManagementPolicyActorExemptions] $ExcludeActors

    [DscProperty()]
    [System.ComponentModel.Description('If set, applies the restriction only to service principals created after this timestamp in the tenant that contains them. A null value applies the restriction to all otherwise-in-scope service principals, regardless of creation time.')]
    [System.String] $RestrictForServicePrincipalsCreatedAfterDateTime

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the restriction is evaluated and enforced. The possible values are: enabled, disabled, audit. If enabled, the restriction is evaluated and enforced. If disabled, it isn''t evaluated or enforced. If audit, the restriction is evaluated and the result is recorded, but the restriction isn''t enforced.')]
    [ValidateSet('enabled', 'disabled', 'audit')]
    [System.String] $State
}

class MSFT_MicrosoftGraphIdentifierUriConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Block new identifier URIs for applications, unless they are the "default" URI of the format api://{appId} or api://{tenantId}/{appId}.')]
    [MSFT_MicrosoftGraphIdentifierUriRestriction] $NonDefaultUriAddition

    [DscProperty()]
    [System.ComponentModel.Description('Block new identifier URIs for applications, unless they contain a unique tenant identifier like the tenant ID, appId (client ID), or verified domain. For example, api://{tenantId}/string, api://{appId}/string, {scheme}://string/{tenantId}, {scheme}://string/{appId}, https://{verified-domain.com}/path, {scheme}://{subdomain}.{verified-domain.com}/path.')]
    [MSFT_MicrosoftGraphIdentifierUriRestriction] $UriAdditionWithoutUniqueTenantIdentifier
}

class MSFT_MicrosoftGraphIdentifierUriRestriction
{
    [DscProperty()]
    [System.ComponentModel.Description('Collection of custom security attribute exemptions. If an actor user or service principal has the custom security attribute defined in this section, they''re exempted from the restriction. This means that calls the user or service principal makes to create or update apps are exempt from this policy enforcement.')]
    [MSFT_MicrosoftGraphAppManagementPolicyActorExemptions] $ExcludeActors

    [DscProperty()]
    [System.ComponentModel.Description('If true, the restriction isn''t enforced for applications that are configured to receive V2 tokens in Microsoft Entra ID; else, the restriction is enforced for those applications.')]
    [System.Nullable[System.Boolean]] $ExcludeAppsReceivingV2Tokens

    [DscProperty()]
    [System.ComponentModel.Description('If true, the restriction isn''t enforced for SAML applications in Microsoft Entra ID; else, the restriction is enforced for those applications.')]
    [System.Nullable[System.Boolean]] $ExcludeSaml

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the date from which the policy restriction applies to newly created applications. For existing applications, the enforcement date can be retroactively applied.')]
    [System.String] $RestrictForAppsCreatedAfterDateTime

    [DscProperty()]
    [System.ComponentModel.Description('Indicates if the restriction is evaluated. The possible values are: enabled, disabled, audit. If enabled, the restriction is evaluated and enforced. If disabled, the restriction isn''t evaluated or enforced. If audit, the restriction is evaluated but not enforced.')]
    [ValidateSet('enabled', 'disabled', 'audit')]
    [System.String] $State
}

class MSFT_MicrosoftGraphIntuneSettingsCatalogexclusions
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Type - Depends on exclusions (excludedPath: Path, excludedFileExtension: File extension, excludedFileName: Process name)')]
    [ValidateSet('excludedPath', 'excludedFileExtension', 'excludedFileName')]
    [System.String] $exclusions_item_type

    [DscProperty()]
    [System.ComponentModel.Description('File extension - Depends on exclusions_item_type=excludedFileExtension')]
    [System.String] $exclusions_item_extension

    [DscProperty()]
    [System.ComponentModel.Description('File name - exclusions_item_type=excludedFileName')]
    [System.String] $exclusions_item_name

    [DscProperty()]
    [System.ComponentModel.Description('Path - exclusions_item_type=excludedPath')]
    [System.String] $exclusions_item_path

    [DscProperty()]
    [System.ComponentModel.Description('Is directory (false: Disabled, true: Enabled) - Depends on exclusions_item_type=excludedPath')]
    [ValidateSet('false', 'true')]
    [System.String] $exclusions_item_isDirectory
}

class MSFT_MicrosoftGraphIntuneSettingsCatalogpol_hardenedpaths
{
    [DscProperty()]
    [System.ComponentModel.Description('Value')]
    [System.String] $value

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name')]
    [System.String] $key
}

class MSFT_MicrosoftGraphIntuneSettingsCatalogthreatTypeSettings
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Threat type - Depends on threatTypeSettings (potentially_unwanted_application, archive_bomb)')]
    [ValidateSet('potentially_unwanted_application', 'archive_bomb')]
    [System.String] $threatTypeSettings_item_key

    [DscProperty()]
    [System.ComponentModel.Description('Action to take - Depends on threatTypeSettings (audit, block, off)')]
    [ValidateSet('audit', 'block', 'off')]
    [System.String] $threatTypeSettings_item_value
}

class MSFT_MicrosoftGraphiosDeviceType
{
    [DscProperty()]
    [System.ComponentModel.Description('Whether the app should run on iPads.')]
    [System.Nullable[System.Boolean]] $IPad

    [DscProperty()]
    [System.ComponentModel.Description('Whether the app should run on iPhones and iPods.')]
    [System.Nullable[System.Boolean]] $IPhoneAndIPod
}

class MSFT_MicrosoftGraphIpRange
{
    [DscProperty()]
    [System.ComponentModel.Description('CIDR address.')]
    [System.String] $CidrAddress

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Lower address.')]
    [System.String] $LowerAddress

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Upper address.')]
    [System.String] $UpperAddress

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The type of the entity.')]
    [ValidateSet('#microsoft.graph.iPv4Range', '#microsoft.graph.iPv6Range')]
    [System.String] $odataType
}

class MSFT_MicrosoftGraphkeyCredential
{
    [DscProperty()]
    [System.ComponentModel.Description('A 40-character binary type that can be used to identify the credential. Optional. When not provided in the payload, defaults to the thumbprint of the certificate.')]
    [System.String] $CustomKeyIdentifier

    [DscProperty()]
    [System.ComponentModel.Description('Friendly name for the key. Optional.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The date and time at which the credential expires. The DateTimeOffset type represents date and time information using ISO 8601 format and is always in UTC time. For example, midnight UTC on Jan 1, 2014 is 2014-01-01T00:00:00Z.')]
    [System.String] $EndDateTime

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier (GUID) for the key.')]
    [System.String] $KeyId

    [DscProperty()]
    [System.ComponentModel.Description('The certificate''s raw data in byte array converted to Base64 string.')]
    [System.String] $Key

    [DscProperty()]
    [System.ComponentModel.Description('The date and time at which the credential becomes valid.The Timestamp type represents date and time information using ISO 8601 format and is always in UTC time. For example, midnight UTC on Jan 1, 2014 is 2014-01-01T00:00:00Z.')]
    [System.String] $StartDateTime

    [DscProperty()]
    [System.ComponentModel.Description('The type of key credential for example, Symmetric, AsymmetricX509Cert.')]
    [System.String] $Type

    [DscProperty()]
    [System.ComponentModel.Description('A string that describes the purpose for which the key can be used for example, Verify.')]
    [System.String] $Usage
}

class MSFT_MicrosoftGraphKeyValuePair2
{
    [DscProperty()]
    [System.ComponentModel.Description('Name for this key-value pair')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('Value for this key-value pair')]
    [System.String] $Value
}

class MSFT_MicrosoftGraphMimeContent
{
    [DscProperty()]
    [System.ComponentModel.Description('Indicates the content mime type.')]
    [System.String] $Type

    [DscProperty()]
    [System.ComponentModel.Description('The Base64 encoded string content.')]
    [System.String] $Value
}

class MSFT_MicrosoftGraphMinimumOperatingSystem
{
    [DscProperty()]
    [System.ComponentModel.Description('Indicates the minimum version support required for the managed device. When ''True'', OS Version 4.0 or later is required to install the app. If ''False'', Version 8.0 is not the minimum version. Applicable only for the ''Android'' TargetPlatform.')]
    [System.Nullable[System.Boolean]] $V4_0

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the minimum version support required for the managed device. When ''True'', OS Version 4.0.3 or later is required to install the app. If ''False'', Version 8.0 is not the minimum version. Applicable only for the ''Android'' TargetPlatform.')]
    [System.Nullable[System.Boolean]] $V4_0_3

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the minimum version support required for the managed device. When ''True'', OS Version 4.1 or later is required to install the app. If ''False'', Version 8.0 is not the minimum version. Applicable only for the ''Android'' TargetPlatform.')]
    [System.Nullable[System.Boolean]] $V4_1

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the minimum version support required for the managed device. When ''True'', OS Version 4.2 or later is required to install the app. If ''False'', Version 8.0 is not the minimum version. Applicable only for the ''Android'' TargetPlatform.')]
    [System.Nullable[System.Boolean]] $V4_2

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the minimum version support required for the managed device. When ''True'', OS Version 4.3 or later is required to install the app. If ''False'', Version 8.0 is not the minimum version. Applicable only for the ''Android'' TargetPlatform.')]
    [System.Nullable[System.Boolean]] $V4_3

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the minimum version support required for the managed device. When ''True'', OS Version 4.4 or later is required to install the app. If ''False'', Version 8.0 is not the minimum version. Applicable only for the ''Android'' TargetPlatform.')]
    [System.Nullable[System.Boolean]] $V4_4

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the minimum version support required for the managed device. When ''True'', OS Version 5.0 or later is required to install the app. If ''False'', Version 8.0 is not the minimum version. Applicable only for the ''Android'' TargetPlatform.')]
    [System.Nullable[System.Boolean]] $V5_0

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the minimum version support required for the managed device. When ''True'', OS Version 5.1 or later is required to install the app. If ''False'', Version 8.0 is not the minimum version. Applicable only for the ''Android'' TargetPlatform.')]
    [System.Nullable[System.Boolean]] $V5_1

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the minimum version support required for the managed device. When ''True'', OS Version 6.0 or later is required to install the app. If ''False'', Version 8.0 is not the minimum version. Applicable only for the ''Android'' TargetPlatform.')]
    [System.Nullable[System.Boolean]] $V6_0

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the minimum version support required for the managed device. When ''True'', OS Version 7.0 or later is required to install the app. If ''False'', Version 8.0 is not the minimum version. Applicable only for the ''Android'' TargetPlatform.')]
    [System.Nullable[System.Boolean]] $V7_0

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the minimum version support required for the managed device. When ''True'', OS Version 7.1 or later is required to install the app. If ''False'', Version 8.0 is not the minimum version. Applicable only for the ''Android'' TargetPlatform.')]
    [System.Nullable[System.Boolean]] $V7_1

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the minimum version support required for the managed device. When ''True'', OS Version 8.0 or later is required to install the app. If ''False'', Version 8.0 is not the minimum version.')]
    [System.Nullable[System.Boolean]] $V8_0

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the minimum version support required for the managed device. When ''True'', OS Version 8.1 or later is required to install the app. If ''False'', Version 8.0 is not the minimum version. Applicable only for the ''Android'' TargetPlatform.')]
    [System.Nullable[System.Boolean]] $V8_1

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the minimum version support required for the managed device. When ''True'', OS Version 9.0 or later is required to install the app. If ''False'', Version 9.0 is not the minimum version.')]
    [System.Nullable[System.Boolean]] $V9_0

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the minimum version support required for the managed device. When ''True'', OS Version 10.0 or later is required to install the app. If ''False'', Version 10.0 is not the minimum version.')]
    [System.Nullable[System.Boolean]] $V10_0

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the minimum version support required for the managed device. When ''True'', OS Version 11.0 or later is required to install the app. If ''False'', Version 11.0 is not the minimum version.')]
    [System.Nullable[System.Boolean]] $V11_0

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the minimum version support required for the managed device. When ''True'', OS Version 12.0 or later is required to install the app. If ''False'', Version 12.0 is not the minimum version.')]
    [System.Nullable[System.Boolean]] $V12_0

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the minimum version support required for the managed device. When ''True'', OS Version 13.0 or later is required to install the app. If ''False'', Version 13.0 is not the minimum version.')]
    [System.Nullable[System.Boolean]] $V13_0

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the minimum version support required for the managed device. When ''True'', OS Version 14.0 or later is required to install the app. If ''False'', Version 14.0 is not the minimum version.')]
    [System.Nullable[System.Boolean]] $V14_0

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the minimum version support required for the managed device. When ''True'', OS Version 15.0 or later is required to install the app. If ''False'', Version 15.0 is not the minimum version.')]
    [System.Nullable[System.Boolean]] $V15_0

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the minimum version support required for the managed device. When ''True'', OS Version 16.0 or later is required to install the app. If ''False'', Version 16.0 is not the minimum version. Applicable only for the ''iOS'' TargetPlatform.')]
    [System.Nullable[System.Boolean]] $V16_0

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the minimum version support required for the managed device. When ''True'', OS Version 17.0 or later is required to install the app. If ''False'', Version 17.0 is not the minimum version. Applicable only for the ''iOS'' TargetPlatform.')]
    [System.Nullable[System.Boolean]] $V17_0

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the minimum version support required for the managed device. When ''True'', OS Version 18.0 or later is required to install the app. If ''False'', Version 18.0 is not the minimum version. Applicable only for the ''iOS'' TargetPlatform.')]
    [System.Nullable[System.Boolean]] $V18_0

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the minimum version support required for the managed device. When ''True'', OS Version 26.0 or later is required to install the app. If ''False'', Version 26.0 is not the minimum version. Applicable only for the ''iOS'' TargetPlatform.')]
    [System.Nullable[System.Boolean]] $V26_0

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the minimum version support required for the managed device. When ''True'', OS Version 27.0 or later is required to install the app. If ''False'', Version 27.0 is not the minimum version. Applicable only for the ''iOS'' TargetPlatform.')]
    [System.Nullable[System.Boolean]] $V27_0
}

class MSFT_MicrosoftGraphOutlookGeoCoordinates
{
    [DscProperty()]
    [System.ComponentModel.Description('The altitude of the location.')]
    [System.Nullable[System.Double]] $Altitude

    [DscProperty()]
    [System.ComponentModel.Description('The latitude of the location.')]
    [System.Nullable[System.Double]] $Latitude

    [DscProperty()]
    [System.ComponentModel.Description('The longitude of the location.')]
    [System.Nullable[System.Double]] $Longitude
}

class MSFT_MicrosoftGraphoutOfBoxExperienceSetting
{
    [DscProperty()]
    [System.ComponentModel.Description('AAD join authentication type. Possible values are: shared, singleUser.')]
    [ValidateSet('shared', 'singleUser')]
    [System.String] $DeviceUsageType

    [DscProperty()]
    [System.ComponentModel.Description('If set to true, then the user can''t start over with different account, on company sign-in')]
    [System.Nullable[System.Boolean]] $EscapeLinkHidden

    [DscProperty()]
    [System.ComponentModel.Description('Show or hide EULA to user')]
    [System.Nullable[System.Boolean]] $EulaHidden

    [DscProperty()]
    [System.ComponentModel.Description('If set, then skip the keyboard selection page if Language and Region are set')]
    [System.Nullable[System.Boolean]] $KeyboardSelectionPageSkipped

    [DscProperty()]
    [System.ComponentModel.Description('Show or hide privacy settings to user')]
    [System.Nullable[System.Boolean]] $PrivacySettingsHidden

    [DscProperty()]
    [System.ComponentModel.Description('Type of user. Possible values are: administrator, standard.')]
    [ValidateSet('administrator', 'standard')]
    [System.String] $UserType
}

class MSFT_MicrosoftGraphpasswordCredential
{
    [DscProperty()]
    [System.ComponentModel.Description('Friendly name for the password. Optional.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The date and time at which the password expires represented using ISO 8601 format and is always in UTC time. For example, midnight UTC on Jan 1, 2014 is 2014-01-01T00:00:00Z. Optional.')]
    [System.String] $EndDateTime

    [DscProperty()]
    [System.ComponentModel.Description('Contains the first three characters of the password. Read-only.')]
    [System.String] $Hint

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for the password.')]
    [System.String] $KeyId

    [DscProperty()]
    [System.ComponentModel.Description('The date and time at which the password becomes valid. The Timestamp type represents date and time information using ISO 8601 format and is always in UTC time. For example, midnight UTC on Jan 1, 2014 is 2014-01-01T00:00:00Z. Optional.')]
    [System.String] $StartDateTime
}

class MSFT_MicrosoftGraphPhysicalAddress
{
    [DscProperty()]
    [System.ComponentModel.Description('The city.')]
    [System.String] $City

    [DscProperty()]
    [System.ComponentModel.Description('The country or region as a two-letter ISO 3166-1 country code, for example, ''US''.')]
    [System.String] $CountryOrRegion

    [DscProperty()]
    [System.ComponentModel.Description('The postal code.')]
    [System.String] $PostalCode

    [DscProperty()]
    [System.ComponentModel.Description('The state.')]
    [System.String] $State

    [DscProperty()]
    [System.ComponentModel.Description('The street.')]
    [System.String] $Street
}

class MSFT_MicrosoftGraphPlaceMode
{
    [DscProperty()]
    [System.ComponentModel.Description('The email address of the user that the place is assigned to. Only applies to desks in the assigned mode.')]
    [System.String] $AssignedUserEmailAddress

    [DscProperty()]
    [System.ComponentModel.Description('The reason that marks the place as unavailable. Required for the unavailable mode.')]
    [System.String] $Reason

    [DscProperty()]
    [System.ComponentModel.Description('The type of the mode.')]
    [ValidateSet('#microsoft.graph.assignedPlaceMode', '#microsoft.graph.reservablePlaceMode', '#microsoft.graph.dropInPlaceMode', '#microsoft.graph.unavailablePlaceMode')]
    [System.String] $odataType
}

class MSFT_MicrosoftGraphProxiedDomain
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The IP address or FQDN')]
    [System.String] $IpAddressOrFQDN

    [DscProperty()]
    [System.ComponentModel.Description('Proxy IP or FQDN')]
    [System.String] $Proxy
}

class MSFT_MicrosoftGraphRecurrenceRange
{
    [DscProperty()]
    [System.ComponentModel.Description('The date to stop applying the recurrence pattern. Depending on the recurrence pattern of the event, the last occurrence of the meeting may not be this date. Required if type is endDate.')]
    [System.String] $EndDate

    [DscProperty()]
    [System.ComponentModel.Description('The number of times to repeat the event. Required and must be positive if type is numbered.')]
    [System.Nullable[System.UInt32]] $NumberOfOccurrences

    [DscProperty()]
    [System.ComponentModel.Description('Time zone for the startDate and endDate properties. Optional. If not specified, the time zone of the event is used.')]
    [System.String] $RecurrenceTimeZone

    [DscProperty()]
    [System.ComponentModel.Description('The date to start applying the recurrence pattern. The first occurrence of the meeting may be this date or later, depending on the recurrence pattern of the event. Must be the same value as the start property of the recurring event. Required.')]
    [System.String] $StartDate

    [DscProperty()]
    [System.ComponentModel.Description('The recurrence range. Possible values are: endDate, noEnd, numbered. Required.')]
    [ValidateSet('endDate', 'noEnd', 'numbered')]
    [System.String] $Type
}

class MSFT_MicrosoftGraphRedirectUriAllowedDomainConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Collection of domain names that are allowed globally across all platforms. Domain validation follows RFC 3986 (URI syntax, section 3.2.2 for the host component). Domain matching is case-insensitive and exact; wildcards are not supported.')]
    [System.String[]] $AllowedDomains

    [DscProperty()]
    [System.ComponentModel.Description('Applications or service principals that are exempt from this restriction.')]
    [MSFT_MicrosoftGraphAppManagementPolicyActorExemptions] $ExcludeActors

    [DscProperty()]
    [System.ComponentModel.Description('Platform-specific allowed domain configuration for public client applications (native/mobile apps).')]
    [MSFT_MicrosoftGraphRedirectUriPlatformAllowedDomainConfiguration] $PublicClient

    [DscProperty()]
    [System.ComponentModel.Description('Date and time when this restriction starts applying to newly created applications. Applications created before this date are not affected.')]
    [System.String] $RestrictForAppsCreatedAfterDateTime

    [DscProperty()]
    [System.ComponentModel.Description('Platform-specific allowed domain configuration for single-page applications (SPAs).')]
    [MSFT_MicrosoftGraphRedirectUriPlatformAllowedDomainConfiguration] $Spa

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the restriction is evaluated. The possible values are: enabled, disabled, audit. If enabled, the restriction is evaluated and enforced. If disabled, the restriction isn''t evaluated or enforced. If audit, the restriction is evaluated but not enforced.')]
    [ValidateSet('enabled', 'disabled', 'audit')]
    [System.String] $State

    [DscProperty()]
    [System.ComponentModel.Description('Platform-specific allowed domain configuration for web applications.')]
    [MSFT_MicrosoftGraphRedirectUriPlatformAllowedDomainConfiguration] $Web
}

class MSFT_MicrosoftGraphRedirectUriAllowedSchemeConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Collection of URI schemes that are allowed globally across all platforms. Schemes refer to URI schemes as defined in RFC 3986 section 3.1. The value "*" can be used to allow any scheme.')]
    [System.String[]] $AllowedSchemes

    [DscProperty()]
    [System.ComponentModel.Description('Applications or service principals that are exempt from this restriction.')]
    [MSFT_MicrosoftGraphAppManagementPolicyActorExemptions] $ExcludeActors

    [DscProperty()]
    [System.ComponentModel.Description('Platform-specific allowed scheme configuration for public client applications (native/mobile apps).')]
    [MSFT_MicrosoftGraphRedirectUriPlatformAllowedSchemeConfiguration] $PublicClient

    [DscProperty()]
    [System.ComponentModel.Description('Date and time when this restriction starts applying to newly created applications. Applications created before this date are not affected.')]
    [System.String] $RestrictForAppsCreatedAfterDateTime

    [DscProperty()]
    [System.ComponentModel.Description('Platform-specific allowed scheme configuration for single-page applications (SPAs).')]
    [MSFT_MicrosoftGraphRedirectUriPlatformAllowedSchemeConfiguration] $Spa

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the restriction is evaluated. The possible values are: enabled, disabled, audit. If enabled, the restriction is evaluated and enforced. If disabled, the restriction isn''t evaluated or enforced. If audit, the restriction is evaluated but not enforced.')]
    [ValidateSet('enabled', 'disabled', 'audit')]
    [System.String] $State

    [DscProperty()]
    [System.ComponentModel.Description('Platform-specific allowed scheme configuration for web applications.')]
    [MSFT_MicrosoftGraphRedirectUriPlatformAllowedSchemeConfiguration] $Web
}

class MSFT_MicrosoftGraphRedirectUriBlockedDomainConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Collection of domain names that are blocked globally across all platforms. Domain validation follows RFC 3986 (URI syntax, section 3.2.2 for the host component). Domain matching is case-insensitive and exact; wildcards are not supported.')]
    [System.String[]] $BlockedDomains

    [DscProperty()]
    [System.ComponentModel.Description('Applications or service principals that are exempt from this restriction.')]
    [MSFT_MicrosoftGraphAppManagementPolicyActorExemptions] $ExcludeActors

    [DscProperty()]
    [System.ComponentModel.Description('Platform-specific blocked domain configuration for public client applications (native/mobile apps).')]
    [MSFT_MicrosoftGraphRedirectUriPlatformBlockedDomainConfiguration] $PublicClient

    [DscProperty()]
    [System.ComponentModel.Description('Date and time when this restriction starts applying to newly created applications. Applications created before this date are not affected.')]
    [System.String] $RestrictForAppsCreatedAfterDateTime

    [DscProperty()]
    [System.ComponentModel.Description('Platform-specific blocked domain configuration for single-page applications (SPAs).')]
    [MSFT_MicrosoftGraphRedirectUriPlatformBlockedDomainConfiguration] $Spa

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the restriction is evaluated. The possible values are: enabled, disabled, audit. If enabled, the restriction is evaluated and enforced. If disabled, the restriction isn''t evaluated or enforced. If audit, the restriction is evaluated but not enforced.')]
    [ValidateSet('enabled', 'disabled', 'audit')]
    [System.String] $State

    [DscProperty()]
    [System.ComponentModel.Description('Platform-specific blocked domain configuration for web applications.')]
    [MSFT_MicrosoftGraphRedirectUriPlatformBlockedDomainConfiguration] $Web
}

class MSFT_MicrosoftGraphRedirectUriBlockedSchemeConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Collection of URI schemes that are blocked globally across all platforms. Schemes refer to URI schemes as defined in RFC 3986 section 3.1.')]
    [System.String[]] $BlockedSchemes

    [DscProperty()]
    [System.ComponentModel.Description('Applications or service principals that are exempt from this restriction.')]
    [MSFT_MicrosoftGraphAppManagementPolicyActorExemptions] $ExcludeActors

    [DscProperty()]
    [System.ComponentModel.Description('Collection of URI patterns that are exempt from the blocked scheme restrictions. Patterns must follow specific validation rules for standard URI formats or URN formats.')]
    [System.String[]] $ExemptFormats

    [DscProperty()]
    [System.ComponentModel.Description('Platform-specific blocked scheme configuration for public client applications (native/mobile apps).')]
    [MSFT_MicrosoftGraphRedirectUriPlatformBlockedSchemeConfiguration] $PublicClient

    [DscProperty()]
    [System.ComponentModel.Description('Date and time when this restriction starts applying to newly created applications. Applications created before this date are not affected.')]
    [System.String] $RestrictForAppsCreatedAfterDateTime

    [DscProperty()]
    [System.ComponentModel.Description('Platform-specific blocked scheme configuration for single-page applications (SPAs).')]
    [MSFT_MicrosoftGraphRedirectUriPlatformBlockedSchemeConfiguration] $Spa

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the restriction is evaluated. The possible values are: enabled, disabled, audit. If enabled, the restriction is evaluated and enforced. If disabled, the restriction isn''t evaluated or enforced. If audit, the restriction is evaluated but not enforced.')]
    [ValidateSet('enabled', 'disabled', 'audit')]
    [System.String] $State

    [DscProperty()]
    [System.ComponentModel.Description('Platform-specific blocked scheme configuration for web applications.')]
    [MSFT_MicrosoftGraphRedirectUriPlatformBlockedSchemeConfiguration] $Web
}

class MSFT_MicrosoftGraphRedirectUriConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Configuration that specifies blocked domains for redirect URIs with global and platform-specific settings.')]
    [MSFT_MicrosoftGraphRedirectUriBlockedDomainConfiguration] $UriWithBlockedDomain

    [DscProperty()]
    [System.ComponentModel.Description('Configuration that specifies blocked URI schemes for redirect URIs with global and platform-specific settings and exempt format patterns.')]
    [MSFT_MicrosoftGraphRedirectUriBlockedSchemeConfiguration] $UriWithBlockedScheme

    [DscProperty()]
    [System.ComponentModel.Description('Configuration that specifies allowed domains for redirect URIs with global and platform-specific settings.')]
    [MSFT_MicrosoftGraphRedirectUriAllowedDomainConfiguration] $UriWithoutAllowedDomain

    [DscProperty()]
    [System.ComponentModel.Description('Configuration that specifies allowed URI schemes for redirect URIs with global and platform-specific settings.')]
    [MSFT_MicrosoftGraphRedirectUriAllowedSchemeConfiguration] $UriWithoutAllowedScheme

    [DscProperty()]
    [System.ComponentModel.Description('Configuration that controls the use of wildcard patterns in redirect URIs with configurable exceptions.')]
    [MSFT_MicrosoftGraphRedirectUriWildcardConfiguration] $UriWithWildcard
}

class MSFT_MicrosoftGraphRedirectUriPlatformAllowedDomainConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Collection of domain names that are allowed for this specific platform. Domain validation follows RFC 3986 (URI syntax, section 3.2.2 for the host component). Domain matching is case-insensitive and exact; wildcards are not supported.')]
    [System.String[]] $AllowedDomains
}

class MSFT_MicrosoftGraphRedirectUriPlatformAllowedSchemeConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Collection of URI schemes that are allowed for this specific platform. Schemes refer to URI schemes as defined in RFC 3986 section 3.1. The value "*" can be used to allow any scheme for this platform.')]
    [System.String[]] $AllowedSchemes
}

class MSFT_MicrosoftGraphRedirectUriPlatformBlockedDomainConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Collection of domain names that are blocked for this specific platform. Domain validation follows RFC 3986 (URI syntax, section 3.2.2 for the host component). Domain matching is case-insensitive and exact; wildcards are not supported.')]
    [System.String[]] $BlockedDomains
}

class MSFT_MicrosoftGraphRedirectUriPlatformBlockedSchemeConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Collection of URI schemes that are blocked for this specific platform. Schemes refer to URI schemes as defined in RFC 3986 section 3.1.')]
    [System.String[]] $BlockedSchemes

    [DscProperty()]
    [System.ComponentModel.Description('Collection of URI patterns that are exempt from the blocked scheme restrictions for this platform. Patterns must follow specific validation rules for standard URI formats or URN formats.')]
    [System.String[]] $ExemptFormats
}

class MSFT_MicrosoftGraphRedirectUriWildcardConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Applications or service principals that are exempt from this restriction.')]
    [MSFT_MicrosoftGraphAppManagementPolicyActorExemptions] $ExcludeActors

    [DscProperty()]
    [System.ComponentModel.Description('Configuration that specifies exceptions to the wildcard restriction, such as allowing wildcards for specific trusted domains.')]
    [MSFT_MicrosoftGraphRedirectUriWildcardExcludeFormats] $ExcludeFormats

    [DscProperty()]
    [System.ComponentModel.Description('Date and time when this restriction starts applying to newly created applications. Applications created before this date are not affected.')]
    [System.String] $RestrictForAppsCreatedAfterDateTime

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the restriction is evaluated. The possible values are: enabled, disabled, audit. If enabled, the restriction is evaluated and enforced. If disabled, the restriction isn''t evaluated or enforced. If audit, the restriction is evaluated but not enforced.')]
    [ValidateSet('enabled', 'disabled', 'audit')]
    [System.String] $State
}

class MSFT_MicrosoftGraphRedirectUriWildcardExcludeFormats
{
    [DscProperty()]
    [System.ComponentModel.Description('When true, blocks the use of wildcards in the path portion of redirect URIs. When false, allows wildcards in paths.')]
    [System.Nullable[System.Boolean]] $ExcludeWildcardsInPath

    [DscProperty()]
    [System.ComponentModel.Description('Collection of domain names where wildcards in the path portion of redirect URIs are blocked. Accepts only valid host names (no wildcards) as defined in RFC 3986 section 3.2.2. For example, login.microsoft.com or contoso.com.')]
    [System.String[]] $ExcludeWildcardsInPathWithDomains
}

class MSFT_MicrosoftGraphServicePrincipalCredentialAdditionRestriction
{
    [DscProperty()]
    [System.ComponentModel.Description('Custom security attribute conditions that exempt calling users or service principals from this restriction when they add credentials to a target service principal. Exemptions apply only to the restriction instance that declares them.')]
    [MSFT_MicrosoftGraphAppManagementPolicyActorExemptions] $ExcludeActors

    [DscProperty()]
    [System.ComponentModel.Description('true if additions of key (certificate) credentials are exempt from this restriction; otherwise, false. Default is false.')]
    [System.Nullable[System.Boolean]] $ExcludeKeyCredentials

    [DscProperty()]
    [System.ComponentModel.Description('true if additions of password (secret) credentials are exempt from this restriction; otherwise, false. Default is false.')]
    [System.Nullable[System.Boolean]] $ExcludePasswordCredentials

    [DscProperty()]
    [System.ComponentModel.Description('true to allow addition of certificates required by the SAML protocol; otherwise, false. Default is false.')]
    [System.Nullable[System.Boolean]] $ExcludeSaml

    [DscProperty()]
    [System.ComponentModel.Description('If set, applies the restriction only to service principals created after this timestamp in the tenant that contains them. A null value applies the restriction to all otherwise-in-scope service principals, regardless of creation time.')]
    [System.String] $RestrictForServicePrincipalsCreatedAfterDateTime

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the restriction is evaluated and enforced. The possible values are: enabled, disabled, audit. If enabled, the restriction is evaluated and enforced. If disabled, it isn''t evaluated or enforced. If audit, the restriction is evaluated and the result is recorded, but the restriction isn''t enforced.')]
    [ValidateSet('enabled', 'disabled', 'audit')]
    [System.String] $State
}

class MSFT_MicrosoftGraphServicePrincipalCredentialConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Restriction that blocks all credential additions to service principals in scope, regardless of where their backing application is registered.')]
    [MSFT_MicrosoftGraphServicePrincipalCredentialAdditionRestriction] $CredentialAddition

    [DscProperty()]
    [System.ComponentModel.Description('Restriction that blocks adding credentials only to service principals whose backing application is registered in a different tenant. Home-tenant service principals are unaffected.')]
    [MSFT_MicrosoftGraphForeignServicePrincipalCredentialAdditionRestriction] $ForeignServicePrincipalCredentialAddition
}

class MSFT_MicrosoftGraphTelecomProviderSettings
{
    [DscProperty()]
    [System.ComponentModel.Description('The application (client) ID used to authenticate to the telecom provider.')]
    [System.String] $AppId

    [DscProperty()]
    [System.ComponentModel.Description('true to run the telecom provider integration in evaluation (nonenforcing) mode; otherwise, false.')]
    [System.Nullable[System.Boolean]] $IsEvaluationModeEnabled

    [DscProperty()]
    [System.ComponentModel.Description('The percentage of authentication traffic routed to the telecom provider. Valid values range from 0 through 100.')]
    [System.Nullable[System.Int32]] $MigrationPercentage

    [DscProperty()]
    [System.ComponentModel.Description('The endpoint URL of the telecom provider integration.')]
    [System.String] $Url
}

class MSFT_MicrosoftGraphvpnServer
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Address (IP address, FQDN or URL)')]
    [System.String] $address

    [DscProperty()]
    [System.ComponentModel.Description('Description.')]
    [System.String] $description

    [DscProperty()]
    [System.ComponentModel.Description('Default server.')]
    [System.Nullable[System.Boolean]] $isDefaultServer
}

class MSFT_MicrosoftGraphWin32LobAppMsiInformation
{
    [DscProperty()]
    [System.ComponentModel.Description('The MSI product code.')]
    [System.String] $ProductCode

    [DscProperty()]
    [System.ComponentModel.Description('The MSI product version.')]
    [System.String] $ProductVersion

    [DscProperty()]
    [System.ComponentModel.Description('The MSI upgrade code.')]
    [System.String] $UpgradeCode

    [DscProperty()]
    [System.ComponentModel.Description('Whether the MSI app requires the machine to reboot to complete installation.')]
    [System.Nullable[System.Boolean]] $RequiresReboot

    [DscProperty()]
    [System.ComponentModel.Description('The MSI package type. Possible values are: perMachine, perUser, dualPurpose.')]
    [ValidateSet('perMachine', 'perUser', 'dualPurpose')]
    [System.String] $PackageType

    [DscProperty()]
    [System.ComponentModel.Description('The MSI product name.')]
    [System.String] $ProductName

    [DscProperty()]
    [System.ComponentModel.Description('The MSI publisher')]
    [System.String] $Publisher
}

class MSFT_MicrosoftGraphWin32LobAppReturnCode
{
    [DscProperty()]
    [System.ComponentModel.Description('Return code.')]
    [System.Nullable[System.Int32]] $ReturnCode

    [DscProperty()]
    [System.ComponentModel.Description('The type of return code. Possible values are: failed, success, softReboot, hardReboot, retry.')]
    [ValidateSet('failed', 'success', 'softReboot', 'hardReboot', 'retry')]
    [System.String] $Type
}

class MSFT_MicrosoftGraphwindowsEnrollmentStatusScreenSettings
{
    [DscProperty()]
    [System.ComponentModel.Description('Allow or block user to use device before profile and app installation complete')]
    [System.Nullable[System.Boolean]] $AllowDeviceUseBeforeProfileAndAppInstallComplete

    [DscProperty()]
    [System.ComponentModel.Description('Allow the user to continue using the device on installation failure')]
    [System.Nullable[System.Boolean]] $AllowDeviceUseOnInstallFailure

    [DscProperty()]
    [System.ComponentModel.Description('Allow or block log collection on installation failure')]
    [System.Nullable[System.Boolean]] $AllowLogCollectionOnInstallFailure

    [DscProperty()]
    [System.ComponentModel.Description('Allow the user to retry the setup on installation failure')]
    [System.Nullable[System.Boolean]] $BlockDeviceSetupRetryByUser

    [DscProperty()]
    [System.ComponentModel.Description('Set custom error message to show upon installation failure')]
    [System.String] $CustomErrorMessage

    [DscProperty()]
    [System.ComponentModel.Description('Show or hide installation progress to user')]
    [System.Nullable[System.Boolean]] $HideInstallationProgress

    [DscProperty()]
    [System.ComponentModel.Description('Set installation progress timeout in minutes')]
    [System.Nullable[System.UInt32]] $InstallProgressTimeoutInMinutes
}

class MSFT_MicrosoftvpnProxyServer
{
    [DscProperty()]
    [System.ComponentModel.Description('Proxy''s automatic configuration script url.')]
    [System.String] $automaticConfigurationScriptUrl

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Address.')]
    [System.String] $address

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Port. Valid values 0 to 65535.')]
    [System.Nullable[System.UInt32]] $port
}

class MSFT_SCDLPContainsSensitiveInformation
{
    [DscProperty()]
    [System.ComponentModel.Description('Sensitive Information Content Types')]
    [MSFT_SCDLPSensitiveInformation[]] $SensitiveInformation

    [DscProperty()]
    [System.ComponentModel.Description('Groups of sensitive information types.')]
    [MSFT_SCDLPContainsSensitiveInformationGroup[]] $Groups

    [DscProperty()]
    [System.ComponentModel.Description('Operator')]
    [ValidateSet('And', 'Or')]
    [System.String] $Operator
}

class MSFT_SCDLPContainsSensitiveInformationGroup
{
    [DscProperty()]
    [System.ComponentModel.Description('Sensitive Information Content Types')]
    [MSFT_SCDLPSensitiveInformation[]] $SensitiveInformation

    [DscProperty()]
    [System.ComponentModel.Description('Sensitive Information Labels')]
    [MSFT_SCDLPLabel[]] $Labels

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name of the group')]
    [System.String] $Name

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Operator')]
    [ValidateSet('And', 'Or')]
    [System.String] $Operator
}

class MSFT_SCDLPLabel
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name of the Sensitive Label')]
    [System.String] $name

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Sensitive Information label')]
    [System.String] $id

    [DscProperty()]
    [System.ComponentModel.Description('Type of the Sensitive Information label')]
    [System.String] $type
}

class MSFT_SCDLPSensitiveInformation
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name of the Sensitive Information Content')]
    [System.String] $name

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Sensitive Information Content')]
    [System.String] $id

    [DscProperty()]
    [System.ComponentModel.Description('Maximum Confidence level value for the Sensitive Information')]
    [System.String] $maxconfidence

    [DscProperty()]
    [System.ComponentModel.Description('Minimum Confidence level value for the Sensitive Information')]
    [System.String] $minconfidence

    [DscProperty()]
    [System.ComponentModel.Description('Type of Classifier value for the Sensitive Information')]
    [System.String] $classifiertype

    [DscProperty()]
    [System.ComponentModel.Description('Minimum Count value for the Sensitive Information')]
    [System.String] $mincount

    [DscProperty()]
    [System.ComponentModel.Description('Maximum Count value for the Sensitive Information')]
    [System.String] $maxcount
}

class MSFT_ScheduledActionConfigurations
{
    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier of the action configuration.')]
    [System.String] $id

    [DscProperty()]
    [System.ComponentModel.Description('Number of hours to wait till the action will be enforced. Valid values 0 to 8760.')]
    [System.Nullable[System.UInt32]] $gracePeriodHours

    [DscProperty()]
    [System.ComponentModel.Description('The action to take.')]
    [ValidateSet('notification', 'block', 'retire', 'remoteLock', 'pushNotification')]
    [System.String] $actionType

    [DscProperty()]
    [System.ComponentModel.Description('The notification Message template to use.')]
    [System.String] $notificationTemplateId

    [DscProperty()]
    [System.ComponentModel.Description('A list of group IDs to specify who to CC this notification message to.')]
    [System.String[]] $notificationMessageCCList
}

class MSFT_SCLabelSetting
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Advanced settings key.')]
    [System.String] $Key

    [DscProperty()]
    [System.ComponentModel.Description('Advanced settings value.')]
    [System.String[]] $Value
}

class MSFT_targetedMobileApps
{
    [DscProperty()]
    [System.ComponentModel.Description('The application name.')]
    [System.String] $name

    [DscProperty()]
    [System.ComponentModel.Description('The publisher of the application.')]
    [System.String] $publisher

    [DscProperty()]
    [System.ComponentModel.Description('The Store URL of the application.')]
    [System.String] $appStoreUrl

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The application or bundle identifier of the application.')]
    [System.String] $appId
}
