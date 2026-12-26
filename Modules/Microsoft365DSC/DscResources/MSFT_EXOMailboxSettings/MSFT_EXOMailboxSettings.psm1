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
    [System.ComponentModel.Description('Present ensures the Mailbox Settings are applied')]
    [ValidateSet('Present')]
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

    [System.String] $Filter

    EXOMailboxSettings() : base()
    {
        $this.ResourceCache['MailboxParameters'] = @('AuditEnabled', 'AuditLogAgeLimit', 'DeliverToMailboxAndForward', 'ExternalOofOptions', 'GrantSendOnBehalfTo', 'HiddenFromAddressListsEnabled', 'MailTip', 'MaxReceiveSize', 'MaxSendSize',
                          'MessageCopyForSendOnBehalfEnabled', 'MessageCopyForSentAsEnabled', 'MessageCopyForSMTPClientSubmissionEnabled', 'RecipientLimits', 'RequireSenderAuthenticationEnabled', 'RetainDeletedItemsFor', 'RetentionHoldEnabled', 'SingleItemRecoveryEnabled',
                          'AcceptMessagesOnlyFromSendersOrMembers', 'CalendarRepairDisabled', 'CalendarVersionStoreDisabled', 'CustomAttribute1', 'CustomAttribute2', 'CustomAttribute3', 'CustomAttribute4',
                          'CustomAttribute5', 'CustomAttribute6', 'CustomAttribute7', 'CustomAttribute8', 'CustomAttribute9', 'CustomAttribute10', 'CustomAttribute11',
                          'CustomAttribute12', 'CustomAttribute13', 'CustomAttribute14', 'CustomAttribute15', 'ElcProcessingDisabled', 'ExtensionCustomAttribute1', 'ExtensionCustomAttribute2',
                          'ExtensionCustomAttribute3', 'ExtensionCustomAttribute4', 'ExtensionCustomAttribute5', 'MailTipTranslations', 'MessageTrackingReadStatusEnabled', 'ModeratedBy', 'ModerationEnabled',
                          'RulesQuota', 'SendModerationNotifications', 'SimpleDisplayName')
        $this.ResourceCache['RecipientAddresses'] = @{}
    }

    [EXOMailboxSettings] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [EXOMailboxSettings]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Exchange Online Mailbox Settings with DisplayName {$($this.DisplayName)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.UserPrincipalName -ne $this.DisplayName)
            {
                Write-Verbose -Message 'No cached instance found, retrieving from service.'
                $null = $this.Connect('ExchangeOnline')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullReturn = @{
                    DisplayName = $this.DisplayName
                }

                $mailboxInfo = Get-Mailbox -Identity $this.DisplayName -ErrorAction SilentlyContinue
            }
            else
            {
                $nullReturn = @{
                    DisplayName = $this.DisplayName
                }
                $mailboxInfo = $this.ExportedInstance
            }


            $mailboxSettings = Get-MailboxRegionalConfiguration -Identity $this.DisplayName -ErrorAction SilentlyContinue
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
                    $mailTipTranslationsValue += [EXOMailboxSettings]::RemoveMailTipHtml($mailTipTranslation)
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
                DateFormat                                = $mailboxSettings.DateFormat
                DeliverToMailboxAndForward                = $mailboxInfo.DeliverToMailboxAndForward
                ExternalOofOptions                        = $mailboxInfo.ExternalOofOptions
                ForwardingAddress                         = [System.String]$this.GetRecipientAddresses($mailboxInfo.ForwardingAddress)
                ForwardingSmtpAddress                     = $mailboxInfo.ForwardingSmtpAddress -replace '^smtp:'
                GrantSendOnBehalfTo                       = $this.GetRecipientAddresses($mailboxInfo.GrantSendOnBehalfTo)
                HiddenFromAddressListsEnabled             = $mailboxInfo.HiddenFromAddressListsEnabled
                MailTip                                   = [EXOMailboxSettings]::RemoveMailTipHtml($mailboxInfo.MailTip)
                MaxReceiveSize                            = $mailboxInfo.MaxReceiveSize
                MaxSendSize                               = $mailboxInfo.MaxSendSize
                MessageCopyForSendOnBehalfEnabled         = $mailboxInfo.MessageCopyForSendOnBehalfEnabled
                MessageCopyForSentAsEnabled               = $mailboxInfo.MessageCopyForSentAsEnabled
                MessageCopyForSMTPClientSubmissionEnabled = $mailboxInfo.MessageCopyForSMTPClientSubmissionEnabled
                RecipientLimits                           = $mailboxInfo.RecipientLimits
                RequireSenderAuthenticationEnabled        = $mailboxInfo.RequireSenderAuthenticationEnabled
                RetainDeletedItemsFor                     = $mailboxInfo.RetainDeletedItemsFor
                RetentionHoldEnabled                      = $mailboxInfo.RetentionHoldEnabled
                SingleItemRecoveryEnabled                 = $mailboxInfo.SingleItemRecoveryEnabled
                TimeFormat                                = $mailboxSettings.TimeFormat
                AcceptMessagesOnlyFromSendersOrMembers    = $this.GetRecipientAddresses($mailboxInfo.AcceptMessagesOnlyFromSendersOrMembers)
                EmailAddresses                            = $emailAddressesValue
                MailTipTranslations                       = $mailTipTranslationsValue
                ModeratedBy                               = $this.GetRecipientAddresses($mailboxInfo.ModeratedBy)
                CalendarRepairDisabled                    = $mailboxInfo.CalendarRepairDisabled
                CalendarVersionStoreDisabled              = $mailboxInfo.CalendarVersionStoreDisabled
                ElcProcessingDisabled                     = $mailboxInfo.ElcProcessingDisabled
                MessageTrackingReadStatusEnabled          = $mailboxInfo.MessageTrackingReadStatusEnabled
                ModerationEnabled                         = $mailboxInfo.ModerationEnabled
                RulesQuota                                = $mailboxInfo.RulesQuota
                SendModerationNotifications               = $mailboxInfo.SendModerationNotifications
                SimpleDisplayName                         = $mailboxInfo.SimpleDisplayName
                Ensure                                    = 'Present'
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
        if ($this.RequiresPowerShellCore())
        {
            $null = $this.InvokeInPowerShellCore('Set')
            return
        }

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
        foreach ($param in @('ForwardingAddress', 'ForwardingSmtpAddress'))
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
        if ($this.RequiresPowerShellCore())
        {
            return [string] $this.InvokeInPowerShellCore('Export')
        }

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
                    try
                    {
                        $user = Get-User -Identity $mailbox.Identity
                        $DisplayNameValue = $user.UserPrincipalName
                    }
                    catch
                    {
                        Write-Verbose -Message "Could not retrieve user with id {$($mailbox.Identity)}"
                    }
                }
                Write-M365DSCHost -Message "    |---[$i/$($mailboxes.Length)] $($DisplayNameValue)" -DeferWrite

                if (-not [System.String]::IsNullOrEmpty($DisplayNameValue))
                {
                    if ($null -ne $Global:M365DSCExportResourceInstancesCount)
                    {
                        $Global:M365DSCExportResourceInstancesCount++
                    }

                    $Params = @{
                        DisplayName = $DisplayNameValue
                    }

                    $this.ExportedInstance = $mailbox
                    $Results = $this.GetForExport($Params)
                    if ($Results -is [System.Collections.Hashtable] -and $Results.Count -gt 1)
                    {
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
                @{ Type = 'Normalize'; Paths = @('MaxReceiveSize', 'MaxSendSize', 'RulesQuota'); Using = 'FormatSize' }
            )
        }
    }

    hidden [System.String[]] GetRecipientAddresses([System.String[]] $Identities)
    {
        $addresses = @()
        foreach ($identity in $Identities)
        {
            if (-not $this.ResourceCache['RecipientAddresses'].ContainsKey($identity))
            {
                $this.ResourceCache['RecipientAddresses'][$identity] = (Get-Recipient -Identity $identity).PrimarySmtpAddress
            }
            $addresses += $this.ResourceCache['RecipientAddresses'][$identity]
        }

        return $addresses
    }

    hidden static [System.String] RemoveMailTipHtml([System.String] $Value)
    {
        if ([System.String]::IsNullOrEmpty($Value))
        {
            return $Value
        }

        return $Value -replace '(?is)<html>\s*<body>\s*(.*?)\s*</body>\s*</html>\s*', '$1'
    }
}
