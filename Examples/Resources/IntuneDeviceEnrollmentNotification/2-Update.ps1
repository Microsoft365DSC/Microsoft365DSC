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
        IntuneDeviceEnrollmentNotification 'IntuneDeviceEnrollmentNotification-Example'
        {
            Assignments           = @(
                MSFT_DeviceManagementConfigurationPolicyAssignments{
                    dataType         = "#microsoft.graph.groupAssignmentTarget"
                    groupDisplayName = "Intune Pilot Users"
                }
            );
            Description           = "Informs employees about the enrollment of a new iPhone or iPad";
            DisplayName           = "New Device Enrolled";
            NotificationTemplates = @(
                MSFT_MicrosoftGraphNotificationMessageTemplate{
                    BrandingOptions               = @("includeCompanyLogo", "includeCompanyName", "includeContactInformation", "includeDeviceDetails")
                    LocalizedNotificationMessages = @(
                        MSFT_DeviceManagementNotificationMessageTemplate{
                            IsDefault       = $true
                            Locale          = "en-us"
                            MessageTemplate = "A new device was enrolled with your account. Contact the Contoso Service Desk if this was not you."
                            Subject         = "A new device was enrolled"
                        }
                        MSFT_DeviceManagementNotificationMessageTemplate{
                            IsDefault       = $false
                            Locale          = "fr-fr"
                            MessageTemplate = "Un nouvel appareil a ete inscrit avec votre compte. Contactez le Service Desk de Contoso si ce n'est pas vous."
                            Subject         = "Un nouvel appareil a ete inscrit"
                        }
                    )
                    TemplateType                  = "email"
                }
                MSFT_MicrosoftGraphNotificationMessageTemplate{
                    LocalizedNotificationMessages = @(
                        MSFT_DeviceManagementNotificationMessageTemplate{
                            IsDefault       = $true
                            Locale          = "en-us"
                            MessageTemplate = "A new device was enrolled with your account. Contact the Service Desk if this was not you." # Updated Property
                            Subject         = "New device"
                        }
                    )
                    TemplateType                  = "push"
                }
            );
            PlatformType          = "ios";
            Priority              = 1;
            RoleScopeTagIds       = @("0");
            Ensure                = "Present";
            ApplicationId         = $ApplicationId;
            TenantId              = $TenantId;
            CertificateThumbprint = $CertificateThumbprint;
        }
    }
}
