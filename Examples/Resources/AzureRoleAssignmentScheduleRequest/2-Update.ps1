<#
This example updates an existing Azure PIM role assignment schedule.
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
        AzureRoleAssignmentScheduleRequest "AzureRoleAssignmentScheduleRequest-Example"
        {
            Principal             = "AdeleV@$TenantId"
            RoleDefinition        = "Owner"
            DirectoryScopeId      = "/subscriptions/<subscription-id>"
            PrincipalType         = "User"
            Justification         = "Owner access for the platform engineering team while the payment gateway rollout completes." # Updated Property
            Ensure                = "Present"
            ScheduleInfo          = MSFT_AzureRoleAssignmentScheduleRequestSchedule{
                expiration = MSFT_AzureRoleAssignmentScheduleRequestScheduleExpiration{
                    type     = 'afterDuration'
                    duration = 'P180D'
                }
            }
            SubscriptionId        = "<subscription-id>"
            ApplicationId         = $ApplicationId
            TenantId              = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }
    }
}
