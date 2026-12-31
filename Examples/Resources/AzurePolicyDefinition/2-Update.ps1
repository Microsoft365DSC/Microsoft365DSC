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
        AzurePolicyDefinition "AzurePolicyDefinition-Example"
        {
            Name                  = "storage-account-locations";
            ScopeId               = "/subscriptions/<subscription-id>";
            DisplayName           = "Allowed locations for storage accounts";
            Description           = "Audits storage accounts that are not in Western Europe."; # Updated Property
            Metadata              = '{"category":"Storage"}';
            Mode                  = "Indexed";
            Parameters            = '{"allowedLocations":{"type":"Array","metadata":{"displayName":"Allowed locations","description":"The locations that are allowed for storage accounts."},"defaultValue":["westeurope"]}}';
            PolicyRule            = '{"if":{"allOf":[{"field":"type","equals":"Microsoft.Storage/storageAccounts"},{"field":"location","notIn":"[parameters(''allowedLocations'')]"}]},"then":{"effect":"audit"}}';
            Version               = "1.0.0";
            Ensure                = "Present";
            SubscriptionId        = "<subscription-id>";
            ApplicationId         = $ApplicationId;
            TenantId              = $TenantId;
            CertificateThumbprint = $CertificateThumbprint;
        }
    }
}
