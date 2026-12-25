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
        PlacesBuilding 'PlacesBuilding-Example'
        {
            Address                = MSFT_MicrosoftGraphPhysicalAddress{
                City            = "Zurich"
                CountryOrRegion = "CH"
                PostalCode      = "8001"
                State           = "ZH"
                Street          = "Bahnhofstrasse 1"
            };
            DisplayName            = "Zurich Headquarters";
            GeoCoordinates         = MSFT_MicrosoftGraphOutlookGeoCoordinates{
                Altitude  = 408.0
                Latitude  = 47.3769
                Longitude = 8.5417
            };
            IsWheelChairAccessible = $true;
            Label                  = "Main office and visitor center"; # Updated Property
            Phone                  = "+41 44 555 01 00";
            ResourceLinks          = @(
                MSFT_MicrosoftGraphResourceLink{
                    LinkType = "url"
                    Name     = "Visitor information"
                    Value    = "https://www.contoso.com/visitors"
                }
            );
            Tags                   = @("headquarters", "parking");
            WifiState              = "enabled";
            Ensure                 = "Present";
            ApplicationId          = $ApplicationId;
            TenantId               = $TenantId;
            CertificateThumbprint  = $CertificateThumbprint;
        }
    }
}
