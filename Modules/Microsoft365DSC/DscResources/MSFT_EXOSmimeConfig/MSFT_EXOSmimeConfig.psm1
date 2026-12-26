using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class EXOSmimeConfig : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Specifies the resource is a single instance, the value must be ''Yes''.')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty()]
    [System.ComponentModel.Description('The NoSignOnReply parameter specifies whether S/MIME signatures are inherited in Reply and Reply all messages. This parameter applies only to new Outlook for Windows.')]
    [System.Nullable[System.Boolean]] $NoSignOnReply

    [DscProperty()]
    [System.ComponentModel.Description('The OWAAllowUserChoiceOfSigningCertificate parameter specifies whether to allow users to select the certificate to use when they digitally sign email messages in Outlook on the web.')]
    [System.Nullable[System.Boolean]] $OWAAllowUserChoiceOfSigningCertificate

    [DscProperty()]
    [System.ComponentModel.Description('The OWAAlwaysEncrypt parameter specifies whether all outgoing messages are automatically encrypted in Outlook on the web.')]
    [System.Nullable[System.Boolean]] $OWAAlwaysEncrypt

    [DscProperty()]
    [System.ComponentModel.Description('The OWAAlwaysSign parameter specifies whether all outgoing messages are automatically signed in Outlook on the web.')]
    [System.Nullable[System.Boolean]] $OWAAlwaysSign

    [DscProperty()]
    [System.ComponentModel.Description('The OWABCCEncryptedEmailForking parameter specifies how Bcc messages are encrypted in Outlook on the web. Valid values are: 0 (One encrypted message per Bcc recipient), 1 (One single encrypted message for all Bcc recipients), 2 (One encrypted message without Bcc forking).')]
    [System.Nullable[System.UInt32]] $OWABCCEncryptedEmailForking

    [DscProperty()]
    [System.ComponentModel.Description('The OWACheckCRLOnSend parameter specifies how the certificate revocation list (CRL) check is enforced when an email message is sent in Outlook on the web.')]
    [System.Nullable[System.Boolean]] $OWACheckCRLOnSend

    [DscProperty()]
    [System.ComponentModel.Description('The OWAClearSign parameter specifies how email messages are signed in Outlook on the web.')]
    [System.Nullable[System.Boolean]] $OWAClearSign

    [DscProperty()]
    [System.ComponentModel.Description('The OWACRLConnectionTimeout parameter specifies the time in milliseconds that Outlook on the web waits while connecting to retrieve a single CRL as part of a certificate validation operation.')]
    [System.Nullable[System.UInt32]] $OWACRLConnectionTimeout

    [DscProperty()]
    [System.ComponentModel.Description('The OWACRLRetrievalTimeout parameter specifies the time in milliseconds that Outlook on the web waits to retrieve all CRLs when validating a certificate.')]
    [System.Nullable[System.UInt32]] $OWACRLRetrievalTimeout

    [DscProperty()]
    [System.ComponentModel.Description('The OWADisableCRLCheck parameter enables or disables CRL checking in Outlook on the web.')]
    [System.Nullable[System.Boolean]] $OWADisableCRLCheck

    [DscProperty()]
    [System.ComponentModel.Description('The OWADLExpansionTimeout parameter specifies the time in milliseconds that Outlook on the web waits when sending encrypted messages to members of a distribution group that requires expansion.')]
    [System.Nullable[System.UInt32]] $OWADLExpansionTimeout

    [DscProperty()]
    [System.ComponentModel.Description('The OWAEncryptionAlgorithms parameter specifies a list of symmetric encryption algorithms that are used by Outlook on the web to encrypt messages. You can specify multiple values separated by semicolons.')]
    [System.String] $OWAEncryptionAlgorithms

    [DscProperty()]
    [System.ComponentModel.Description('The OWAEncryptTemporaryBuffers parameter specifies whether the Outlook on the web client-side temporary message storage buffers are encrypted.')]
    [System.Nullable[System.Boolean]] $OWAEncryptTemporaryBuffers

    [DscProperty()]
    [System.ComponentModel.Description('The OWAForceSMIMEClientUpgrade parameter specifies whether or not users are forced to upgrade an S/MIME control that''s older than their current version in Outlook on the web.')]
    [System.Nullable[System.Boolean]] $OWAForceSMIMEClientUpgrade

    [DscProperty()]
    [System.ComponentModel.Description('The OWAIncludeCertificateChainAndRootCertificate parameter specifies whether the certificate chains and root certificates of the signing or encryption certificates are included in the message in Outlook on the web.')]
    [System.Nullable[System.Boolean]] $OWAIncludeCertificateChainAndRootCertificate

    [DscProperty()]
    [System.ComponentModel.Description('The OWAIncludeCertificateChainWithoutRootCertificate parameter specifies whether the certificate chains of the signing or encryption certificates are included in messages in Outlook on the web.')]
    [System.Nullable[System.Boolean]] $OWAIncludeCertificateChainWithoutRootCertificate

    [DscProperty()]
    [System.ComponentModel.Description('The OWAIncludeSMIMECapabilitiesInMessage parameter specifies whether signed and encrypted messages in Outlook on the web include attributes that describe the supported encryption and signing algorithms.')]
    [System.Nullable[System.Boolean]] $OWAIncludeSMIMECapabilitiesInMessage

    [DscProperty()]
    [System.ComponentModel.Description('The OWAOnlyUseSmartCard parameter specifies whether smartcard-based certificates are required for Outlook on the web message signing and decryption.')]
    [System.Nullable[System.Boolean]] $OWAOnlyUseSmartCard

    [DscProperty()]
    [System.ComponentModel.Description('The OWASenderCertificateAttributesToDisplay parameter controls which certificate attributes are displayed when signature verification proceeds despite a mismatch between the sender''s email address and the email address in sender''s certificate. The parameter accepts a comma-separated list of object identifiers (OIDs).')]
    [System.String] $OWASenderCertificateAttributesToDisplay

    [DscProperty()]
    [System.ComponentModel.Description('The OWASignedEmailCertificateInclusion parameter specifies whether the sender''s encryption certificate is excluded from a signed email message in Outlook on the web.')]
    [System.Nullable[System.Boolean]] $OWASignedEmailCertificateInclusion

    [DscProperty()]
    [System.ComponentModel.Description('The OWASigningAlgorithms parameter specifies the list of symmetric encryption signing algorithms that are used by Outlook on the web to sign messages with the S/MIME control. You can specify multiple values separated by semicolons.')]
    [System.String] $OWASigningAlgorithms

    [DscProperty()]
    [System.ComponentModel.Description('The OWATripleWrapSignedEncryptedMail parameter specifies whether signed and encrypted email messages in Outlook on the web are triple-wrapped.')]
    [System.Nullable[System.Boolean]] $OWATripleWrapSignedEncryptedMail

    [DscProperty()]
    [System.ComponentModel.Description('The OWAUseKeyIdentifier parameter specifies whether a certificate''s key identifier is used to encode the asymmetrically encrypted token in Outlook on the web.')]
    [System.Nullable[System.Boolean]] $OWAUseKeyIdentifier

    [DscProperty()]
    [System.ComponentModel.Description('The OWAUseSecondaryProxiesWhenFindingCertificates parameter specifies whether alternative proxies are used during the certificate search in Outlook on the web.')]
    [System.Nullable[System.Boolean]] $OWAUseSecondaryProxiesWhenFindingCertificates

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the workload''s Admin.')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID tenant used for authentication.')]
    [System.String] $TenantId

    [DscProperty()]
    [System.ComponentModel.Description('Thumbprint of the Entra ID application''s authentication certificate to use for authentication.')]
    [System.String] $CertificateThumbprint

    [DscProperty()]
    [System.ComponentModel.Description('Username can be made up to anything but password will be used for CertificatePassword.')]
    [System.Management.Automation.PSCredential] $CertificatePassword

    [DscProperty()]
    [System.ComponentModel.Description('Path to certificate used in service principal usually a PFX file.')]
    [System.String] $CertificatePath

    [DscProperty()]
    [System.ComponentModel.Description('Managed ID being used for authentication.')]
    [System.Nullable[System.Boolean]] $ManagedIdentity

    [DscProperty()]
    [System.ComponentModel.Description('Access token used for authentication.')]
    [System.String[]] $AccessTokens

    [EXOSmimeConfig] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [EXOSmimeConfig]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message 'Getting configuration of the Exchange Online S/MIME Config'

        try
        {
            if (-not $this.ExportedInstance)
            {
                $null = $this.Connect('ExchangeOnline')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $smimeConfiguration = Get-SmimeConfig -ErrorAction Stop
            }
            else
            {
                $smimeConfiguration = $this.ExportedInstance
            }

            Write-Verbose -Message 'Found the Exchange Online S/MIME Config'
            $result = @{
                IsSingleInstance                                 = 'Yes'
                NoSignOnReply                                    = $smimeConfiguration.NoSignOnReply
                OWAAllowUserChoiceOfSigningCertificate           = $smimeConfiguration.OWAAllowUserChoiceOfSigningCertificate
                OWAAlwaysEncrypt                                 = $smimeConfiguration.OWAAlwaysEncrypt
                OWAAlwaysSign                                    = $smimeConfiguration.OWAAlwaysSign
                OWABCCEncryptedEmailForking                      = $smimeConfiguration.OWABCCEncryptedEmailForking
                OWACheckCRLOnSend                                = $smimeConfiguration.OWACheckCRLOnSend
                OWAClearSign                                     = $smimeConfiguration.OWAClearSign
                OWACRLConnectionTimeout                          = $smimeConfiguration.OWACRLConnectionTimeout
                OWACRLRetrievalTimeout                           = $smimeConfiguration.OWACRLRetrievalTimeout
                OWADisableCRLCheck                               = $smimeConfiguration.OWADisableCRLCheck
                OWADLExpansionTimeout                            = $smimeConfiguration.OWADLExpansionTimeout
                OWAEncryptionAlgorithms                          = $smimeConfiguration.OWAEncryptionAlgorithms
                OWAEncryptTemporaryBuffers                       = $smimeConfiguration.OWAEncryptTemporaryBuffers
                OWAForceSMIMEClientUpgrade                       = $smimeConfiguration.OWAForceSMIMEClientUpgrade
                OWAIncludeCertificateChainAndRootCertificate     = $smimeConfiguration.OWAIncludeCertificateChainAndRootCertificate
                OWAIncludeCertificateChainWithoutRootCertificate = $smimeConfiguration.OWAIncludeCertificateChainWithoutRootCertificate
                OWAIncludeSMIMECapabilitiesInMessage             = $smimeConfiguration.OWAIncludeSMIMECapabilitiesInMessage
                OWAOnlyUseSmartCard                              = $smimeConfiguration.OWAOnlyUseSmartCard
                OWASenderCertificateAttributesToDisplay          = $smimeConfiguration.OWASenderCertificateAttributesToDisplay
                OWASignedEmailCertificateInclusion               = $smimeConfiguration.OWASignedEmailCertificateInclusion
                OWASigningAlgorithms                             = $smimeConfiguration.OWASigningAlgorithms
                OWATripleWrapSignedEncryptedMail                 = $smimeConfiguration.OWATripleWrapSignedEncryptedMail
                OWAUseKeyIdentifier                              = $smimeConfiguration.OWAUseKeyIdentifier
                OWAUseSecondaryProxiesWhenFindingCertificates    = $smimeConfiguration.OWAUseSecondaryProxiesWhenFindingCertificates
            }

            return $this.AsResult($result)
        }
        catch
        {
            $this.LogError($_, 'Error retrieving data:')

            throw
        }
    }

    [void] Set()
    {
        if ($this.RequiresPowerShellCore())
        {
            $null = $this.InvokeInPowerShellCore('Set')
            return
        }

        Write-Verbose -Message 'Setting configuration of the Exchange Online S/MIME Config'

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $null = $this.Connect('ExchangeOnline')

        $updateParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
        $updateParameters.Remove('IsSingleInstance') | Out-Null

        Set-SmimeConfig @updateParameters -ErrorAction Stop
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    [string] Export()
    {
        if ($this.RequiresPowerShellCore())
        {
            return [string] $this.InvokeInPowerShellCore('Export')
        }

        $ConnectionMode = $this.Connect('ExchangeOnline')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        try
        {
            $smimeConfiguration = Get-SmimeConfig -ErrorAction Stop

            $dscContent = [System.Text.StringBuilder]::new()
            if ($null -ne $Global:M365DSCExportResourceInstancesCount)
            {
                $Global:M365DSCExportResourceInstancesCount++
            }

            $Params = @{
                IsSingleInstance = 'Yes'
            }
            $this.ExportedInstance = $smimeConfiguration
            $Results = $this.GetForExport($Params)
            if ($Results -is [System.Collections.Hashtable] -and $Results.Count -gt 1)
            {
                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential
                [void]$dscContent.Append($currentDSCBlock)
                Save-M365DSCPartialExport -Content $currentDSCBlock `
                    -FileName $Global:PartialExportFileName

                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiRedX -CommitWrite
            }

            return $dscContent.ToString()
        }
        catch
        {
            $this.LogError($_, 'Error during Export:')

            throw
        }
    }
}
