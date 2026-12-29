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

        AADAccessReviewDefinition "AADAccessReviewDefinition-Example"
        {
            AdditionalNotificationRecipients = @(
                MSFT_AADAccessReviewDefinitionReviewer{
                    DisplayName = "Alex Wilber"
                    Type        = "User"
                }
            );
            DescriptionForAdmins             = "Drift"; # Updated Property
            DescriptionForReviewers          = "";
            DisplayName                      = "Review guest access across Microsoft 365 groups";
            Ensure                           = "Present";
            FallbackReviewers                = @(
                MSFT_AADAccessReviewDefinitionReviewer{
                    DisplayName = "Adele Vance"
                    Type        = "User"
                }
            );
            InstanceEnumerationScope         = MSFT_MicrosoftGraphAccessReviewScope2{
                Query     = "/groups?`$filter=(groupTypes/any(c:c+eq+'Unified'))&`$count=true"
                QueryType = "MicrosoftGraph"
            };
            Reviewers                        = @(
                MSFT_AADAccessReviewDefinitionReviewer{
                    Type = "Owner"
                }
            );
            ScopeValue                       = MSFT_MicrosoftGraphaccessReviewScope{
                Query     = "./members/microsoft.graph.user/?`$count=true&`$filter=(userType eq 'Guest')"
                QueryType = "MicrosoftGraph"
                odataType = "#microsoft.graph.accessReviewQueryScope"
            };
            Settings                         = MSFT_MicrosoftGraphaccessReviewScheduleSettings{
                ApplyActions                         = @(
                    MSFT_MicrosoftGraphAccessReviewApplyAction{
                        odataType = "#microsoft.graph.removeAccessApplyAction"
                    }
                )
                AutoApplyDecisionsEnabled            = $True
                DecisionHistoriesForReviewersEnabled = $False
                DefaultDecision                      = "None"
                DefaultDecisionEnabled               = $False
                InstanceDurationInDays               = 3
                JustificationRequiredOnApproval      = $True
                MailNotificationsEnabled             = $True
                RecommendationInsightSettings        = @(
                    MSFT_MicrosoftGraphAccessReviewRecommendationInsightSetting{
                        RecommendationLookBackDuration = "P30D"
                        SignInScope                    = "tenant"
                        odataType                      = "#microsoft.graph.userLastSignInRecommendationInsightSetting"
                    }
                )
                RecommendationLookBackDuration       = "P30D"
                RecommendationsEnabled               = $True
                Recurrence                           = MSFT_MicrosoftGraphPatternedRecurrence{
                    Pattern = MSFT_MicrosoftGraphRecurrencePattern{
                        Interval = 1
                        Type     = "absoluteMonthly"
                    }
                    Range   = MSFT_MicrosoftGraphRecurrenceRange{
                        NumberOfOccurrences = 0
                        StartDate           = "2026-01-01T00:00:00.0000000Z"
                        Type                = "noEnd"
                    }
                }
                ReminderNotificationsEnabled         = $True
            }
            ApplicationId                    = $ApplicationId
            TenantId                         = $TenantId
            CertificateThumbprint            = $CertificateThumbprint
        }
    }
}
