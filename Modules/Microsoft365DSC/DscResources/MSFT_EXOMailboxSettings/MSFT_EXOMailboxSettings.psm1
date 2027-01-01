using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class EXOMailboxSettings : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The display name of the Shared Mailbox')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('Associated retention policy.')]
    [System.String] $RetentionPolicy

    [DscProperty()]
    [System.ComponentModel.Description('Associated address book policy.')]
    [System.String] $AddressBookPolicy

    [DscProperty()]
    [System.ComponentModel.Description('Associated role assignment policy.')]
    [System.String] $RoleAssignmentPolicy

    [DscProperty()]
    [System.ComponentModel.Description('Associated sharing policy.')]
    [System.String] $SharingPolicy

    [DscProperty()]
    [System.ComponentModel.Description('The name of the Time Zone to assign to the mailbox')]
    [System.String] $TimeZone

    [DscProperty()]
    [System.ComponentModel.Description('The code of the Locale to assign to the mailbox')]
    [System.String] $Locale

    [DscProperty()]
    [System.ComponentModel.Description('The AuditEnabled parameter specifies whether to enable or disable mailbox audit logging for the mailbox. If auditing is enabled, actions specified in the AuditAdmin, AuditDelegate, and AuditOwner parameters are logged')]
    [System.Nullable[System.Boolean]] $AuditEnabled

    [DscProperty()]
    [System.ComponentModel.Description('The AuditLogAgeLimit parameter specifies the maximum age of audit log entries for the mailbox. Log entries older than the specified value are removed. The default value is 90 days. To specify a value, enter it as a time span: dd.hh:mm:ss where dd = days, hh = hours, mm = minutes, and ss = seconds.')]
    [System.String] $AuditLogAgeLimit

    [DscProperty()]
    [System.ComponentModel.Description('The AuditAdmin parameter specifies the mailbox operations to log for administrators as part of mailbox audit logging. Valid values are: None, AddFolderPermissions, ApplyRecord, Copy, Create, FolderBind, HardDelete, ModifyFolderPermissions, Move, MoveToDeletedItems, RecordDelete, RemoveFolderPermissions, SendAs, SendOnBehalf, SoftDelete, Update, UpdateFolderPermissions, UpdateCalendarDelegation, UpdateInboxRules. The AuditEnabled parameter must be set to $true to enable mailbox audit logging.')]
    [System.String[]] $AuditAdmin

    [DscProperty()]
    [System.ComponentModel.Description('The AuditDelegate parameter specifies the mailbox operations to log for delegate users as part of mailbox audit logging. Valid values are: None, AddFolderPermissions, ApplyRecord, Create, FolderBind, HardDelete, ModifyFolderPermissions, Move, MoveToDeletedItems, RecordDelete, RemoveFolderPermissions, SendAs, SendOnBehalf, SoftDelete, Update, UpdateFolderPermissions, UpdateInboxRules. The AuditEnabled parameter must be set to $true to enable mailbox audit logging.')]
    [System.String[]] $AuditDelegate

    [DscProperty()]
    [System.ComponentModel.Description('The AuditOwner parameter specifies the mailbox operations to log for mailbox owners as part of mailbox audit logging. Valid values include: None, AddFolderPermissions, ApplyRecord, Create, HardDelete, MailboxLogin, ModifyFolderPermissions, Move, MoveToDeletedItems, RecordDelete, RemoveFolderPermissions, SoftDelete, Update, UpdateFolderPermissions, UpdateCalendarDelegation, UpdateInboxRules. The AuditEnabled parameter must be set to $true to enable mailbox audit logging.')]
    [System.String[]] $AuditOwner

    [DscProperty()]
    [System.ComponentModel.Description('The DefaultAuditSet parameter specifies whether to revert the mailbox operations that are logged in the mailbox audit log back to the set of default operations for the specified logon type. Valid values are: Admin: Reverts the mailbox operations to log for administrators back to the default list of operations. Delegate: Reverts the mailbox operations to log for delegate users back to the default list of operations. Owner: Reverts the mailbox operations to log for mailbox owners back to the default list of operations. With on-by-default mailbox auditing in the cloud-based service, a set of mailbox operations are logged by default for each logon type. This list of operations is managed by Microsoft, and new mailbox operations are automatically added to auditing as they''re released. If you change the list of mailbox operations for any logon type (by using the AuditAdmin, AuditDelegate, or AuditOwner parameters), any new mailbox operation released by Microsoft aren''t audited. You need to explicitly add new mailbox operations to the list of operations for a logon type. Use this parameter to revert the mailbox back to the Microsoft-managed list of mailbox operations that are audited for a logon type. Specify a logon type either in this parameter or with its own list of operations. A logon type is only removed from this parameter when its own list of operations is specified.')]
    [ValidateSet('Admin', 'Delegate', 'Owner')]
    [System.String[]] $DefaultAuditSet

    [DscProperty()]
    [System.ComponentModel.Description('The DateFormat parameter specifies a valid date format based on the current or specified language for the mailbox.')]
    [System.String] $DateFormat

    [DscProperty()]
    [System.ComponentModel.Description('The DeliverToMailboxAndForward parameter specifies the message delivery behavior when a forwarding address is specified by the ForwardingAddress or ForwardingSmtpAddress parameters.')]
    [System.Nullable[System.Boolean]] $DeliverToMailboxAndForward

    [DscProperty()]
    [System.ComponentModel.Description('The ExternalOofOptions parameter specifies the automatic replies or Out of Office (also known OOF) message options that are available for the mailbox.')]
    [ValidateSet('External', 'InternalOnly')]
    [System.String] $ExternalOofOptions

    [DscProperty()]
    [System.ComponentModel.Description('The ForwardingAddress parameter specifies a forwarding address in your organization for messages that are sent to this mailbox. Use the primary SMTP address.')]
    [System.String] $ForwardingAddress

    [DscProperty()]
    [System.ComponentModel.Description('The ForwardingSmtpAddress parameter specifies a forwarding SMTP address for messages that are sent to this mailbox. If you configure values for both the ForwardingAddress and ForwardingSmtpAddress parameters, the value of ForwardingSmtpAddress is ignored.')]
    [System.String] $ForwardingSmtpAddress

    [DscProperty()]
    [System.ComponentModel.Description('The GrantSendOnBehalfTo parameter specifies who can send on behalf of this mailbox. Use the primary SMTP addresses.')]
    [System.String[]] $GrantSendOnBehalfTo

    [DscProperty()]
    [System.ComponentModel.Description('The HiddenFromAddressListsEnabled parameter specifies whether this recipient is visible in address lists.')]
    [System.Nullable[System.Boolean]] $HiddenFromAddressListsEnabled

    [DscProperty()]
    [System.ComponentModel.Description('The IssueWarningQuota parameter specifies the warning threshold for the size of the mailbox. If the mailbox reaches or exceeds this size, the user receives a descriptive warning message. A valid value is a number up to 1.999999999 terabytes (2199023254528 bytes) or the value unlimited. When you enter a number, you can qualify it with one of the following units: B (bytes), KB (kilobytes), MB (megabytes), GB (gigabytes), TB (terabytes). Unqualified values are typically treated as bytes, but small values might be rounded up to the nearest kilobyte. The IssueWarningQuota value must be less than or equal to the ProhibitSendReceiveQuota value. In Exchange Online, the quota value is determined by the subscriptions and licenses that administrators purchase and assign in the Microsoft 365 admin center. You can lower the quota value, and you might be able to raise the quota, but you can''t exceed the maximum value that''s allowed by the subscription or license. In Exchange Online, you can''t use this parameter on public folder mailboxes.')]
    [System.String] $IssueWarningQuota

    [DscProperty()]
    [System.ComponentModel.Description('The LitigationHoldDuration parameter specifies how long mailbox items are held if the mailbox is placed on litigation hold. The duration is calculated from the date a mailbox item is received or created. A valid value is an integer that represents the number of days, or the value unlimited. The default value is unlimited, which means items are held indefinitely or until the hold is removed. Enter the number of days as a time span, for example 30.00:00:00. Requires LitigationHoldEnabled.')]
    [System.String] $LitigationHoldDuration

    [DscProperty()]
    [System.ComponentModel.Description('The LitigationHoldEnabled parameter specifies whether to place the mailbox on litigation hold. Valid values are: $true: The mailbox is on litigation hold. $false: The mailbox isn''t on litigation hold. This value is the default. After a mailbox is placed on litigation hold, messages can''t be deleted from the mailbox. Deleted items and all versions of changed items are retained in the Recoverable Items folder. Items that are purged from the dumpster are also retained and the items are held indefinitely. If you enable litigation hold, single-item recovery quotas aren''t applied. Placing public folder mailboxes on Litigation Hold isn''t supported. To place public folder mailboxes on hold, create an In-Place Hold by using the New-MailboxSearch cmdlet with the InPlaceHoldEnabled parameter.')]
    [System.Nullable[System.Boolean]] $LitigationHoldEnabled

    [DscProperty()]
    [System.ComponentModel.Description('The MailTip parameter specifies the custom MailTip text for this recipient. The MailTip is shown to senders when they start drafting an email message to this recipient.')]
    [System.String] $MailTip

    [DscProperty()]
    [System.ComponentModel.Description('The MaxReceiveSize parameter specifies the maximum size of a message that can be sent to the mailbox. Messages larger than the maximum size are rejected.')]
    [System.String] $MaxReceiveSize

    [DscProperty()]
    [System.ComponentModel.Description('The MaxSendSize parameter specifies the maximum size of a message that can be sent by the mailbox.')]
    [System.String] $MaxSendSize

    [DscProperty()]
    [System.ComponentModel.Description('The MessageCopyForSendOnBehalfEnabled parameter specifies whether to copy the sender for messages that are sent from a mailbox by users that have the "send on behalf of" permission.')]
    [System.Nullable[System.Boolean]] $MessageCopyForSendOnBehalfEnabled

    [DscProperty()]
    [System.ComponentModel.Description('The MessageCopyForSentAsEnabled parameter specifies whether to copy the sender for messages that are sent from a mailbox by users that have the "send as" permission.')]
    [System.Nullable[System.Boolean]] $MessageCopyForSentAsEnabled

    [DscProperty()]
    [System.ComponentModel.Description('The MessageCopyForSMTPClientSubmissionEnabled parameter specifies whether to copy the sender for messages that are sent using SMTP client submission (SMTP AUTH).')]
    [System.Nullable[System.Boolean]] $MessageCopyForSMTPClientSubmissionEnabled

    [DscProperty()]
    [System.ComponentModel.Description('The ProhibitSendQuota parameter specifies a size limit for the mailbox. If the mailbox reaches or exceeds this size, the mailbox can''t send new messages, and the user receives a descriptive warning message. A valid value is a number up to 1.999999999 terabytes (2199023254528 bytes) or the value unlimited. When you enter a number, you can qualify it with one of the following units: B (bytes), KB (kilobytes), MB (megabytes), GB (gigabytes), TB (terabytes). Unqualified values are typically treated as bytes, but small values might be rounded up to the nearest kilobyte. The ProhibitSendQuota value must be less than or equal to the ProhibitSendReceiveQuota value. In Exchange Online, the quota value is determined by the subscriptions and licenses that administrators purchase and assign in the Microsoft 365 admin center. You can lower the quota value, and you might be able to raise the quota, but you can''t exceed the maximum value that''s allowed by the subscription or license. In Exchange Online, you can''t use this parameter on public folder mailboxes.')]
    [System.String] $ProhibitSendQuota

    [DscProperty()]
    [System.ComponentModel.Description('The ProhibitSendReceiveQuota parameter specifies a size limit for the mailbox. If the mailbox reaches or exceeds this size, the mailbox can''t send or receive new messages. Messages sent to the mailbox are returned to the sender with a descriptive error message. This value effectively determines the maximum size of the mailbox. A valid value is a number up to 1.999999999 terabytes (2199023254528 bytes) or the value unlimited. When you enter a number, you can qualify it with one of the following units: B (bytes), KB (kilobytes), MB (megabytes), GB (gigabytes), TB (terabytes). Unqualified values are typically treated as bytes, but small values might be rounded up to the nearest kilobyte. The value must be greater than or equal to the ProhibitSendQuota or IssueWarningQuota values. In Exchange Online, the quota value is determined by the subscriptions and licenses that administrators purchase and assign in the Microsoft 365 admin center. You can lower the quota value, but you can''t exceed the maximum value that''s allowed by the subscription or license. In Exchange Online, you can''t use this parameter on public folder mailboxes.')]
    [System.String] $ProhibitSendReceiveQuota

    [DscProperty()]
    [System.ComponentModel.Description('The RecipientLimits parameter specifies the maximum number of recipients allowed in messages sent by the mailbox. In the cloud-based service, a valid value is an integer from 1 to 1000. The default value is 500.')]
    [System.String] $RecipientLimits

    [DscProperty()]
    [System.ComponentModel.Description('The RequireSenderAuthenticationEnabled parameter specifies whether to accept messages only from authenticated (internal) senders.')]
    [System.Nullable[System.Boolean]] $RequireSenderAuthenticationEnabled

    [DscProperty()]
    [System.ComponentModel.Description('The RetainDeletedItemsFor parameter specifies the length of time to keep soft-deleted items for the mailbox. To specify a value, enter it as a time span: dd.hh:mm:ss where dd = days, hh = hours, mm = minutes, and ss = seconds.')]
    [System.String] $RetainDeletedItemsFor

    [DscProperty()]
    [System.ComponentModel.Description('The RetentionHoldEnabled parameter specifies whether the mailbox is placed on retention hold. Placing the mailbox on retention hold temporarily suspends the processing of retention policies or managed folder mailbox policies for the mailbox (for example, when the user is on vacation).')]
    [System.Nullable[System.Boolean]] $RetentionHoldEnabled

    [DscProperty()]
    [System.ComponentModel.Description('The SingleItemRecoveryEnabled parameter specifies whether to prevent the Recoverable Items folder from being purged.')]
    [System.Nullable[System.Boolean]] $SingleItemRecoveryEnabled

    [DscProperty()]
    [System.ComponentModel.Description('The TimeFormat parameter specifies a valid time format based on the current or specified language value for the mailbox.')]
    [System.String] $TimeFormat

    [DscProperty()]
    [System.ComponentModel.Description('The AcceptMessagesOnlyFromSendersOrMembers parameter specifies who is allowed to send messages to this recipient. Messages from other senders are rejected. Valid values for this parameter are individual senders and groups in your organization. Use the primary SMTP addresses.')]
    [System.String[]] $AcceptMessagesOnlyFromSendersOrMembers

    [DscProperty()]
    [System.ComponentModel.Description('The RejectMessagesFromSendersOrMembers parameter specifies who isn''t allowed to send messages to this recipient. Messages from these senders are rejected. Valid values for this parameter are individual senders and groups in your organization. Individual senders are mailboxes, mail users, and mail contacts. Groups are distribution groups, mail-enabled security groups, and dynamic distribution groups. Specifying a group means all members of the group aren''t allowed to send messages to this recipient. Use the primary SMTP addresses.')]
    [System.String[]] $RejectMessagesFromSendersOrMembers

    [DscProperty()]
    [System.ComponentModel.Description('The CalendarRepairDisabled parameter specifies whether to prevent calendar items in the mailbox from being repaired by the Calendar Repair Assistant.')]
    [System.Nullable[System.Boolean]] $CalendarRepairDisabled

    [DscProperty()]
    [System.ComponentModel.Description('The CalendarVersionStoreDisabled parameter specifies whether to prevent calendar changes in the mailbox from being logged.')]
    [System.Nullable[System.Boolean]] $CalendarVersionStoreDisabled

    [DscProperty()]
    [System.ComponentModel.Description('The CustomAttribute1 parameter specifies the value of the CustomAttribute1.')]
    [System.String] $CustomAttribute1

    [DscProperty()]
    [System.ComponentModel.Description('The CustomAttribute2 parameter specifies the value of the CustomAttribute2.')]
    [System.String] $CustomAttribute2

    [DscProperty()]
    [System.ComponentModel.Description('The CustomAttribute3 parameter specifies the value of the CustomAttribute3.')]
    [System.String] $CustomAttribute3

    [DscProperty()]
    [System.ComponentModel.Description('The CustomAttribute4 parameter specifies the value of the CustomAttribute4.')]
    [System.String] $CustomAttribute4

    [DscProperty()]
    [System.ComponentModel.Description('The CustomAttribute5 parameter specifies the value of the CustomAttribute5.')]
    [System.String] $CustomAttribute5

    [DscProperty()]
    [System.ComponentModel.Description('The CustomAttribute6 parameter specifies the value of the CustomAttribute6.')]
    [System.String] $CustomAttribute6

    [DscProperty()]
    [System.ComponentModel.Description('The CustomAttribute7 parameter specifies the value of the CustomAttribute7.')]
    [System.String] $CustomAttribute7

    [DscProperty()]
    [System.ComponentModel.Description('The CustomAttribute8 parameter specifies the value of the CustomAttribute8.')]
    [System.String] $CustomAttribute8

    [DscProperty()]
    [System.ComponentModel.Description('The CustomAttribute9 parameter specifies the value of the CustomAttribute9.')]
    [System.String] $CustomAttribute9

    [DscProperty()]
    [System.ComponentModel.Description('The CustomAttribute10 parameter specifies the value of the CustomAttribute10.')]
    [System.String] $CustomAttribute10

    [DscProperty()]
    [System.ComponentModel.Description('The CustomAttribute11 parameter specifies the value of the CustomAttribute11.')]
    [System.String] $CustomAttribute11

    [DscProperty()]
    [System.ComponentModel.Description('The CustomAttribute12 parameter specifies the value of the CustomAttribute12.')]
    [System.String] $CustomAttribute12

    [DscProperty()]
    [System.ComponentModel.Description('The CustomAttribute13 parameter specifies the value of the CustomAttribute13.')]
    [System.String] $CustomAttribute13

    [DscProperty()]
    [System.ComponentModel.Description('The CustomAttribute14 parameter specifies the value of the CustomAttribute14.')]
    [System.String] $CustomAttribute14

    [DscProperty()]
    [System.ComponentModel.Description('The CustomAttribute15 parameter specifies the value of the CustomAttribute15.')]
    [System.String] $CustomAttribute15

    [DscProperty()]
    [System.ComponentModel.Description('The ElcProcessingDisabled parameter specifies whether to prevent the Managed Folder Assistant from processing the mailbox.')]
    [System.Nullable[System.Boolean]] $ElcProcessingDisabled

    [DscProperty()]
    [System.ComponentModel.Description('The EmailAddresses parameter specifies all email addresses (proxy addresses) for the recipient, excluding the primary SMTP address. Only SMTP addresses are managed.')]
    [System.String[]] $EmailAddresses

    [DscProperty()]
    [System.ComponentModel.Description('The ExtensionCustomAttribute1 parameter specifies the value of the ExtensionCustomAttribute1.')]
    [System.String[]] $ExtensionCustomAttribute1

    [DscProperty()]
    [System.ComponentModel.Description('The ExtensionCustomAttribute2 parameter specifies the value of the ExtensionCustomAttribute2.')]
    [System.String[]] $ExtensionCustomAttribute2

    [DscProperty()]
    [System.ComponentModel.Description('The ExtensionCustomAttribute3 parameter specifies the value of the ExtensionCustomAttribute3.')]
    [System.String[]] $ExtensionCustomAttribute3

    [DscProperty()]
    [System.ComponentModel.Description('The ExtensionCustomAttribute4 parameter specifies the value of the ExtensionCustomAttribute4.')]
    [System.String[]] $ExtensionCustomAttribute4

    [DscProperty()]
    [System.ComponentModel.Description('The ExtensionCustomAttribute5 parameter specifies the value of the ExtensionCustomAttribute5.')]
    [System.String[]] $ExtensionCustomAttribute5

    [DscProperty()]
    [System.ComponentModel.Description('The MailTipTranslations parameter specifies additional languages for the custom MailTip text that''s defined by the MailTip parameter. Requires MailTip.')]
    [System.String[]] $MailTipTranslations

    [DscProperty()]
    [System.ComponentModel.Description('The MessageTrackingReadStatusEnabled parameter specifies whether to include detailed information in delivery reports for messages sent to the mailbox.')]
    [System.Nullable[System.Boolean]] $MessageTrackingReadStatusEnabled

    [DscProperty()]
    [System.ComponentModel.Description('The ModeratedBy parameter specifies one or more moderators for this recipient. A moderator approves messages sent to the recipient before the messages are delivered. A moderator must be a mailbox, mail user, or mail contact in your organization.')]
    [System.String[]] $ModeratedBy

    [DscProperty()]
    [System.ComponentModel.Description('The ModerationEnabled parameter specifies whether moderation is enabled for this recipient.')]
    [System.Nullable[System.Boolean]] $ModerationEnabled

    [DscProperty()]
    [System.ComponentModel.Description('The RulesQuota parameter specifies the limit for the size of Inbox rules for the mailbox. A valid value is a number from 32 to 256 kilobytes (32768 to 262144 bytes).')]
    [System.String] $RulesQuota

    [DscProperty()]
    [System.ComponentModel.Description('The SendModerationNotifications parameter specifies when moderation notification messages are sent. Valid values are: Always, Internal, Never.')]
    [ValidateSet('Always', 'Internal', 'Never')]
    [System.String] $SendModerationNotifications

    [DscProperty()]
    [System.ComponentModel.Description('The SimpleDisplayName parameter is used to display an alternative description of the object when only a limited set of characters is permitted.')]
    [System.String] $SimpleDisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The ArchiveName parameter specifies the name of the archive mailbox. This is the name displayed to users in Outlook on the web (formerly known as Outlook Web App). In Exchange Online, the default value is In-Place Archive -<Display Name>. In Outlook in Exchange Online, the value of this parameter is ignored. The name of the archive mailbox that''s shown in the folder list is Online Archive - <PrimarySMTPAddress>.')]
    [System.String] $ArchiveName

    [DscProperty()]
    [System.ComponentModel.Description('The BypassModerationFromSendersOrMembers parameter specifies who is allowed to send messages to this moderated recipient without approval from a moderator. Valid values for this parameter are individual senders and groups in your organization. Specifying a group means all members of the group are allowed to send messages to this recipient without approval from a moderator. This parameter is meaningful only when moderation is enabled for the recipient.')]
    [System.String[]] $BypassModerationFromSendersOrMembers

    [DscProperty()]
    [System.ComponentModel.Description('The StartDateForRetentionHold parameter specifies the start date for the retention hold that''s placed on the mailbox. To use this parameter, you need to set the RetentionHoldEnabled parameter to value $true.')]
    [System.String] $StartDateForRetentionHold

    [DscProperty()]
    [System.ComponentModel.Description('The EndDateForRetentionHold parameter specifies the end date for retention hold for messaging records management (MRM). To use this parameter, you need to set the RetentionHoldEnabled parameter to the value $true. Using this parameter does not change the RetentionHoldEnabled value to $false after the specified date. The RetentionHoldEnabled is still $true on the mailbox after the specified date, but MRM starts processing mailbox items as normal.')]
    [System.String] $EndDateForRetentionHold

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the Mailbox Settings are applied')]
    [ValidateSet('Present')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the account to authenticate with.')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Entra ID tenant used for authentication. Format contoso.onmicrosoft.com')]
    [System.String] $TenantId

    [DscProperty()]
    [System.ComponentModel.Description('Thumbprint of the Entra ID application''s authentication certificate to use for authentication.')]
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

    [System.String] $Filter

    EXOMailboxSettings() : base()
    {
        $this.ResourceCache['MailboxParameters'] = @('AuditEnabled', 'AuditLogAgeLimit', 'DeliverToMailboxAndForward', 'ExternalOofOptions', 'GrantSendOnBehalfTo', 'HiddenFromAddressListsEnabled', 'MailTip', 'MaxReceiveSize', 'MaxSendSize',
                          'MessageCopyForSendOnBehalfEnabled', 'MessageCopyForSentAsEnabled', 'MessageCopyForSMTPClientSubmissionEnabled', 'RecipientLimits', 'RequireSenderAuthenticationEnabled', 'RetainDeletedItemsFor', 'RetentionHoldEnabled', 'SingleItemRecoveryEnabled',
                          'AcceptMessagesOnlyFromSendersOrMembers', 'CalendarRepairDisabled', 'CalendarVersionStoreDisabled', 'CustomAttribute1', 'CustomAttribute2', 'CustomAttribute3', 'CustomAttribute4',
                          'CustomAttribute5', 'CustomAttribute6', 'CustomAttribute7', 'CustomAttribute8', 'CustomAttribute9', 'CustomAttribute10', 'CustomAttribute11',
                          'CustomAttribute12', 'CustomAttribute13', 'CustomAttribute14', 'CustomAttribute15', 'ElcProcessingDisabled', 'ExtensionCustomAttribute1', 'ExtensionCustomAttribute2',
                          'ExtensionCustomAttribute3', 'ExtensionCustomAttribute4', 'ExtensionCustomAttribute5', 'MailTipTranslations', 'MessageTrackingReadStatusEnabled', 'ModeratedBy', 'ModerationEnabled',
                          'RulesQuota', 'SendModerationNotifications', 'SimpleDisplayName', 'AuditAdmin', 'AuditDelegate', 'AuditOwner', 'IssueWarningQuota', 'ProhibitSendQuota',
                          'ProhibitSendReceiveQuota', 'RejectMessagesFromSendersOrMembers', 'LitigationHoldDuration', 'BypassModerationFromSendersOrMembers')
        $this.ResourceCache['RecipientAddresses'] = @{}
    }

    [EXOMailboxSettings] Get()
    {
        Write-Verbose -Message "Getting configuration of the Exchange Online Mailbox Settings with DisplayName {$($this.DisplayName)}"

        try
        {
            $exportedNames = @($this.ExportedInstance.UserPrincipalName, $this.ExportedInstance.Name)
            if (-not $this.ExportedInstance -or $this.DisplayName -notin $exportedNames)
            {
                Write-Verbose -Message 'No cached instance found, retrieving from service.'
                $null = $this.Connect('ExchangeOnline')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullReturn = @{
                    DisplayName = $this.DisplayName
                }

                $mailboxInfo = Invoke-M365DSCCommand -ScriptBlock { Get-Mailbox -Identity $this.DisplayName -ErrorAction Stop } -SuppressNotFoundError
            }
            else
            {
                $nullReturn = @{
                    DisplayName = $this.DisplayName
                }
                $mailboxInfo = $this.ExportedInstance
            }


            $mailboxSettings = Invoke-M365DSCCommand -ScriptBlock { Get-MailboxRegionalConfiguration -Identity $this.DisplayName -ErrorAction Stop } -SuppressNotFoundError
            if ($null -eq $mailboxSettings -or $null -eq $mailboxInfo)
            {
                Write-Verbose -Message "Could not find the Exchange Online Mailbox Settings with DisplayName {$($this.DisplayName)}"
                return $this.AsResult($nullReturn)
            }

            $emailAddressesValue = @()
            foreach ($emailAddress in $mailboxInfo.EmailAddresses)
            {
                if ($emailAddress.StartsWith('smtp:', [System.StringComparison]::Ordinal))
                {
                    $emailAddressesValue += $emailAddress.Substring(5)
                }
            }

            $mailTipTranslationsValue = @()
            foreach ($mailTipTranslation in $mailboxInfo.MailTipTranslations)
            {
                if (-not $mailTipTranslation.StartsWith('default:'))
                {
                    $mailTipTranslationsValue += Remove-M365DSCMailTipHtml -Value $mailTipTranslation
                }
            }

            Write-Verbose -Message "Found the Exchange Online Mailbox Settings with DisplayName {$($this.DisplayName)}"
            $result = @{
                DisplayName                               = $this.DisplayName
                TimeZone                                  = $mailboxSettings.TimeZone
                Locale                                    = $mailboxSettings.Language.Name
                RetentionPolicy                           = $mailboxInfo.RetentionPolicy
                AddressBookPolicy                         = $mailboxInfo.AddressBookPolicy
                RoleAssignmentPolicy                      = $mailboxInfo.RoleAssignmentPolicy
                SharingPolicy                             = $mailboxInfo.SharingPolicy
                AuditEnabled                              = $mailboxInfo.AuditEnabled
                AuditLogAgeLimit                          = $mailboxInfo.AuditLogAgeLimit
                DefaultAuditSet                           = $mailboxInfo.DefaultAuditSet
                DateFormat                                = $mailboxSettings.DateFormat
                DeliverToMailboxAndForward                = $mailboxInfo.DeliverToMailboxAndForward
                ExternalOofOptions                        = $mailboxInfo.ExternalOofOptions
                ForwardingAddress                         = [System.String](Get-M365DSCRecipientAddress -Identity $mailboxInfo.ForwardingAddress -Cache $this.ResourceCache['RecipientAddresses'])
                ForwardingSmtpAddress                     = $mailboxInfo.ForwardingSmtpAddress -replace '^smtp:'
                GrantSendOnBehalfTo                       = Get-M365DSCRecipientAddress -Identity $mailboxInfo.GrantSendOnBehalfTo -Cache $this.ResourceCache['RecipientAddresses']
                HiddenFromAddressListsEnabled             = $mailboxInfo.HiddenFromAddressListsEnabled
                IssueWarningQuota                         = $mailboxInfo.IssueWarningQuota
                LitigationHoldDuration                    = $mailboxInfo.LitigationHoldDuration
                LitigationHoldEnabled                     = $mailboxInfo.LitigationHoldEnabled
                MailTip                                   = Remove-M365DSCMailTipHtml -Value $mailboxInfo.MailTip
                MaxReceiveSize                            = $mailboxInfo.MaxReceiveSize
                MaxSendSize                               = $mailboxInfo.MaxSendSize
                MessageCopyForSendOnBehalfEnabled         = $mailboxInfo.MessageCopyForSendOnBehalfEnabled
                MessageCopyForSentAsEnabled               = $mailboxInfo.MessageCopyForSentAsEnabled
                MessageCopyForSMTPClientSubmissionEnabled = $mailboxInfo.MessageCopyForSMTPClientSubmissionEnabled
                ProhibitSendQuota                         = $mailboxInfo.ProhibitSendQuota
                ProhibitSendReceiveQuota                  = $mailboxInfo.ProhibitSendReceiveQuota
                RecipientLimits                           = $mailboxInfo.RecipientLimits
                RequireSenderAuthenticationEnabled        = $mailboxInfo.RequireSenderAuthenticationEnabled
                RetainDeletedItemsFor                     = $mailboxInfo.RetainDeletedItemsFor
                RetentionHoldEnabled                      = $mailboxInfo.RetentionHoldEnabled
                SingleItemRecoveryEnabled                 = $mailboxInfo.SingleItemRecoveryEnabled
                TimeFormat                                = $mailboxSettings.TimeFormat
                AcceptMessagesOnlyFromSendersOrMembers    = Get-M365DSCRecipientAddress -Identity $mailboxInfo.AcceptMessagesOnlyFromSendersOrMembers -Cache $this.ResourceCache['RecipientAddresses']
                RejectMessagesFromSendersOrMembers        = Get-M365DSCRecipientAddress -Identity $mailboxInfo.RejectMessagesFromSendersOrMembers -Cache $this.ResourceCache['RecipientAddresses']
                EmailAddresses                            = $emailAddressesValue
                MailTipTranslations                       = $mailTipTranslationsValue
                ModeratedBy                               = Get-M365DSCRecipientAddress -Identity $mailboxInfo.ModeratedBy -Cache $this.ResourceCache['RecipientAddresses']
                CalendarRepairDisabled                    = $mailboxInfo.CalendarRepairDisabled
                CalendarVersionStoreDisabled              = $mailboxInfo.CalendarVersionStoreDisabled
                ElcProcessingDisabled                     = $mailboxInfo.ElcProcessingDisabled
                MessageTrackingReadStatusEnabled          = $mailboxInfo.MessageTrackingReadStatusEnabled
                ModerationEnabled                         = $mailboxInfo.ModerationEnabled
                RulesQuota                                = $mailboxInfo.RulesQuota
                SendModerationNotifications               = $mailboxInfo.SendModerationNotifications
                SimpleDisplayName                         = $mailboxInfo.SimpleDisplayName
                ArchiveName                               = [System.String]$mailboxInfo.ArchiveName
                BypassModerationFromSendersOrMembers      = Get-M365DSCRecipientAddress -Identity $mailboxInfo.BypassModerationFromSendersOrMembers -Cache $this.ResourceCache['RecipientAddresses']
                StartDateForRetentionHold                 = [M365DSCResourceBase]::FormatDateTime($mailboxInfo.StartDateForRetentionHold)
                EndDateForRetentionHold                   = [M365DSCResourceBase]::FormatDateTime($mailboxInfo.EndDateForRetentionHold)
                Ensure                                    = 'Present'
            }

            foreach ($auditList in @('AuditAdmin', 'AuditDelegate', 'AuditOwner'))
            {
                # Exchange Online returns an empty list for the value None
                $result.$auditList = @('None')
                if ($mailboxInfo.$auditList.Count -gt 0)
                {
                    $result.$auditList = $mailboxInfo.$auditList
                }
            }

            for ($i = 1; $i -le 15; $i++)
            {
                if ($mailboxInfo."CustomAttribute$i")
                {
                    $result."CustomAttribute$i" = $mailboxInfo."CustomAttribute$i"
                }
            }
            for ($i = 1; $i -le 5; $i++)
            {
                $result."ExtensionCustomAttribute$i" = @()
                if ($mailboxInfo."ExtensionCustomAttribute$i")
                {
                    $result."ExtensionCustomAttribute$i" = $mailboxInfo."ExtensionCustomAttribute$i"
                }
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
        Write-Verbose -Message "Setting configuration of the Exchange Online Mailbox Settings with DisplayName {$($this.DisplayName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')
        $null = $this.Connect('ExchangeOnline')

        $boundParameters = $this.GetBoundParameters()

        $regionalParameters = @{}
        foreach ($param in @('DateFormat', 'TimeFormat', 'TimeZone'))
        {
            if ($boundParameters.ContainsKey($param))
            {
                $regionalParameters.Add($param, $this.$param)
            }
        }
        if ($boundParameters.ContainsKey('Locale'))
        {
            $regionalParameters.Add('Language', $this.Locale)
        }
        if ($regionalParameters.Count -gt 0)
        {
            Set-MailboxRegionalConfiguration -Identity $this.DisplayName @regionalParameters
        }

        $needToUpdate = $false
        $updateParams = @{
            Identity = $this.DisplayName
        }
        if (-not [System.String]::IsNullOrEmpty($this.AddressBookPolicy))
        {
            $needToUpdate = $true
            $updateParams.Add('AddressBookPolicy', $this.AddressBookPolicy)
        }
        if (-not [System.String]::IsNullOrEmpty($this.RoleAssignmentPolicy))
        {
            $needToUpdate = $true
            $updateParams.Add('RoleAssignmentPolicy', $this.RoleAssignmentPolicy)
        }
        if (-not [System.String]::IsNullOrEmpty($this.RetentionPolicy))
        {
            $needToUpdate = $true
            $updateParams.Add('RetentionPolicy', $this.RetentionPolicy)
        }
        if (-not [System.String]::IsNullOrEmpty($this.SharingPolicy))
        {
            $needToUpdate = $true
            $updateParams.Add('SharingPolicy', $this.SharingPolicy)
        }
        foreach ($param in $this.ResourceCache['MailboxParameters'])
        {
            if ($boundParameters.ContainsKey($param))
            {
                $needToUpdate = $true
                $updateParams.Add($param, $this.$param)
            }
        }
        if ($boundParameters.ContainsKey('RejectMessagesFromSendersOrMembers') -and $this.RejectMessagesFromSendersOrMembers.Count -eq 0)
        {
            # Exchange Online ignores an empty list in RejectMessagesFromSendersOrMembers
            $updateParams.Remove('RejectMessagesFromSendersOrMembers')
            $updateParams.Add('RejectMessagesFrom', $null)
            $updateParams.Add('RejectMessagesFromDLMembers', $null)
        }
        if ($boundParameters.ContainsKey('BypassModerationFromSendersOrMembers') -and $this.BypassModerationFromSendersOrMembers.Count -eq 0)
        {
            # Exchange Online also ignores an empty list in BypassModerationFromSendersOrMembers
            $currentSenders = (Get-Mailbox -Identity $this.DisplayName -ErrorAction Stop).BypassModerationFromSendersOrMembers
            $updateParams.BypassModerationFromSendersOrMembers = @{
                Remove = @($currentSenders)
            }
        }
        if ($boundParameters.ContainsKey('LitigationHoldEnabled'))
        {
            # Exchange Online replaces the date and the owner of the hold with each update of LitigationHoldEnabled
            $currentMailbox = Get-Mailbox -Identity $this.DisplayName -ErrorAction Stop
            if ($currentMailbox.LitigationHoldEnabled -ne $this.LitigationHoldEnabled)
            {
                $needToUpdate = $true
                $updateParams.Add('LitigationHoldEnabled', $this.LitigationHoldEnabled)
            }
        }
        foreach ($param in @('ArchiveName', 'EndDateForRetentionHold', 'ForwardingAddress', 'ForwardingSmtpAddress', 'StartDateForRetentionHold'))
        {
            if ($boundParameters.ContainsKey($param))
            {
                $needToUpdate = $true
                $updateParams.Add($param, $null)
                if (-not [System.String]::IsNullOrEmpty($this.$param))
                {
                    $updateParams[$param] = $this.$param
                }
            }
        }
        if ($boundParameters.ContainsKey('EmailAddresses'))
        {
            $needToUpdate = $true
            $emailAddressesValue = @()
            foreach ($emailAddress in (Get-Mailbox -Identity $this.DisplayName -ErrorAction Stop).EmailAddresses)
            {
                if (-not $emailAddress.StartsWith('smtp:', [System.StringComparison]::Ordinal))
                {
                    $emailAddressesValue += $emailAddress
                }
            }
            $updateParams.Add('EmailAddresses', $emailAddressesValue + $this.EmailAddresses)
        }
        # DefaultAuditSet cannot be used together with the audit lists
        if ($this.DefaultAuditSet.Count -gt 0)
        {
            Set-Mailbox -Identity $this.DisplayName -DefaultAuditSet $this.DefaultAuditSet
        }
        if ($needToUpdate)
        {
            Write-Verbose -Message "Updating Mailbox specific properties with:`r`n$(Convert-M365DscHashtableToString -Hashtable $updateParams)"
            Set-Mailbox @updateParams
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    [string] Export()
    {
        $ConnectionMode = $this.Connect('ExchangeOnline')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        try
        {
            [array]$mailboxes = Get-M365DSCExportCachedCollection -Collection 'exoMailboxes' -Filter $this.Filter

            $i = 1
            if ($mailboxes.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n"-DeferWrite
            }
            $dscContent = [System.Text.StringBuilder]::new()
            foreach ($mailbox in $mailboxes)
            {
                $DisplayNameValue = $mailbox.Name
                if ([System.Guid]::TryParse($mailbox.Identity, [ref][System.Guid]::Empty))
                {
                    $DisplayNameValue = $mailbox.UserPrincipalName
                }
                Write-M365DSCHost -Message "    |---[$i/$($mailboxes.Length)] $($DisplayNameValue)" -DeferWrite

                if (-not [System.String]::IsNullOrEmpty($DisplayNameValue))
                {
                    $Params = @{
                        DisplayName = $DisplayNameValue
                    }

                    $this.ExportedInstance = $mailbox
                    $Results = $this.GetForExport($Params)
                    if ($Results -is [System.Collections.Hashtable] -and $Results.Count -gt 1)
                    {
                        # Setting an audit list explicitly detaches it from the default list of Microsoft
                        foreach ($logonType in $Results.DefaultAuditSet)
                        {
                            $Results.Remove("Audit$logonType")
                        }

                        # A duration can only be set while the hold is on
                        if (-not $Results.LitigationHoldEnabled)
                        {
                            $Results.Remove('LitigationHoldDuration')
                        }

                        $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                            -ConnectionMode $ConnectionMode `
                            -ModulePath $this.GetModulePath() `
                            -Results $Results `
                            -Credential $this.Credential `
                            -RawResults $this.RawExportResults
                        [void]$dscContent.Append($currentDSCBlock)
                        Save-M365DSCPartialExport -Content $currentDSCBlock `
                            -FileName $Global:PartialExportFileName

                        Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
                    }
                    else
                    {
                        Write-M365DSCHost -Message $Global:M365DSCEmojiRedX -CommitWrite
                    }
                }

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

    [System.Collections.Hashtable] GetCompareParameters()
    {
        return @{
            CompareRules = @(
                @{ Type = 'Normalize'; Paths = @('IssueWarningQuota', 'MaxReceiveSize', 'MaxSendSize', 'ProhibitSendQuota', 'ProhibitSendReceiveQuota', 'RulesQuota'); Using = 'FormatSize' }
                @{ Type = 'Normalize'; Paths = @('EndDateForRetentionHold', 'StartDateForRetentionHold'); Using = 'FormatDateTime' }
            )
        }
    }
}
