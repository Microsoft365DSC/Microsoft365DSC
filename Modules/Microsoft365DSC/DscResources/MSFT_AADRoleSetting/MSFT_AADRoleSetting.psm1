using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADRoleSetting : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('RuleDefinition DisplayName')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the RoleId.')]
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
    [System.ComponentModel.Description('Send notifications when members are assigned as eligible to this role: Role assignment alert, default recipient (True/False)')]
    [System.Nullable[System.Boolean]] $EligibleAlertNotificationDefaultRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as eligible to this role: Role assignment alert, additional recipient (UPN)')]
    [System.String[]] $EligibleAlertNotificationAdditionalRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as eligible to this role: Role assignment alert, only critical Email (True/False)')]
    [System.Nullable[System.Boolean]] $EligibleAlertNotificationOnlyCritical

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as eligible to this role: Notification to the assigned user (assignee), default recipient (True/False)')]
    [System.Nullable[System.Boolean]] $EligibleAssigneeNotificationDefaultRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as eligible to this role: Notification to the assigned user (assignee), additional recipient (UPN)')]
    [System.String[]] $EligibleAssigneeNotificationAdditionalRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as eligible to this role: Notification to the assigned user (assignee), only critical Email (True/False)')]
    [System.Nullable[System.Boolean]] $EligibleAssigneeNotificationOnlyCritical

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as eligible to this role: Request to approve a role assignment renewal/extension, default recipient (True/False)')]
    [System.Nullable[System.Boolean]] $EligibleApproveNotificationDefaultRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as eligible to this role: Request to approve a role assignment renewal/extension, additional recipient (UPN)')]
    [System.String[]] $EligibleApproveNotificationAdditionalRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as eligible to this role: Request to approve a role assignment renewal/extension, only critical Email (True/False)')]
    [System.Nullable[System.Boolean]] $EligibleApproveNotificationOnlyCritical

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as active to this role: Role assignment alert, default recipient (True/False)')]
    [System.Nullable[System.Boolean]] $ActiveAlertNotificationDefaultRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as active to this role: Role assignment alert, additional recipient (UPN)')]
    [System.String[]] $ActiveAlertNotificationAdditionalRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as active to this role: Role assignment alert, only critical Email (True/False)')]
    [System.Nullable[System.Boolean]] $ActiveAlertNotificationOnlyCritical

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as active to this role: Notification to the assigned user (assignee), default recipient (True/False)')]
    [System.Nullable[System.Boolean]] $ActiveAssigneeNotificationDefaultRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as active to this role: Notification to the assigned user (assignee), additional recipient (UPN)')]
    [System.String[]] $ActiveAssigneeNotificationAdditionalRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as active to this role: Notification to the assigned user (assignee), only critical Email (True/False)')]
    [System.Nullable[System.Boolean]] $ActiveAssigneeNotificationOnlyCritical

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as active to this role: Request to approve a role assignment renewal/extension, default recipient (True/False)')]
    [System.Nullable[System.Boolean]] $ActiveApproveNotificationDefaultRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as active to this role: Request to approve a role assignment renewal/extension, additional recipient (UPN)')]
    [System.String[]] $ActiveApproveNotificationAdditionalRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when members are assigned as active to this role: Request to approve a role assignment renewal/extension, only critical Email (True/False)')]
    [System.Nullable[System.Boolean]] $ActiveApproveNotificationOnlyCritical

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when eligible members activate this role: Role assignment alert, default recipient (True/False)')]
    [System.Nullable[System.Boolean]] $EligibleAssignmentAlertNotificationDefaultRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when eligible members activate this role: Role assignment alert, additional recipient (UPN)')]
    [System.String[]] $EligibleAssignmentAlertNotificationAdditionalRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when eligible members activate this role: Role assignment alert, only critical Email (True/False)')]
    [System.Nullable[System.Boolean]] $EligibleAssignmentAlertNotificationOnlyCritical

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when eligible members activate this role: Notification to activated user (requestor), default recipient (True/False)')]
    [System.Nullable[System.Boolean]] $EligibleAssignmentAssigneeNotificationDefaultRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when eligible members activate this role: Notification to activated user (requestor), additional recipient (UPN)')]
    [System.String[]] $EligibleAssignmentAssigneeNotificationAdditionalRecipient

    [DscProperty()]
    [System.ComponentModel.Description('Send notifications when eligible members activate this role: Notification to activated user (requestor), only critical Email (True/False)')]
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
    [System.ComponentModel.Description('Specify if the Azure AD role setting should exist or not.')]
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

    [AADRoleSetting] Get()
    {
        $policyId = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADRoleSetting]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Entra ID Role Setting with Id {$($this.Id)} and DisplayName {$($this.DisplayName)}"

        if (-not $this.ExportedInstance -or $this.ExportedInstance.DisplayName -ne $this.DisplayName)
        {
            $null = $this.Connect('MicrosoftGraph')

            Write-Verbose -Message 'Getting configuration of Role'

            #Ensure the proper dependencies are installed in the current environment.
            Confirm-M365DSCDependencies

            #region Telemetry
            $this.AddTelemetry('Get')
            #endregion

            if ($null -eq $this.ResourceCache['RoleDefinitions'])
            {
                $this.ResourceCache['RoleDefinitions'] = [System.Collections.Generic.Dictionary[string, hashtable]]::new()
                $allRoleDefinitions = Get-MgBetaRoleManagementDirectoryRoleDefinition -All -Property 'id,displayName'
                foreach ($roleDefinition in $allRoleDefinitions)
                {
                    $this.ResourceCache['RoleDefinitions'][$roleDefinition.Id] = @{
                        Id          = $roleDefinition.Id
                        DisplayName = $roleDefinition.DisplayName
                    }
                }
            }

            $RoleDefinition = $null
            if (-not [System.String]::IsNullOrEmpty($this.Id))
            {
                $RoleDefinition = $this.ResourceCache['RoleDefinitions'][$this.Id]
            }

            if ($null -eq $RoleDefinition -and -not [System.String]::IsNullOrEmpty($this.DisplayName))
            {
                $roleDisplayName = $this.DisplayName
                $RoleDefinition = ($this.ResourceCache['RoleDefinitions'].GetEnumerator() | Where-Object { $_.Value.DisplayName -eq $roleDisplayName }).Value
            }
        }
        else
        {
            $RoleDefinition = $this.ExportedInstance
        }

        $nullReturn = @{
            DisplayName = $this.DisplayName
        }
        if ($null -eq $RoleDefinition)
        {
            return $this.AsResult($nullReturn)
        }

        try
        {
            if ($null -eq $this.ResourceCache['PolicyAssignments'])
            {
                $this.ResourceCache['PolicyAssignments'] = [System.Collections.Generic.Dictionary[string, string]]::new()
                $allFilter = "scopeId eq '/' and scopeType eq 'DirectoryRole'"
                $assignments = Get-MgBetaPolicyRoleManagementPolicyAssignment -Filter $allFilter -All -Property 'roleDefinitionId,policyId'
                foreach ($assignment in $assignments)
                {
                    $this.ResourceCache['PolicyAssignments'][$assignment.RoleDefinitionId] = $assignment.PolicyId
                }
            }

            $policyId = $this.ResourceCache['PolicyAssignments'][$RoleDefinition.Id]
        }
        catch
        {
            $errorMessage = "$($_.Exception.Message) $($_.ErrorDetails.Message)"
            if ($errorMessage -like '*The tenant needs an AAD Premium 2 license*' -or $errorMessage -like '*The tenant needs to have Microsoft Entra*')
            {
                Write-Warning -Message 'WARNING: AAD Premium License is required to get the role'
                return $this.AsResult($nullReturn)
            }
            throw
        }

        if ($null -eq $policyId)
        {
            return $this.AsResult($nullReturn)
        }

        if ($null -eq $this.ResourceCache['Policies'])
        {
            $this.ResourceCache['Policies'] = [System.Collections.Generic.Dictionary[string, object]]::new()
            $allPolicies = Get-MgBetaPolicyRoleManagementPolicy -Filter "scopeId eq '/' and scopeType eq 'DirectoryRole'" -ExpandProperty 'rules' -Property 'Id,rules'
            foreach ($policy in $allPolicies)
            {
                $this.ResourceCache['Policies'][$policy.Id] = $policy
            }
        }

        # Get Policy Rule
        $rule = $this.ResourceCache['Policies'][$policyId].Rules

        $DisplayNameValue = $RoleDefinition.DisplayName
        $ActivationMaxDurationValue = ($rule | Where-Object { $_.Id -eq 'Expiration_EndUser_Assignment' }).maximumDuration
        $ActivationReqJustificationValue = (($rule | Where-Object { $_.Id -eq 'Enablement_EndUser_Assignment' }).enabledRules) -contains 'Justification'
        $ActivationReqTicketValue = (($rule | Where-Object { $_.Id -eq 'Enablement_EndUser_Assignment' }).enabledRules) -contains 'Ticketing'
        $ActivationReqMFAValue = (($rule | Where-Object { $_.Id -eq 'Enablement_EndUser_Assignment' }).enabledRules) -contains 'MultiFactorAuthentication'
        $AuthenticationContext = ($rule | Where-Object { $_.Id -eq 'AuthenticationContext_EndUser_Assignment' })
        $AuthenticationContextRequiredValue = $AuthenticationContext.isEnabled
        $AuthenticationContextIdValue = $null
        $AuthenticationContextNameValue = $null
        if ($AuthenticationContextRequiredValue)
        {
            $AuthenticationContextIdValue = $AuthenticationContext.claimValue
            $AuthenticationContextNameValue = (Get-MgBetaIdentityConditionalAccessAuthenticationContextClassReference -AuthenticationContextClassReferenceId $AuthenticationContextIdValue).DisplayName
        }
        $ApprovaltoActivateValue = (($rule | Where-Object { $_.Id -eq 'Approval_EndUser_Assignment' }).setting.isApprovalRequired)
        [array]$ActivateApprovers = (($rule | Where-Object { $_.Id -eq 'Approval_EndUser_Assignment' }).setting.approvalStages.primaryApprovers)
        [string[]]$ActivateApproverValue = @()
        foreach ($Item in $ActivateApprovers.id)
        {
            $user = Get-MgUser -UserId $Item -ErrorAction SilentlyContinue
            if ($null -ne $user)
            {
                $ActivateApproverValue += $user.UserPrincipalName
                continue
            }

            $group = Get-MgGroup -GroupId $Item -ErrorAction SilentlyContinue
            if ($null -ne $group)
            {
                $ActivateApproverValue += $group.DisplayName
                continue
            }
            Write-Verbose -Message "Could not find an approver with id {$Item}"
        }
        $PermanentEligibleAssignmentisExpirationRequiredValue = ($rule | Where-Object { $_.Id -eq 'Expiration_Admin_Eligibility' }).isExpirationRequired
        $ExpireEligibleAssignmentValue = ($rule | Where-Object { $_.Id -eq 'Expiration_Admin_Eligibility' }).maximumDuration
        $PermanentActiveAssignmentisExpirationRequiredValue = ($rule | Where-Object { $_.Id -eq 'Expiration_Admin_Assignment' }).isExpirationRequired
        $ExpireActiveAssignmentValue = ($rule | Where-Object { $_.Id -eq 'Expiration_Admin_Assignment' }).maximumDuration
        $AssignmentReqMFAValue = (($rule | Where-Object { $_.Id -eq 'Enablement_Admin_Assignment' }).enabledRules) -contains 'MultiFactorAuthentication'
        $AssignmentReqJustificationValue = (($rule | Where-Object { $_.Id -eq 'Enablement_Admin_Assignment' }).enabledRules) -contains 'Justification'
        $EligibilityAssignmentReqMFAValue = (($rule | Where-Object { $_.Id -eq 'Enablement_Admin_Eligibility' }).enabledRules) -contains 'MultiFactorAuthentication'
        $EligibilityAssignmentReqJustificationValue = (($rule | Where-Object { $_.Id -eq 'Enablement_Admin_Eligibility' }).enabledRules) -contains 'Justification'
        $EligibleAlertNotificationDefaultRecipientValue = ($rule | Where-Object { $_.Id -eq 'Notification_Admin_Admin_Eligibility' }).isDefaultRecipientsEnabled
        [string[]]$EligibleAlertNotificationAdditionalRecipientValue = ($rule | Where-Object { $_.Id -eq 'Notification_Admin_Admin_Eligibility' }).notificationRecipients
        $EligibleAlertNotificationOnlyCriticalValue = (($rule | Where-Object { $_.Id -eq 'Notification_Admin_Admin_Eligibility' }).notificationLevel) -contains ('Critical')
        $EligibleAssigneeNotificationDefaultRecipientValue = ($rule | Where-Object { $_.Id -eq 'Notification_Requestor_Admin_Eligibility' }).isDefaultRecipientsEnabled
        [string[]]$EligibleAssigneeNotificationAdditionalRecipientValue = ($rule | Where-Object { $_.Id -eq 'Notification_Requestor_Admin_Eligibility' }).notificationRecipients
        $EligibleAssigneeNotificationOnlyCriticalValue = (($rule | Where-Object { $_.Id -eq 'Notification_Requestor_Admin_Eligibility' }).notificationLevel) -contains ('Critical')
        $EligibleApproveNotificationDefaultRecipientValue = ($rule | Where-Object { $_.Id -eq 'Notification_Approver_Admin_Eligibility' }).isDefaultRecipientsEnabled
        [string[]]$EligibleApproveNotificationAdditionalRecipientValue = ($rule | Where-Object { $_.Id -eq 'Notification_Approver_Admin_Eligibility' }).notificationRecipients
        $EligibleApproveNotificationOnlyCriticalValue = (($rule | Where-Object { $_.Id -eq 'Notification_Approver_Admin_Eligibility' }).notificationLevel) -contains ('Critical')
        $ActiveAlertNotificationDefaultRecipientValue = ($rule | Where-Object { $_.Id -eq 'Notification_Admin_Admin_Assignment' }).isDefaultRecipientsEnabled
        [string[]]$ActiveAlertNotificationAdditionalRecipientValue = ($rule | Where-Object { $_.Id -eq 'Notification_Admin_Admin_Assignment' }).notificationRecipients
        $ActiveAlertNotificationOnlyCriticalValue = (($rule | Where-Object { $_.Id -eq 'Notification_Admin_Admin_Assignment' }).notificationLevel) -contains ('Critical')
        $ActiveAssigneeNotificationDefaultRecipientValue = ($rule | Where-Object { $_.Id -eq 'Notification_Requestor_Admin_Assignment' }).isDefaultRecipientsEnabled
        [string[]]$ActiveAssigneeNotificationAdditionalRecipientValue = ($rule | Where-Object { $_.Id -eq 'Notification_Requestor_Admin_Assignment' }).notificationRecipients
        $ActiveAssigneeNotificationOnlyCriticalValue = (($rule | Where-Object { $_.Id -eq 'Notification_Requestor_Admin_Assignment' }).notificationLevel) -contains ('Critical')
        $ActiveApproveNotificationDefaultRecipientValue = ($rule | Where-Object { $_.Id -eq 'Notification_Approver_Admin_Assignment' }).isDefaultRecipientsEnabled
        [string[]]$ActiveApproveNotificationAdditionalRecipientValue = ($rule | Where-Object { $_.Id -eq 'Notification_Approver_Admin_Assignment' }).notificationRecipients
        $ActiveApproveNotificationOnlyCriticalValue = (($rule | Where-Object { $_.Id -eq 'Notification_Approver_Admin_Assignment' }).notificationLevel) -contains ('Critical')
        $EligibleAssignmentAlertNotificationDefaultRecipientValue = ($rule | Where-Object { $_.Id -eq 'Notification_Admin_EndUser_Assignment' }).isDefaultRecipientsEnabled
        [string[]]$EligibleAssignmentAlertNotificationAdditionalRecipientValue = ($rule | Where-Object { $_.Id -eq 'Notification_Admin_EndUser_Assignment' }).notificationRecipients
        $EligibleAssignmentAlertNotificationOnlyCriticalValue = (($rule | Where-Object { $_.Id -eq 'Notification_Admin_EndUser_Assignment' }).notificationLevel) -contains ('Critical')
        $EligibleAssignmentAssigneeNotificationDefaultRecipientValue = ($rule | Where-Object { $_.Id -eq 'Notification_Requestor_EndUser_Assignment' }).isDefaultRecipientsEnabled
        [string[]]$EligibleAssignmentAssigneeNotificationAdditionalRecipientValue = ($rule | Where-Object { $_.Id -eq 'Notification_Requestor_EndUser_Assignment' }).notificationRecipients
        $EligibleAssignmentAssigneeNotificationOnlyCriticalValue = (($rule | Where-Object { $_.Id -eq 'Notification_Requestor_EndUser_Assignment' }).notificationLevel) -contains ('Critical')

        try
        {
            Write-Verbose -Message "Found the Entra ID Role Setting with DisplayName {$($this.DisplayName)}"
            $result = @{
                Id                                                        = $RoleDefinition.Id
                DisplayName                                               = $DisplayNameValue
                ActivationMaxDuration                                     = $ActivationMaxDurationValue
                ActivationReqJustification                                = $ActivationReqJustificationValue
                ActivationReqTicket                                       = $ActivationReqTicketValue
                ActivationReqMFA                                          = $ActivationReqMFAValue
                ApprovaltoActivate                                        = $ApprovaltoActivateValue
                ActivateApprover                                          = [System.String[]]$ActivateApproverValue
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
        if ($this.RequiresPowerShellCore())
        {
            $null = $this.InvokeInPowerShellCore('Set')
            return
        }

        Write-Verbose -Message "Setting configuration of the Entra ID Role Setting with DisplayName {$($this.DisplayName)}"

        $null = $this.Connect('MicrosoftGraph')

        #Ensure the proper dependencies are installed in the current environment.
        Confirm-M365DSCDependencies
        #region Telemetry
        $this.AddTelemetry('Set')
        #endregion

        #get role
        $RoleDefinition = Get-MgBetaRoleManagementDirectoryRoleDefinition -Filter "DisplayName eq '$($this.DisplayName -replace "'", "''")'"

        $Policy = $null
        if (-not [System.String]::IsNullOrEmpty($this.Id))
        {
            $assignmentFilter = "scopeId eq '/' and scopeType eq 'DirectoryRole' and RoleDefinitionId eq '" + $this.Id + "'"
            $Policy = Get-MgBetaPolicyRoleManagementPolicyAssignment -Filter $assignmentFilter
        }
        else
        {
            Write-Verbose -Message "Finding Policy Assignment by Role Definition Id {$($RoleDefinition.Id)}"
            $assignmentFilter = "scopeId eq '/' and scopeType eq 'DirectoryRole' and RoleDefinitionId eq '$($RoleDefinition.Id)'"
            $Policy = Get-MgBetaPolicyRoleManagementPolicyAssignment -Filter $assignmentFilter
        }
        #get Policyrule
        $roles = Get-MgBetaPolicyRoleManagementPolicyRule -UnifiedRoleManagementPolicyId $Policy.PolicyId `
            -ErrorAction SilentlyContinue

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
                Write-Verbose -Message "Updating rule {$($role.Id)} of role {$($this.DisplayName)}"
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

        try
        {
            Get-MgBetaPolicyRoleManagementPolicyAssignment -Filter "scopeId eq '/' and scopeType eq 'DirectoryRole'" -ErrorAction Stop | Out-Null
        }
        catch
        {
            if ("$($_.Exception.Message) $($_.ErrorDetails.Message)" -like '*The tenant needs to have Microsoft Entra*')
            {
                Write-M365DSCHost -Message "`r`n    $($Global:M365DSCEmojiYellowCircle) AAD Premium License is required to get the role."
                $this.SkipExport($_)
                return ''
            }
        }
        try
        {
            [array] $exportedInstances = Get-MgBetaRoleManagementDirectoryRoleDefinition -Filter $this.Filter -All -Sort DisplayName -ErrorAction Stop
            $i = 1
            $dscContent = [System.Text.StringBuilder]::new()
            Write-M365DSCHost -Message "`r`n" -DeferWrite
            foreach ($role in $exportedInstances)
            {
                if ($null -ne $Global:M365DSCExportResourceInstancesCount)
                {
                    $Global:M365DSCExportResourceInstancesCount++
                }

                Write-M365DSCHost -Message "    |---[$i/$($exportedInstances.Count)] $($role.DisplayName)" -DeferWrite
                $Params = @{
                    Id          = $role.Id
                    DisplayName = $role.DisplayName
                }

                $this.ExportedInstance = $role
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
            return $dscContent.ToString()
        }

        catch
        {
            $this.LogError($_, 'Error during Export:')

            throw
        }
    }
}
