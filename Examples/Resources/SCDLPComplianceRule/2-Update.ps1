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
        SCDLPComplianceRule 'SCDLPComplianceRule-Example'
        {
            Name                                         = "Low volume EU Sensitive content found"
            Policy                                       = "Customer Financial Data Protection"
            AccessScope                                  = "InOrganization"
            BlockAccess                                  = $true
            BlockAccessScope                             = "All"
            AnyOfRecipientAddressContainsWords           = @("external")
            AnyOfRecipientAddressMatchesPatterns         = @("@fabrikam[.]com")
            ApplyBrandingTemplate                        = "OME Configuration"
            EnforcePortalAccess                          = $true
            Comment                                      = "Applies to payment card data shared outside the finance and payroll departments" # Updated Property
            DisplayName                                  = "Low volume EU Sensitive content found"
            AddRecipients                                = MSFT_SCDLPAddRecipients{
                BlindCopyTo     = @("AdeleV@$TenantId")
                AddToRecipients = @("AlexW@$TenantId")
                CopyTo          = @("MeganB@$TenantId")
            }
            ApplyHtmlDisclaimer                          = MSFT_SCDLPHtmlDisclaimer{
                FallbackAction = "Wrap"
                Location       = "Append"
                Text           = "<p>This message contains payment card data. Do not forward it.</p>"
            }
            ContentCharacterSetContainsWords             = @("utf-8")
            ContentContainsSensitiveInformation          = MSFT_SCDLPContainsSensitiveInformation{
                SensitiveInformation = @(
                    MSFT_SCDLPSensitiveInformation{
                        name           = "EU Debit Card Number"
                        id             = "0e9b3178-9678-47dd-a509-37222ca96b42"
                        maxconfidence  = "100"
                        minconfidence  = "75"
                        classifiertype = "Content"
                        mincount       = "1"
                        maxcount       = "9"
                    }
                )
            }
            ContentExtensionMatchesWords                 = @("csv", "xlsx")
            ContentFileTypeMatches                       = @("Word processing", "Spreadsheet")
            ContentIsNotLabeled                          = $false
            ContentIsShared                              = $false
            ContentPropertyContainsWords                 = @("Department:Finance")
            Disabled                                     = $false
            DocumentContainsWords                        = @("primary account number")
            DocumentIsPasswordProtected                  = $false
            DocumentIsUnsupported                        = $false
            DocumentMatchesPatterns                      = @("[0-9]{4}-[0-9]{4}")
            DocumentNameMatchesPatterns                  = @("statement-[0-9]{4}")
            DocumentNameMatchesWords                     = @("cardholder")
            DocumentSizeOver                             = "10MB"
            EncryptRMSTemplate                           = "Encrypt"
            EndpointDlpRestrictions                      = @(
                MSFT_SCDLPEndpointDlpRestriction{
                    Setting = "Print"
                    Value   = "Audit"
                }
            )
            EvaluateRulePerComponent                     = $false
            ExceptIfAccessScope                          = "NotInOrganization"
            ExceptIfAnyOfRecipientAddressContainsWords   = @("archive")
            ExceptIfAnyOfRecipientAddressMatchesPatterns = @("@contoso[.]com")
            ExceptIfContentCharacterSetContainsWords     = @("iso-8859-1")
            ExceptIfContentContainsSensitiveInformation  = MSFT_SCDLPContainsSensitiveInformation{
                SensitiveInformation = @(
                    MSFT_SCDLPSensitiveInformation{
                        name           = "Credit Card Number"
                        maxconfidence  = "100"
                        minconfidence  = "85"
                        classifiertype = "Content"
                        mincount       = "1"
                        maxcount       = "9"
                    }
                )
            }
            ExceptIfContentExtensionMatchesWords         = @("pdf")
            ExceptIfContentFileTypeMatches               = @("Archive")
            ExceptIfContentIsShared                      = $false
            ExceptIfContentPropertyContainsWords         = @("Department:Marketing")
            ExceptIfDocumentContainsWords                = @("public price list")
            ExceptIfDocumentIsPasswordProtected          = $false
            ExceptIfDocumentIsUnsupported                = $false
            ExceptIfDocumentMatchesPatterns              = @("brochure-[0-9]{4}")
            ExceptIfDocumentNameMatchesPatterns          = @("^draft-")
            ExceptIfDocumentNameMatchesWords             = @("template")
            ExceptIfDocumentSizeOver                     = "50MB"
            ExceptIfFrom                                 = @("AlexW@$TenantId")
            ExceptIfFromAddressContainsWords             = @("noreply")
            ExceptIfFromAddressMatchesPatterns           = @("^alerts@")
            ExceptIfFromMemberOf                         = @("Retail@$TenantId")
            ExceptIfFromScope                            = @("NotInOrganization")
            ExceptIfHasSenderOverride                    = $false
            ExceptIfHeaderContainsWords                  = @("X-Classification:Public")
            ExceptIfHeaderMatchesPatterns                = @("X-Ticket:EXC-[0-9]{6}")
            ExceptIfMessageSizeOver                      = "50MB"
            ExceptIfMessageTypeMatches                   = @("Calendaring")
            ExceptIfProcessingLimitExceeded              = $false
            ExceptIfRecipientADAttributeContainsWords    = @("Department:Audit")
            ExceptIfRecipientADAttributeMatchesPatterns  = @("Office:HQ-[0-9]{2}")
            ExceptIfRecipientDomainIs                    = @("partner.fabrikam.com")
            ExceptIfSenderADAttributeContainsWords       = @("Department:Treasury")
            ExceptIfSenderADAttributeMatchesPatterns     = @("Office:HQ-[0-9]{2}")
            ExceptIfSenderDomainIs                       = @("supplier.fabrikam.com")
            ExceptIfSenderIPRanges                       = @("192.168.10.0/24")
            ExceptIfSentTo                               = @("AlexW@$TenantId")
            ExceptIfSentToMemberOf                       = @("Retail@$TenantId")
            ExceptIfSubjectContainsWords                 = @("approved exception")
            ExceptIfSubjectMatchesPatterns               = @("^RE:")
            ExceptIfSubjectOrBodyContainsWords           = @("public price list")
            ExceptIfSubjectOrBodyMatchesPatterns         = @("^Newsletter")
            ExceptIfUnscannableDocumentExtensionIs       = @("log")
            ExceptIfWithImportance                       = "Low"
            From                                         = @("AdeleV@$TenantId")
            FromAddressContainsWords                     = @("finance")
            FromAddressMatchesPatterns                   = @("^payroll@")
            FromMemberOf                                 = @("SalesandMarketing@$TenantId")
            FromScope                                    = @("InOrganization")
            GenerateAlert                                = @("AdeleV@$TenantId")
            AlertProperties                              = MSFT_SCDLPAlertProperties{
                AggregationType = "SimpleAggregation"
                Threshold       = 15
                TimeWindow      = 60
                VolumeThreshold = 20
            }
            GenerateIncidentReport                       = @("SiteAdmin")
            HasSenderOverride                            = $false
            HeaderContainsWords                          = @("X-Classification:Confidential")
            HeaderMatchesPatterns                        = @("X-Ticket:FIN-[0-9]{6}")
            IncidentReportContent                        = @("DocumentLastModifier", "Detections", "Severity", "DetectionDetails", "OriginalContent")
            MessageSizeOver                              = "10MB"
            MessageTypeMatches                           = @("Signed")
            ModifySubject                                = MSFT_SCDLPModifySubject{
                Patterns        = @("card number [0-9]{4}")
                ReplaceStrategy = "Replace"
                SubjectText     = "[card number removed]"
            }
            NotifyAllowOverride                          = @("WithJustification")
            NotifyOverrideRequirements                   = "WithAcknowledgement"
            NotifyEmailCustomSenderDisplayName           = "Contoso Information Protection"
            NotifyEmailCustomSubject                     = "Payment card data found in your message"
            NotifyEmailCustomText                        = "This message contains payment card data. Remove the card numbers or ask the compliance team to record an exception."
            NotifyEmailExchangeIncludeAttachment         = $true
            NotifyPolicyTipCustomText                    = "This content contains payment card data and cannot be shared outside the finance department."
            NotifyPolicyTipCustomTextTranslations        = @("de:Dieser Inhalt enthaelt Zahlungskartendaten.")
            NotifyPolicyTipDisplayOption                 = "Tip"
            NotifyPolicyTipUrl                           = "https://intranet.contoso.com/compliance/payment-data"
            NotifyUser                                   = @("LastModifier")
            NotifyUserType                               = "Email,PolicyTip"
            OnPremisesScannerDlpRestrictions             = @(
                MSFT_SCDLPOnPremisesScannerDlpRestriction{
                    Setting = "RestrictAccess"
                    Value   = "RemoveOversharing"
                }
            )
            PrependSubject                               = "[Finance] "
            Priority                                     = 0
            ProcessingLimitExceeded                      = $false
            Quarantine                                   = $false
            RecipientADAttributeContainsWords            = @("Department:Sales")
            RecipientADAttributeMatchesPatterns          = @("Office:BR-[0-9]{2}")
            RecipientDomainIs                            = @("fabrikam.com")
            RedirectMessageTo                            = @("AdeleV@$TenantId")
            RemoveHeader                                 = @("X-Internal-Routing")
            RemoveRMSTemplate                            = $false
            ReportSeverityLevel                          = "Low"
            RuleErrorAction                              = "Ignore"
            SenderADAttributeContainsWords               = @("Department:Finance")
            SenderADAttributeMatchesPatterns             = @("Office:BR-[0-9]{2}")
            SenderAddressLocation                        = "HeaderOrEnvelope"
            SenderDomainIs                               = @("contoso.com")
            SenderIPRanges                               = @("192.168.20.0/24")
            SentTo                                       = @("AlexW@$TenantId")
            SentToMemberOf                               = @("SalesandMarketing@$TenantId")
            SharedByIRMUserRisk                          = @("FCB9FA93-6269-4ACF-A756-832E79B36A2A")
            StopPolicyProcessing                         = $false
            SubjectContainsWords                         = @("cardholder data")
            SubjectMatchesPatterns                       = @("card number [0-9]{4}")
            SubjectOrBodyContainsWords                   = @("credit card")
            SubjectOrBodyMatchesPatterns                 = @("account number [0-9]+")
            ThirdPartyAppDlpRestrictions                 = @(
                MSFT_SCDLPThirdPartyAppDlpRestriction{
                    App     = "Box"
                    Setting = "SendMatch"
                    Value   = "On"
                }
            )
            UnscannableDocumentExtensionIs               = @("dwg")
            WithImportance                               = "High"
            Ensure                                       = "Present"
            ApplicationId                                = $ApplicationId
            TenantId                                     = $TenantId
            CertificateThumbprint                        = $CertificateThumbprint
        }
    }
}
