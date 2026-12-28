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
        IntuneMaintenanceWindowsPolicyWindows10 'IntuneMaintenanceWindowsPolicyWindows10-Example'
        {
            Assignments              = @(
                MSFT_DeviceManagementConfigurationPolicyAssignments{
                    dataType                                   = "#microsoft.graph.groupAssignmentTarget"
                    deviceAndAppManagementAssignmentFilterType = "none"
                    groupDisplayName                           = "Intune Pilot Devices"
                }
                MSFT_DeviceManagementConfigurationPolicyAssignments{
                    dataType         = '#microsoft.graph.exclusionGroupAssignmentTarget'
                    groupDisplayName = 'Intune Excluded Devices'
                }
            );
            DayOfTheWeek             = 3;
            Description              = "Installs quality updates on the second Tuesday night"; # Updated Property
            DisplayName              = "Monthly Patch Window - Retail Kiosks";
            Duration                 = 4;
            EnableMaintenanceWindows = 1;
            MonthlyScheduleType      = 2;
            RepeatSchedule           = 4;
            RoleScopeTagIds          = @("Default");
            StartDate                = "2027-01-12";
            StartTime                = "22:00";
            UpdateAction             = 1;
            WeekInMonth              = 2;
            WorkloadType             = @(1);
            Ensure                   = "Present";
            ApplicationId            = $ApplicationId;
            TenantId                 = $TenantId;
            CertificateThumbprint    = $CertificateThumbprint;
        }
    }
}
