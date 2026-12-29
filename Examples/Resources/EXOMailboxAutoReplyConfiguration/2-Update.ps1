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
        EXOMailboxAutoReplyConfiguration "EXOMailboxAutoReplyConfiguration-Example"
        {
            AutoDeclineFutureRequestsWhenOOF = $False;
            AutoReplyState                   = "Scheduled";
            CreateOOFEvent                   = $False;
            DeclineAllEventsForScheduledOOF  = $False;
            DeclineEventsForScheduledOOF     = $False;
            DeclineMeetingMessage            = "";
            EndTime                          = "2030-01-23T15:00:00";
            Ensure                           = "Present";
            ExternalAudience                 = "All";
            ExternalMessage                  = "<html>`n<body>`nI am out of the office until 23 January.`n</body>`n</html>`n"; # Updated Property
            Identity                         = "AdeleV@$TenantId";
            InternalMessage                  = "";
            OOFEventSubject                  = "";
            StartTime                        = "2030-01-22T15:00:00";
            ApplicationId                    = $ApplicationId
            TenantId                         = $TenantId
            CertificateThumbprint            = $CertificateThumbprint
        }
    }
}
