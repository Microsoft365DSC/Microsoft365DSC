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
        PlacesWorkspace 'PlacesWorkspace-Example'
        {
            Address                = MSFT_MicrosoftGraphPhysicalAddress{
                City            = "Zurich"
                CountryOrRegion = "CH"
                PostalCode      = "8001"
                State           = "ZH"
                Street          = "Bahnhofstrasse 1"
            };
            Building               = "HQ";
            Capacity               = 10; # Updated Property
            DisplayDeviceName      = "Docking monitor";
            DisplayName            = "Project desks";
            EmailAddress           = "project-desks@$TenantId";
            FloorLabel             = "G";
            FloorNumber            = 0;
            GeoCoordinates         = MSFT_MicrosoftGraphOutlookGeoCoordinates{
                Altitude  = 408.0
                Latitude  = 47.3769
                Longitude = 8.5417
            };
            IsWheelChairAccessible = $true;
            Label                  = "Desks for projects";
            Mode                   = MSFT_MicrosoftGraphPlaceMode{
                odataType = "#microsoft.graph.unavailablePlaceMode"
                Reason    = "Maintenance"
            }; # Updated Property
            Nickname               = "Project desks";
            ParentBuilding         = "Zurich Headquarters";
            ParentFloor            = "Ground floor";
            ParentSection          = "North wing";
            Phone                  = "+41 44 555 01 00";
            Tags                   = @("quiet", "focus");
            Ensure                 = "Present";
            ApplicationId          = $ApplicationId;
            TenantId               = $TenantId;
            CertificateThumbprint  = $CertificateThumbprint;
        }
    }
}
