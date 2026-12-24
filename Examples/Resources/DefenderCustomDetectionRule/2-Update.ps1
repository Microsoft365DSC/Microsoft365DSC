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
        DefenderCustomDetectionRule 'DefenderCustomDetectionRule-Example'
        {
            DisplayName           = 'Encoded PowerShell command on a server'
            Description           = 'Finds encoded PowerShell commands on servers'
            DetectionAction       = MSFT_MicrosoftGraphSecurityDetectionAction{
                AlertTemplate    = MSFT_MicrosoftGraphSecurityAlertTemplate{
                    CustomDetails      = @(
                        MSFT_MicrosoftGraphSecurityAlertCustomDetails{
                            Name  = 'Command'
                            Value = 'ProcessCommandLine'
                        }
                    )
                    Description        = 'A server ran an encoded PowerShell command.'
                    EntityMappings     = MSFT_MicrosoftGraphSecurityEntityMappingConfiguration{
                        Accounts = @(
                            MSFT_MicrosoftGraphSecurityAccountEntityMapping{
                                NameColumn = 'AccountName'
                                SidColumn  = 'AccountSid'
                            }
                        )
                        Hosts    = @(
                            MSFT_MicrosoftGraphSecurityHostEntityMapping{
                                DeviceIdColumn = 'DeviceId'
                                NameColumn     = 'DeviceName'
                            }
                        )
                    }
                    EventGroupingKind  = 'alertPerEvent'
                    RecommendedActions = 'Review the decoded command with the server owner.'
                    Severity           = 'high' # Updated Property
                    Tactics            = @(
                        MSFT_MicrosoftGraphSecurityMitreTactic{
                            Tactic     = 'Execution'
                            Techniques = @(
                                MSFT_MicrosoftGraphSecurityMitreTechnique{
                                    SubTechniques = @('T1059.001')
                                    Technique     = 'T1059'
                                }
                            )
                        }
                    )
                    Title              = 'Encoded PowerShell command on a server'
                }
                AutomatedActions = MSFT_MicrosoftGraphSecurityAutomatedActionSet{
                    CollectInvestigationPackages = @(
                        MSFT_MicrosoftGraphSecurityDeviceAction{
                            DeviceIdColumn = 'DeviceId'
                        }
                    )
                }
            }
            QueryCondition        = MSFT_MicrosoftGraphSecurityQueryCondition{
                QueryText = 'DeviceProcessEvents | where FileName =~ "powershell.exe" and ProcessCommandLine has "-EncodedCommand" | project Timestamp, ReportId, DeviceId, DeviceName, AccountName, AccountSid, ProcessCommandLine'
            }
            Schedule              = MSFT_MicrosoftGraphSecurityRuleSchedule{
                Frequency = 'PT1H' # Updated Property
            }
            Status                = 'enabled'
            Ensure                = 'Present'
            ApplicationId         = $ApplicationId
            TenantId              = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }
    }
}
