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
        EXOSmimeConfig 'EXOSmimeConfig-Example'
        {
            IsSingleInstance                                 = 'Yes'
            NoSignOnReply                                    = $true
            OWAAllowUserChoiceOfSigningCertificate           = $true
            OWAAlwaysEncrypt                                 = $false
            OWAAlwaysSign                                    = $true
            OWABCCEncryptedEmailForking                      = 0
            OWACheckCRLOnSend                                = $true
            OWAClearSign                                     = $true
            OWACRLConnectionTimeout                          = 60000
            OWACRLRetrievalTimeout                           = 10000
            OWADisableCRLCheck                               = $false
            OWADLExpansionTimeout                            = 60000
            OWAEncryptionAlgorithms                          = '6610'
            OWAEncryptTemporaryBuffers                       = $true
            OWAForceSMIMEClientUpgrade                       = $true
            OWAIncludeCertificateChainAndRootCertificate     = $false
            OWAIncludeCertificateChainWithoutRootCertificate = $true
            OWAIncludeSMIMECapabilitiesInMessage             = $true
            OWAOnlyUseSmartCard                              = $false
            OWASenderCertificateAttributesToDisplay          = '2.5.4.3,1.2.840.113549.1.9.1'
            OWASignedEmailCertificateInclusion               = $true
            OWASigningAlgorithms                             = '800C'
            OWATripleWrapSignedEncryptedMail                 = $false
            OWAUseKeyIdentifier                              = $false
            OWAUseSecondaryProxiesWhenFindingCertificates    = $true
            ApplicationId                                    = $ApplicationId
            TenantId                                         = $TenantId
            CertificateThumbprint                            = $CertificateThumbprint
        }
    }
}
