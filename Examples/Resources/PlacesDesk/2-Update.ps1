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
        PlacesDesk 'PlacesDesk-Example'
        {
            Building               = "Zurich Headquarters";
            DisplayDeviceName      = "Docking monitor";
            DisplayName            = "Desk 101";
            Floor                  = "Ground floor";
            GeoCoordinates         = MSFT_MicrosoftGraphOutlookGeoCoordinates{
                Altitude  = 408.0
                Latitude  = 47.3769
                Longitude = 8.5417
            };
            HeightAdjustableState  = "enabled";
            IsWheelChairAccessible = $true;
            Label                  = "Corner desk"; # Updated Property
            Mode                   = MSFT_MicrosoftGraphPlaceMode{
                odataType = "#microsoft.graph.unavailablePlaceMode"
                Reason    = "Maintenance"
            }; # Updated Property
            Phone                  = "+41 44 555 01 00";
            Section                = "North wing";
            Tags                   = @("quiet", "focus");
            Ensure                 = "Present";
            ApplicationId          = $ApplicationId;
            TenantId               = $TenantId;
            CertificateThumbprint  = $CertificateThumbprint;
        }
    }
}
