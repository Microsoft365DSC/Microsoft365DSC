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
        PlacesRoom 'PlacesRoom-Example'
        {
            Address                = MSFT_MicrosoftGraphPhysicalAddress{
                City            = "Zurich"
                CountryOrRegion = "CH"
                PostalCode      = "8001"
                State           = "ZH"
                Street          = "Bahnhofstrasse 1"
            };
            AudioDeviceName        = "Ceiling microphone";
            Building               = "HQ";
            Capacity               = 10; # Updated Property
            DisplayDeviceName      = "Surface Hub";
            DisplayName            = "Matterhorn";
            EmailAddress           = "matterhorn@$TenantId";
            FloorLabel             = "G";
            FloorNumber            = 0;
            GeoCoordinates         = MSFT_MicrosoftGraphOutlookGeoCoordinates{
                Altitude  = 408.0
                Latitude  = 47.3769
                Longitude = 8.5417
            };
            IsTeamsEnabled         = $true;
            IsWheelChairAccessible = $true;
            Label                  = "Meeting room"; # Updated Property
            Nickname               = "Matterhorn";
            ParentBuilding         = "Zurich Headquarters";
            ParentFloor            = "Ground floor";
            ParentSection          = "North wing";
            Phone                  = "+41 44 555 01 00";
            Tags                   = @("whiteboard", "daylight");
            VideoDeviceName        = "Room camera";
            Ensure                 = "Present";
            ApplicationId          = $ApplicationId;
            TenantId               = $TenantId;
            CertificateThumbprint  = $CertificateThumbprint;
        }
    }
}
