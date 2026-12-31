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
        AADGroupAssignmentSchedule 'AADGroupAssignmentSchedule-Example'
        {
            AccessId              = "member"
            Ensure                = "Present"
            GroupDisplayName      = "Retail"
            Principal             = "AdeleV@$TenantId"
            PrincipalType         = "user"
            ScheduleInfo          = MSFT_MicrosoftGraphRequestSchedule1{
                StartDateTime = "2027-01-04T07:00:00.0000000Z"
                Expiration    = MSFT_MicrosoftGraphExpirationPattern{
                    EndDateTime = "2027-04-30T16:00:00.0000000Z" # Updated Property
                    Type        = "afterDateTime"
                }
            }
            ApplicationId         = $ApplicationId
            TenantId              = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }
    }
}
