<#
This example is used to test new resources and showcase the usage of new resources being worked on.
It is not meant to use as a production baseline.
#>

Configuration Example
{
    param
    (
        [Parameter()]
        [System.String]
        $ApplicationId,

        [Parameter()]
        [System.String]
        $TenantId,

        [Parameter()]
        [System.String]
        $CertificateThumbprint
    )

    Import-DscResource -ModuleName Microsoft365DSC

    Node localhost
    {
        EXOMailboxSettings 'EXOMailboxSettings-Example'
        {
            DisplayName                               = 'Conf Room Adams'
            TimeZone                                  = 'Eastern Standard Time'
            Locale                                    = 'en-US'
            RetentionPolicy                           = 'Default MRM Policy'
            RoleAssignmentPolicy                      = 'Default Role Assignment Policy'
            SharingPolicy                             = 'Default Sharing Policy'
            AuditEnabled                              = $true
            AuditAdmin                                = @('Create', 'HardDelete', 'SoftDelete', 'Update')
            AuditDelegate                             = @('Create', 'HardDelete', 'SendAs', 'SendOnBehalf')
            DefaultAuditSet                           = @('Owner')
            CustomAttribute1                          = 'Building 4'
            ExternalOofOptions                        = 'InternalOnly' # Updated Property
            HiddenFromAddressListsEnabled             = $false
            IssueWarningQuota                         = '40 GB'
            LitigationHoldEnabled                     = $false
            MailTip                                   = 'Book this room in Outlook.'
            MailTipTranslations                       = @('DE:Buchen Sie diesen Raum in Outlook.')
            MaxReceiveSize                            = '36 MB'
            MaxSendSize                               = '35 MB'
            ProhibitSendQuota                         = '45 GB'
            ProhibitSendReceiveQuota                  = '50 GB'
            RecipientLimits                           = '500'
            RejectMessagesFromSendersOrMembers        = @("AlexW@$TenantId")
            RetainDeletedItemsFor                     = '14.00:00:00'
            SingleItemRecoveryEnabled                 = $true
            AuditLogAgeLimit                          = '120.00:00:00'
            ArchiveName                               = 'Conf Room Adams Archive'
            BypassModerationFromSendersOrMembers      = @("AlexW@$TenantId")
            CalendarRepairDisabled                    = $false
            CalendarVersionStoreDisabled              = $false
            ElcProcessingDisabled                     = $false
            GrantSendOnBehalfTo                       = @("AdeleV@$TenantId")
            MessageTrackingReadStatusEnabled          = $true
            ModeratedBy                               = @("AdeleV@$TenantId")
            ModerationEnabled                         = $false
            RequireSenderAuthenticationEnabled        = $true
            RetentionHoldEnabled                      = $true
            StartDateForRetentionHold                 = '2030-01-01T00:00:00Z'
            EndDateForRetentionHold                   = '2030-02-01T00:00:00Z'
            RulesQuota                                = '128 KB'
            SendModerationNotifications               = 'Internal'
            SimpleDisplayName                         = 'Conf Room Adams'
            CustomAttribute2                          = 'Floor 2'
            CustomAttribute3                          = 'Seattle'
            CustomAttribute4                          = 'Video'
            CustomAttribute5                          = 'Whiteboard'
            CustomAttribute6                          = 'Projector'
            CustomAttribute7                          = '12 seats'
            CustomAttribute8                          = 'Wheelchair access'
            CustomAttribute9                          = 'Facilities'
            CustomAttribute10                         = 'Bookable'
            CustomAttribute11                         = 'Catering'
            CustomAttribute12                         = 'Badge required'
            CustomAttribute13                         = 'Cleaned daily'
            CustomAttribute14                         = 'Lease 2030'
            CustomAttribute15                         = 'Active'
            ExtensionCustomAttribute1                 = @('Building 4')
            ExtensionCustomAttribute2                 = @('Building 4', 'Floor 2')
            ExtensionCustomAttribute3                 = @('Surface Hub', 'Speakerphone')
            ExtensionCustomAttribute4                 = @('Reception', 'Facilities')
            ExtensionCustomAttribute5                 = @('Quarterly inspection')
            Ensure                                    = 'Present'
            ApplicationId                             = $ApplicationId
            TenantId                                  = $TenantId
            CertificateThumbprint                     = $CertificateThumbprint
        }
    }
}
