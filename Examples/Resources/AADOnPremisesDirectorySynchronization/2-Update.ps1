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
        AADOnPremisesDirectorySynchronization 'AADOnPremisesDirectorySynchronization-Example'
        {
            IsSingleInstance = "Yes"
            Features         = MSFT_MicrosoftGraphOnPremisesDirectorySynchronizationFeature{
                BlockCloudObjectTakeoverThroughHardMatchEnabled = $true
                BlockSoftMatchEnabled                           = $true # Updated Property
            }
            Credential       = $Credential
        }
    }
}
