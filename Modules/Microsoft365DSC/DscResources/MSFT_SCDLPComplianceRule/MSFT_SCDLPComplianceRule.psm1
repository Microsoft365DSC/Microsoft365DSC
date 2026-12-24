using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class SCDLPComplianceRule : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Name of the Rule.')]
    [System.String] $Name

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name of the associated DLP Compliance Policy.')]
    [System.String] $Policy

    [DscProperty()]
    [System.ComponentModel.Description('The AccessScope parameter specifies a condition for the DLP rule that''s based on the access scope of the content. The rule is applied to content that matches the specified access scope.')]
    [ValidateSet('InOrganization', 'NotInOrganization', 'None')]
    [System.String] $AccessScope

    [DscProperty()]
    [System.ComponentModel.Description('The BlockAccess parameter specifies an action for the DLP rule that blocks access to the source item when the conditions of the rule are met. $true: Blocks further access to the source item that matched the rule. The owner, author, and site owner can still access the item. $false: Allows access to the source item that matched the rule. This is the default value.')]
    [System.Nullable[System.Boolean]] $BlockAccess

    [DscProperty()]
    [System.ComponentModel.Description('The BlockAccessScope parameter specifies the scope of the block access action.')]
    [ValidateSet('All', 'PerUser', 'None')]
    [System.String] $BlockAccessScope

    [DscProperty()]
    [System.ComponentModel.Description('The Comment parameter specifies an optional comment. If you specify a value that contains spaces, enclose the value in quotation marks.')]
    [System.String] $Comment

    [DscProperty()]
    [System.ComponentModel.Description('You can change the display name of DLP policies and rules.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The AdvancedRule parameter uses complex rule syntax that supports multiple AND, OR, and NOT operators and nested groups')]
    [System.String] $AdvancedRule

    [DscProperty()]
    [System.ComponentModel.Description('The ContentContainsSensitiveInformation parameter specifies a condition for the rule that''s based on a sensitive information type match in content. The rule is applied to content that contains the specified sensitive information type.')]
    [MSFT_SCDLPContainsSensitiveInformation[]] $ContentContainsSensitiveInformation

    [DscProperty()]
    [System.ComponentModel.Description('The EndpointDlpRestrictions parameter specifies the restricted endpoints for Endpoint DLP.')]
    [MSFT_SCDLPEndpointDlpRestriction[]] $EndpointDlpRestrictions

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfContentContainsSensitiveInformation parameter specifies an exception for the rule that''s based on a sensitive information type match in content. The rule isn''t applied to content that contains the specified sensitive information type.')]
    [MSFT_SCDLPContainsSensitiveInformation[]] $ExceptIfContentContainsSensitiveInformation

    [DscProperty()]
    [System.ComponentModel.Description('The ContentPropertyContainsWords parameter specifies a condition for the DLP rule that''s based on a property match in content. The rule is applied to content that contains the specified property.')]
    [System.String[]] $ContentPropertyContainsWords

    [DscProperty()]
    [System.ComponentModel.Description('The Disabled parameter specifies whether the DLP rule is disabled.')]
    [System.Nullable[System.Boolean]] $Disabled

    [DscProperty()]
    [System.ComponentModel.Description('The Quarantine parameter specifies an action that quarantines messages. Valid values are: $true: The message is delivered to the hosted quarantine. $false: The message is not quarantined.')]
    [System.Nullable[System.Boolean]] $Quarantine

    [DscProperty()]
    [System.ComponentModel.Description('The GenerateAlert parameter specifies an action for the DLP rule that notifies the specified users when the conditions of the rule are met.')]
    [System.String[]] $GenerateAlert

    [DscProperty()]
    [System.ComponentModel.Description('The GenerateIncidentReport parameter specifies an action for the DLP rule that sends an incident report to the specified users when the conditions of the rule are met.')]
    [System.String[]] $GenerateIncidentReport

    [DscProperty()]
    [System.ComponentModel.Description('The IncidentReportContent parameter specifies the content to include in the report when you use the GenerateIncidentReport parameter.')]
    [ValidateSet('All', 'Default', 'DetectionDetails', 'Detections', 'DocumentAuthor', 'DocumentLastModifier', 'MatchedItem', 'OriginalContent', 'RulesMatched', 'Service', 'Severity', 'Title', 'RetentionLabel', 'SensitivityLabel')]
    [System.String[]] $IncidentReportContent

    [DscProperty()]
    [System.ComponentModel.Description('The NotifyAllowOverride parameter specifies the notification override options when the conditions of the rule are met.')]
    [ValidateSet('FalsePositive', 'WithoutJustification', 'WithJustification')]
    [System.String[]] $NotifyAllowOverride

    [DscProperty()]
    [System.ComponentModel.Description('The NotifyEmailCustomText parameter specifies the custom text in the email notification message that''s sent to recipients when the conditions of the rule are met.')]
    [System.String] $NotifyEmailCustomText

    [DscProperty()]
    [System.ComponentModel.Description('The NotifyPolicyTipCustomText parameter specifies the custom text in the Policy Tip notification message that''s shown to recipients when the conditions of the rule are met. The maximum length is 256 characters. HTML tags and tokens (variables) aren''t supported.')]
    [System.String] $NotifyPolicyTipCustomText

    [DscProperty()]
    [System.ComponentModel.Description('The NotifyUser parameter specifies an action for the DLP rule that notifies the specified users when the conditions of the rule are met.')]
    [System.String[]] $NotifyUser

    [DscProperty()]
    [System.ComponentModel.Description('The ReportSeverityLevel parameter specifies the severity level of the incident report for content detections based on the rule.')]
    [ValidateSet('Low', 'Medium', 'High', 'None')]
    [System.String] $ReportSeverityLevel

    [DscProperty()]
    [System.ComponentModel.Description('The RuleErrorAction parameter specifies what to do if an error is encountered during the evaluation of the rule.')]
    [ValidateSet('Ignore', 'RetryThenBlock')]
    [System.String] $RuleErrorAction

    [DscProperty()]
    [System.ComponentModel.Description('The AnyOfRecipientAddressContainsWords parameter specifies a condition for the DLP rule that looks for words or phrases in recipient email addresses.')]
    [System.String[]] $AnyOfRecipientAddressContainsWords

    [DscProperty()]
    [System.ComponentModel.Description('The AnyOfRecipientAddressMatchesPatterns parameter specifies a condition for the DLP rule that looks for text patterns in recipient email addresses by using regular expressions.')]
    [System.String[]] $AnyOfRecipientAddressMatchesPatterns

    [DscProperty()]
    [System.ComponentModel.Description('The RemoveRMSTemplate parameter specifies an action for the DLP rule that removes Office 365 Message Encryption from messages and their attachments.')]
    [System.Nullable[System.Boolean]] $RemoveRMSTemplate

    [DscProperty()]
    [System.ComponentModel.Description('The StopPolicyProcessing parameter specifies an action that stops processing more DLP policy rules.')]
    [System.Nullable[System.Boolean]] $StopPolicyProcessing

    [DscProperty()]
    [System.ComponentModel.Description('The DocumentIsUnsupported parameter specifies a condition for the DLP rule that looks for files that can''t be scanned.')]
    [System.Nullable[System.Boolean]] $DocumentIsUnsupported

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfDocumentIsUnsupported parameter specifies an exception for the DLP rule that looks for files that can''t be scanned.')]
    [System.Nullable[System.Boolean]] $ExceptIfDocumentIsUnsupported

    [DscProperty()]
    [System.ComponentModel.Description('The SenderOverride parameter specifies a condition for the rule that looks for messages where the sender chose to override a DLP policy.')]
    [System.Nullable[System.Boolean]] $HasSenderOverride

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfHasSenderOverride parameter specifies an exception for the rule that looks for messages where the sender chose to override a DLP policy.')]
    [System.Nullable[System.Boolean]] $ExceptIfHasSenderOverride

    [DscProperty()]
    [System.ComponentModel.Description('The ProcessingLimitExceeded parameter specifies a condition for the DLP rule that looks for files where scanning couldn''t complete.')]
    [System.Nullable[System.Boolean]] $ProcessingLimitExceeded

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfProcessingLimitExceeded parameter specifies an exception for the DLP rule that looks for files where scanning couldn''t complete.')]
    [System.Nullable[System.Boolean]] $ExceptIfProcessingLimitExceeded

    [DscProperty()]
    [System.ComponentModel.Description('The DocumentIsPasswordProtected parameter specifies a condition for the DLP rule that looks for password protected files (because the contents of the file can''t be inspected). Password detection only works for Office documents and .zip files.')]
    [System.Nullable[System.Boolean]] $DocumentIsPasswordProtected

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfDocumentIsPasswordProtected parameter specifies an exception for the DLP rule that looks for password protected files (because the contents of the file can''t be inspected). Password detection only works for Office documents and .zip files. ')]
    [System.Nullable[System.Boolean]] $ExceptIfDocumentIsPasswordProtected

    [DscProperty()]
    [System.ComponentModel.Description('The MessageTypeMatches parameter specifies a condition for the DLP rule that looks for types of SMIME message patterns.')]
    [System.String[]] $MessageTypeMatches

    [DscProperty()]
    [System.ComponentModel.Description('The FromScope parameter specifies whether messages from inside or outside the organisation are in scope for the DLP rule.')]
    [System.String[]] $FromScope

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfFromScope parameter specifies whether messages from inside or outside the organisation are in scope for the DLP rule.')]
    [System.String[]] $ExceptIfFromScope

    [DscProperty()]
    [System.ComponentModel.Description('The SubjectContainsWords parameter specifies a condition for the DLP rule that looks for words or phrases in the Subject field of messages. You can specify multiple words or phrases separated by commas.')]
    [System.String[]] $SubjectContainsWords

    [DscProperty()]
    [System.ComponentModel.Description('The SubjectMatchesPatterns parameter specifies a condition for the DLP rule that looks for text patterns in the Subject field of messages by using regular expressions.')]
    [System.String[]] $SubjectMatchesPatterns

    [DscProperty()]
    [System.ComponentModel.Description('The SubjectOrBodyContainsWords parameter specifies a condition for the rule that looks for words in the Subject field or body of messages.')]
    [System.String[]] $SubjectOrBodyContainsWords

    [DscProperty()]
    [System.ComponentModel.Description('The SubjectOrBodyMatchesPatterns parameter specifies a condition for the rule that looks for text patterns in the Subject field or body of messages.')]
    [System.String[]] $SubjectOrBodyMatchesPatterns

    [DscProperty()]
    [System.ComponentModel.Description('The ContentCharacterSetContainsWords parameter specifies a condition for the rule that looks for character set names in messages. You can specify multiple values separated by commas.')]
    [System.String[]] $ContentCharacterSetContainsWords

    [DscProperty()]
    [System.ComponentModel.Description('The DocumentNameMatchesPatterns parameter specifies a condition for the DLP rule that looks for text patterns in the name of message attachments by using regular expressions.')]
    [System.String[]] $DocumentNameMatchesPatterns

    [DscProperty()]
    [System.ComponentModel.Description('The DocumentNameMatchesWords parameter specifies a condition for the DLP rule that looks for words or phrases in the name of message attachments. ')]
    [System.String[]] $DocumentNameMatchesWords

    [DscProperty()]
    [System.ComponentModel.Description('he ExceptIfAnyOfRecipientAddressContainsWords parameter specifies an exception for the DLP rule that looks for words or phrases in recipient email addresses.')]
    [System.String[]] $ExceptIfAnyOfRecipientAddressContainsWords

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfAnyOfRecipientAddressMatchesPatterns parameter specifies an exception for the DLP rule that looks for text patterns in recipient email addresses by using regular expressions.')]
    [System.String[]] $ExceptIfAnyOfRecipientAddressMatchesPatterns

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfContentCharacterSetContainsWords parameter specifies an exception for the rule that looks for character set names in messages.')]
    [System.String[]] $ExceptIfContentCharacterSetContainsWords

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfContentPropertyContainsWords parameter specifies an exception for the DLP rule that''s based on a property match in content.')]
    [System.String[]] $ExceptIfContentPropertyContainsWords

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfDocumentNameMatchesPatterns parameter specifies an exception for the DLP rule that looks for text patterns in the name of message attachments by using regular expressions.')]
    [System.String[]] $ExceptIfDocumentNameMatchesPatterns

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfDocumentNameMatchesWords parameter specifies an exception for the DLP rule that looks for words or phrases in the name of message attachments.')]
    [System.String[]] $ExceptIfDocumentNameMatchesWords

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfFromAddressContainsWords parameter specifies an exception for the DLP rule that looks for words or phrases in the sender''s email address.')]
    [System.String[]] $ExceptIfFromAddressContainsWords

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfFromAddressMatchesPatterns parameter specifies an exception for the DLP rule that looks for text patterns in the sender''s email address by using regular expressions.')]
    [System.String[]] $ExceptIfFromAddressMatchesPatterns

    [DscProperty()]
    [System.ComponentModel.Description('The FromAddressContainsWords parameter specifies a condition for the DLP rule that looks for words or phrases in the sender''s email address.')]
    [System.String[]] $FromAddressContainsWords

    [DscProperty()]
    [System.ComponentModel.Description('The FromAddressMatchesPatterns parameter specifies a condition for the DLP rule that looks for text patterns in the sender''s email address by using regular expressions. ')]
    [System.String[]] $FromAddressMatchesPatterns

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfMessageTypeMatches parameter specifies an exception for the rule that looks for messages of the specified type.')]
    [System.String[]] $ExceptIfMessageTypeMatches

    [DscProperty()]
    [System.ComponentModel.Description('The RecipientDomainIs parameter specifies a condition for the DLP rule that looks for recipients with email addresses in the specified domains.')]
    [System.String[]] $RecipientDomainIs

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfRecipientDomainIs parameter specifies an exception for the DLP rule that looks for recipients with email addresses in the specified domains.')]
    [System.String[]] $ExceptIfRecipientDomainIs

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfSenderDomainIs parameter specifies an exception for the DLP rule that looks for messages from senders with email address in the specified domains. ')]
    [System.String[]] $ExceptIfSenderDomainIs

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfSenderIpRanges parameter specifies an exception for the DLP rule that looks for senders whose IP addresses matches the specified value, or fall within the specified ranges.')]
    [System.String[]] $ExceptIfSenderIPRanges

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfSentTo parameter specifies an exception for the DLP rule that looks for recipients in messages. You identify the recipients by email address.')]
    [System.String[]] $ExceptIfSentTo

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfSubjectContainsWords parameter specifies an exception for the DLP rule that looks for words or phrases in the Subject field of messages.')]
    [System.String[]] $ExceptIfSubjectContainsWords

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfSubjectMatchesPatterns parameter specifies an exception for the DLP rule that looks for text patterns in the Subject field of messages by using regular expressions.')]
    [System.String[]] $ExceptIfSubjectMatchesPatterns

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfSubjectOrBodyContainsWords parameter specifies an exception for the rule that looks for words in the Subject field or body of messages.')]
    [System.String[]] $ExceptIfSubjectOrBodyContainsWords

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfSubjectOrBodyMatchesPatterns parameter specifies an exception for the rule that looks for text patterns in the Subject field or body of messages.')]
    [System.String[]] $ExceptIfSubjectOrBodyMatchesPatterns

    [DscProperty()]
    [System.ComponentModel.Description('The DocumentContainsWords parameter specifies a condition for the DLP rule that looks for words in message attachments. Only supported attachment types are checked.')]
    [System.String[]] $DocumentContainsWords

    [DscProperty()]
    [System.ComponentModel.Description('The SentToMemberOf parameter specifies a condition for the DLP rule that looks for messages sent to members of distribution groups, dynamic distribution groups, or mail-enabled security groups.')]
    [System.String[]] $SentToMemberOf

    [DscProperty()]
    [System.ComponentModel.Description('The ContentIsNotLabeled parameter specifies if the content is labeled. A True or False condition.')]
    [System.Nullable[System.Boolean]] $ContentIsNotLabeled

    [DscProperty()]
    [System.ComponentModel.Description('The SetHeader The SetHeader parameter specifies an action for the DLP rule that adds or modifies a header field and value in the message header. You can specify multiple header name and value pairs separated by commas')]
    [System.String[]] $SetHeader

    [DscProperty()]
    [System.ComponentModel.Description('The ContentExtensionMatchesWords parameter specifies a condition for the DLP rule that looks for words in file name extensions. You can specify multiple words separated by commas.')]
    [System.String[]] $ContentExtensionMatchesWords

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfContentExtensionMatchesWords parameter specifies an exception for the DLP rule that looks for words in file name extensions. You can specify multiple words separated by commas.')]
    [System.String[]] $ExceptIfContentExtensionMatchesWords

    [DscProperty()]
    [System.ComponentModel.Description('The DocumentMatchesPatterns parameter specifies a condition for the DLP rule that looks for text patterns in the content of message attachments by using regular expressions. Only supported attachment types are checked. You can use this condition in DLP policies that are scoped only to Exchange.')]
    [System.String[]] $DocumentMatchesPatterns

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfDocumentContainsWords parameter specifies an exception for the DLP rule that looks for words in message attachments. Only supported attachment types are checked. Don''t use leading or trailing spaces. You can use this exception in DLP policies that are scoped only to Exchange.')]
    [System.String[]] $ExceptIfDocumentContainsWords

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfDocumentMatchesPatterns parameter specifies an exception for the DLP rule that looks for text patterns in the content of message attachments by using regular expressions. Only supported attachment types are checked. You can use this exception in DLP policies that are scoped only to Exchange.')]
    [System.String[]] $ExceptIfDocumentMatchesPatterns

    [DscProperty()]
    [System.ComponentModel.Description('The DocumentSizeOver parameter specifies a condition for the DLP rule that looks for messages where any attachment is greater than the specified size. When you enter a value, qualify the value with one of the following units: B (bytes), KB (kilobytes), MB (megabytes), GB (gigabytes), TB (terabytes). Unqualified values are typically treated as bytes, but small values might be rounded up to the nearest kilobyte. You can use this condition in DLP policies that are scoped only to Exchange.')]
    [System.String] $DocumentSizeOver

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfDocumentSizeOver parameter specifies an exception for the DLP rule that looks for messages where any attachment is greater than the specified size. When you enter a value, qualify the value with one of the following units: B (bytes), KB (kilobytes), MB (megabytes), GB (gigabytes), TB (terabytes). Unqualified values are typically treated as bytes, but small values might be rounded up to the nearest kilobyte. You can use this exception in DLP policies that are scoped only to Exchange.')]
    [System.String] $ExceptIfDocumentSizeOver

    [DscProperty()]
    [System.ComponentModel.Description('The MessageSizeOver parameter specifies a condition for the DLP rule that looks for messages larger than the specified size. The size includes the message and all attachments. When you enter a value, qualify the value with one of the following units: B (bytes), KB (kilobytes), MB (megabytes), GB (gigabytes), TB (terabytes). Unqualified values are typically treated as bytes, but small values might be rounded up to the nearest kilobyte. You can use this condition in DLP policies that are scoped only to Exchange.')]
    [System.String] $MessageSizeOver

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfMessageSizeOver parameter specifies an exception for the DLP rule that looks for messages larger than the specified size. The size includes the message and all attachments. When you enter a value, qualify the value with one of the following units: B (bytes), KB (kilobytes), MB (megabytes), GB (gigabytes), TB (terabytes). Unqualified values are typically treated as bytes, although small values might be rounded up to the nearest kilobyte. You can use this exception in DLP policies that are scoped only to Exchange.')]
    [System.String] $ExceptIfMessageSizeOver

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfAccessScope parameter specifies an exception for the DLP rule that''s based on the access scope of the content. The rule isn''t applied to content that matches the specified access scope. Valid values are: InOrganization: The rule isn''t applied to content that''s accessible or delivered to a recipient inside the organization. NotInOrganization: The rule isn''t applied to content that''s accessible or delivered to a recipient outside the organization. None: The exception isn''t used.')]
    [ValidateSet('InOrganization', 'NotInOrganization', 'None')]
    [System.String] $ExceptIfAccessScope

    [DscProperty()]
    [System.ComponentModel.Description('The NonBifurcatingAccessScope parameter specifies a condition for the DLP rule that looks for recipients in the specified access scope. The rule is applied to all copies of the message. Valid values are: HasInternal: At least one recipient is inside the organization. HasExternal: At least one recipient is outside the organization. None: The condition isn''t used. You can use this condition in DLP policies that are scoped only to Exchange.')]
    [ValidateSet('HasInternal', 'HasExternal', 'None')]
    [System.String] $NonBifurcatingAccessScope

    [DscProperty()]
    [System.ComponentModel.Description('The From parameter specifies a condition for the DLP rule that looks for messages from specific senders. You identify the senders by email address. You can use this condition in DLP policies that are scoped only to Exchange.')]
    [System.String[]] $From

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfFrom parameter specifies an exception for the DLP rule that looks for messages from specific senders. You identify the senders by email address. You can use this exception in DLP policies that are scoped only to Exchange.')]
    [System.String[]] $ExceptIfFrom

    [DscProperty()]
    [System.ComponentModel.Description('The FromMemberOf parameter specifies a condition for the DLP rule that looks for messages sent by group members. You identify the group by its email address.')]
    [System.String[]] $FromMemberOf

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfFromMemberOf parameter specifies an exception for the DLP rule that looks for messages sent by group members. You identify the group by its email address.')]
    [System.String[]] $ExceptIfFromMemberOf

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfSentToMemberOf parameter specifies an exception for the DLP rule that looks for messages sent to members of distribution groups, dynamic distribution groups, or mail-enabled security groups. You identify the groups by email address. You can use this exception in DLP policies that are scoped only to Exchange.')]
    [System.String[]] $ExceptIfSentToMemberOf

    [DscProperty()]
    [System.ComponentModel.Description('The SentTo parameter specifies a condition for the DLP rule that looks for recipients in messages. You identify the recipients by email address. You can use this condition in DLP policies that are scoped only to Exchange.')]
    [System.String[]] $SentTo

    [DscProperty()]
    [System.ComponentModel.Description('The SenderDomainIs parameter specifies a condition for the DLP rule that looks for messages from senders with email address in the specified domains. You can use this condition in DLP policies that are scoped only to Exchange.')]
    [System.String[]] $SenderDomainIs

    [DscProperty()]
    [System.ComponentModel.Description('The SenderIPRanges parameter specifies a condition for the DLP rule that looks for senders whose IP addresses matches the specified value, or fall within the specified ranges. Valid values are: Single IP address: For example, 192.168.1.1. IP address range: For example, 192.168.0.1-192.168.0.254. Classless InterDomain Routing (CIDR) IP address range: For example, 192.168.0.1/25.')]
    [System.String[]] $SenderIPRanges

    [DscProperty()]
    [System.ComponentModel.Description('The SenderAddressLocation parameter specifies where to look for sender addresses in conditions and exceptions that examine sender email addresses. Valid values are: Header: Only examine senders in the message headers (the From field). This value is the default. Envelope: Only examine senders from the message envelope (the MAIL FROM value used in SMTP message transmission, which is typically stored in the Return-Path field). HeaderOrEnvelope: Examine senders in the message header (the From field) and the message envelope (the Return-Path field). Message envelope searching is available only for the following conditions and exceptions: From and ExceptIfFrom, FromAddressContainsWords and ExceptIfFromAddressContainsWords, FromAddressMatchesPatterns and ExceptIfFromAddressMatchesPatterns, FromMemberOf and ExceptIfFromMemberOf, SenderDomainIs and ExceptIfSenderDomainIs.')]
    [ValidateSet('Header', 'Envelope', 'HeaderOrEnvelope')]
    [System.String] $SenderAddressLocation

    [DscProperty()]
    [System.ComponentModel.Description('The HeaderContainsWords parameter specifies a condition for the DLP rule that looks for words in a header field. Don''t use leading or trailing spaces. Use the format ''HeaderName:Value''. You can use this condition in DLP policies that are scoped only to Exchange.')]
    [System.String[]] $HeaderContainsWords

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfHeaderContainsWords parameter specifies an exception for the DLP rule that looks for words in a header field. Don''t use leading or trailing spaces. Use the format ''HeaderName:Value''. You can use this exception in DLP policies that are scoped only to Exchange.')]
    [System.String[]] $ExceptIfHeaderContainsWords

    [DscProperty()]
    [System.ComponentModel.Description('The HeaderMatchesPatterns parameter specifies a condition for the DLP rule that looks for text patterns in a header field by using regular expressions. Use the format ''HeaderName:Value''. You can use this condition in DLP policies that are scoped only to Exchange.')]
    [System.String[]] $HeaderMatchesPatterns

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfHeaderMatchesPatterns parameter specifies an exception for the DLP rule that looks for text patterns in a header field by using regular expressions. Use the format ''HeaderName:Value''. You can use this exception in DLP policies that are scoped only to Exchange.')]
    [System.String[]] $ExceptIfHeaderMatchesPatterns

    [DscProperty()]
    [System.ComponentModel.Description('The RecipientADAttributeContainsWords parameter specifies a condition for the DLP rule that looks for words in Active Directory attributes of message recipients. You can use any of the following Active Directory attributes: City, Company, Country or Region, CustomAttribute1 to CustomAttribute15, Department, DisplayName, Email Addresses, Fax, FirstName, HomePhoneNumber, Initials, LastName, Manager, Mobile Phone, Notes, Office, OtherFax, OtherHomePhone, Other Telephone, Pager, Phone, Post Office Box, State or Province, Street Address, Title, UserLogonName, Postal Code. Use the format ''Attribute:Value''. Don''t use words with leading or trailing spaces. When you specify multiple attributes, the OR operator is used. You can use this condition in DLP policies that are scoped only to Exchange.')]
    [System.String[]] $RecipientADAttributeContainsWords

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfRecipientADAttributeContainsWords parameter specifies an exception for the DLP rule that looks for words in Active Directory attributes of message recipients. You can use any of the following Active Directory attributes: City, Company, Country or Region, CustomAttribute1 to CustomAttribute15, Department, DisplayName, Email Addresses, Fax, FirstName, HomePhoneNumber, Initials, LastName, Manager, Mobile Phone, Notes, Office, OtherFax, OtherHomePhone, Other Telephone, Pager, Phone, Post Office Box, State or Province, Street Address, Title, UserLogonName, Postal Code. Use the format ''Attribute:Value''. Don''t use words with leading or trailing spaces. When you specify multiple attributes, the OR operator is used. You can use this exception in DLP policies that are scoped only to Exchange.')]
    [System.String[]] $ExceptIfRecipientADAttributeContainsWords

    [DscProperty()]
    [System.ComponentModel.Description('The RecipientADAttributeMatchesPatterns parameter specifies a condition for the DLP rule that looks for text patterns in Active Directory attributes of message recipients by using regular expressions. You can use any of the following Active Directory attributes: City, Company, Country or Region, CustomAttribute1 to CustomAttribute15, Department, DisplayName, Email Addresses, Fax, FirstName, HomePhoneNumber, Initials, LastName, Manager, Mobile Phone, Notes, Office, OtherFax, OtherHomePhone, Other Telephone, Pager, Phone, Post Office Box, State or Province, Street Address, Title, UserLogonName, Postal Code. Use the format ''Attribute:Value''. Don''t use words with leading or trailing spaces. When you specify multiple attributes, the OR operator is used. You can use this condition in DLP policies that are scoped only to Exchange.')]
    [System.String[]] $RecipientADAttributeMatchesPatterns

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfRecipientADAttributeMatchesPatterns parameter specifies an exception for the DLP rule that looks for text patterns in Active Directory attributes of message recipients by using regular expressions. You can use any of the following Active Directory attributes: City, Company, Country or Region, CustomAttribute1 to CustomAttribute15, Department, DisplayName, Email Addresses, Fax, FirstName, HomePhoneNumber, Initials, LastName, Manager, Mobile Phone, Notes, Office, OtherFax, OtherHomePhone, Other Telephone, Pager, Phone, Post Office Box, State or Province, Street Address, Title, UserLogonName, Postal Code. Use the format ''Attribute:Value''. Don''t use words with leading or trailing spaces. When you specify multiple attributes, the OR operator is used. You can use this exception in DLP policies that are scoped only to Exchange.')]
    [System.String[]] $ExceptIfRecipientADAttributeMatchesPatterns

    [DscProperty()]
    [System.ComponentModel.Description('The SenderADAttributeContainsWords parameter specifies a condition for the DLP rule that looks for words in Active Directory attributes of message senders. You can use any of the following Active Directory attributes: City, Company, Country or Region, CustomAttribute1 to CustomAttribute15, Department, DisplayName, Email Addresses, Fax, FirstName, HomePhoneNumber, Initials, LastName, Manager, Mobile Phone, Notes, Office, OtherFax, OtherHomePhone, Other Telephone, Pager, Phone, Post Office Box, State or Province, Street Address, Title, UserLogonName, Postal Code. Use the format ''Attribute:Value''. Don''t use words with leading or trailing spaces. When you specify multiple attributes, the OR operator is used. You can use this condition in DLP policies that are scoped only to Exchange.')]
    [System.String[]] $SenderADAttributeContainsWords

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfSenderADAttributeContainsWords parameter specifies an exception for the DLP rule that looks for words in Active Directory attributes of message senders. You can use any of the following Active Directory attributes: City, Company, Country or Region, CustomAttribute1 to CustomAttribute15, Department, DisplayName, Email Addresses, Fax, FirstName, HomePhoneNumber, Initials, LastName, Manager, Mobile Phone, Notes, Office, OtherFax, OtherHomePhone, Other Telephone, Pager, Phone, Post Office Box, State or Province, Street Address, Title, UserLogonName, Postal Code. Use the format ''Attribute:Value''. Don''t use words with leading or trailing spaces. When you specify multiple attributes, the OR operator is used. You can use this exception in DLP policies that are scoped only to Exchange.')]
    [System.String[]] $ExceptIfSenderADAttributeContainsWords

    [DscProperty()]
    [System.ComponentModel.Description('The SenderADAttributeMatchesPatterns parameter specifies a condition for the DLP rule that looks for text patterns in Active Directory attributes of message senders by using regular expressions. You can use any of the following Active Directory attributes: City, Company, Country or Region, CustomAttribute1 to CustomAttribute15, Department, DisplayName, Email Addresses, Fax, FirstName, HomePhoneNumber, Initials, LastName, Manager, Mobile Phone, Notes, Office, OtherFax, OtherHomePhone, Other Telephone, Pager, Phone, Post Office Box, State or Province, Street Address, Title, UserLogonName, Postal Code. Use the format ''Attribute:Value''. Don''t use words with leading or trailing spaces. When you specify multiple attributes, the OR operator is used. You can use this condition in DLP policies that are scoped only to Exchange.')]
    [System.String[]] $SenderADAttributeMatchesPatterns

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfSenderADAttributeMatchesPatterns parameter specifies an exception for the DLP rule that looks for text patterns in Active Directory attributes of message senders by using regular expressions. You can use any of the following Active Directory attributes: City, Company, Country or Region, CustomAttribute1 to CustomAttribute15, Department, DisplayName, Email Addresses, Fax, FirstName, HomePhoneNumber, Initials, LastName, Manager, Mobile Phone, Notes, Office, OtherFax, OtherHomePhone, Other Telephone, Pager, Phone, Post Office Box, State or Province, Street Address, Title, UserLogonName, Postal Code. Use the format ''Attribute:Value''. Don''t use words with leading or trailing spaces. When you specify multiple attributes, the OR operator is used. You can use this exception in DLP policies that are scoped only to Exchange.')]
    [System.String[]] $ExceptIfSenderADAttributeMatchesPatterns

    [DscProperty()]
    [System.ComponentModel.Description('The UnscannableDocumentExtensionIs parameter specifies a condition for the rule that looks for the specified true file extension when the files are unscannable. Irrespective of what the original file type is, this predicate matches based on the extension that is present in the name of the file.')]
    [System.String[]] $UnscannableDocumentExtensionIs

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfUnscannableDocumentExtensionIs parameter specifies an exception for the rule that looks for the specified true file extension when the files are unscannable. Irrespective of the original file type, this predicate matches based on the extension that is present in the name of the file.')]
    [System.String[]] $ExceptIfUnscannableDocumentExtensionIs

    [DscProperty()]
    [System.ComponentModel.Description('The WithImportance parameter specifies a condition for the rule that looks for messages with the specified importance level. Valid values are: Low, Normal, High. You can use this condition in DLP policies that are scoped only to Exchange.')]
    [ValidateSet('Low', 'Normal', 'High')]
    [System.String] $WithImportance

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfWithImportance parameter specifies an exception for the rule that looks for messages with the specified importance level. Valid values are: Low, Normal, High. You can use this exception in DLP policies that are scoped only to Exchange.')]
    [ValidateSet('Low', 'Normal', 'High')]
    [System.String] $ExceptIfWithImportance

    [DscProperty()]
    [System.ComponentModel.Description('The EvaluateRulePerComponent parameter specifies whether a match for conditions and exceptions in the rule is contained within the same message component. Valid values are: $true: A DLP rule match for conditions and exceptions must be in the same message component (for example, in the message body or in a single attachment). $false: A DLP rule match for conditions and exceptions can be anywhere in the message. This parameter works with the following conditions or exceptions only: Content contains, Attachment contains, Attachment is not labeled, File extension is.')]
    [System.Nullable[System.Boolean]] $EvaluateRulePerComponent

    [DscProperty()]
    [System.ComponentModel.Description('The EncryptRMSTemplate parameter specifies an action for the DLP rule that applies rights management service (RMS) templates to files. You identify the RMS template by name.')]
    [System.String] $EncryptRMSTemplate

    [DscProperty()]
    [System.ComponentModel.Description('The PrependSubject parameter specifies an action for the rule that adds text to add to the beginning of the Subject field of messages. The value for this parameter is the text that you specify. Consider ending the value for this parameter with a colon (:) and a space, or at least a space, to separate it from the original subject. You can use this condition in DLP policies that are scoped only to Exchange.')]
    [System.String] $PrependSubject

    [DscProperty()]
    [System.ComponentModel.Description('The RedirectMessageTo parameter specifies an action for the DLP rule that redirects the message to the specified email address. You can use this action in DLP policies that are scoped only to Exchange.')]
    [System.String[]] $RedirectMessageTo

    [DscProperty()]
    [System.ComponentModel.Description('The RemoveHeader parameter specifies an action for the DLP rule that removes a header field from the message header. This parameter uses the syntax ''HeaderName'' or ''HeaderName:HeaderValue''. The maximum header name length is 64 characters, and header names can''t contain spaces or colons ( : ). The maximum header value length is 128 characters. You can use this action in DLP policies that are scoped only to Exchange.')]
    [System.String[]] $RemoveHeader

    [DscProperty()]
    [System.ComponentModel.Description('The NotifyEmailCustomSubject parameter specifies the custom text in the subject line of email notification message that''s sent to recipients when the conditions of the rule are met.')]
    [System.String] $NotifyEmailCustomSubject

    [DscProperty()]
    [System.ComponentModel.Description('The NotifyPolicyTipCustomTextTranslations parameter specifies the localized policy tip text that''s shown when the conditions of the rule are met, based on the client settings. This parameter uses the syntax ''CultureCode:Text''. Valid culture codes are supported values from the Microsoft .NET Framework CultureInfo class.')]
    [System.String[]] $NotifyPolicyTipCustomTextTranslations

    [DscProperty()]
    [System.ComponentModel.Description('The NotifyPolicyTipDisplayOption parameter specifies a display option for the policy tip. Valid values are: Tip: Displays policy tip at the top of the mail. This value is the default. Dialog: Displays policy tip at the top of the mail and as a popup dialog (exchange only).')]
    [ValidateSet('Tip', 'Dialog')]
    [System.String] $NotifyPolicyTipDisplayOption

    [DscProperty()]
    [System.ComponentModel.Description('The NotifyPolicyTipUrl parameter specifies the URL in the popup dialog for Exchange workloads. This URL value has priority over the global: Set-PolicyConfig -ComplianceUrl.')]
    [System.String] $NotifyPolicyTipUrl

    [DscProperty()]
    [System.ComponentModel.Description('The NotifyUserType parameter specifies the type of notification that''s used for the rule. Valid values are: NotSet; Email; PolicyTip; Email,PolicyTip.')]
    [ValidateSet('NotSet', 'Email', 'PolicyTip', 'Email,PolicyTip')]
    [System.String] $NotifyUserType

    [DscProperty()]
    [System.ComponentModel.Description('The AddRecipients parameter specifies an action for the DLP rule that adds the specified recipients to email messages. You can use this action in DLP policies that are scoped only to Exchange.')]
    [MSFT_SCDLPAddRecipients] $AddRecipients

    [DscProperty()]
    [System.ComponentModel.Description('The ApplyBrandingTemplate parameter specifies an action for the DLP rule that applies a custom branding template for messages encrypted by Microsoft Purview Message Encryption. You identify the custom branding template by name.')]
    [System.String] $ApplyBrandingTemplate

    [DscProperty()]
    [System.ComponentModel.Description('The ApplyHtmlDisclaimer parameter specifies an action for the rule that adds disclaimer text to messages. You can use this condition in DLP policies that are scoped only to Exchange.')]
    [MSFT_SCDLPHtmlDisclaimer] $ApplyHtmlDisclaimer

    [DscProperty()]
    [System.ComponentModel.Description('The EnforcePortalAccess parameter specifies whether external recipients are required to view encrypted mail using the encrypted message portal when the ApplyBrandingTemplate action is also specified.')]
    [System.Nullable[System.Boolean]] $EnforcePortalAccess

    [DscProperty()]
    [System.ComponentModel.Description('The Moderate parameter specifies an action for the DLP rule that sends the email message to a moderator. You can use this action in DLP policies that are scoped only to Exchange.')]
    [MSFT_SCDLPModerate] $Moderate

    [DscProperty()]
    [System.ComponentModel.Description('The ModifySubject parameter uses regular expressions to find text patterns in the subject of the email message, and then modifies the subject with the text that you specify.')]
    [MSFT_SCDLPModifySubject] $ModifySubject

    [DscProperty()]
    [System.ComponentModel.Description('The RestrictAccess parameter specifies an action for the DLP rule that restricts an activity on content that matches the rule.')]
    [MSFT_SCDLPRestrictAccess[]] $RestrictAccess

    [DscProperty()]
    [System.ComponentModel.Description('The RestrictWebGrounding parameter specifies an action for the DLP rule that blocks web grounding.')]
    [System.Nullable[System.Boolean]] $RestrictWebGrounding

    [DscProperty()]
    [System.ComponentModel.Description('The DocumentCreatedBy parameter specifies a condition for the DLP rule that looks for documents that are created by the specified identity. This parameter applies to SharePoint and OneDrive workloads.')]
    [System.String[]] $DocumentCreatedBy

    [DscProperty()]
    [System.ComponentModel.Description('The SharedByIRMUserRisk parameter specifies the risk category of the user performing the violating action. Valid values are: FCB9FA93-6269-4ACF-A756-832E79B36A2A (Elevated Risk Level), 797C4446-5C73-484F-8E58-0CCA08D6DF6C (Moderate Risk Level), 75A4318B-94A2-4323-BA42-2CA6DB29AAFE (Minor Risk Level). This parameter applies to the Exchange, Teams, devices and Applications workloads.')]
    [System.String[]] $SharedByIRMUserRisk

    [DscProperty()]
    [System.ComponentModel.Description('Specify if this rule should exist or not.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the Exchange Global Admin')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Azure Active Directory application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Azure Active Directory tenant used for authentication.')]
    [System.String] $TenantId

    [DscProperty()]
    [System.ComponentModel.Description('Thumbprint of the Azure Active Directory application''s authentication certificate to use for authentication.')]
    [System.String] $CertificateThumbprint

    [DscProperty()]
    [System.ComponentModel.Description('Username can be made up to anything but password will be used for CertificatePassword')]
    [System.Management.Automation.PSCredential] $CertificatePassword

    [DscProperty()]
    [System.ComponentModel.Description('Path to certificate used in service principal usually a PFX file.')]
    [System.String] $CertificatePath

    [DscProperty()]
    [System.ComponentModel.Description('Managed ID being used for authentication.')]
    [System.Nullable[System.Boolean]] $ManagedIdentity

    [DscProperty()]
    [System.ComponentModel.Description('Access token used for authentication.')]
    [System.String[]] $AccessTokens

    [SCDLPComplianceRule] Get()
    {
        $NotifyAllowOverrideValue = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [SCDLPComplianceRule]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of DLPCompliancePolicy for $($this.Name)"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Name -ne $this.Name)
            {
                $null = $this.Connect('SecurityComplianceCenter')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullReturn = $this.GetBoundParameters()
                $nullReturn.Ensure = 'Absent'

                $PolicyRule = Invoke-M365DSCCommand -ScriptBlock { Get-DlpComplianceRule -Identity $this.Name -ErrorAction Stop } -SuppressNotFoundError

                if ($null -eq $PolicyRule -or $PolicyRule.Mode -eq 'PendingDeletion')
                {
                    Write-Verbose -Message "DLPComplianceRule $($this.Name) does not exist."
                    return $this.AsResult($nullReturn)
                }
            }
            else
            {
                $PolicyRule = $this.ExportedInstance
            }

            Write-Verbose "Found existing DLPComplianceRule $($this.Name)"

            # Cmdlet returns a string, but in order to properly validate valid values, we need to convert
            # to a String array
            $ArrayIncidentReportContent = @()

            if ($null -ne $PolicyRule.IncidentReportContent)
            {
                $ArrayIncidentReportContent = $PolicyRule.IncidentReportContent.Replace(' ', '').Split(',')
            }

            if ($null -ne $PolicyRule.NotifyAllowOverride)
            {
                $NotifyAllowOverrideValue = $PolicyRule.NotifyAllowOverride.Replace(' ', '').Split(',')
            }

            $anyOfRecipientAddressContainsWordsValue = $null
            if ($null -ne $PolicyRule.AnyOfRecipientAddressContainsWords -and $PolicyRule.AnyOfRecipientAddressContainsWords.Count -gt 0)
            {
                $anyOfRecipientAddressContainsWordsValue = $PolicyRule.AnyOfRecipientAddressContainsWords.Replace(' ', '').Split(',')
            }

            $exceptIfAnyOfRecipientAddressContainsWordsValue = $null
            if ($null -ne $PolicyRule.ExceptIfAnyOfRecipientAddressContainsWords -and $PolicyRule.ExceptIfAnyOfRecipientAddressContainsWords.Count -gt 0)
            {
                $exceptIfAnyOfRecipientAddressContainsWordsValue = $PolicyRule.ExceptIfAnyOfRecipientAddressContainsWords.Replace(' ', '').Split(',')
            }

            $anyOfRecipientAddressMatchesPatternsValue = $null
            if ($null -ne $PolicyRule.AnyOfRecipientAddressMatchesPatterns -and $PolicyRule.AnyOfRecipientAddressMatchesPatterns.Count -gt 0)
            {
                $anyOfRecipientAddressMatchesPatternsValue = $PolicyRule.AnyOfRecipientAddressMatchesPatterns.Replace(' ', '').Split(',')
            }

            $contentExtensionMatchesWordsValue = $null
            if ($null -ne $PolicyRule.ContentExtensionMatchesWords -and $PolicyRule.ContentExtensionMatchesWords.Count -gt 0)
            {
                $contentExtensionMatchesWordsValue = $PolicyRule.ContentExtensionMatchesWords.Replace(' ', '').Split(',')
            }

            $exceptIfContentExtensionMatchesWordsValue = $null
            if ($null -ne $PolicyRule.ExceptIfContentExtensionMatchesWords -and $PolicyRule.ExceptIfContentExtensionMatchesWords.Count -gt 0)
            {
                $exceptIfContentExtensionMatchesWordsValue = $PolicyRule.ExceptIfContentExtensionMatchesWords.Replace(' ', '').Split(',')
            }

            if ($null -ne $PolicyRule.AdvancedRule -and $PolicyRule.AdvancedRule.Count -gt 0)
            {
                $newAdvancedRule = $this.FormatAdvancedRuleWithoutConditionId($PolicyRule.AdvancedRule)
            }
            else
            {
                $newAdvancedRule = $null
            }

            $notifyUserTypeValue = $null
            if ($null -ne $PolicyRule.NotifyUserType)
            {
                $notifyUserTypeValue = $PolicyRule.NotifyUserType.Replace(' ', '')
            }

            $fancyDoubleQuotes = '[\u201C\u201D]'
            $result = @{
                Ensure                                       = 'Present'
                Name                                         = $PolicyRule.Name
                Policy                                       = $PolicyRule.ParentPolicyName
                AccessScope                                  = $PolicyRule.AccessScope
                BlockAccess                                  = $PolicyRule.BlockAccess
                BlockAccessScope                             = $PolicyRule.BlockAccessScope
                Comment                                      = $PolicyRule.Comment
                DisplayName                                  = $PolicyRule.DisplayName
                AdvancedRule                                 = $newAdvancedRule
                ContentContainsSensitiveInformation          = $this.ConvertToContainsSensitiveInformation($PolicyRule.ContentContainsSensitiveInformation)
                EndpointDlpRestrictions                      = [SCDLPComplianceRule]::ConvertSCDLPEndpointDlpRestrictions($PolicyRule.EndpointDlpRestrictions)
                ExceptIfContentContainsSensitiveInformation  = $this.ConvertToContainsSensitiveInformation($PolicyRule.ExceptIfContentContainsSensitiveInformation)
                ContentPropertyContainsWords                 = $PolicyRule.ContentPropertyContainsWords
                Disabled                                     = $PolicyRule.Disabled
                Quarantine                                   = $PolicyRule.Quarantine
                GenerateAlert                                = Get-M365DSCArrayFromProperty -PropertyValue $PolicyRule.GenerateAlert -ElementType ([System.String])
                GenerateIncidentReport                       = $PolicyRule.GenerateIncidentReport
                IncidentReportContent                        = $ArrayIncidentReportContent
                NotifyAllowOverride                          = $NotifyAllowOverrideValue
                NotifyEmailCustomText                        = [regex]::Replace($PolicyRule.NotifyEmailCustomText, $fancyDoubleQuotes, "`"")
                NotifyPolicyTipCustomText                    = [regex]::Replace($PolicyRule.NotifyPolicyTipCustomText, $fancyDoubleQuotes, "`"")
                NotifyUser                                   = $PolicyRule.NotifyUser
                ReportSeverityLevel                          = $PolicyRule.ReportSeverityLevel
                RuleErrorAction                              = $PolicyRule.RuleErrorAction
                RemoveRMSTemplate                            = $PolicyRule.RemoveRMSTemplate
                StopPolicyProcessing                         = $PolicyRule.StopPolicyProcessing
                DocumentIsUnsupported                        = $PolicyRule.DocumentIsUnsupported
                ExceptIfDocumentIsUnsupported                = $PolicyRule.ExceptIfDocumentIsUnsupported
                HasSenderOverride                            = $PolicyRule.HasSenderOverride
                ExceptIfHasSenderOverride                    = $PolicyRule.ExceptIfHasSenderOverride
                ProcessingLimitExceeded                      = $PolicyRule.ProcessingLimitExceeded
                ExceptIfProcessingLimitExceeded              = $PolicyRule.ExceptIfProcessingLimitExceeded
                DocumentIsPasswordProtected                  = $PolicyRule.DocumentIsPasswordProtected
                ExceptIfDocumentIsPasswordProtected          = $PolicyRule.ExceptIfDocumentIsPasswordProtected
                MessageTypeMatches                           = $PolicyRule.MessageTypeMatches
                ExceptIfMessageTypeMatches                   = $PolicyRule.ExceptIfMessageTypeMatches
                FromScope                                    = $PolicyRule.FromScope
                ExceptIfFromScope                            = $PolicyRule.ExceptIfFromScope
                SubjectContainsWords                         = $PolicyRule.SubjectContainsWords
                SubjectMatchesPatterns                       = $PolicyRule.SubjectMatchesPatterns
                SubjectOrBodyContainsWords                   = $PolicyRule.SubjectOrBodyContainsWords
                SubjectOrBodyMatchesPatterns                 = $PolicyRule.SubjectOrBodyMatchesPatterns
                ContentCharacterSetContainsWords             = $PolicyRule.ContentCharacterSetContainsWords
                DocumentNameMatchesPatterns                  = $PolicyRule.DocumentNameMatchesPatterns
                DocumentNameMatchesWords                     = $PolicyRule.DocumentNameMatchesWords
                ExceptIfAnyOfRecipientAddressMatchesPatterns = $PolicyRule.ExceptIfAnyOfRecipientAddressMatchesPatterns
                ExceptIfContentCharacterSetContainsWords     = $PolicyRule.ExceptIfContentCharacterSetContainsWords
                ExceptIfContentPropertyContainsWords         = $PolicyRule.ExceptIfContentPropertyContainsWords
                ExceptIfDocumentNameMatchesPatterns          = $PolicyRule.ExceptIfDocumentNameMatchesPatterns
                ExceptIfDocumentNameMatchesWords             = $PolicyRule.ExceptIfDocumentNameMatchesWords
                RecipientDomainIs                            = $PolicyRule.RecipientDomainIs
                ExceptIfRecipientDomainIs                    = $PolicyRule.ExceptIfRecipientDomainIs
                ExceptIfSenderDomainIs                       = $PolicyRule.ExceptIfSenderDomainIs
                ExceptIfSenderIPRanges                       = $PolicyRule.ExceptIfSenderIPRanges
                ExceptIfSentTo                               = $PolicyRule.ExceptIfSentTo
                ExceptIfSubjectContainsWords                 = $PolicyRule.ExceptIfSubjectContainsWords
                ExceptIfSubjectMatchesPatterns               = $PolicyRule.ExceptIfSubjectMatchesPatterns
                ExceptIfSubjectOrBodyContainsWords           = $PolicyRule.ExceptIfSubjectOrBodyContainsWords
                ExceptIfSubjectOrBodyMatchesPatterns         = $PolicyRule.ExceptIfSubjectOrBodyMatchesPatterns
                FromAddressMatchesPatterns                   = $PolicyRule.FromAddressMatchesPatterns
                FromAddressContainsWords                     = $PolicyRule.FromAddressContainsWords
                ExceptIfFromAddressContainsWords             = $PolicyRule.ExceptIfFromAddressContainsWords
                ExceptIfFromAddressMatchesPatterns           = $PolicyRule.ExceptIfFromAddressMatchesPatterns
                SentToMemberOf                               = $PolicyRule.SentToMemberOf
                DocumentContainsWords                        = $PolicyRule.DocumentContainsWords
                ContentIsNotLabeled                          = $PolicyRule.ContentIsNotLabeled
                SetHeader                                    = [SCDLPComplianceRule]::ConvertFromKeyValueTable($PolicyRule.SetHeader)
                AnyOfRecipientAddressContainsWords           = $anyOfRecipientAddressContainsWordsValue
                AnyOfRecipientAddressMatchesPatterns         = $anyOfRecipientAddressMatchesPatternsValue
                ExceptIfAnyOfRecipientAddressContainsWords   = $exceptIfAnyOfRecipientAddressContainsWordsValue
                ContentExtensionMatchesWords                 = $contentExtensionMatchesWordsValue
                ExceptIfContentExtensionMatchesWords         = $exceptIfContentExtensionMatchesWordsValue
                DocumentMatchesPatterns                      = $PolicyRule.DocumentMatchesPatterns
                ExceptIfDocumentContainsWords                = $PolicyRule.ExceptIfDocumentContainsWords
                ExceptIfDocumentMatchesPatterns              = $PolicyRule.ExceptIfDocumentMatchesPatterns
                DocumentSizeOver                             = $PolicyRule.DocumentSizeOver
                ExceptIfDocumentSizeOver                     = $PolicyRule.ExceptIfDocumentSizeOver
                MessageSizeOver                              = $PolicyRule.MessageSizeOver
                ExceptIfMessageSizeOver                      = $PolicyRule.ExceptIfMessageSizeOver
                ExceptIfAccessScope                          = $PolicyRule.ExceptIfAccessScope
                NonBifurcatingAccessScope                    = $PolicyRule.NonBifurcatingAccessScope
                From                                         = $PolicyRule.From
                ExceptIfFrom                                 = $PolicyRule.ExceptIfFrom
                FromMemberOf                                 = $PolicyRule.FromMemberOf
                ExceptIfFromMemberOf                         = $PolicyRule.ExceptIfFromMemberOf
                ExceptIfSentToMemberOf                       = $PolicyRule.ExceptIfSentToMemberOf
                SentTo                                       = $PolicyRule.SentTo
                SenderDomainIs                               = $PolicyRule.SenderDomainIs
                SenderIPRanges                               = $PolicyRule.SenderIPRanges
                SenderAddressLocation                        = $PolicyRule.SenderAddressLocation
                HeaderContainsWords                          = [SCDLPComplianceRule]::ConvertFromKeyValueTable($PolicyRule.HeaderContainsWords)
                ExceptIfHeaderContainsWords                  = [SCDLPComplianceRule]::ConvertFromKeyValueTable($PolicyRule.ExceptIfHeaderContainsWords)
                HeaderMatchesPatterns                        = [SCDLPComplianceRule]::ConvertFromKeyValueTable($PolicyRule.HeaderMatchesPatterns)
                ExceptIfHeaderMatchesPatterns                = [SCDLPComplianceRule]::ConvertFromKeyValueTable($PolicyRule.ExceptIfHeaderMatchesPatterns)
                RecipientADAttributeContainsWords            = [SCDLPComplianceRule]::ConvertFromKeyValueTable($PolicyRule.RecipientADAttributeContainsWords)
                ExceptIfRecipientADAttributeContainsWords    = [SCDLPComplianceRule]::ConvertFromKeyValueTable($PolicyRule.ExceptIfRecipientADAttributeContainsWords)
                RecipientADAttributeMatchesPatterns          = [SCDLPComplianceRule]::ConvertFromKeyValueTable($PolicyRule.RecipientADAttributeMatchesPatterns)
                ExceptIfRecipientADAttributeMatchesPatterns  = [SCDLPComplianceRule]::ConvertFromKeyValueTable($PolicyRule.ExceptIfRecipientADAttributeMatchesPatterns)
                SenderADAttributeContainsWords               = [SCDLPComplianceRule]::ConvertFromKeyValueTable($PolicyRule.SenderADAttributeContainsWords)
                ExceptIfSenderADAttributeContainsWords       = [SCDLPComplianceRule]::ConvertFromKeyValueTable($PolicyRule.ExceptIfSenderADAttributeContainsWords)
                SenderADAttributeMatchesPatterns             = [SCDLPComplianceRule]::ConvertFromKeyValueTable($PolicyRule.SenderADAttributeMatchesPatterns)
                ExceptIfSenderADAttributeMatchesPatterns     = [SCDLPComplianceRule]::ConvertFromKeyValueTable($PolicyRule.ExceptIfSenderADAttributeMatchesPatterns)
                UnscannableDocumentExtensionIs               = $PolicyRule.UnscannableDocumentExtensionIs
                ExceptIfUnscannableDocumentExtensionIs       = $PolicyRule.ExceptIfUnscannableDocumentExtensionIs
                WithImportance                               = $PolicyRule.WithImportance
                ExceptIfWithImportance                       = $PolicyRule.ExceptIfWithImportance
                EvaluateRulePerComponent                     = $PolicyRule.EvaluateRulePerComponent
                EncryptRMSTemplate                           = $PolicyRule.EncryptRMSTemplate
                PrependSubject                               = $PolicyRule.PrependSubject
                RedirectMessageTo                            = $PolicyRule.RedirectMessageTo
                RemoveHeader                                 = $PolicyRule.RemoveHeader
                NotifyEmailCustomSubject                     = $PolicyRule.NotifyEmailCustomSubject
                NotifyPolicyTipCustomTextTranslations        = $PolicyRule.NotifyPolicyTipCustomTextTranslations
                NotifyPolicyTipDisplayOption                 = $PolicyRule.NotifyPolicyTipDisplayOption
                NotifyPolicyTipUrl                           = $PolicyRule.NotifyPolicyTipUrl
                NotifyUserType                               = $notifyUserTypeValue
                AddRecipients                                = [SCDLPComplianceRule]::ConvertFromActionTable($PolicyRule.AddRecipients, @('AddManagerAsRecipientType', 'AddToRecipients', 'BlindCopyTo', 'CopyTo'))
                ApplyBrandingTemplate                        = $PolicyRule.ApplyBrandingTemplate
                ApplyHtmlDisclaimer                          = [SCDLPComplianceRule]::ConvertFromActionTable($PolicyRule.ApplyHtmlDisclaimer, @('FallbackAction', 'Location', 'Text'))
                EnforcePortalAccess                          = $PolicyRule.EnforcePortalAccess
                Moderate                                     = [SCDLPComplianceRule]::ConvertFromActionTable($PolicyRule.Moderate, @('ModerateMessageByManager', 'ModerateMessageByUser'))
                ModifySubject                                = [SCDLPComplianceRule]::ConvertFromActionTable($PolicyRule.ModifySubject, @('Patterns', 'ReplaceStrategy', 'SubjectText'))
                RestrictAccess                               = [SCDLPComplianceRule]::ConvertSCDLPEndpointDlpRestrictions($PolicyRule.RestrictAccess)
                RestrictWebGrounding                         = $PolicyRule.RestrictWebGrounding
                DocumentCreatedBy                            = $PolicyRule.DocumentCreatedBy
                SharedByIRMUserRisk                          = $PolicyRule.SharedByIRMUserRisk
            }

            $paramsToRemove = @()
            if (-not [System.String]::IsNullOrEmpty($PolicyRule.AdvancedRule))
            {
                foreach ($paramName in $result.Keys)
                {
                    if ($paramName -eq 'GenerateAlert')
                    {
                        continue
                    }

                    if ($null -eq $result[$paramName] -or '' -eq $result[$paramName] -or @() -eq $result[$paramName])
                    {
                        $paramsToRemove += $paramName
                    }
                }
            }

            foreach ($paramName in $paramsToRemove)
            {
                $result.Remove($paramName)
            }

            return $this.AsResult($result)
        }
        catch
        {
            $this.LogError($_, 'Error retrieving data:')

            throw
        }
    }

    [void] Set()
    {
        if ($this.RequiresPowerShellCore())
        {
            $null = $this.InvokeInPowerShellCore('Set')
            return
        }

        Write-Verbose -Message "Setting configuration of DLPComplianceRule for $($this.Name)"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $CurrentRule = $this.Get().ToHashtable()
        $boundParameters = $this.GetBoundParameters()

        if ($null -ne $boundParameters.AdvancedRule)
        {
            $newAdvancedRule = $boundParameters.AdvancedRule | ConvertFrom-Json | ConvertFrom-Json
            $newAdvancedRule.Condition = $this.AddAdvancedRuleConditionId($newAdvancedRule.Condition, $this.ResourceCache)
            $boundParameters.AdvancedRule = [SCDLPComplianceRule]::FormatJson(($newAdvancedRule | ConvertTo-Json -Depth 32))
        }

        $keyValueProperties = @(
            'SetHeader'
            'HeaderContainsWords'
            'ExceptIfHeaderContainsWords'
            'HeaderMatchesPatterns'
            'ExceptIfHeaderMatchesPatterns'
            'RecipientADAttributeContainsWords'
            'ExceptIfRecipientADAttributeContainsWords'
            'RecipientADAttributeMatchesPatterns'
            'ExceptIfRecipientADAttributeMatchesPatterns'
            'SenderADAttributeContainsWords'
            'ExceptIfSenderADAttributeContainsWords'
            'SenderADAttributeMatchesPatterns'
            'ExceptIfSenderADAttributeMatchesPatterns'
        )
        foreach ($propertyName in $keyValueProperties)
        {
            if ($null -ne $boundParameters[$propertyName])
            {
                $boundParameters[$propertyName] = [SCDLPComplianceRule]::ConvertToKeyValueTable($boundParameters[$propertyName])
            }
        }

        foreach ($propertyName in @('AddRecipients', 'ApplyHtmlDisclaimer', 'Moderate', 'ModifySubject'))
        {
            if ($null -ne $boundParameters[$propertyName])
            {
                $boundParameters[$propertyName] = [SCDLPComplianceRule]::ConvertToActionTable($this.$propertyName)
            }
        }

        if ($null -ne $boundParameters.RestrictAccess)
        {
            $restrictAccessValue = @()
            foreach ($restriction in $this.RestrictAccess)
            {
                $restrictAccessValue += @{
                    setting = $restriction.Setting
                    value   = $restriction.Value
                }
            }
            $boundParameters.RestrictAccess = $restrictAccessValue
        }

        if ($this.Ensure -eq 'Present' -and $CurrentRule.Ensure -eq 'Absent')
        {
            Write-Verbose "Rule {$($CurrentRule.Name)} doesn't exists but need to. Creating Rule."
            $createParameters = $boundParameters
            $CreationParams = Remove-M365DSCAuthenticationParameter -BoundParameters $createParameters
            if ($null -ne $CreationParams.ContentContainsSensitiveInformation)
            {
                $value = @()
                foreach ($item in $CreationParams.ContentContainsSensitiveInformation)
                {
                    if ($null -ne $item.groups)
                    {
                        $value += [SCDLPComplianceRule]::GetSCDLPSensitiveInformationGroups($item)
                    }
                    else
                    {
                        $value += [SCDLPComplianceRule]::GetSCDLPSensitiveInformation($item)
                    }
                }
                $CreationParams.ContentContainsSensitiveInformation = $value
            }

            if ($null -ne $CreationParams.ExceptIfContentContainsSensitiveInformation)
            {
                $value = @()
                foreach ($item in $CreationParams.ExceptIfContentContainsSensitiveInformation)
                {
                    if ($null -ne $item.groups)
                    {
                        $value += [SCDLPComplianceRule]::GetSCDLPSensitiveInformationGroups($item)
                    }
                    else
                    {
                        $value += [SCDLPComplianceRule]::GetSCDLPSensitiveInformation($item)
                    }
                }
                $CreationParams.ExceptIfContentContainsSensitiveInformation = $value
            }

            if ($null -ne $CreationParams.ContentContainsSensitiveInformation)
            {
                $CreationParams.Remove('AdvancedRule')
            }

            if ($null -ne $CreationParams.EndpointDlpRestrictions)
            {
                $CreationParams.EndpointDlpRestrictions = [SCDLPComplianceRule]::ConvertSCDLPEndpointDlpRestrictions($CreationParams.EndpointDlpRestrictions)
            }

            Write-Verbose -Message "Calling New-DLPComplianceRule with Values: $(Convert-M365DscHashtableToString -Hashtable $CreationParams)"
            New-DLPComplianceRule @CreationParams -Confirm:$false
        }
        elseif ($this.Ensure -eq 'Present' -and $CurrentRule.Ensure -eq 'Present')
        {
            Write-Verbose "Rule {$($CurrentRule.Name)} already exists and needs to get updated. Updating Rule."
            $updateParameters = $boundParameters
            $UpdateParams = Remove-M365DSCAuthenticationParameter -BoundParameters $updateParameters

            if ($null -ne $UpdateParams.ContentContainsSensitiveInformation)
            {
                $value = @()
                foreach ($item in $UpdateParams.ContentContainsSensitiveInformation)
                {
                    if ($null -ne $item.groups)
                    {
                        $value += [SCDLPComplianceRule]::GetSCDLPSensitiveInformationGroups($item)
                    }
                    else
                    {
                        $value += [SCDLPComplianceRule]::GetSCDLPSensitiveInformation($item)
                    }
                }
                $UpdateParams.ContentContainsSensitiveInformation = $value
            }

            if ($null -ne $UpdateParams.ExceptIfContentContainsSensitiveInformation)
            {
                $value = @()
                foreach ($item in $UpdateParams.ExceptIfContentContainsSensitiveInformation)
                {
                    if ($null -ne $item.groups)
                    {
                        $value += [SCDLPComplianceRule]::GetSCDLPSensitiveInformationGroups($item)
                    }
                    else
                    {
                        $value += [SCDLPComplianceRule]::GetSCDLPSensitiveInformation($item)
                    }
                }
                $UpdateParams.ExceptIfContentContainsSensitiveInformation = $value
            }

            if ($null -ne $UpdateParams.ContentContainsSensitiveInformation)
            {
                $UpdateParams.Remove('AdvancedRule')
            }

            if ($null -ne $UpdateParams.EndpointDlpRestrictions)
            {
                $UpdateParams.EndpointDlpRestrictions = [SCDLPComplianceRule]::ConvertSCDLPEndpointDlpRestrictions($UpdateParams.EndpointDlpRestrictions)
            }

            $UpdateParams.Remove('Name') | Out-Null
            $UpdateParams.Remove('Policy') | Out-Null
            $UpdateParams.Add('Identity', $this.Name)

            Write-Verbose "Updating Rule with values: $(Convert-M365DscHashtableToString -Hashtable $UpdateParams)"
            Set-DLPComplianceRule @UpdateParams -Confirm:$false
        }
        elseif ($this.Ensure -eq 'Absent' -and $CurrentRule.Ensure -eq 'Present')
        {
            Write-Verbose "Rule {$($CurrentRule.Name)} already exists but shouldn't. Deleting Rule."
            Remove-DLPComplianceRule -Identity $CurrentRule.Name -Confirm:$false
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    [System.Collections.Hashtable] GetCompareParameters()
    {
        return @{
            CompareRules = @(
                @{ Type = 'CustomCompare'; Name = 'SCDLPComplianceRule' }
                @{ Type = 'Normalize'; Paths = @('DocumentSizeOver', 'ExceptIfDocumentSizeOver', 'MessageSizeOver', 'ExceptIfMessageSizeOver'); Using = 'FormatSize' }
            )
        }
    }

    [string] Export()
    {
        if ($this.RequiresPowerShellCore())
        {
            return [string] $this.InvokeInPowerShellCore('Export')
        }

        $ConnectionMode = $this.Connect('SecurityComplianceCenter')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        try
        {
            [array]$rules = Get-DLPComplianceRule -ErrorAction Stop | Where-Object { $_.Mode -ne 'PendingDeletion' }

            $i = 1
            $dscContent = [System.Text.StringBuilder]::new()
            if ($rules.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }
            foreach ($rule in $rules)
            {
                if ($null -ne $Global:M365DSCExportResourceInstancesCount)
                {
                    $Global:M365DSCExportResourceInstancesCount++
                }

                Write-M365DSCHost -Message "    |---[$i/$($rules.Length)] $($rule.Name)" -DeferWrite

                $this.ExportedInstance = $rule
                $Results = $this.GetForExport(@{ Name = $rule.name; Policy = $rule.ParentPolicyName })

                # Purview ignores single conditions when AdvancedRule is specified
                if ($null -eq $Results.ContentContainsSensitiveInformation)
                {
                    foreach ($match in [regex]::Matches($rule.AdvancedRule, '"ConditionName":\s*"(\w+)"'))
                    {
                        $conditionName = $match.Groups[1].Value
                        $Results.Remove($conditionName) | Out-Null
                        $Results.Remove("ExceptIf$conditionName") | Out-Null
                    }
                }

                if ($null -ne $Results.ContentContainsSensitiveInformation)
                {
                    $complexTypeMapping = @(
                        @{
                            Name            = 'ContentContainsSensitiveInformation'
                            CimInstanceName = 'SCDLPContainsSensitiveInformation'
                        },
                        @{
                            Name            = 'Groups'
                            CimInstanceName = 'SCDLPContainsSensitiveInformationGroup'
                            IsArray         = $true
                        },
                        @{
                            Name            = 'SensitiveInformation'
                            CimInstanceName = 'SCDLPSensitiveInformation'
                            IsArray         = $true
                        },
                        @{
                            Name            = 'Labels'
                            CimInstanceName = 'SCDLPLabel'
                            IsArray         = $true
                        }
                    )

                    $complexTypeStringResult = Get-M365DSCDRGComplexTypeToString `
                        -ComplexObject $Results.ContentContainsSensitiveInformation `
                        -CIMInstanceName 'SCDLPContainsSensitiveInformation' `
                        -ComplexTypeMapping $complexTypeMapping
                    if (-not [String]::IsNullOrEmpty($complexTypeStringResult))
                    {
                        $Results.ContentContainsSensitiveInformation = $complexTypeStringResult
                    }
                    else
                    {
                        $Results.Remove('ContentContainsSensitiveInformation') | Out-Null
                    }
                }

                if ($null -ne $Results.ExceptIfContentContainsSensitiveInformation)
                {
                    $complexTypeMapping = @(
                        @{
                            Name            = 'ExceptIfContentContainsSensitiveInformation'
                            CimInstanceName = 'SCDLPContainsSensitiveInformation'
                        },
                        @{
                            Name            = 'Groups'
                            CimInstanceName = 'SCDLPContainsSensitiveInformationGroup'
                            IsArray         = $true
                        },
                        @{
                            Name            = 'SensitiveInformation'
                            CimInstanceName = 'SCDLPSensitiveInformation'
                            IsArray         = $true
                        },
                        @{
                            Name            = 'Labels'
                            CimInstanceName = 'SCDLPLabel'
                            IsArray         = $true
                        }
                    )

                    $complexTypeStringResult = Get-M365DSCDRGComplexTypeToString `
                        -ComplexObject $Results.ExceptIfContentContainsSensitiveInformation `
                        -CIMInstanceName 'SCDLPContainsSensitiveInformation' `
                        -ComplexTypeMapping $complexTypeMapping
                    if (-not [String]::IsNullOrEmpty($complexTypeStringResult))
                    {
                        $Results.ExceptIfContentContainsSensitiveInformation = $complexTypeStringResult
                    }
                    else
                    {
                        $Results.Remove('ExceptIfContentContainsSensitiveInformation') | Out-Null
                    }
                }

                if ($null -ne $Results.EndpointDlpRestrictions)
                {
                    $complexTypeStringResult = Get-M365DSCDRGComplexTypeToString `
                        -ComplexObject $Results.EndpointDlpRestrictions `
                        -CIMInstanceName 'SCDLPEndpointDlpRestriction' `
                        -IsArray
                    if (-not [String]::IsNullOrEmpty($complexTypeStringResult))
                    {
                        $Results.EndpointDlpRestrictions = $complexTypeStringResult
                    }
                    else
                    {
                        $Results.Remove('EndpointDlpRestrictions') | Out-Null
                    }
                }

                $actionClasses = @{
                    AddRecipients       = 'SCDLPAddRecipients'
                    ApplyHtmlDisclaimer = 'SCDLPHtmlDisclaimer'
                    Moderate            = 'SCDLPModerate'
                    ModifySubject       = 'SCDLPModifySubject'
                    RestrictAccess      = 'SCDLPRestrictAccess'
                }
                foreach ($action in $actionClasses.Keys)
                {
                    if ($null -ne $Results.$action)
                    {
                        $Results.$action = Get-M365DSCDRGComplexTypeToString `
                            -ComplexObject $Results.$action `
                            -CIMInstanceName $actionClasses.$action `
                            -IsArray:($action -eq 'RestrictAccess')
                    }
                }

                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential `
                    -NoEscape (@('ContentContainsSensitiveInformation', 'EndpointDlpRestrictions', 'ExceptIfContentContainsSensitiveInformation') + $actionClasses.Keys) `
                    -RawResults $this.RawExportResults

                [void]$dscContent.Append($currentDSCBlock)

                Save-M365DSCPartialExport -Content $currentDSCBlock `
                    -FileName $Global:PartialExportFileName
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
                $i++
            }

            return $dscContent.ToString()
        }
        catch
        {
            $this.LogError($_, 'Error during Export:')

            throw
        }
    }

    hidden [System.Object] AddAdvancedRuleConditionId([System.Object] $Condition, [System.Collections.Hashtable] $Cache)
    {
        for ($i = 0; $i -lt $Condition.SubConditions.Count; $i++)
        {
            $Condition.SubConditions[$i] = $this.AddAdvancedRuleConditionId($Condition.SubConditions[$i], $Cache)
        }

        if ([System.String]::IsNullOrEmpty($Condition.ConditionName))
        {
            return $Condition
        }

        $index = $Condition.ConditionName.IndexOf('ContentContainsSensitiveInformation')
        if ($index -ne -1)
        {
            if ($null -ne $Condition.Value.Groups.Sensitivetypes)
            {
                if ($null -eq $Cache['SensitiveInformationTypes'])
                {
                    $Cache['SensitiveInformationTypes'] = Get-DlpSensitiveInformationType
                }

                $sensitiveTypesValue = $Condition.Value.Groups.Sensitivetypes
                foreach ($stype in $sensitiveTypesValue)
                {
                    # Do not attempt to resolve trainable classifiers that have a classifier type set, e.g. MLModel
                    # See https://github.com/Microsoft365DSC/Microsoft365DSC/issues/7156
                    if ($null -eq $stype.Id -and [System.String]::IsNullOrEmpty($stype.Classifiertype))
                    {
                        $stype.Id = $Cache['SensitiveInformationTypes'] | Where-Object -FilterScript { $_.Name -eq $stype.Name } | Select-Object -ExpandProperty Id
                    }
                }
            }
        }

        return $Condition
    }

    hidden [System.String] FormatAdvancedRuleWithoutConditionId([System.String] $AdvancedRule)
    {
        $ruleObject = $AdvancedRule | ConvertFrom-Json

        $ruleObject.Condition = $this.RemoveAdvancedRuleConditionId($ruleObject.Condition)
        $newAdvancedRule = [SCDLPComplianceRule]::FormatJson(($ruleObject | ConvertTo-Json -Depth 32))
        return $newAdvancedRule | ConvertTo-Json -Compress
    }

    hidden [System.Object] RemoveAdvancedRuleConditionId([System.Object] $Condition)
    {
        for ($i = 0; $i -lt $Condition.SubConditions.Count; $i++)
        {
            $Condition.SubConditions[$i] = $this.RemoveAdvancedRuleConditionId($Condition.SubConditions[$i])
        }

        if ([System.String]::IsNullOrEmpty($Condition.ConditionName))
        {
            return $Condition
        }

        $index = $Condition.ConditionName.IndexOf('ContentContainsSensitiveInformation')
        if ($index -ne -1)
        {
            if ($null -eq $Condition.Value.Groups)
            {
                $Condition.Value = $Condition.Value | Select-Object * -ExcludeProperty Id
            }
            elseif ($null -ne $Condition.Value.Groups.Sensitivetypes)
            {
                $sensitiveTypesValue = $Condition.Value.Groups.Sensitivetypes
                foreach ($stype in $sensitiveTypesValue)
                {
                    if ($null -ne $stype.Id)
                    {
                        $stype.Id = $null
                    }
                }
            }
        }

        return $Condition
    }

    hidden [System.Collections.Hashtable] ConvertToContainsSensitiveInformation([System.Object] $SensitiveInformation)
    {
        if ($null -eq $SensitiveInformation)
        {
            return $null
        }

        if ($null -ne $SensitiveInformation.groups)
        {
            $shapedGroups = @()
            foreach ($group in $SensitiveInformation.groups)
            {
                $shapedGroup = @{}
                foreach ($key in $group.Keys)
                {
                    $shapedGroup[$key] = $group[$key]
                }

                $shapedTypes = @()
                foreach ($sensitiveType in $group.sensitivetypes)
                {
                    $shapedType = @{}
                    foreach ($key in $sensitiveType.Keys)
                    {
                        if ($key -in @('confidencelevel', 'rulePackId'))
                        {
                            continue
                        }
                        $shapedType[$key] = $sensitiveType[$key]
                    }
                    $shapedTypes += $shapedType
                }

                $null = $shapedGroup.Remove('sensitivetypes')
                if ($shapedTypes.Count -gt 0)
                {
                    $shapedGroup.SensitiveInformation = [array]$shapedTypes
                }
                $shapedGroups += $shapedGroup
            }

            return @{
                Groups   = [array]$shapedGroups
                Operator = $SensitiveInformation.operator
            }
        }

        $shapedInformation = @()
        foreach ($item in $SensitiveInformation)
        {
            $shapedItem = @{}
            foreach ($key in $item.Keys)
            {
                if ($key -in @('confidencelevel', 'rulePackId'))
                {
                    continue
                }
                $shapedItem[$key] = $item[$key]
            }
            $shapedInformation += $shapedItem
        }

        if ($shapedInformation.Count -eq 0)
        {
            return $null
        }

        return @{
            SensitiveInformation = [array]$shapedInformation
        }
    }

    hidden static [System.Object[]] GetSCDLPSensitiveInformationGroups([System.Object[]] $SensitiveInformationGroups)
    {
        $returnValue = @()
        $sits = @()
        $groups = @()

        $result = @{
            operator = $SensitiveInformationGroups.operator
        }

        foreach ($group in $SensitiveInformationGroups.groups)
        {
            $myGroup = [ordered]@{
                name = $group.name
            }
            if ($null -ne $group.operator)
            {
                $myGroup.Add('operator', $group.operator)
            }
            $sits = @()
            foreach ($item in $group.SensitiveInformation)
            {
                $sit = @{
                    name = $item.name
                }

                if ($null -ne $item.id)
                {
                    $sit.Add('id', $item.id)
                }

                if ($null -ne $item.maxconfidence)
                {
                    $sit.Add('maxconfidence', $item.maxconfidence)
                }

                if ($null -ne $item.minconfidence)
                {
                    $sit.Add('minconfidence', $item.minconfidence)
                }

                if ($null -ne $item.classifiertype)
                {
                    $sit.Add('classifiertype', $item.classifiertype)
                }

                if ($null -ne $item.mincount)
                {
                    $sit.Add('mincount', $item.mincount)
                }

                if ($null -ne $item.maxcount)
                {
                    $sit.Add('maxcount', $item.maxcount)
                }
                $sits += $sit
            }
            foreach ($item in $group.SensitiveTypes)
            {
                $sit = @{
                    name = $item.name
                }

                if ($null -ne $item.id)
                {
                    $sit.Add('id', $item.id)
                }

                if ($null -ne $item.maxconfidence)
                {
                    $sit.Add('maxconfidence', $item.maxconfidence)
                }

                if ($null -ne $item.minconfidence)
                {
                    $sit.Add('minconfidence', $item.minconfidence)
                }

                if ($null -ne $item.classifiertype)
                {
                    $sit.Add('classifiertype', $item.classifiertype)
                }

                if ($null -ne $item.mincount)
                {
                    $sit.Add('mincount', $item.mincount)
                }

                if ($null -ne $item.maxcount)
                {
                    $sit.Add('maxcount', $item.maxcount)
                }
                $sits += $sit
            }
            if ($sits.Length -gt 0)
            {
                $myGroup.Add('sensitivetypes', $sits)
            }
            $labels = @()
            foreach ($item in $group.labels)
            {
                $label = @{
                    name = $item.name
                }

                if ($null -ne $item.id)
                {
                    $label.Add('id', $item.id)
                }

                if ($null -ne $item.type)
                {
                    $label.Add('type', $item.type)
                }
                $labels += $label
            }
            if ($labels.Length -gt 0)
            {
                $myGroup.Add('labels', $labels)
            }
            $groups += $myGroup
        }
        $result.Add('groups', $groups)
        $returnValue += $result
        return $returnValue
    }

    hidden static [System.String[]] ConvertFromKeyValueTable([System.Object] $Table)
    {
        if ($null -eq $Table)
        {
            return $null
        }

        $entries = @()
        foreach ($key in $Table.Keys)
        {
            $entries += "$($key):$($Table[$key])"
        }

        return $entries
    }

    hidden static [System.Collections.Hashtable] ConvertToKeyValueTable([System.String[]] $Entries)
    {
        $table = @{}
        foreach ($entry in $Entries)
        {
            $key, $value = $entry -split ':', 2
            $table[$key] = $value
        }

        return $table
    }

    hidden static [System.Collections.Hashtable] ConvertFromActionTable([System.Object] $Action, [System.String[]] $PropertyNames)
    {
        if ($null -eq $Action)
        {
            return $null
        }

        $values = @{}
        foreach ($propertyName in $PropertyNames)
        {
            $values[$propertyName] = $Action[$propertyName]
            if ($propertyName -in @('AddToRecipients', 'BlindCopyTo', 'CopyTo', 'ModerateMessageByUser'))
            {
                $values[$propertyName] = @($Action[$propertyName] -split ',' -ne '')
            }
        }

        return $values
    }

    hidden static [System.Collections.Hashtable] ConvertToActionTable([System.Object] $Action)
    {
        $values = @{}
        foreach ($property in $Action.PSObject.Properties)
        {
            if ([System.String]::IsNullOrEmpty($property.Value))
            {
                continue
            }

            $values[$property.Name] = $property.Value
            if ($property.Name -in @('AddToRecipients', 'BlindCopyTo', 'CopyTo', 'ModerateMessageByUser'))
            {
                $values[$property.Name] = $property.Value -join ','
            }
        }

        return $values
    }

    hidden static [System.String] FormatJson([System.String] $json)
    {
        $indent = 0
        return ($json -split "`n" | ForEach-Object {
            if ($_ -match '[\}\]]\s*,?\s*$')
            {
                # This line ends with ] or }, decrement the indentation level
                $indent--
            }
            $line = ('  ' * $indent) + $($_.TrimStart() -replace '":  (["{[])', '": $1' -replace ':  ', ': ')
            if ($_ -match '[\{\[]\s*$')
            {
                # This line ends with [ or {, increment the indentation level
                $indent++
            }
            $line
        }) -join "`n"
    }

    hidden static [System.Object[]] ConvertSCDLPEndpointDlpRestrictions([System.Object[]] $EndpointDlpRestrictions)
    {
        if ($null -eq $EndpointDlpRestrictions)
        {
            return $null
        }

        $returnValue = @()
        foreach ($restriction in $EndpointDlpRestrictions)
        {
            $currentRestriction = @{}
            foreach ($propertyName in @('Setting', 'Value', 'Value2'))
            {
                if ($restriction -is [System.Collections.IDictionary])
                {
                    if ($restriction.Contains($propertyName) -and $null -ne $restriction[$propertyName])
                    {
                        $currentRestriction[$propertyName] = $restriction[$propertyName]
                    }
                }
                elseif ($null -ne $restriction.$propertyName)
                {
                    $currentRestriction[$propertyName] = $restriction.$propertyName
                }
            }
            $returnValue += $currentRestriction
        }

        return $returnValue
    }

    hidden static [System.Object[]] GetSCDLPSensitiveInformation([System.Object[]] $SensitiveInformationItems)
    {
        $returnValue = @()

        foreach ($item in $SensitiveInformationItems.SensitiveInformation)
        {
            $result = @{
                name = $item.name
            }

            if ($null -ne $item.id)
            {
                $result.Add('id', $item.id)
            }

            if ($null -ne $item.maxconfidence)
            {
                $result.Add('maxconfidence', $item.maxconfidence)
            }

            if ($null -ne $item.minconfidence)
            {
                $result.Add('minconfidence', $item.minconfidence)
            }

            if ($null -ne $item.classifiertype)
            {
                $result.Add('classifiertype', $item.classifiertype)
            }

            if ($null -ne $item.mincount)
            {
                $result.Add('mincount', $item.mincount)
            }

            if ($null -ne $item.maxcount)
            {
                $result.Add('maxcount', $item.maxcount)
            }
            $returnValue += $result
        }
        return $returnValue
    }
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

class MSFT_SCDLPEndpointDlpRestriction
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The Endpoint DLP restriction setting.')]
    [System.String] $Setting

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The Endpoint DLP restriction value.')]
    [System.String] $Value

    [DscProperty()]
    [System.ComponentModel.Description('Additional Endpoint DLP restriction value.')]
    [System.String] $Value2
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

class MSFT_SCDLPAddRecipients
{
    [DscProperty()]
    [System.ComponentModel.Description('Adds the sender''s manager as the specified recipient type.')]
    [ValidateSet('To', 'Cc', 'Bcc')]
    [System.String] $AddManagerAsRecipientType

    [DscProperty()]
    [System.ComponentModel.Description('The email addresses to add to the To field.')]
    [System.String[]] $AddToRecipients

    [DscProperty()]
    [System.ComponentModel.Description('The email addresses to add to the Bcc field.')]
    [System.String[]] $BlindCopyTo

    [DscProperty()]
    [System.ComponentModel.Description('The email addresses to add to the Cc field.')]
    [System.String[]] $CopyTo
}

class MSFT_SCDLPHtmlDisclaimer
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Specifies what to do if the HTML disclaimer can''t be added to a message.')]
    [ValidateSet('Wrap', 'Ignore', 'Reject')]
    [System.String] $FallbackAction

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Specifies where to insert the HTML disclaimer text in the body of messages.')]
    [ValidateSet('Append', 'Prepend')]
    [System.String] $Location

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Specifies the disclaimer text to add. Disclaimer text can include HTML tags and inline cascading style sheet (CSS) tags. You can add images using the IMG tag.')]
    [System.String] $Text
}

class MSFT_SCDLPModerate
{
    [DscProperty()]
    [System.ComponentModel.Description('Sends the message to the sender''s manager for moderation.')]
    [System.Nullable[System.Boolean]] $ModerateMessageByManager

    [DscProperty()]
    [System.ComponentModel.Description('The email addresses of the moderators.')]
    [System.String[]] $ModerateMessageByUser
}

class MSFT_SCDLPModifySubject
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The regular expressions to find in the subject. The maximum individual regular expression length is 128 characters. The maximum number of regular expressions is 10.')]
    [System.String[]] $Patterns

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Specifies whether the SubjectText value replaces the regular expression matches or is inserted at the beginning or the end of the subject.')]
    [ValidateSet('Replace', 'Append', 'Prepend')]
    [System.String] $ReplaceStrategy

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The text to insert into the subject.')]
    [System.String] $SubjectText
}

class MSFT_SCDLPRestrictAccess
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The activity to restrict, for example UploadText.')]
    [System.String] $Setting

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The restriction to apply to the activity.')]
    [ValidateSet('Audit', 'Block', 'None', 'Warn')]
    [System.String] $Value
}
