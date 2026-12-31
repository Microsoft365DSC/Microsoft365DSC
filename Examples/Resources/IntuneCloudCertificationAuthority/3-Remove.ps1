<#
This example is used to test new resources and showcase the usage of new resources being worked on.
It is not meant to use as a production baseline.
#>

Configuration Example
{
    param
    (
        [Parameter()]
        [System.Management.Automation.PSCredential]
        $Credential
    )

    Import-DscResource -ModuleName Microsoft365DSC

    Node localhost
    {
        IntuneCloudCertificationAuthority 'IntuneCloudCertificationAuthority-Example'
        {
            DisplayName = "Contoso Root CA";
            Ensure      = "Absent";
            Credential  = $Credential;
        }
    }
}
