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
        PlacesSection 'PlacesSection-Example'
        {
            Building               = "Zurich Headquarters";
            DisplayName            = "North wing";
            Floor                  = "Ground floor";
            GeoCoordinates         = MSFT_MicrosoftGraphOutlookGeoCoordinates{
                Altitude  = 408.0
                Latitude  = 47.3769
                Longitude = 8.5417
            };
            IsWheelChairAccessible = $true;
            Label                  = "Project area"; # Updated Property
            Phone                  = "+41 44 555 01 00";
            Tags                   = @("quiet", "focus");
            Ensure                 = "Present";
            ApplicationId          = $ApplicationId;
            TenantId               = $TenantId;
            CertificateThumbprint  = $CertificateThumbprint;
        }
    }
}
