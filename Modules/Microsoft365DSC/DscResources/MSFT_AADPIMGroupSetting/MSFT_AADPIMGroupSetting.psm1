using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADPIMGroupSetting : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('RuleDefinition DisplayName')]
    [System.String] $DisplayName

    [DscProperty(Key)]
    [System.ComponentModel.Description('The identifier of the membership or ownership eligibility to the group that is governed by PIM. Required. The possible values are: owner, member. Supports $filter (eq).')]
    [ValidateSet('owner', 'member')]
    [System.String] $RoleDefinitionId

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the Group Policy Id.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('Activation maximum duration (hours).')]
    [System.String] $ActivationMaxDuration

    [DscProperty()]
    [System.ComponentModel.Description('Require justification on activation (True/False)')]
    [System.Nullable[System.Boolean]] $ActivationReqJustification

    [DscProperty()]
    [System.ComponentModel.Description('Require ticket information on activation (True/False)')]
    [System.Nullable[System.Boolean]] $ActivationReqTicket

    [DscProperty()]
    [System.ComponentModel.Description('Require MFA on activation (True/False)')]
    [System.Nullable[System.Boolean]] $ActivationReqMFA

    [DscProperty()]
    [System.ComponentModel.Description('Require approval to activate (True/False)')]
    [System.Nullable[System.Boolean]] $ApprovaltoActivate

    [DscProperty()]
    [System.ComponentModel.Description('Approver User UPN and/or Group Displayname')]
    [System.String[]] $ActivateApprover

    [DscProperty()]
    [System.ComponentModel.Description('Allow permanent eligible assignment (True/False)')]
    [System.Nullable[System.Boolean]] $PermanentEligibleAssignmentisExpirationRequired

    [DscProperty()]
    [System.ComponentModel.Description('Expire eligible assignments after (Days)')]
    [System.String] $ExpireEligibleAssignment

    [DscProperty()]
    [System.ComponentModel.Description('Allow permanent active assignment (True/False)')]
    [System.Nullable[System.Boolean]] $PermanentActiveAssignmentisExpirationRequired

    [DscProperty()]
    [System.ComponentModel.Description('Expire active assignments after (Days)')]
    [System.String] $ExpireActiveAssignment

    [DscProperty()]
    [System.ComponentModel.Description('Require Azure Multi-Factor Authentication on active assignment (True/False)')]
    [System.Nullable[System.Boolean]] $AssignmentReqMFA

    [DscProperty()]
    [System.ComponentModel.Description('Require justification on active assignment (True/False)')]
    [System.Nullable[System.Boolean]] $AssignmentReqJustification

    [DscProperty()]
    [System.ComponentModel.Description('Require Azure Multi-Factor Authentication on eligible assignment (True/False)')]
    [System.Nullable[System.Boolean]] $EligibilityAssignmentReqMFA

    [DscProperty()]
    [System.ComponentModel.Description('Require justification on eligible assignment (True/False)')]
    [System.Nullable[System.Boolean]] $EligibilityAssignmentReqJustification

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as eligible to this group: Group assignment alert, default recipient (True/False)')]
    [System.Nullable[System.Boolean]] $EligibleAlertNotificationDefaultRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as eligible to this group: Group assignment alert, additional recipient (UPN)')]
    [System.String[]] $EligibleAlertNotificationAdditionalRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as eligible to this group: Group assignment alert, only critical Email (True/False)')]
    [System.Nullable[System.Boolean]] $EligibleAlertNotificationOnlyCritical

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as eligible to this group: Notification to the assigned user (assignee), default recipient (True/False)')]
    [System.Nullable[System.Boolean]] $EligibleAssigneeNotificationDefaultRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as eligible to this group: Notification to the assigned user (assignee), additional recipient (UPN)')]
    [System.String[]] $EligibleAssigneeNotificationAdditionalRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as eligible to this group: Notification to the assigned user (assignee), only critical Email (True/False)')]
    [System.Nullable[System.Boolean]] $EligibleAssigneeNotificationOnlyCritical

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as eligible to this group: Request to approve a group assignment renewal/extension, default recipient (True/False)')]
    [System.Nullable[System.Boolean]] $EligibleApproveNotificationDefaultRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as eligible to this group: Request to approve a group assignment renewal/extension, additional recipient (UPN)')]
    [System.String[]] $EligibleApproveNotificationAdditionalRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as eligible to this group: Request to approve a group assignment renewal/extension, only critical Email (True/False)')]
    [System.Nullable[System.Boolean]] $EligibleApproveNotificationOnlyCritical

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as active to this group: Group assignment alert, default recipient (True/False)')]
    [System.Nullable[System.Boolean]] $ActiveAlertNotificationDefaultRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as active to this group: Group assignment alert, additional recipient (UPN)')]
    [System.String[]] $ActiveAlertNotificationAdditionalRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as active to this group: Group assignment alert, only critical Email (True/False)')]
    [System.Nullable[System.Boolean]] $ActiveAlertNotificationOnlyCritical

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as active to this group: Notification to the assigned user (assignee), default recipient (True/False)')]
    [System.Nullable[System.Boolean]] $ActiveAssigneeNotificationDefaultRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as active to this group: Notification to the assigned user (assignee), additional recipient (UPN)')]
    [System.String[]] $ActiveAssigneeNotificationAdditionalRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as active to this group: Notification to the assigned user (assignee), only critical Email (True/False)')]
    [System.Nullable[System.Boolean]] $ActiveAssigneeNotificationOnlyCritical

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as active to this group: Request to approve a group assignment renewal/extension, default recipient (True/False)')]
    [System.Nullable[System.Boolean]] $ActiveApproveNotificationDefaultRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as active to this group: Request to approve a group assignment renewal/extension, additional recipient (UPN)')]
    [System.String[]] $ActiveApproveNotificationAdditionalRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as active to this group: Request to approve a group assignment renewal/extension, only critical Email (True/False)')]
    [System.Nullable[System.Boolean]] $ActiveApproveNotificationOnlyCritical

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when eligible members activate this group: Group assignment alert, default recipient (True/False)')]
    [System.Nullable[System.Boolean]] $EligibleAssignmentAlertNotificationDefaultRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when eligible members activate this group: Group assignment alert, additional recipient (UPN)')]
    [System.String[]] $EligibleAssignmentAlertNotificationAdditionalRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when eligible members activate this group: Group assignment alert, only critical Email (True/False)')]
    [System.Nullable[System.Boolean]] $EligibleAssignmentAlertNotificationOnlyCritical

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when eligible members activate this group: Notification to activated user (requestor), default recipient (True/False)')]
    [System.Nullable[System.Boolean]] $EligibleAssignmentAssigneeNotificationDefaultRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when eligible members activate this group: Notification to activated user (requestor), additional recipient (UPN)')]
    [System.String[]] $EligibleAssignmentAssigneeNotificationAdditionalRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when eligible members activate this group: Notification to activated user (requestor), only critical Email (True/False)')]
    [System.Nullable[System.Boolean]] $EligibleAssignmentAssigneeNotificationOnlyCritical

    [DscProperty()]
    [System.ComponentModel.Description('Authorization context is required (True/False)')]
    [System.Nullable[System.Boolean]] $AuthenticationContextRequired

    [DscProperty()]
    [System.ComponentModel.Description('Descriptive name of associated authorization context')]
    [System.String] $AuthenticationContextName

    [DscProperty()]
    [System.ComponentModel.Description('Authorization context id')]
    [System.String] $AuthenticationContextId

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the Azure AD group setting should exist or not.')]
    [ValidateSet('Present')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('Credentials for the Microsoft Graph delegated permissions.')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Azure Active Directory application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Azure Active Directory tenant used for authentication.')]
    [System.String] $TenantId

    [DscProperty()]
    [System.ComponentModel.Description('Secret of the Azure Active Directory application to authenticate with.')]
    [System.Management.Automation.PSCredential] $ApplicationSecret

    [DscProperty()]
    [System.ComponentModel.Description('Thumbprint of the Azure Active Directory application''s authentication certificate to use for authentication.')]
    [System.String] $CertificateThumbprint

    [DscProperty()]
    [System.ComponentModel.Description('Username can be made up to anything but password will be used for CertificatePassword')]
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

    [System.String] $Filter

    [AADPIMGroupSetting] Get()
    {
        $AuthenticationContextNameValue = $null
        $GroupId = $null
        $AuthenticationContextIdValue = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADPIMGroupSetting]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Entra ID PIM Group Setting with Id {$($this.Id)}, DisplayName {$($this.DisplayName)} and RoleDefinitionId {$($this.RoleDefinitionId)}"

        $nullReturn = @{
            DisplayName      = $this.DisplayName
            RoleDefinitionId = $this.RoleDefinitionId
        }
        if (-not $this.ExportedInstance -or $this.ExportedInstance.Id -ne $this.Id)
        {
            $null = $this.Connect('MicrosoftGraph')

            #Ensure the proper dependencies are installed in the current environment.
            Confirm-M365DSCDependencies

            #region Telemetry
            $this.AddTelemetry('Get')
            #endregion

            $Policy = $null
            if ([System.String]::IsNullOrEmpty($GroupId))
            {
                Write-Verbose -Message 'GroupID was NULL, looking up group'
                $groupFilter = "DisplayName eq '" + $($this.DisplayName -replace "'", "''") + "'"
                $GroupId = (Get-MgGroup -Filter $groupFilter).Id
            }

            if ([System.String]::IsNullOrEmpty($GroupId))
            {
                Write-Verbose -Message "Could not find the group {$($this.DisplayName)}"
                return $this.AsResult($nullReturn)
            }

            $policyFilter = "scopeId eq '$groupId' and scopeType eq 'Group' and roleDefinitionId eq '$($this.RoleDefinitionId)'"
            $policyResponses = Invoke-M365DSCGraphBatchRequest -AsList -Requests @(@{
                    id     = $groupId
                    method = 'GET'
                    url    = "/policies/roleManagementPolicyAssignments?filter=$policyFilter&`$expand=policy(`$expand=rules)"
                })
            $Policy = @($policyResponses)[0].body.value | Select-Object -First 1
        }
        else
        {
            $Policy = $this.ExportedInstance
        }

        if ($null -eq $Policy.policy.rules)
        {
            Write-Verbose -Message 'No Policy Rules found, returning null'
            return $this.AsResult($nullReturn)
        }

        #Rules
        $role = $Policy.policy.rules

        $ActivationMaxDurationValue = ($role | Where-Object { $_.Id -eq 'Expiration_EndUser_Assignment' }).maximumDuration
        $ActivationReqJustificationValue = (($role | Where-Object { $_.Id -eq 'Enablement_EndUser_Assignment' }).enabledRules) -contains 'Justification'
        $ActivationReqTicketValue = (($role | Where-Object { $_.Id -eq 'Enablement_EndUser_Assignment' }).enabledRules) -contains 'Ticketing'
        $ActivationReqMFAValue = (($role | Where-Object { $_.Id -eq 'Enablement_EndUser_Assignment' }).enabledRules) -contains 'MultiFactorAuthentication'
        $AuthenticationContextValue = ($role | Where-Object { $_.Id -eq 'AuthenticationContext_EndUser_Assignment' })
        $ApprovaltoActivateValue = (($role | Where-Object { $_.Id -eq 'Approval_EndUser_Assignment' }).setting.isApprovalRequired)
        [array]$ActivateApproversValue = (($role | Where-Object { $_.Id -eq 'Approval_EndUser_Assignment' }).setting.approvalStages.primaryApprovers)
        $AuthenticationContextRequiredValue = $AuthenticationContextValue.isEnabled
        if ($AuthenticationContextRequiredValue)
        {
            $AuthenticationContextIdValue = $AuthenticationContextValue.claimValue
            $AuthenticationContextNameValue = (Get-MgBetaIdentityConditionalAccessAuthenticationContextClassReference -AuthenticationContextClassReferenceId $AuthenticationContextIdValue).DisplayName
        }

        [string[]]$activateApproverValue = @()
        foreach ($Item in $ActivateApproversValue.id)
        {
            $user = Get-MgUser -UserId $Item -ErrorAction SilentlyContinue
            if ($null -ne $user)
            {
                $activateApproverValue += $user.UserPrincipalName
                continue
            }

            $group = Get-MgGroup -GroupId $Item -ErrorAction SilentlyContinue
            if ($null -ne $group)
            {
                $activateApproverValue += $group.DisplayName
                continue
            }
            Write-Verbose -Message "Could not find an approver with id {$Item}"
        }

        if ($this.ResourceCache['ExportMode'])
        {
            $PermanentEligibleAssignmentisExpirationRequiredValue = ($role | Where-Object { $_.Id -eq 'Expiration_Admin_Eligibility' }).isExpirationRequired
            $ExpireEligibleAssignmentValue = ($role | Where-Object { $_.Id -eq 'Expiration_Admin_Eligibility' }).maximumDuration
            $PermanentActiveAssignmentisExpirationRequiredValue = ($role | Where-Object { $_.Id -eq 'Expiration_Admin_Assignment' }).isExpirationRequired
            $ExpireActiveAssignmentValue = ($role | Where-Object { $_.Id -eq 'Expiration_Admin_Assignment' }).maximumDuration
            $AssignmentReqMFAValue = (($role | Where-Object { $_.Id -eq 'Enablement_Admin_Assignment' }).enabledRules) -contains 'MultiFactorAuthentication'
            $AssignmentReqJustificationValue = (($role | Where-Object { $_.Id -eq 'Enablement_Admin_Assignment' }).enabledRules) -contains 'Justification'
            $EligibilityAssignmentReqMFAValue = (($role | Where-Object { $_.Id -eq 'Enablement_Admin_Eligibility' }).enabledRules) -contains 'MultiFactorAuthentication'
            $EligibilityAssignmentReqJustificationValue = (($role | Where-Object { $_.Id -eq 'Enablement_Admin_Eligibility' }).enabledRules) -contains 'Justification'
            $EligibleAlertNotificationDefaultRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Admin_Admin_Eligibility' }).isDefaultRecipientsEnabled
            [string[]]$EligibleAlertNotificationAdditionalRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Admin_Admin_Eligibility' }).notificationRecipients
            $EligibleAlertNotificationOnlyCriticalValue = (($role | Where-Object { $_.Id -eq 'Notification_Admin_Admin_Eligibility' }).notificationLevel) -contains ('Critical')
            $EligibleAssigneeNotificationDefaultRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Requestor_Admin_Eligibility' }).isDefaultRecipientsEnabled
            [string[]]$EligibleAssigneeNotificationAdditionalRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Requestor_Admin_Eligibility' }).notificationRecipients
            $EligibleAssigneeNotificationOnlyCriticalValue = (($role | Where-Object { $_.Id -eq 'Notification_Requestor_Admin_Eligibility' }).notificationLevel) -contains ('Critical')
            $EligibleApproveNotificationDefaultRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Approver_Admin_Eligibility' }).isDefaultRecipientsEnabled
            [string[]]$EligibleApproveNotificationAdditionalRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Approver_Admin_Eligibility' }).notificationRecipients
            $EligibleApproveNotificationOnlyCriticalValue = (($role | Where-Object { $_.Id -eq 'Notification_Approver_Admin_Eligibility' }).notificationLevel) -contains ('Critical')
            $ActiveAlertNotificationDefaultRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Admin_Admin_Assignment' }).isDefaultRecipientsEnabled
            [string[]]$ActiveAlertNotificationAdditionalRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Admin_Admin_Assignment' }).notificationRecipients
            $ActiveAlertNotificationOnlyCriticalValue = (($role | Where-Object { $_.Id -eq 'Notification_Admin_Admin_Assignment' }).notificationLevel) -contains ('Critical')
            $ActiveAssigneeNotificationDefaultRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Requestor_Admin_Assignment' }).isDefaultRecipientsEnabled
            [string[]]$ActiveAssigneeNotificationAdditionalRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Requestor_Admin_Assignment' }).notificationRecipients
            $ActiveAssigneeNotificationOnlyCriticalValue = (($role | Where-Object { $_.Id -eq 'Notification_Requestor_Admin_Assignment' }).notificationLevel) -contains ('Critical')
            $ActiveApproveNotificationDefaultRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Approver_Admin_Assignment' }).isDefaultRecipientsEnabled
            [string[]]$ActiveApproveNotificationAdditionalRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Approver_Admin_Assignment' }).notificationRecipients
            $ActiveApproveNotificationOnlyCriticalValue = (($role | Where-Object { $_.Id -eq 'Notification_Approver_Admin_Assignment' }).notificationLevel) -contains ('Critical')
            $EligibleAssignmentAlertNotificationDefaultRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Admin_EndUser_Assignment' }).isDefaultRecipientsEnabled
            [string[]]$EligibleAssignmentAlertNotificationAdditionalRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Admin_EndUser_Assignment' }).notificationRecipients
            $EligibleAssignmentAlertNotificationOnlyCriticalValue = (($role | Where-Object { $_.Id -eq 'Notification_Admin_EndUser_Assignment' }).notificationLevel) -contains ('Critical')
            $EligibleAssignmentAssigneeNotificationDefaultRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Requestor_EndUser_Assignment' }).isDefaultRecipientsEnabled
            [string[]]$EligibleAssignmentAssigneeNotificationAdditionalRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Requestor_EndUser_Assignment' }).notificationRecipients
            $EligibleAssignmentAssigneeNotificationOnlyCriticalValue = (($role | Where-Object { $_.Id -eq 'Notification_Requestor_EndUser_Assignment' }).notificationLevel) -contains ('Critical')
        }
        else
        {
            $PermanentEligibleAssignmentisExpirationRequiredValue = ($role | Where-Object { $_.Id -eq 'Expiration_Admin_Eligibility' }).isExpirationRequired
            $ExpireEligibleAssignmentValue = ($role | Where-Object { $_.Id -eq 'Expiration_Admin_Eligibility' }).maximumDuration
            $PermanentActiveAssignmentisExpirationRequiredValue = ($role | Where-Object { $_.Id -eq 'Expiration_Admin_Assignment' }).isExpirationRequired
            $ExpireActiveAssignmentValue = ($role | Where-Object { $_.Id -eq 'Expiration_Admin_Assignment' }).maximumDuration
            $AssignmentReqMFAValue = (($role | Where-Object { $_.Id -eq 'Enablement_Admin_Assignment' }).enabledRules) -contains 'MultiFactorAuthentication'
            $AssignmentReqJustificationValue = (($role | Where-Object { $_.Id -eq 'Enablement_Admin_Assignment' }).enabledRules) -contains 'Justification'
            $EligibilityAssignmentReqMFAValue = (($role | Where-Object { $_.Id -eq 'Enablement_Admin_Eligibility' }).enabledRules) -contains 'MultiFactorAuthentication'
            $EligibilityAssignmentReqJustificationValue = (($role | Where-Object { $_.Id -eq 'Enablement_Admin_Eligibility' }).enabledRules) -contains 'Justification'
            $EligibleAlertNotificationDefaultRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Admin_Admin_Eligibility' }).isDefaultRecipientsEnabled
            [string[]]$EligibleAlertNotificationAdditionalRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Admin_Admin_Eligibility' }).notificationRecipients
            $EligibleAlertNotificationOnlyCriticalValue = (($role | Where-Object { $_.Id -eq 'Notification_Admin_Admin_Eligibility' }).notificationLevel) -contains ('Critical')
            $EligibleAssigneeNotificationDefaultRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Requestor_Admin_Eligibility' }).isDefaultRecipientsEnabled
            [string[]]$EligibleAssigneeNotificationAdditionalRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Requestor_Admin_Eligibility' }).notificationRecipients
            $EligibleAssigneeNotificationOnlyCriticalValue = (($role | Where-Object { $_.Id -eq 'Notification_Requestor_Admin_Eligibility' }).notificationLevel) -contains ('Critical')
            $EligibleApproveNotificationDefaultRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Approver_Admin_Eligibility' }).isDefaultRecipientsEnabled
            [string[]]$EligibleApproveNotificationAdditionalRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Approver_Admin_Eligibility' }).notificationRecipients
            $EligibleApproveNotificationOnlyCriticalValue = (($role | Where-Object { $_.Id -eq 'Notification_Approver_Admin_Eligibility' }).notificationLevel) -contains ('Critical')
            $ActiveAlertNotificationDefaultRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Admin_Admin_Assignment' }).isDefaultRecipientsEnabled
            [string[]]$ActiveAlertNotificationAdditionalRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Admin_Admin_Assignment' }).notificationRecipients
            $ActiveAlertNotificationOnlyCriticalValue = (($role | Where-Object { $_.Id -eq 'Notification_Admin_Admin_Assignment' }).notificationLevel) -contains ('Critical')
            $ActiveAssigneeNotificationDefaultRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Requestor_Admin_Assignment' }).isDefaultRecipientsEnabled
            [string[]]$ActiveAssigneeNotificationAdditionalRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Requestor_Admin_Assignment' }).notificationRecipients
            $ActiveAssigneeNotificationOnlyCriticalValue = (($role | Where-Object { $_.Id -eq 'Notification_Requestor_Admin_Assignment' }).notificationLevel) -contains ('Critical')
            $ActiveApproveNotificationDefaultRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Approver_Admin_Assignment' }).isDefaultRecipientsEnabled
            [string[]]$ActiveApproveNotificationAdditionalRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Approver_Admin_Assignment' }).notificationRecipients
            $ActiveApproveNotificationOnlyCriticalValue = (($role | Where-Object { $_.Id -eq 'Notification_Approver_Admin_Assignment' }).notificationLevel) -contains ('Critical')
            $EligibleAssignmentAlertNotificationDefaultRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Admin_EndUser_Assignment' }).isDefaultRecipientsEnabled
            [string[]]$EligibleAssignmentAlertNotificationAdditionalRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Admin_EndUser_Assignment' }).notificationRecipients
            $EligibleAssignmentAlertNotificationOnlyCriticalValue = (($role | Where-Object { $_.Id -eq 'Notification_Admin_EndUser_Assignment' }).notificationLevel) -contains ('Critical')
            $EligibleAssignmentAssigneeNotificationDefaultRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Requestor_EndUser_Assignment' }).isDefaultRecipientsEnabled
            [string[]]$EligibleAssignmentAssigneeNotificationAdditionalRecipientValue = ($role | Where-Object { $_.Id -eq 'Notification_Requestor_EndUser_Assignment' }).notificationRecipients
            $EligibleAssignmentAssigneeNotificationOnlyCriticalValue = (($role | Where-Object { $_.Id -eq 'Notification_Requestor_EndUser_Assignment' }).notificationLevel) -contains ('Critical')
        }

        try
        {
            Write-Verbose -Message "Found the Entra ID PIM Group Setting with DisplayName {$($this.DisplayName)} and RoleDefinitionId {$($this.RoleDefinitionId)}"
            $result = @{
                Id                                                        = $Policy.Id
                DisplayName                                               = $this.DisplayName
                RoleDefinitionId                                          = $this.RoleDefinitionId
                ActivationMaxDuration                                     = $ActivationMaxDurationValue
                ActivationReqJustification                                = $ActivationReqJustificationValue
                ActivationReqTicket                                       = $ActivationReqTicketValue
                ActivationReqMFA                                          = $ActivationReqMFAValue
                ApprovaltoActivate                                        = $ApprovaltoActivateValue
                ActivateApprover                                          = [System.String[]]$activateApproverValue
                PermanentEligibleAssignmentisExpirationRequired           = $PermanentEligibleAssignmentisExpirationRequiredValue
                ExpireEligibleAssignment                                  = $ExpireEligibleAssignmentValue
                PermanentActiveAssignmentisExpirationRequired             = $PermanentActiveAssignmentisExpirationRequiredValue
                ExpireActiveAssignment                                    = $ExpireActiveAssignmentValue
                AssignmentReqMFA                                          = $AssignmentReqMFAValue
                AssignmentReqJustification                                = $AssignmentReqJustificationValue
                EligibilityAssignmentReqMFA                               = $EligibilityAssignmentReqMFAValue
                EligibilityAssignmentReqJustification                     = $EligibilityAssignmentReqJustificationValue
                EligibleAlertNotificationDefaultRecipient                 = $EligibleAlertNotificationDefaultRecipientValue
                EligibleAlertNotificationAdditionalRecipient              = [System.String[]]$EligibleAlertNotificationAdditionalRecipientValue
                EligibleAlertNotificationOnlyCritical                     = $EligibleAlertNotificationOnlyCriticalValue
                EligibleAssigneeNotificationDefaultRecipient              = $EligibleAssigneeNotificationDefaultRecipientValue
                EligibleAssigneeNotificationAdditionalRecipient           = [System.String[]]$EligibleAssigneeNotificationAdditionalRecipientValue
                EligibleAssigneeNotificationOnlyCritical                  = $EligibleAssigneeNotificationOnlyCriticalValue
                EligibleApproveNotificationDefaultRecipient               = $EligibleApproveNotificationDefaultRecipientValue
                EligibleApproveNotificationAdditionalRecipient            = [System.String[]]$EligibleApproveNotificationAdditionalRecipientValue
                EligibleApproveNotificationOnlyCritical                   = $EligibleApproveNotificationOnlyCriticalValue
                ActiveAlertNotificationDefaultRecipient                   = $ActiveAlertNotificationDefaultRecipientValue
                ActiveAlertNotificationAdditionalRecipient                = [System.String[]]$ActiveAlertNotificationAdditionalRecipientValue
                ActiveAlertNotificationOnlyCritical                       = $ActiveAlertNotificationOnlyCriticalValue
                ActiveAssigneeNotificationDefaultRecipient                = $ActiveAssigneeNotificationDefaultRecipientValue
                ActiveAssigneeNotificationAdditionalRecipient             = [System.String[]]$ActiveAssigneeNotificationAdditionalRecipientValue
                ActiveAssigneeNotificationOnlyCritical                    = $ActiveAssigneeNotificationOnlyCriticalValue
                ActiveApproveNotificationDefaultRecipient                 = $ActiveApproveNotificationDefaultRecipientValue
                ActiveApproveNotificationAdditionalRecipient              = [System.String[]]$ActiveApproveNotificationAdditionalRecipientValue
                ActiveApproveNotificationOnlyCritical                     = $ActiveApproveNotificationOnlyCriticalValue
                EligibleAssignmentAlertNotificationDefaultRecipient       = $EligibleAssignmentAlertNotificationDefaultRecipientValue
                EligibleAssignmentAlertNotificationAdditionalRecipient    = [System.String[]]$EligibleAssignmentAlertNotificationAdditionalRecipientValue
                EligibleAssignmentAlertNotificationOnlyCritical           = $EligibleAssignmentAlertNotificationOnlyCriticalValue
                EligibleAssignmentAssigneeNotificationDefaultRecipient    = $EligibleAssignmentAssigneeNotificationDefaultRecipientValue
                EligibleAssignmentAssigneeNotificationAdditionalRecipient = [System.String[]]$EligibleAssignmentAssigneeNotificationAdditionalRecipientValue
                EligibleAssignmentAssigneeNotificationOnlyCritical        = $EligibleAssignmentAssigneeNotificationOnlyCriticalValue
                AuthenticationContextRequired                             = $AuthenticationContextRequiredValue
                AuthenticationContextId                                   = $AuthenticationContextIdValue
                AuthenticationContextName                                 = $AuthenticationContextNameValue
                Ensure                                                    = 'Present'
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
        $GroupId = $null
        if ($this.RequiresPowerShellCore())
        {
            $null = $this.InvokeInPowerShellCore('Set')
            return
        }

        Write-Verbose -Message "Setting configuration of the Entra ID PIM Group Setting with DisplayName {$($this.DisplayName)} and RoleDefinitionId {$($this.RoleDefinitionId)}"

        $null = $this.Connect('MicrosoftGraph')

        #Ensure the proper dependencies are installed in the current environment.
        Confirm-M365DSCDependencies
        #region Telemetry
        $this.AddTelemetry('Set')
        #endregion
        $Policy = $null

        if ([System.String]::IsNullOrEmpty($GroupId))
        {
            $groupFilter = "DisplayName eq '" + $this.DisplayName + "'"
            $GroupId = (Get-MgGroup -Filter $groupFilter).Id
        }

        $policyFilter = "scopeId eq '$groupId' and scopeType eq 'Group' and roleDefinitionId eq '$($this.RoleDefinitionId)'"
        $policyResponses = Invoke-M365DSCGraphBatchRequest -AsList -Requests @(@{
                id     = $groupId
                method = 'GET'
                url    = "/policies/roleManagementPolicyAssignments?filter=$policyFilter&`$expand=policy(`$expand=rules)"
            })
        $Policy = @($policyResponses)[0].body.value | Select-Object -First 1

        #Rules
        $roles = $Policy.policy.rules

        $boundParameters = $this.GetBoundParameters()
        $notificationPrefixes = @{
            'Notification_Admin_Admin_Eligibility'      = 'EligibleAlertNotification'
            'Notification_Requestor_Admin_Eligibility'  = 'EligibleAssigneeNotification'
            'Notification_Approver_Admin_Eligibility'   = 'EligibleApproveNotification'
            'Notification_Admin_Admin_Assignment'       = 'ActiveAlertNotification'
            'Notification_Requestor_Admin_Assignment'   = 'ActiveAssigneeNotification'
            'Notification_Approver_Admin_Assignment'    = 'ActiveApproveNotification'
            'Notification_Admin_EndUser_Assignment'     = 'EligibleAssignmentAlertNotification'
            'Notification_Requestor_EndUser_Assignment' = 'EligibleAssignmentAssigneeNotification'
        }
        $enablementProperties = @{
            'Enablement_EndUser_Assignment' = @{
                Justification             = 'ActivationReqJustification'
                Ticketing                 = 'ActivationReqTicket'
                MultiFactorAuthentication = 'ActivationReqMFA'
            }
            'Enablement_Admin_Assignment'   = @{
                Justification             = 'AssignmentReqJustification'
                MultiFactorAuthentication = 'AssignmentReqMFA'
            }
            'Enablement_Admin_Eligibility'  = @{
                Justification             = 'EligibilityAssignmentReqJustification'
                MultiFactorAuthentication = 'EligibilityAssignmentReqMFA'
            }
        }
        $expirationProperties = @{
            'Expiration_EndUser_Assignment' = @{
                maximumDuration = 'ActivationMaxDuration'
            }
            'Expiration_Admin_Eligibility'  = @{
                isExpirationRequired = 'PermanentEligibleAssignmentisExpirationRequired'
                maximumDuration      = 'ExpireEligibleAssignment'
            }
            'Expiration_Admin_Assignment'   = @{
                isExpirationRequired = 'PermanentActiveAssignmentisExpirationRequired'
                maximumDuration      = 'ExpireActiveAssignment'
            }
        }

        foreach ($role in $roles)
        {
            $ruleValues = @{}
            if ($notificationPrefixes.ContainsKey($role.Id))
            {
                $prefix = $notificationPrefixes[$role.Id]
                $isRuleConfigured = $boundParameters.ContainsKey("$($prefix)OnlyCritical") `
                    -or $boundParameters.ContainsKey("$($prefix)DefaultRecipient") `
                    -or $boundParameters.ContainsKey("$($prefix)AdditionalRecipient")
                if ($isRuleConfigured)
                {
                    $ruleValues = @{
                        recipientType              = $role.recipientType
                        notificationType           = 'Email'
                        notificationLevel          = $role.notificationLevel
                        isDefaultRecipientsEnabled = $role.isDefaultRecipientsEnabled
                        notificationRecipients     = @($role.notificationRecipients)
                    }
                    if ($boundParameters.ContainsKey("$($prefix)OnlyCritical"))
                    {
                        $ruleValues.notificationLevel = if ($boundParameters["$($prefix)OnlyCritical"]) { 'Critical' } else { 'All' }
                    }
                    if ($boundParameters.ContainsKey("$($prefix)DefaultRecipient"))
                    {
                        $ruleValues.isDefaultRecipientsEnabled = $boundParameters["$($prefix)DefaultRecipient"]
                    }
                    if ($boundParameters.ContainsKey("$($prefix)AdditionalRecipient"))
                    {
                        $ruleValues.notificationRecipients = @($boundParameters["$($prefix)AdditionalRecipient"])
                    }
                }
            }
            elseif ($enablementProperties.ContainsKey($role.Id))
            {
                $properties = $enablementProperties[$role.Id]
                $configuredRules = @($properties.Keys | Where-Object -FilterScript { $boundParameters.ContainsKey($properties[$_]) })
                if ($configuredRules.Count -gt 0)
                {
                    $enabledRules = @($role.enabledRules | Where-Object -FilterScript { $_ -notin $configuredRules })
                    $enabledRules += @($configuredRules | Where-Object -FilterScript { $boundParameters[$properties[$_]] })
                    $ruleValues = @{
                        enabledRules = [System.String[]]$enabledRules
                    }
                }
            }
            elseif ($expirationProperties.ContainsKey($role.Id))
            {
                $properties = $expirationProperties[$role.Id]
                $configuredValues = @($properties.Keys | Where-Object -FilterScript { $boundParameters.ContainsKey($properties[$_]) })
                if ($configuredValues.Count -gt 0)
                {
                    foreach ($name in $properties.Keys)
                    {
                        $ruleValues[$name] = if ($name -in $configuredValues) { $boundParameters[$properties[$name]] } else { $role.$name }
                    }
                }
            }
            elseif ($role.Id -eq 'Approval_EndUser_Assignment')
            {
                if ($boundParameters.ContainsKey('ApprovaltoActivate') -or $boundParameters.ContainsKey('ActivateApprover'))
                {
                    $isApprovalRequired = $role.setting.isApprovalRequired
                    if ($boundParameters.ContainsKey('ApprovaltoActivate'))
                    {
                        $isApprovalRequired = $this.ApprovaltoActivate
                    }

                    $primaryApprovers = @($role.setting.approvalStages.primaryApprovers | Where-Object -FilterScript { $null -ne $_ })
                    if ($boundParameters.ContainsKey('ActivateApprover'))
                    {
                        $primaryApprovers = @($this.ActivateApprover | ForEach-Object -Process { $this.GetApprover($_) })
                    }

                    $ruleValues = @{
                        setting = @{
                            isApprovalRequired               = $isApprovalRequired
                            isApprovalRequiredForExtension   = $false
                            isRequestorJustificationRequired = $true
                            approvalMode                     = 'SingleStage'
                            approvalStages                   = @(
                                @{
                                    approvalStageTimeOutInDays      = 1
                                    isApproverJustificationRequired = $true
                                    escalationTimeInMinutes         = 0
                                    isEscalationEnabled             = $false
                                    primaryApprovers                = $primaryApprovers
                                    escalationApprovers             = @()
                                }
                            )
                        }
                    }
                }
            }
            elseif ($role.Id -eq 'AuthenticationContext_EndUser_Assignment')
            {
                if ($boundParameters.ContainsKey('AuthenticationContextRequired') -or $boundParameters.ContainsKey('AuthenticationContextId'))
                {
                    $ruleValues = @{
                        isEnabled  = $role.isEnabled
                        claimValue = $role.claimValue
                    }
                    if ($boundParameters.ContainsKey('AuthenticationContextRequired'))
                    {
                        $ruleValues.isEnabled = $this.AuthenticationContextRequired
                    }
                    if ($boundParameters.ContainsKey('AuthenticationContextId'))
                    {
                        $ruleValues.claimValue = $this.AuthenticationContextId
                    }
                }
            }

            if ($ruleValues.Count -gt 0)
            {
                Write-Verbose -Message "Updating rule {$($role.Id)} of group {$($this.DisplayName)}"
                $params = @{
                    '@odata.type' = $role.'@odata.type'
                    id            = $role.Id
                    target        = @{
                        '@odata.type' = '#microsoft.graph.unifiedRoleManagementPolicyRuleTarget'
                    }
                }
                Update-MgBetaPolicyRoleManagementPolicyRule `
                    -UnifiedRoleManagementPolicyId $Policy.PolicyId `
                    -UnifiedRoleManagementPolicyRuleId $role.Id `
                    -BodyParameter ($params + $ruleValues) `
                    -ErrorAction Stop
            }
        }
    }

    hidden [System.Collections.Hashtable] GetApprover([System.String] $Name)
    {
        $escapedName = $Name -replace "'", "''"
        $user = Get-MgUser -Filter "UserPrincipalName eq '$escapedName'"
        if ($null -ne $user)
        {
            return @{
                '@odata.type' = '#microsoft.graph.singleUser'
                userId        = $user.Id
            }
        }

        Write-Verbose -Message "User '$Name' not found, trying with group"
        $group = Get-MgGroup -Filter "displayName eq '$escapedName'"
        if ($null -eq $group)
        {
            throw "Group '$Name' not found. Cannot add as approver."
        }

        return @{
            '@odata.type' = '#microsoft.graph.groupMembers'
            groupId       = $group.Id
        }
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

        $ConnectionMode = $this.Connect('MicrosoftGraph')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        $mergedFilter = $this.Filter
        if ($this.Filter -notlike '*DynamicMembership*')
        {
            if (-not [string]::IsNullOrEmpty($this.Filter))
            {
                $mergedFilter = "($($this.Filter)) and"
            }
            $mergedFilter = "$mergedFilter NOT(groupTypes/any(x:x eq 'DynamicMembership'))"
        }

        $ExportParameters = @{
            Filter           = $mergedFilter
            All              = [switch]$true
            Property         = 'displayname,Id'
            CountVariable    = 'CountVar'
            ConsistencyLevel = 'eventual'
            ErrorAction      = 'Stop'
            Sort             = 'displayname'
        }

        try
        {
            $this.ResourceCache['ExportMode'] = $true
            $pimGroupIds = [System.Collections.Generic.HashSet[System.String]]::new([System.StringComparer]::OrdinalIgnoreCase)
            foreach ($pimGroup in (Get-M365DSCExportCachedCollection -Collection 'pimGroups'))
            {
                $null = $pimGroupIds.Add($pimGroup.Id)
            }

            [array] $this.ResourceCache['exportedGroups'] = Get-MgGroup @ExportParameters
            $this.ResourceCache['exportedGroups'] = $this.ResourceCache['exportedGroups'] | Where-Object -FilterScript {
                $pimGroupIds.Contains($_.Id) -and `
                    -not ($_.MailEnabled -and ($null -eq $_.GroupTypes -or $_.GroupTypes.Length -eq 0)) -and `
                    -not ($_.MailEnabled -and $_.SecurityEnabled)
            }

            $j = 1
            if ($this.ResourceCache['exportedGroups'].Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }
            $batchRequests = @()
            foreach ($group in $this.ResourceCache['exportedGroups'])
            {
                $batchRequests += @{
                    id     = $group.Id
                    method = 'GET'
                    url    = "/policies/roleManagementPolicyAssignments?filter=scopeId eq '$($group.Id)' and scopeType eq 'Group'&`$expand=policy(`$expand=rules)"
                }
            }

            $batchResponses = Invoke-M365DSCGraphBatchRequest -Requests $batchRequests -AsList

            $dscContent = [System.Text.StringBuilder]::new()
            foreach ($group in $this.ResourceCache['exportedGroups'])
            {
                $response = $batchResponses | Where-Object { $_.id -eq $group.Id }
                $getValue = $response.body.value
                Write-M365DSCHost -Message "    |---[$j/$($this.ResourceCache['exportedGroups'].Count)] $($group.DisplayName)" -DeferWrite

                $i = 1

                if ($getValue.Length -eq 0)
                {
                    Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
                }
                else
                {
                    Write-M365DSCHost -Message "`r`n" -DeferWrite
                }
                foreach ($config in $getValue)
                {
                    if ($null -ne $Global:M365DSCExportResourceInstancesCount)
                    {
                        $Global:M365DSCExportResourceInstancesCount++
                    }
                    Write-M365DSCHost -Message "        |---[$i/$($getValue.Count)] $($config.Id)" -DeferWrite

                    $Params = @{
                        Id               = $config.Id
                        RoleDefinitionId = $config.roleDefinitionId
                        DisplayName      = $group.DisplayName
                    }

                    $this.ExportedInstance = $config
                    $Results = $this.GetForExport($Params)
                    if ($Results.Ensure -eq 'Present')
                    {
                        $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                            -ConnectionMode $ConnectionMode `
                            -ModulePath $this.GetModulePath() `
                            -Results $Results `
                            -Credential $this.Credential `
                            -RawResults $this.RawExportResults
                        [void]$dscContent.Append($currentDSCBlock)
                        Save-M365DSCPartialExport -Content $currentDSCBlock `
                            -FileName $Global:PartialExportFileName
                    }
                    Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
                    $i++
                }
                $j++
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
