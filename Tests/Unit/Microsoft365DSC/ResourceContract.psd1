@{
    AADActivityBasedTimeoutPolicy = @{ Service = @{ Definition = '{"ActivityBasedTimeoutPolicy":{"ApplicationPolicies":[{"ApplicationId":"c44b4083-3bb0-49c1-b47d-974e53cbdf3c","WebSessionIdleTimeout":"ContractAzurePortalTimeOut"},{"ApplicationId":"default","WebSessionIdleTimeout":"ContractDefaultTimeOut"}]}}' } }
    AADAppManagementPolicyAssignment = @{
        Always  = 'Get-MgBetaApplication', 'Get-MgBetaPolicyAppManagementPolicy'
        Service = @{ DisplayName = 'ContractId' }
        Value   = @{ PolicyDisplayName = 'ContractId'; Target = 'ContractId' }
    }
    AADAuthenticationMethodPolicyExternal = @{
        Service = @{ '@odata.type' = '#microsoft.graph.externalAuthenticationMethodConfiguration' }
        Wrap    = 'AuthenticationMethodConfigurations'
    }
    AADEntitlementManagementRoleAssignment = @{ Service = @{ PrincipalId = 'ContractPrincipal' } }
    AADExternalIdUserFlow = @{
        Service = @{ Conditions = @{ Applications = @{ IncludeApplications = @(@{ AppId = 'ContractApplications' }) } } }
        Value   = @{ IdentityProviders = 'ContractId' }
        Always  = 'Get-MgBetaIdentityProvider'
        Map     = @{
            IdentityProviders = 'OnAuthenticationMethodLoadStart.IdentityProviders.Id'
            IsSignUpAllowed   = 'OnInteractiveAuthFlowStart.IsSignUpAllowed'
            PageDescription   = 'OnAttributeCollection.AttributeCollectionPage.Views.Description'
            PageTitle         = 'OnAttributeCollection.AttributeCollectionPage.Views.Title'
        }
    }
    AADFeatureRolloutPolicy = @{ Skip = 'AppliesTo' }
    AADGroupAssignmentSchedule = @{
        Always  = 'Get-MgGroup', 'Get-MgUser'
        Service = @{ AssignmentType = 'assigned'; PrincipalId = 'ContractId'; Principal = @{ '@odata.type' = '#microsoft.graph.user' }; ScheduleInfo = @{ StartDateTime = '2030-07-07T07:07:07.0000000Z' } }
    }
    AADRoleDefinition = @{ Map = @{ RolePermissions = 'RolePermissions.AllowedResourceActions' } }
    AADRoleSetting = @{ Service = @{ RoleDefinitionId = 'ContractRoleDefinitionId' } }
    AADUser = @{ Value = @{ AdministrativeUnits = '7c1d2f7e-0000-4000-8000-000000000007'; EmployeeHireDate = '2030-07-07T07:07:07.0000000Z'; EmployeeLeaveDateTime = '2030-07-07T07:07:07.0000000Z' } }
    AzurePolicyAssignment = @{
        Value   = @{ Metadata = '{"contract":"metadata"}'; Parameters = '{"contract":"parameters"}'; PolicyDefinition = '/providers/Microsoft.Authorization/policyDefinitions/Contract' }
        Service = @{ Metadata = @{ contract = 'metadata' }; Parameters = @{ contract = 'parameters' }; PolicyDefinitionId = '/providers/Microsoft.Authorization/policyDefinitions/Contract' }
    }
    AzurePolicyDefinition = @{
        Value   = @{ Metadata = '{"contract":"metadata"}'; Parameters = '{"contract":"parameters"}'; PolicyRule = '{"contract":"policyRule"}' }
        Service = @{ Metadata = @{ contract = 'metadata' }; Parameters = @{ contract = 'parameters' }; PolicyRule = @{ contract = 'policyRule' } }
    }
    AzurePolicyExemption = @{
        Value   = @{ Metadata = '{"contract":"metadata"}'; PolicyAssignment = '/providers/Microsoft.Authorization/policyAssignments/Contract' }
        Service = @{ Metadata = @{ contract = 'metadata' }; PolicyAssignmentId = '/providers/Microsoft.Authorization/policyAssignments/Contract' }
    }
    AzurePolicySetDefinition = @{
        Value   = @{ Metadata = '{"contract":"metadata"}'; Parameters = '{"contract":"parameters"}' }
        Service = @{ Metadata = @{ contract = 'metadata' }; Parameters = @{ contract = 'parameters' } }
        Skip    = 'PolicyDefinitions'
    }
    AzureRoleDefinition = @{ Map = @{ Actions = 'Permissions.Actions'; NotActions = 'Permissions.NotActions'; DataActions = 'Permissions.DataActions'; NotDataActions = 'Permissions.NotDataActions' } }
    AzureSubscription = @{ Map = @{ Id = 'name'; DisplayName = 'properties.displayName'; Status = 'properties.status'; InvoiceSectionId = 'properties.invoiceSectionId' } }
    DefenderSubscriptionPlan = @{ Map = @{ SubPlanName = 'SubPlan'; SubscriptionId = 'Subscription.Id'; SubscriptionName = 'Subscription.Name' } }
    EXOAntiPhishPolicy = @{ Map = @{ MakeDefault = 'IsDefault' }; Skip = 'MakeDefault' }
    EXOAntiPhishRule = @{ Always = 'Get-AntiPhishPolicy'; Service = @{ State = 'Enabled'; Name = 'ContractAntiPhishPolicy'; Identity = 'ContractAntiPhishPolicy' }; Value = @{ Identity = 'ContractAntiPhishPolicy' } }
    EXOAtpProtectionPolicyRule = @{ Service = @{ State = 'Enabled' } }
    EXOHostedConnectionFilterPolicy = @{ Skip = 'MakeDefault' }
    EXOHostedContentFilterRule = @{ Service = @{ State = 'Enabled' } }
    EXOManagementRoleAssignment = @{ Always = 'Get-MgDirectoryAdministrativeUnit' }
    EXOServicePrincipal = @{ Always = 'Get-MgServicePrincipal' }
    IntuneCloudCertificationAuthority = @{ Value = @{ CloudCertificationAuthorityType = 'issuingCertificationAuthority'; CertificationAuthorityIssuerId = 'ContractDisplayName' } }
    IntuneDeviceConfigurationPkcsCertificatePolicyWindows10 = @{ Service = @{ '@odata.type' = '#microsoft.graph.windows10PkcsCertificateProfile' } }
    IntuneMicrosoftTunnelSite = @{
        Always = 'Get-MgBetaDeviceManagementMicrosoftTunnelConfiguration'
        Value  = @{ MicrosoftTunnelConfiguration = 'ContractDisplayName'; UpgradeWindowEndTime = '07:00:00'; UpgradeWindowStartTime = '05:00:00' }
    }
    IntuneMobileAppsSystemAppAndroid = @{ Service = @{ '@odata.type' = '#microsoft.graph.androidManagedStoreApp'; isSystemApp = $true } }
    IntuneRoleDefinition = @{ Skip = 'AllowedResourceActions', 'NotAllowedResourceActions' }
    IntuneWifiConfigurationPolicyAndroidForWork = @{ Service = @{ '@odata.type' = '#microsoft.graph.androidForWorkWifiConfiguration' } }
    IntuneWifiConfigurationPolicyMacOS = @{ Skip = 'ForcePreSharedKeyUpdate', 'PreSharedKey'; Value = @{ ProxySettings = 'automatic'; ProxyManualAddress = ''; ProxyManualPort = 0 }; Service = @{ '@odata.type' = '#microsoft.graph.macOSWiFiConfiguration' } }
    O365BrowserSiteList = @{ Service = @{ HostOrDomain = 'contoso.com' } }
    O365ExternalConnection = @{ Skip = 'AuthorizedAppIds' }
    PlannerTask = @{ Value = @{ StartDateTime = '2030-07-07T07:07:07.0000000Z'; DueDateTime = '2030-07-07T07:07:07.0000000Z' } }
    PPPowerAppsEnvironment = @{ Skip = 'MacroRegion' }
    SCAutoSensitivityLabelPolicy = @{ Value = @{ PolicyRBACScopes = '7c1d2f7e-0000-4000-8000-000000000007' } }
    SCComplianceSearch = @{ Value = @{ Language = 'de-DE' }; Map = @{ Language = 'Language.Name' }; Skip = 'Case' }
    SCComplianceTag = @{ Skip = 'EventType' }
    SCDeviceConditionalAccessRule = @{ Always = 'Get-Group' }
    SCDLPCompliancePolicy = @{ Value = @{ PolicyRBACScopes = '7c1d2f7e-0000-4000-8000-000000000007' } }
    SCFeatureConfiguration = @{
        Service = @{ ScenarioConfig = '{"Activities":["ContractActivities"],"EnforcementPlanes":["Application"],"SensitiveTypeIds":["7c1d2f7e-0000-4000-8000-000000000007"],"ExcludedSensitiveTypeIds":["7c1d2f7e-0000-4000-8000-000000000008"],"FileExtensions":["ContractFileExtensions"],"IsIngestionEnabled":true}' }
        Value   = @{ SensitiveTypeIds = '7c1d2f7e-0000-4000-8000-000000000007'; ExcludedSensitiveTypeIds = '7c1d2f7e-0000-4000-8000-000000000008'; PolicyRBACScopes = '7c1d2f7e-0000-4000-8000-000000000007' }
    }
    SCRetentionComplianceRule = @{ Value = @{ ApplyComplianceTag = 'ContractName' } }
    SPOApp = @{ Skip = 'StoreAssetId' }
    SPOSiteGroup = @{ Map = @{ RequestToJoinEmail = 'RequestToJoinLeaveEmailSetting' } }
    TeamsOnlineVoicemailPolicy = @{ Skip = 'MaximumRecordingLength' }
    TeamsVoiceRoute = @{ Service = @{ Usage = 'ContractOnlinePstnUsages'; Identity = 'ContractOnlinePstnGatewayList' }; Value = @{ Identity = 'ContractOnlinePstnGatewayList' }; Always = 'Get-CsOnlinePstnUsage', 'Get-CsOnlinePSTNGateway' }
    TeamsVoiceRoutingPolicy = @{ Service = @{ Usage = 'ContractOnlinePstnUsages' }; Always = 'Get-CsOnlinePstnUsage' }
}
