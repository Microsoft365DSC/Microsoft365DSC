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
            DisplayName                   = 'Conf Room Adams'
            TimeZone                      = 'Eastern Standard Time'
            Locale                        = 'en-US'
            RetentionPolicy               = 'Default MRM Policy'
            RoleAssignmentPolicy          = 'Default Role Assignment Policy'
            SharingPolicy                 = 'Default Sharing Policy'
            AuditEnabled                  = $true
            CustomAttribute1              = 'Building 4'
            ExternalOofOptions            = 'InternalOnly' # Updated Property
            HiddenFromAddressListsEnabled = $false
            MailTip                       = 'Book this room in Outlook.'
            MailTipTranslations           = @('DE:Buchen Sie diesen Raum in Outlook.')
            MaxReceiveSize                = '36 MB'
            MaxSendSize                   = '35 MB'
            RecipientLimits               = '500'
            RetainDeletedItemsFor         = '14.00:00:00'
            SingleItemRecoveryEnabled     = $true
            Ensure                        = 'Present'
            ApplicationId                 = $ApplicationId
            TenantId                      = $TenantId
            CertificateThumbprint         = $CertificateThumbprint
        }
    }
}
