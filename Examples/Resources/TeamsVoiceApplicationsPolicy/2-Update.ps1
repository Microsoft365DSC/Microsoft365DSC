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
        TeamsVoiceApplicationsPolicy 'TeamsVoiceApplicationsPolicy-Example'
        {
            Identity                                            = "Front Desk Supervisors"
            Description                                         = "Voice applications policy for front desk leads" # Updated Property
            AllowAutoAttendantBusinessHoursGreetingChange       = $true
            AllowAutoAttendantAfterHoursGreetingChange          = $false
            AllowAutoAttendantHolidayGreetingChange             = $true
            AllowAutoAttendantBusinessHoursChange               = $false
            AllowAutoAttendantTimeZoneChange                    = $true
            AllowAutoAttendantLanguageChange                    = $false
            AllowAutoAttendantHolidaysChange                    = $true
            AllowAutoAttendantBusinessHoursRoutingChange        = $false
            AllowAutoAttendantAfterHoursRoutingChange           = $true
            AllowAutoAttendantHolidayRoutingChange              = $false
            AllowCallQueueWelcomeGreetingChange                 = $true
            AllowCallQueueMusicOnHoldChange                     = $false
            AllowCallQueueOverflowSharedVoicemailGreetingChange = $true
            AllowCallQueueTimeoutSharedVoicemailGreetingChange  = $false
            AllowCallQueueOptOutChange                          = $true
            AllowCallQueueAgentOptChange                        = $false
            AllowCallQueueMembershipChange                      = $true
            AllowCallQueueRoutingMethodChange                   = $false
            AllowCallQueuePresenceBasedRoutingChange            = $true
            AllowCallQueueLanguageChange                        = $false
            AllowCallQueueOverflowRoutingChange                 = $true
            AllowCallQueueTimeoutRoutingChange                  = $false
            AllowCallQueueNoAgentsRoutingChange                 = $true
            AllowCallQueueConferenceModeChange                  = $false
            AllowCallQueueNoAgentSharedVoicemailGreetingChange  = $true
            CallQueueAgentMonitorMode                           = "Whisper"
            CallQueueAgentMonitorNotificationMode               = "Agent"
            RealTimeAutoAttendantMetricsPermission              = "AuthorizedOnly"
            RealTimeCallQueueMetricsPermission                  = "AuthorizedOnly"
            RealTimeAgentMetricsPermission                      = "AuthorizedOnly"
            HistoricalAutoAttendantMetricsPermission            = "AuthorizedOnly"
            HistoricalCallQueueMetricsPermission                = "AuthorizedOnly"
            HistoricalAgentMetricsPermission                    = "AuthorizedOnly"
            Ensure                                              = "Present"
            ApplicationId                                       = $ApplicationId
            TenantId                                            = $TenantId
            CertificateThumbprint                               = $CertificateThumbprint
        }
    }
}
