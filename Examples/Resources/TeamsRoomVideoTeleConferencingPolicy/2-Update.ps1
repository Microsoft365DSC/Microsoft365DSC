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
        TeamsRoomVideoTeleConferencingPolicy 'TeamsRoomVideoTeleConferencingPolicy-Example'
        {
            Identity              = "Meeting Room Video Calls"
            AreaCode              = "6b1a9c5e-4b1d-4f2a-9c3e-1a2b3c4d5e01"
            Description           = "Video teleconferencing for all meeting rooms" # Updated Property
            Enabled               = $true
            PlaceExternalCalls    = "Disabled"
            PlaceInternalCalls    = "Enabled"
            ReceiveExternalCalls  = "Disabled"
            ReceiveInternalCalls  = "Enabled"
            Ensure                = "Present"
            ApplicationId         = $ApplicationId
            TenantId              = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }
    }
}
