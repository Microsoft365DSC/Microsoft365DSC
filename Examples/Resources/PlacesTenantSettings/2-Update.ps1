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
        PlacesTenantSettings 'PlacesTenantSettings-Example'
        {
            IsSingleInstance             = "Yes";
            EnableBuildings              = @('Default:true'); # Updated Property
            EnablePlacesWebApp           = @('Default:true');
            PlacesFinderEnabled          = @('Default:false', 'OID:53212aff-b481-41b1-970b-2ca512e6ae53@ef2a9712-22c7-4bcb-8a8c-bc2a4256201c:true');
            SpaceAnalyticsBuildingsList  = 'Default:All';
            SpaceAnalyticsEnabled        = @('Default:false');
            WorkplaceWifiNetworkSSIDList = 'Default:Contoso-Corp;Contoso-Guest';
            ApplicationId                = $ApplicationId;
            TenantId                     = $TenantId;
            CertificateThumbprint        = $CertificateThumbprint;
        }
    }
}
