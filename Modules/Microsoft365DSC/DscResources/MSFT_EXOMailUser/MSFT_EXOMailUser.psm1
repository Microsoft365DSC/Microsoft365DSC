using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class EXOMailUser : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The MicrosoftOnlineServicesID parameter specifies the user ID for the object.')]
    [System.String] $MicrosoftOnlineServicesID

    [DscProperty()]
    [System.ComponentModel.Description('The Name parameter specifies the unique name of the mail user. The maximum length is 64 characters. Required to create the mail user.')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('The Password parameter specifies the password for the user''s account. Only the password of the credential is used, and only to create the mail user.')]
    [System.Management.Automation.PSCredential] $Password

    [DscProperty()]
    [System.ComponentModel.Description('The ExternalEmailAddress parameter specifies the target email address of the mail contact or mail user. By default, this value is used as the primary email address of the mail contact or mail user. Required to create the mail user.')]
    [System.String] $ExternalEmailAddress

    [DscProperty()]
    [System.ComponentModel.Description('The Alias parameter specifies the Exchange alias (also known as the mail nickname) for the recipient. This value identifies the recipient as a mail-enabled object, and shouldn''t be confused with multiple email addresses for the same recipient (also known as proxy addresses). A recipient can have only one Alias value. The maximum length is 64 characters.')]
    [ValidateLength(0, 64)]
    [System.String] $Alias

    [DscProperty()]
    [System.ComponentModel.Description('The DisplayName parameter specifies the display name of the mail user. The display name is visible in the Exchange admin center and in address lists.')]
    [ValidateLength(0, 256)]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The PrimarySmtpAddress parameter specifies the primary return email address that''s used for the recipient.')]
    [System.String] $PrimarySmtpAddress

    [DscProperty()]
    [System.ComponentModel.Description('The EmailAddresses parameter specifies all email addresses (proxy addresses) for the recipient, excluding the primary SMTP address.')]
    [System.String[]] $EmailAddresses

    [DscProperty()]
    [System.ComponentModel.Description('The MacAttachmentFormat parameter specifies the Apple Macintosh operating system attachment format to use for messages sent to the mail contact or mail user. Valid values are: BinHex, UuEncode, AppleSingle, AppleDouble.')]
    [ValidateSet('BinHex', 'UuEncode', 'AppleSingle', 'AppleDouble')]
    [System.String] $MacAttachmentFormat

    [DscProperty()]
    [System.ComponentModel.Description('The MessageBodyFormat parameter specifies the message body format for messages sent to the mail contact or mail user. Valid values are: Text, Html, TextAndHtml.')]
    [ValidateSet('Text', 'Html', 'TextAndHtml')]
    [System.String] $MessageBodyFormat

    [DscProperty()]
    [System.ComponentModel.Description('The MessageFormat parameter specifies the message format for messages sent to the mail contact or mail user. Valid values are: Mime, Text.')]
    [ValidateSet('Mime', 'Text')]
    [System.String] $MessageFormat

    [DscProperty()]
    [System.ComponentModel.Description('The UsePreferMessageFormat specifies whether the message format settings configured for the mail user or mail contact override the global settings configured for the remote domain or configured by the message sender.')]
    [System.Nullable[System.Boolean]] $UsePreferMessageFormat

    [DscProperty()]
    [System.ComponentModel.Description('The UseMapiRichTextFormat parameter specifies what to do with messages that are sent to the mail user or mail contact in MAPI rich text format, also known as Outlook Rich Text or Transport Neutral Encapsulation Format (TNEF).')]
    [ValidateSet('Always', 'Never', 'UseDefaultSettings')]
    [System.String] $UseMapiRichTextFormat

    [DscProperty()]
    [System.ComponentModel.Description('The ModeratedBy parameter specifies one or more moderators for this recipient. A moderator approves messages sent to the recipient before the messages are delivered. A moderator must be a mailbox, mail user, or mail contact in your organization.')]
    [System.String[]] $ModeratedBy

    [DscProperty()]
    [System.ComponentModel.Description('The ModerationEnabled parameter specifies whether moderation is enabled for this recipient.')]
    [System.Nullable[System.Boolean]] $ModerationEnabled

    [DscProperty()]
    [System.ComponentModel.Description('The SendModerationNotifications parameter specifies when moderation notification messages are sent. Valid values are: Always, Internal, Never.')]
    [ValidateSet('Always', 'Internal', 'Never')]
    [System.String] $SendModerationNotifications

    [DscProperty()]
    [System.ComponentModel.Description('The AcceptMessagesOnlyFromSendersOrMembers parameter specifies who is allowed to send messages to this recipient. Messages from other senders are rejected. Valid values for this parameter are individual senders and groups in your organization. Use the primary SMTP addresses.')]
    [System.String[]] $AcceptMessagesOnlyFromSendersOrMembers

    [DscProperty()]
    [System.ComponentModel.Description('The GrantSendOnBehalfTo parameter specifies who can send on behalf of this mail user. Use the primary SMTP addresses.')]
    [System.String[]] $GrantSendOnBehalfTo

    [DscProperty()]
    [System.ComponentModel.Description('The HiddenFromAddressListsEnabled parameter specifies whether this recipient is visible in address lists.')]
    [System.Nullable[System.Boolean]] $HiddenFromAddressListsEnabled

    [DscProperty()]
    [System.ComponentModel.Description('The MailTip parameter specifies the custom MailTip text for this recipient. The MailTip is shown to senders when they start drafting an email message to this recipient.')]
    [System.String] $MailTip

    [DscProperty()]
    [System.ComponentModel.Description('The MailTipTranslations parameter specifies additional languages for the custom MailTip text that''s defined by the MailTip parameter.')]
    [System.String[]] $MailTipTranslations

    [DscProperty()]
    [System.ComponentModel.Description('The MaxReceiveSize parameter specifies the maximum size of a message that can be sent to the mail user. Messages larger than the maximum size are rejected.')]
    [System.String] $MaxReceiveSize

    [DscProperty()]
    [System.ComponentModel.Description('The MaxSendSize parameter specifies the maximum size of a message that can be sent by the mail user.')]
    [System.String] $MaxSendSize

    [DscProperty()]
    [System.ComponentModel.Description('The RequireSenderAuthenticationEnabled parameter specifies whether to accept messages only from authenticated (internal) senders.')]
    [System.Nullable[System.Boolean]] $RequireSenderAuthenticationEnabled

    [DscProperty()]
    [System.ComponentModel.Description('The SimpleDisplayName parameter is used to display an alternative description of the object when only a limited set of characters is permitted.')]
    [System.String] $SimpleDisplayName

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
    [System.ComponentModel.Description('Present ensures the instance exists, absent ensures it is removed.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the workload''s Admin.')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID tenant used for authentication.')]
    [System.String] $TenantId

    [DscProperty()]
    [System.ComponentModel.Description('Thumbprint of the Entra ID application''s authentication certificate to use for authentication.')]
    [System.String] $CertificateThumbprint

    [DscProperty()]
    [System.ComponentModel.Description('Username can be made up to anything but password will be used for CertificatePassword.')]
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

    [DscProperty()]
    [System.ComponentModel.Description('OPATH filter used to limit the mail users during export.')]
    [System.String] $Filter

    EXOMailUser() : base()
    {
        $this.ResourceCache['NewParameters'] = @('Alias', 'DisplayName', 'ExternalEmailAddress', 'MicrosoftOnlineServicesID', 'Name', 'PrimarySmtpAddress')
        $this.ResourceCache['RecipientAddresses'] = @{}
    }

    [EXOMailUser] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [EXOMailUser]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Exchange Online Mail User with MicrosoftOnlineServicesID {$($this.MicrosoftOnlineServicesID)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.MicrosoftOnlineServicesID -ne $this.MicrosoftOnlineServicesID)
            {
                $null = $this.Connect('ExchangeOnline')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $mailUser = Get-MailUser -Identity $this.MicrosoftOnlineServicesID -ErrorAction SilentlyContinue
                if ($null -eq $mailUser)
                {
                    Write-Verbose -Message "Could not find the Exchange Online Mail User with MicrosoftOnlineServicesID {$($this.MicrosoftOnlineServicesID)}"
                    $nullResult = $this.GetBoundParameters()
                    $nullResult.Ensure = 'Absent'
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $mailUser = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Exchange Online Mail User with MicrosoftOnlineServicesID {$($this.MicrosoftOnlineServicesID)}"

            $emailAddressesValue = @()
            foreach ($emailAddress in $mailUser.EmailAddresses)
            {
                if (-not $emailAddress.StartsWith('SMTP:', [System.StringComparison]::Ordinal))
                {
                    $emailAddressesValue += $emailAddress -creplace '^smtp:', ''
                }
            }

            $mailTipTranslationsValue = @()
            foreach ($mailTipTranslation in $mailUser.MailTipTranslations)
            {
                if (-not $mailTipTranslation.StartsWith('default:'))
                {
                    $mailTipTranslationsValue += [EXOMailUser]::RemoveMailTipHtml($mailTipTranslation)
                }
            }

            $result = @{
                MicrosoftOnlineServicesID              = $mailUser.MicrosoftOnlineServicesID
                Name                                   = $mailUser.Name
                Password                               = $this.Password
                ExternalEmailAddress                   = $mailUser.ExternalEmailAddress -replace '^SMTP:', ''
                Alias                                  = $mailUser.Alias
                DisplayName                            = $mailUser.DisplayName
                PrimarySmtpAddress                     = $mailUser.PrimarySmtpAddress
                EmailAddresses                         = $emailAddressesValue
                MacAttachmentFormat                    = $mailUser.MacAttachmentFormat
                MessageBodyFormat                      = $mailUser.MessageBodyFormat
                MessageFormat                          = $mailUser.MessageFormat
                UsePreferMessageFormat                 = $mailUser.UsePreferMessageFormat
                UseMapiRichTextFormat                  = $mailUser.UseMapiRichTextFormat
                ModeratedBy                            = $this.GetRecipientAddresses($mailUser.ModeratedBy)
                ModerationEnabled                      = $mailUser.ModerationEnabled
                SendModerationNotifications            = $mailUser.SendModerationNotifications
                AcceptMessagesOnlyFromSendersOrMembers = $this.GetRecipientAddresses($mailUser.AcceptMessagesOnlyFromSendersOrMembers)
                GrantSendOnBehalfTo                    = $this.GetRecipientAddresses($mailUser.GrantSendOnBehalfTo)
                HiddenFromAddressListsEnabled          = $mailUser.HiddenFromAddressListsEnabled
                MailTip                                = [EXOMailUser]::RemoveMailTipHtml($mailUser.MailTip)
                MailTipTranslations                    = $mailTipTranslationsValue
                MaxReceiveSize                         = $mailUser.MaxReceiveSize
                MaxSendSize                            = $mailUser.MaxSendSize
                RequireSenderAuthenticationEnabled     = $mailUser.RequireSenderAuthenticationEnabled
                SimpleDisplayName                      = $mailUser.SimpleDisplayName
                Ensure                                 = 'Present'
            }

            foreach ($i in (1..15))
            {
                if ($mailUser."CustomAttribute$i")
                {
                    $result."CustomAttribute$i" = $mailUser."CustomAttribute$i"
                }
            }
            foreach ($i in (1..5))
            {
                $result."ExtensionCustomAttribute$i" = @()
                if ($mailUser."ExtensionCustomAttribute$i")
                {
                    $result."ExtensionCustomAttribute$i" = $mailUser."ExtensionCustomAttribute$i"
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

        Write-Verbose -Message "Setting configuration of the Exchange Online Mail User with MicrosoftOnlineServicesID {$($this.MicrosoftOnlineServicesID)}"

        $currentMailUser = $this.Get().ToHashtable()

        $null = $this.Connect('ExchangeOnline')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        if ($this.Ensure -eq 'Absent')
        {
            if ($currentMailUser.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing Mail User {$($this.MicrosoftOnlineServicesID)}"
                Remove-MailUser -Identity $this.MicrosoftOnlineServicesID -Confirm:$false -ErrorAction Stop
            }
            return
        }

        $updateParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

        if ($currentMailUser.Ensure -eq 'Absent')
        {
            if ($null -eq $this.Password)
            {
                throw "The Password property is required to create the Mail User {$($this.MicrosoftOnlineServicesID)}."
            }

            Write-Verbose -Message "Creating Mail User {$($this.MicrosoftOnlineServicesID)}"
            $createParameters = @{
                Password = $this.Password.Password
            }
            foreach ($parameter in $this.ResourceCache['NewParameters'])
            {
                if ($updateParameters.ContainsKey($parameter))
                {
                    $createParameters.Add($parameter, $updateParameters.$parameter)
                }
            }

            New-MailUser @createParameters -ErrorAction Stop | Out-Null
            $null = Wait-M365DSCCondition -Description "Mail User {$($this.MicrosoftOnlineServicesID)}" -ConsecutiveCount 2 -ScriptBlock {
                $null -ne (Get-MailUser -Identity $createParameters.MicrosoftOnlineServicesID -ErrorAction 'SilentlyContinue')
            }
        }

        Write-Verbose -Message "Updating Mail User {$($this.MicrosoftOnlineServicesID)}"
        $updateParameters.Remove('MicrosoftOnlineServicesID') | Out-Null
        $updateParameters.Remove('Password') | Out-Null

        # Exchange rejects both address parameters in one command
        if ($updateParameters.ContainsKey('EmailAddresses'))
        {
            $primaryAddress = $this.PrimarySmtpAddress
            if ([System.String]::IsNullOrEmpty($primaryAddress))
            {
                $primaryAddress = (Get-MailUser -Identity $this.MicrosoftOnlineServicesID -ErrorAction Stop).PrimarySmtpAddress
            }
            $updateParameters.EmailAddresses = @("SMTP:$primaryAddress") + $this.EmailAddresses
            $updateParameters.Remove('PrimarySmtpAddress') | Out-Null

            # A new external address replaces the previous one in the list when both are set together
            if ($updateParameters.ContainsKey('ExternalEmailAddress'))
            {
                Set-MailUser -Identity $this.MicrosoftOnlineServicesID -ExternalEmailAddress $this.ExternalEmailAddress -Confirm:$false -ErrorAction Stop
                $updateParameters.Remove('ExternalEmailAddress') | Out-Null
            }
        }

        Set-MailUser -Identity $this.MicrosoftOnlineServicesID @updateParameters -Confirm:$false -ErrorAction Stop
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    [System.Collections.Hashtable] GetCompareParameters()
    {
        return @{
            ExcludedProperties = @('Password')
            CompareRules       = @(
                @{ Type = 'Normalize'; Paths = @('MaxReceiveSize', 'MaxSendSize'); Using = 'FormatSize' }
            )
        }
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
            $filterSplat = @{}
            if (-not [System.String]::IsNullOrEmpty($this.Filter))
            {
                $filterSplat.Add('Filter', $this.Filter)
            }

            # Guests are managed in Entra ID
            [array] $mailUsers = Get-MailUser -ResultSize 'Unlimited' @filterSplat -ErrorAction Stop | Where-Object -Property RecipientTypeDetails -NE 'GuestMailUser'

            $dscContent = [System.Text.StringBuilder]::new()
            $i = 1

            if ($mailUsers.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }

            foreach ($mailUser in $mailUsers)
            {
                if ($null -ne $Global:M365DSCExportResourceInstancesCount)
                {
                    $Global:M365DSCExportResourceInstancesCount++
                }

                Write-M365DSCHost -Message "    |---[$i/$($mailUsers.Count)] $($mailUser.MicrosoftOnlineServicesID)" -DeferWrite
                $Params = @{
                    MicrosoftOnlineServicesID = $mailUser.MicrosoftOnlineServicesID
                }

                $this.ExportedInstance = $mailUser
                $Results = $this.GetForExport($Params)
                $Results.Password = "New-Object System.Management.Automation.PSCredential('Password', (ConvertTo-SecureString ((New-Guid).ToString()) -AsPlainText -Force))"

                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential `
                    -NoEscape @('Password')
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
