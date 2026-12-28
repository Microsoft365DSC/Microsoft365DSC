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
        EXOMailContact 'EXOMailContact-Example'
        {
            Alias                                  = 'AlbertoPereira'
            DisplayName                            = 'Alberto Pereira'
            Ensure                                 = 'Present'
            ExternalEmailAddress                   = 'SMTP:orders@tailspintoys.com'
            FirstName                              = 'Alberto'
            Initials                               = 'R'
            LastName                               = 'Pereira'
            MacAttachmentFormat                    = 'BinHex'
            MessageBodyFormat                      = 'TextAndHtml'
            MessageFormat                          = 'Mime'
            ModeratedBy                            = @()
            ModerationEnabled                      = $false
            Name                                   = 'Tailspin Toys Orders'
            OrganizationalUnit                     = $TenantId
            SendModerationNotifications            = 'Always'
            UsePreferMessageFormat                 = $false # Updated Property
            CustomAttribute1                       = 'Supplier'
            CustomAttribute2                       = 'Toys and Games'
            CustomAttribute3                       = 'Tailspin Toys'
            CustomAttribute4                       = 'North America'
            CustomAttribute5                       = 'Seattle'
            CustomAttribute6                       = 'Procurement'
            CustomAttribute7                       = 'Net 30'
            CustomAttribute8                       = 'Preferred'
            CustomAttribute9                       = 'Wholesale'
            CustomAttribute10                      = 'English'
            CustomAttribute11                      = 'Pacific Standard Time'
            CustomAttribute12                      = 'Contract 4471'
            CustomAttribute13                      = 'Renews 2027'
            CustomAttribute14                      = 'Account Management'
            CustomAttribute15                      = 'Active'
            ExtensionCustomAttribute1              = @("Product Catalogue")
            ExtensionCustomAttribute2              = @("Product Catalogue", "Price List")
            ExtensionCustomAttribute3              = @("Order Confirmations", "Shipping Notices")
            ExtensionCustomAttribute4              = @("Trade Shows", "Partner Webinars")
            ExtensionCustomAttribute5              = @("Quarterly Business Review", "Annual Supplier Summit")
            City                                   = 'Seattle'
            Company                                = 'Tailspin Toys'
            CountryOrRegion                        = 'United States'
            Department                             = 'Order Management'
            HiddenFromAddressListsEnabled          = $false
            MailTip                                = 'Orders are processed within two business days.'
            Office                                 = 'Building 7' # Updated Property
            Phone                                  = '+1 206 555 0109'
            PostalCode                             = '98101'
            StateOrProvince                        = 'WA'
            StreetAddress                          = '4567 Main Street'
            Title                                  = 'Supplier Contact'
            AcceptMessagesOnlyFromSendersOrMembers = @("AdeleV@$TenantId", "MeganB@$TenantId")
            AssistantName                          = 'Rosa Diaz'
            Fax                                    = '+1 206 555 0110'
            GeoCoordinates                         = '47.6062;-122.3321'
            GrantSendOnBehalfTo                    = @("AdeleV@$TenantId")
            HomePhone                              = '+1 206 555 0111'
            MailTipTranslations                    = @('DE:Bestellungen werden innerhalb von zwei Werktagen bearbeitet.')
            Manager                                = "MeganB@$TenantId"
            MobilePhone                            = '+1 206 555 0112'
            Notes                                  = 'Main contact for toy orders and returns'
            OtherFax                               = @("+1 206 555 0113")
            OtherHomePhone                         = @("+1 206 555 0114")
            OtherTelephone                         = @("+1 206 555 0115")
            Pager                                  = '+1 206 555 0116'
            PostOfficeBox                          = @("PO Box 4471")
            RequireSenderAuthenticationEnabled     = $true
            SeniorityIndex                         = 10
            SimpleDisplayName                      = 'Alberto Pereira Orders'
            TelephoneAssistant                     = '+1 206 555 0117'
            UseMapiRichTextFormat                  = 'Never'
            WebPage                                = 'https://www.tailspintoys.com'
            ApplicationId                          = $ApplicationId
            TenantId                               = $TenantId
            CertificateThumbprint                  = $CertificateThumbprint
        }
    }
}
