using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class DefenderCustomDetectionRule : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The display name of the rule.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('A user-supplied description of the detection rule.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('The actions taken when a detection is made by this rule, including the alert that is created and any automated response actions.')]
    [MSFT_MicrosoftGraphSecurityDetectionAction] $DetectionAction

    [DscProperty()]
    [System.ComponentModel.Description('The advanced hunting query that defines the detection logic of this rule.')]
    [MSFT_MicrosoftGraphSecurityQueryCondition] $QueryCondition

    [DscProperty()]
    [System.ComponentModel.Description('How often the rule runs and how far back each run reads events, through frequency and lookback.')]
    [MSFT_MicrosoftGraphSecurityRuleSchedule] $Schedule

    [DscProperty()]
    [System.ComponentModel.Description('The current run status of the rule. The possible values are: enabled, disabled.')]
    [ValidateSet('enabled', 'disabled')]
    [System.String] $Status

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the instance exists, absent ensures it is removed.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('Credentials for the Microsoft Graph delegated permissions.')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID tenant used for authentication.')]
    [System.String] $TenantId

    [DscProperty()]
    [System.ComponentModel.Description('Secret of the Entra ID application to authenticate with.')]
    [System.Management.Automation.PSCredential] $ApplicationSecret

    [DscProperty()]
    [System.ComponentModel.Description('Thumbprint of the Entra ID application''s authentication certificate to use for authentication.')]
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

    [DefenderCustomDetectionRule] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [DefenderCustomDetectionRule]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Defender Custom Detection Rule with DisplayName {$($this.DisplayName)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.displayName -ne $this.DisplayName)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $rule = $this.GetDetectionRule()
                if ($null -eq $rule)
                {
                    Write-Verbose -Message "Could not find the Defender Custom Detection Rule with DisplayName {$($this.DisplayName)}"
                    $nullResult = $this.GetBoundParameters()
                    $nullResult.Ensure = 'Absent'
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $rule = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Defender Custom Detection Rule with DisplayName {$($this.DisplayName)}"

            # Defender turns off a rule that fails repeatedly
            $statusValue = $rule.status
            if ($statusValue -eq 'autoDisabled')
            {
                $statusValue = 'disabled'
            }

            $result = @{
                DisplayName     = $rule.displayName
                Description     = $rule.description
                DetectionAction = [DefenderCustomDetectionRule]::RemoveUnusedValues($rule.detectionAction)
                QueryCondition  = @{
                    QueryText = $rule.queryCondition.queryText
                }
                Schedule        = @{
                    Frequency = $rule.schedule.frequency
                    Lookback  = $rule.schedule.lookback
                }
                Status          = $statusValue
                Ensure          = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Defender Custom Detection Rule with DisplayName {$($this.DisplayName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            $uri = '/beta/security/rules/detectionRules'
            $currentRule = $this.GetDetectionRule()

            if ($this.Ensure -eq 'Absent')
            {
                if ($null -ne $currentRule)
                {
                    Write-Verbose -Message "Removing Defender Custom Detection Rule {$($this.DisplayName)}"
                    Invoke-M365DSCGraphRequest -Method DELETE -Uri "$uri/$($currentRule.id)" -ErrorAction Stop | Out-Null
                }
                return
            }

            $ruleParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
            $ruleParameters = Rename-M365DSCCimInstanceParameter -Properties $ruleParameters

            $alertTemplate = $ruleParameters.detectionAction.alertTemplate
            if ($null -ne $alertTemplate.customDetails)
            {
                $customDetails = @{}
                foreach ($customDetail in $alertTemplate.customDetails)
                {
                    $customDetails[$customDetail.name] = $customDetail.value
                }
                $alertTemplate.customDetails = $customDetails
            }

            $alertGrouping = $ruleParameters.detectionAction.incidentConfiguration.alertGroupingConfiguration
            foreach ($property in @('groupByAlertFields', 'groupByEntities'))
            {
                if ($null -ne $alertGrouping.$property)
                {
                    $alertGrouping.$property = $alertGrouping.$property -join ','
                }
            }

            if ($null -eq $currentRule)
            {
                Write-Verbose -Message "Creating Defender Custom Detection Rule {$($this.DisplayName)}"
                Invoke-M365DSCGraphRequest -Method POST -Uri $uri -Body $ruleParameters -ErrorAction Stop | Out-Null
            }
            else
            {
                Write-Verbose -Message "Updating Defender Custom Detection Rule {$($this.DisplayName)}"
                Invoke-M365DSCGraphRequest -Method PATCH -Uri "$uri/$($currentRule.id)" -Body $ruleParameters -ErrorAction Stop | Out-Null
            }
        }
        catch
        {
            $this.LogError($_, 'Error updating data:')

            throw
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    [System.Collections.Hashtable] GetCompareParameters()
    {
        return @{
            CompareRules = @(
                @{ Type = 'Normalize'; Paths = @('QueryCondition.QueryText'); Using = 'StripNewlines' }
                @{ Type = 'Normalize'; Paths = @('Schedule.Frequency', 'Schedule.Lookback', 'DetectionAction.IncidentConfiguration.AlertGroupingConfiguration.LookbackDuration'); Using = 'FormatDuration' }
            )
        }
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
            $uri = '/beta/security/rules/detectionRules'
            if (-not [System.String]::IsNullOrEmpty($this.Filter))
            {
                $uri += "?`$filter=$([System.Uri]::EscapeDataString($this.Filter))"
            }
            [array] $exportedInstances = (Invoke-M365DSCGraphRequest -Method GET -Uri $uri -All -ErrorAction Stop).value

            $dscContent = [System.Text.StringBuilder]::new()
            $i = 1

            if ($exportedInstances.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }

            $complexTypes = @{
                DetectionAction = 'MicrosoftGraphSecurityDetectionAction'
                QueryCondition  = 'MicrosoftGraphSecurityQueryCondition'
                Schedule        = 'MicrosoftGraphSecurityRuleSchedule'
            }
            $nestedTypes = @{
                AlertGroupingConfiguration = 'MicrosoftGraphSecurityAlertGroupingConfiguration'
                AlertTemplate              = 'MicrosoftGraphSecurityAlertTemplate'
                AutomatedActions           = 'MicrosoftGraphSecurityAutomatedActionSet'
                EntityMappings             = 'MicrosoftGraphSecurityEntityMappingConfiguration'
                IncidentConfiguration      = 'MicrosoftGraphSecurityIncidentConfiguration'
                OrganizationalScope        = 'MicrosoftGraphSecurityOrganizationalScope'
            }
            $nestedArrayTypes = @{
                Accounts                     = 'MicrosoftGraphSecurityAccountEntityMapping'
                AiAgents                     = 'MicrosoftGraphSecurityAiAgentEntityMapping'
                AllowFiles                   = 'MicrosoftGraphSecurityFileAction'
                AmazonResources              = 'MicrosoftGraphSecurityAmazonResourceEntityMapping'
                AzureResources               = 'MicrosoftGraphSecurityAzureResourceEntityMapping'
                BlockFiles                   = 'MicrosoftGraphSecurityFileAction'
                CloudApplications            = 'MicrosoftGraphSecurityCloudApplicationEntityMapping'
                CollectInvestigationPackages = 'MicrosoftGraphSecurityDeviceAction'
                CustomDetails                = 'MicrosoftGraphSecurityAlertCustomDetails'
                DisableUsers                 = 'MicrosoftGraphSecurityAccountSidAction'
                Dns                          = 'MicrosoftGraphSecurityDnsEntityMapping'
                Files                        = 'MicrosoftGraphSecurityFileEntityMapping'
                ForceUserPasswordResets      = 'MicrosoftGraphSecurityAccountSidAction'
                GoogleCloudResources         = 'MicrosoftGraphSecurityGoogleCloudResourceEntityMapping'
                HardDeleteEmails             = 'MicrosoftGraphSecurityEmailAction'
                Hosts                        = 'MicrosoftGraphSecurityHostEntityMapping'
                InitiateInvestigations       = 'MicrosoftGraphSecurityDeviceAction'
                Ips                          = 'MicrosoftGraphSecurityIpEntityMapping'
                IsolateDevices               = 'MicrosoftGraphSecurityIsolateDeviceAction'
                Mailboxes                    = 'MicrosoftGraphSecurityMailboxEntityMapping'
                MailClusters                 = 'MicrosoftGraphSecurityMailClusterEntityMapping'
                MailMessages                 = 'MicrosoftGraphSecurityMailMessageEntityMapping'
                MarkUsersAsCompromised       = 'MicrosoftGraphSecurityAccountObjectIdAction'
                MoveEmailsToDeletedItems     = 'MicrosoftGraphSecurityEmailAction'
                MoveEmailsToInbox            = 'MicrosoftGraphSecurityEmailAction'
                MoveEmailsToJunk             = 'MicrosoftGraphSecurityEmailAction'
                OAuthApplications            = 'MicrosoftGraphSecurityOAuthApplicationEntityMapping'
                Processes                    = 'MicrosoftGraphSecurityProcessEntityMapping'
                RegistryKeys                 = 'MicrosoftGraphSecurityRegistryKeyEntityMapping'
                RegistryValues               = 'MicrosoftGraphSecurityRegistryValueEntityMapping'
                RestrictAppExecutions        = 'MicrosoftGraphSecurityDeviceAction'
                RunAntivirusScans            = 'MicrosoftGraphSecurityDeviceAction'
                SecurityGroups               = 'MicrosoftGraphSecuritySecurityGroupEntityMapping'
                SoftDeleteEmails             = 'MicrosoftGraphSecurityEmailAction'
                StopAndQuarantineFiles       = 'MicrosoftGraphSecurityStopAndQuarantineFileAction'
                Tactics                      = 'MicrosoftGraphSecurityMitreTactic'
                TeamsMessages                = 'MicrosoftGraphSecurityTeamsMessageEntityMapping'
                Techniques                   = 'MicrosoftGraphSecurityMitreTechnique'
                Urls                         = 'MicrosoftGraphSecurityUrlEntityMapping'
            }

            $complexTypeMapping = @()
            foreach ($nestedType in ($nestedTypes.GetEnumerator() + $nestedArrayTypes.GetEnumerator()))
            {
                $complexTypeMapping += @{
                    Name            = $nestedType.Key
                    CimInstanceName = $nestedType.Value
                    IsArray         = $nestedArrayTypes.ContainsKey($nestedType.Key)
                }
            }

            foreach ($exportedInstance in $exportedInstances)
            {
                if ($null -ne $Global:M365DSCExportResourceInstancesCount)
                {
                    $Global:M365DSCExportResourceInstancesCount++
                }

                Write-M365DSCHost -Message "    |---[$i/$($exportedInstances.Count)] $($exportedInstance.displayName)" -DeferWrite

                $Params = @{
                    DisplayName = $exportedInstance.displayName
                }

                $this.ExportedInstance = $exportedInstance
                $Results = $this.GetForExport($Params)

                foreach ($property in $complexTypes.Keys)
                {
                    $Results.$property = Get-M365DSCDRGComplexTypeToString `
                        -ComplexObject $Results.$property `
                        -CIMInstanceName $complexTypes.$property `
                        -ComplexTypeMapping $complexTypeMapping
                }

                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential `
                    -NoEscape @('DetectionAction', 'QueryCondition', 'Schedule')
                [void]$dscContent.Append($currentDSCBlock)
                Save-M365DSCPartialExport -Content $currentDSCBlock `
                    -FileName $Global:PartialExportFileName

                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
                $i++
            }

            return $dscContent.ToString()
        }
        catch
        {
            Write-M365DSCHost -Message $Global:M365DSCEmojiRedX

            $this.LogError($_, 'Error during Export:')

            throw
        }
    }

    hidden [System.Object] GetDetectionRule()
    {
        $ruleFilter = [System.Uri]::EscapeDataString("displayName eq '$($this.DisplayName -replace "'", "''")'")
        return (Invoke-M365DSCGraphRequest -Method GET -Uri "/beta/security/rules/detectionRules?`$filter=$ruleFilter" -ErrorAction Stop).value | Select-Object -First 1
    }

    hidden static [System.Object] RemoveUnusedValues([System.Object] $Value)
    {
        $deprecatedProperties = @('category', 'impactedAssets', 'mitreTechniques', 'responseActions', 'scopeNames', 'scopeType')

        $values = @{}
        foreach ($key in $Value.Keys)
        {
            $property = $Value[$key]
            if ($key -in $deprecatedProperties -or [System.String]::IsNullOrEmpty($property))
            {
                continue
            }

            if ($key -eq 'customDetails')
            {
                $customDetails = @()
                foreach ($detail in $property.GetEnumerator())
                {
                    $customDetails += @{
                        Name  = $detail.Key
                        Value = $detail.Value
                    }
                }
                $values[$key] = $customDetails
            }
            elseif ($key -in @('groupByAlertFields', 'groupByEntities'))
            {
                $values[$key] = $property -split ',\s*'
            }
            elseif ($property -is [System.Collections.IDictionary])
            {
                $values[$key] = [DefenderCustomDetectionRule]::RemoveUnusedValues($property)
            }
            elseif ($property -is [System.Collections.IList])
            {
                $items = @()
                foreach ($item in $property)
                {
                    if ($item -is [System.Collections.IDictionary])
                    {
                        $items += [DefenderCustomDetectionRule]::RemoveUnusedValues($item)
                    }
                    else
                    {
                        $items += $item
                    }
                }
                $values[$key] = $items
            }
            else
            {
                $values[$key] = $property
            }
        }

        return $values
    }
}

class MSFT_MicrosoftGraphSecurityDetectionAction
{
    [DscProperty()]
    [System.ComponentModel.Description('The template that defines the alert that is generated when this rule detects a match, including alert metadata (severity, title, description), entity mappings, custom details, and MITRE tactics.')]
    [MSFT_MicrosoftGraphSecurityAlertTemplate] $AlertTemplate

    [DscProperty()]
    [System.ComponentModel.Description('The set of automated actions to run against entities that match the detection.')]
    [MSFT_MicrosoftGraphSecurityAutomatedActionSet] $AutomatedActions

    [DscProperty()]
    [System.ComponentModel.Description('The settings that control how alerts generated by the custom detection rule are associated with incidents.')]
    [MSFT_MicrosoftGraphSecurityIncidentConfiguration] $IncidentConfiguration

    [DscProperty()]
    [System.ComponentModel.Description('The set of groups (for example, device groups) to which the parent custom detection rule applies.')]
    [MSFT_MicrosoftGraphSecurityOrganizationalScope] $OrganizationalScope
}

class MSFT_MicrosoftGraphSecurityAlertTemplate
{
    [DscProperty()]
    [System.ComponentModel.Description('Custom key-value detail pairs to include in the alert. Each value identifies the detection query column that supplies the corresponding custom detail.')]
    [MSFT_MicrosoftGraphSecurityAlertCustomDetails[]] $CustomDetails

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Description of the alert triggered by the custom detection rule.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('Defines how detection query columns map to the entities that are attached to the resulting alert.')]
    [MSFT_MicrosoftGraphSecurityEntityMappingConfiguration] $EntityMappings

    [DscProperty()]
    [System.ComponentModel.Description('How events matched by one rule execution are grouped into alerts. The possible values are: alertPerEvent, singleAlert. alertPerEvent creates a separate alert for each matching event and is the default when omitted. singleAlert groups all matching events from one scheduled rule execution into a single alert; it doesn''t merge alerts across executions.')]
    [ValidateSet('alertPerEvent', 'singleAlert')]
    [System.String] $EventGroupingKind

    [DscProperty()]
    [System.ComponentModel.Description('Recommended actions to mitigate the threat related to the alert triggered by the custom detection rule.')]
    [System.String] $RecommendedActions

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Severity assigned to the alert triggered by the custom detection rule. The possible values are: informational, low, medium, high.')]
    [ValidateSet('informational', 'low', 'medium', 'high')]
    [System.String] $Severity

    [DscProperty()]
    [System.ComponentModel.Description('The MITRE ATT&CK tactics framing for this alert.')]
    [MSFT_MicrosoftGraphSecurityMitreTactic[]] $Tactics

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name of the alert triggered by the custom detection rule.')]
    [System.String] $Title
}

class MSFT_MicrosoftGraphSecurityEntityMappingConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Mappings from detection query columns to account entities attached to the alert.')]
    [MSFT_MicrosoftGraphSecurityAccountEntityMapping[]] $Accounts

    [DscProperty()]
    [System.ComponentModel.Description('Mappings from detection query columns to AI agent entities attached to the alert. Non-nullable; defaults to an empty collection.')]
    [MSFT_MicrosoftGraphSecurityAiAgentEntityMapping[]] $AiAgents

    [DscProperty()]
    [System.ComponentModel.Description('Mappings from detection query columns to Amazon Web Services resource entities attached to the alert.')]
    [MSFT_MicrosoftGraphSecurityAmazonResourceEntityMapping[]] $AmazonResources

    [DscProperty()]
    [System.ComponentModel.Description('Mappings from detection query columns to Azure resource entities attached to the alert.')]
    [MSFT_MicrosoftGraphSecurityAzureResourceEntityMapping[]] $AzureResources

    [DscProperty()]
    [System.ComponentModel.Description('Mappings from detection query columns to cloud application entities attached to the alert.')]
    [MSFT_MicrosoftGraphSecurityCloudApplicationEntityMapping[]] $CloudApplications

    [DscProperty()]
    [System.ComponentModel.Description('Mappings from detection query columns to DNS entities attached to the alert.')]
    [MSFT_MicrosoftGraphSecurityDnsEntityMapping[]] $Dns

    [DscProperty()]
    [System.ComponentModel.Description('Mappings from detection query columns to file entities attached to the alert.')]
    [MSFT_MicrosoftGraphSecurityFileEntityMapping[]] $Files

    [DscProperty()]
    [System.ComponentModel.Description('Mappings from detection query columns to Google Cloud resource entities attached to the alert.')]
    [MSFT_MicrosoftGraphSecurityGoogleCloudResourceEntityMapping[]] $GoogleCloudResources

    [DscProperty()]
    [System.ComponentModel.Description('Mappings from detection query columns to host entities attached to the alert.')]
    [MSFT_MicrosoftGraphSecurityHostEntityMapping[]] $Hosts

    [DscProperty()]
    [System.ComponentModel.Description('Mappings from detection query columns to IP address entities attached to the alert.')]
    [MSFT_MicrosoftGraphSecurityIpEntityMapping[]] $Ips

    [DscProperty()]
    [System.ComponentModel.Description('Mappings from detection query columns to mailbox entities attached to the alert.')]
    [MSFT_MicrosoftGraphSecurityMailboxEntityMapping[]] $Mailboxes

    [DscProperty()]
    [System.ComponentModel.Description('Mappings from detection query columns to mail cluster entities attached to the alert.')]
    [MSFT_MicrosoftGraphSecurityMailClusterEntityMapping[]] $MailClusters

    [DscProperty()]
    [System.ComponentModel.Description('Mappings from detection query columns to mail message entities attached to the alert.')]
    [MSFT_MicrosoftGraphSecurityMailMessageEntityMapping[]] $MailMessages

    [DscProperty()]
    [System.ComponentModel.Description('Mappings from detection query columns to OAuth application entities attached to the alert.')]
    [MSFT_MicrosoftGraphSecurityOAuthApplicationEntityMapping[]] $OAuthApplications

    [DscProperty()]
    [System.ComponentModel.Description('Mappings from detection query columns to process entities attached to the alert.')]
    [MSFT_MicrosoftGraphSecurityProcessEntityMapping[]] $Processes

    [DscProperty()]
    [System.ComponentModel.Description('Mappings from detection query columns to registry key entities attached to the alert. Non-nullable; defaults to an empty collection.')]
    [MSFT_MicrosoftGraphSecurityRegistryKeyEntityMapping[]] $RegistryKeys

    [DscProperty()]
    [System.ComponentModel.Description('Mappings from detection query columns to registry value entities attached to the alert.')]
    [MSFT_MicrosoftGraphSecurityRegistryValueEntityMapping[]] $RegistryValues

    [DscProperty()]
    [System.ComponentModel.Description('Mappings from detection query columns to security group entities attached to the alert.')]
    [MSFT_MicrosoftGraphSecuritySecurityGroupEntityMapping[]] $SecurityGroups

    [DscProperty()]
    [System.ComponentModel.Description('Mappings from detection query columns to Teams message entities attached to the alert.')]
    [MSFT_MicrosoftGraphSecurityTeamsMessageEntityMapping[]] $TeamsMessages

    [DscProperty()]
    [System.ComponentModel.Description('Mappings from detection query columns to URL entities attached to the alert.')]
    [MSFT_MicrosoftGraphSecurityUrlEntityMapping[]] $Urls
}

class MSFT_MicrosoftGraphSecurityAccountEntityMapping
{
    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the Microsoft Entra tenant ID of the alert entity.')]
    [System.String] $AadTenantIdColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the Microsoft Entra user ID of the alert entity.')]
    [System.String] $AadUserIdColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the cloud application account identifier of the alert entity.')]
    [System.String] $CloudAppAccountIdColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the display name of the alert entity.')]
    [System.String] $DisplayNameColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the DNS domain of the alert entity.')]
    [System.String] $DnsDomainColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the full account name of the alert entity.')]
    [System.String] $FullNameColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the domain-joined status of the alert entity.')]
    [System.String] $IsDomainJoinedColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the name of the alert entity.')]
    [System.String] $NameColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the NT domain of the alert entity.')]
    [System.String] $NtDomainColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the object GUID of the alert entity.')]
    [System.String] $ObjectGuidColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the passport unique identifier (PUID) of the alert entity.')]
    [System.String] $PuidColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the security identifier (SID) of the alert entity.')]
    [System.String] $SidColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the user principal name (UPN) of the alert entity.')]
    [System.String] $UpnColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the UPN suffix of the alert entity.')]
    [System.String] $UpnSuffixColumn
}

class MSFT_MicrosoftGraphSecurityAiAgentEntityMapping
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name of the detection query column that maps to the agent identifier.')]
    [System.String] $AgentIdColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the agent identifier type.')]
    [System.String] $AgentIdTypeColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the agent name.')]
    [System.String] $AgentNameColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the hosting platform type.')]
    [System.String] $HostingPlatformTypeColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the agent instructions.')]
    [System.String] $InstructionsColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the tenant identifier.')]
    [System.String] $TenantIdColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the agent vendor.')]
    [System.String] $VendorColumn
}

class MSFT_MicrosoftGraphSecurityAmazonResourceEntityMapping
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name of the detection query column that maps to the Amazon resource ID of the alert entity.')]
    [System.String] $AmazonResourceIdColumn
}

class MSFT_MicrosoftGraphSecurityAzureResourceEntityMapping
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name of the detection query column that maps to the resource ID of the alert entity.')]
    [System.String] $ResourceIdColumn
}

class MSFT_MicrosoftGraphSecurityCloudApplicationEntityMapping
{
    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the application ID of the alert entity.')]
    [System.String] $AppIdColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the cloud application instance name of the alert entity.')]
    [System.String] $InstanceNameColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the name of the alert entity.')]
    [System.String] $NameColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the SaaS application identifier of the alert entity.')]
    [System.String] $SaasIdColumn
}

class MSFT_MicrosoftGraphSecurityDnsEntityMapping
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name of the detection query column that maps to the domain name of the alert entity.')]
    [System.String] $DomainNameColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the host IP address of the alert entity.')]
    [System.String] $HostIpAddressColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to a single resolved IPv4 or IPv6 address for the DNS record, not a serialized list of addresses.')]
    [System.String] $IpAddressColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the server IP address of the alert entity.')]
    [System.String] $ServerIpColumn
}

class MSFT_MicrosoftGraphSecurityFileEntityMapping
{
    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the Microsoft Defender for Endpoint device ID associated with the file.')]
    [System.String] $DeviceIdColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the host name associated with the file.')]
    [System.String] $DeviceNameColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the directory of the alert entity.')]
    [System.String] $DirectoryColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the name of the alert entity.')]
    [System.String] $NameColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the SHA-1 hash of the alert entity.')]
    [System.String] $Sha1Column

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the SHA-256 hash of the alert entity.')]
    [System.String] $Sha256Column
}

class MSFT_MicrosoftGraphSecurityGoogleCloudResourceEntityMapping
{
    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the full resource name of the alert entity.')]
    [System.String] $FullResourceNameColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the location of the alert entity.')]
    [System.String] $LocationColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the location type of the alert entity.')]
    [System.String] $LocationTypeColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the Google Cloud project ID of the alert entity.')]
    [System.String] $ProjectIdColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the Google Cloud project number of the alert entity.')]
    [System.String] $ProjectNumberColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the resource name of the alert entity.')]
    [System.String] $ResourceNameColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the resource type of the alert entity.')]
    [System.String] $ResourceTypeColumn
}

class MSFT_MicrosoftGraphSecurityHostEntityMapping
{
    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the Azure device identifier of the alert entity.')]
    [System.String] $AzureIdColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the device ID of the alert entity.')]
    [System.String] $DeviceIdColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the IP address of the alert entity.')]
    [System.String] $DeviceIpColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the DNS domain of the alert entity.')]
    [System.String] $DnsDomainColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the full host name of the alert entity.')]
    [System.String] $FullNameColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the domain-joined status of the alert entity.')]
    [System.String] $IsDomainJoinedColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the name of the alert entity.')]
    [System.String] $NameColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the NetBIOS name of the alert entity.')]
    [System.String] $NetBiosNameColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the NT domain of the alert entity.')]
    [System.String] $NtDomainColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the OMS agent identifier of the alert entity.')]
    [System.String] $OmsAgentIdColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the operating system family of the alert entity.')]
    [System.String] $OsFamilyColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the operating system version of the alert entity.')]
    [System.String] $OsVersionColumn
}

class MSFT_MicrosoftGraphSecurityIpEntityMapping
{
    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the IP address of the alert entity.')]
    [System.String] $AddressColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the scope of the alert entity.')]
    [System.String] $ScopeColumn
}

class MSFT_MicrosoftGraphSecurityMailboxEntityMapping
{
    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the display name of the alert entity.')]
    [System.String] $DisplayNameColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the external directory object ID of the alert entity.')]
    [System.String] $ExternalDirectoryObjectIdColumn

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name of the detection query column that maps to the primary email address of the alert entity.')]
    [System.String] $PrimaryAddressColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the risk level of the alert entity.')]
    [System.String] $RiskLevelColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the user principal name (UPN) of the alert entity.')]
    [System.String] $UpnColumn
}

class MSFT_MicrosoftGraphSecurityMailClusterEntityMapping
{
    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the cluster group of the alert entity.')]
    [System.String] $ClusterGroupColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the cluster query end time of the alert entity.')]
    [System.String] $ClusterQueryEndTimeColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the cluster query start time of the alert entity.')]
    [System.String] $ClusterQueryStartTimeColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the cluster source identifier of the alert entity.')]
    [System.String] $ClusterSourceIdentifierColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the cluster source type of the alert entity.')]
    [System.String] $ClusterSourceTypeColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the message counts by delivery location of the alert entity.')]
    [System.String] $CountByDeliveryLocationColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the message counts by delivery status of the alert entity.')]
    [System.String] $CountByDeliveryStatusColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the message counts by protection status of the alert entity.')]
    [System.String] $CountByProtectionStatusColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the message counts by threat type of the alert entity.')]
    [System.String] $CountByThreatTypeColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the email cluster ID of the alert entity.')]
    [System.String] $EmailClusterIdColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the volume anomaly indicator of the alert entity.')]
    [System.String] $IsVolumeAnomalyColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the mail count of the alert entity.')]
    [System.String] $MailCountColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the network message IDs of the alert entity.')]
    [System.String] $NetworkMessageIdsColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the query of the alert entity.')]
    [System.String] $QueryColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the query time of the alert entity.')]
    [System.String] $QueryTimeColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the source of the alert entity.')]
    [System.String] $SourceColumn
}

class MSFT_MicrosoftGraphSecurityMailMessageEntityMapping
{
    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the antispam direction of the alert entity.')]
    [System.String] $AntispamDirectionColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to body fingerprint bin 1 of the alert entity.')]
    [System.String] $BodyFingerprintBin1Column

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to body fingerprint bin 2 of the alert entity.')]
    [System.String] $BodyFingerprintBin2Column

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to body fingerprint bin 3 of the alert entity.')]
    [System.String] $BodyFingerprintBin3Column

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to body fingerprint bin 4 of the alert entity.')]
    [System.String] $BodyFingerprintBin4Column

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to body fingerprint bin 5 of the alert entity.')]
    [System.String] $BodyFingerprintBin5Column

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the delivery action of the alert entity.')]
    [System.String] $DeliveryActionColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the delivery location of the alert entity.')]
    [System.String] $DeliveryLocationColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the internet message ID of the alert entity.')]
    [System.String] $InternetMessageIdColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the language of the alert entity.')]
    [System.String] $LanguageColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the network message ID of the alert entity.')]
    [System.String] $NetworkMessageIdColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the envelope sender of the alert entity.')]
    [System.String] $P1SenderColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the envelope sender display name of the alert entity.')]
    [System.String] $P1SenderDisplayNameColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the envelope sender domain of the alert entity.')]
    [System.String] $P1SenderDomainColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the header sender display name of the alert entity.')]
    [System.String] $P2SenderDisplayNameColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the header sender domain of the alert entity.')]
    [System.String] $P2SenderDomainColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the received date and time of the alert entity.')]
    [System.String] $ReceivedDateColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the recipient of the alert entity.')]
    [System.String] $RecipientColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the sender of the alert entity.')]
    [System.String] $SenderColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the sender IPv4 address of the alert entity.')]
    [System.String] $SenderIpv4Column

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the sender IPv6 address of the alert entity.')]
    [System.String] $SenderIpv6Column

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the subject of the alert entity.')]
    [System.String] $SubjectColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the threat detection methods of the alert entity.')]
    [System.String] $ThreatDetectionMethodsColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the threats of the alert entity.')]
    [System.String] $ThreatsColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the message URL of the alert entity.')]
    [System.String] $UrlsColumn
}

class MSFT_MicrosoftGraphSecurityOAuthApplicationEntityMapping
{
    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the name of the alert entity.')]
    [System.String] $NameColumn

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name of the detection query column that maps to the OAuth application ID of the alert entity.')]
    [System.String] $OAuthAppIdColumn
}

class MSFT_MicrosoftGraphSecurityProcessEntityMapping
{
    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the command line of the alert entity.')]
    [System.String] $CommandLineColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the creation time in UTC of the alert entity.')]
    [System.String] $CreatedDateTimeColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the elevation token of the alert entity.')]
    [System.String] $ElevationTokenColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the process ID of the alert entity.')]
    [System.String] $IdColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the SHA-1 hash of the alert entity.')]
    [System.String] $Sha1Column

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the SHA-256 hash of the alert entity.')]
    [System.String] $Sha256Column
}

class MSFT_MicrosoftGraphSecurityRegistryKeyEntityMapping
{
    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the registry hive.')]
    [System.String] $HiveColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the registry key path.')]
    [System.String] $KeyColumn
}

class MSFT_MicrosoftGraphSecurityRegistryValueEntityMapping
{
    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the registry key of the alert entity.')]
    [System.String] $KeyColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the registry value data of the alert entity.')]
    [System.String] $ValueColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the value name of the alert entity.')]
    [System.String] $ValueNameColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the registry value type of the alert entity.')]
    [System.String] $ValueTypeColumn
}

class MSFT_MicrosoftGraphSecuritySecurityGroupEntityMapping
{
    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the distinguished name of the alert entity.')]
    [System.String] $DistinguishedNameColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the object ID of the alert entity.')]
    [System.String] $ObjectIdColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the security identifier (SID) of the alert entity.')]
    [System.String] $SidColumn
}

class MSFT_MicrosoftGraphSecurityTeamsMessageEntityMapping
{
    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the message delivery action.')]
    [System.String] $DeliveryActionColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the message delivery location.')]
    [System.String] $DeliveryLocationColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the message identifier. One of the supported alternative identifiers.')]
    [System.String] $MessageIdColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the sender address.')]
    [System.String] $SenderFromAddressColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the message subject. One of the supported alternative identifiers.')]
    [System.String] $SubjectColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the Teams message source identifier. One of the supported alternative identifiers.')]
    [System.String] $TeamsMessageSourceIdColumn

    [DscProperty()]
    [System.ComponentModel.Description('Name of the detection query column that maps to the chat thread identifier. One of the supported alternative identifiers.')]
    [System.String] $ThreadIdColumn
}

class MSFT_MicrosoftGraphSecurityUrlEntityMapping
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name of the detection query column that maps to the URL address of the alert entity.')]
    [System.String] $AddressColumn
}

class MSFT_MicrosoftGraphSecurityMitreTactic
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The MITRE tactic identifier, for example, Exploit.')]
    [System.String] $Tactic

    [DscProperty()]
    [System.ComponentModel.Description('The techniques observed within this tactic.')]
    [MSFT_MicrosoftGraphSecurityMitreTechnique[]] $Techniques
}

class MSFT_MicrosoftGraphSecurityMitreTechnique
{
    [DscProperty()]
    [System.ComponentModel.Description('The MITRE ATT&CK subtechnique identifiers that are associated with this technique, for example, T1059.001.')]
    [System.String[]] $SubTechniques

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The MITRE ATT&CK technique identifier, for example, T1059.')]
    [System.String] $Technique
}

class MSFT_MicrosoftGraphSecurityAutomatedActionSet
{
    [DscProperty()]
    [System.ComponentModel.Description('File actions that allow files identified by file hash columns in the hunting-query results.')]
    [MSFT_MicrosoftGraphSecurityFileAction[]] $AllowFiles

    [DscProperty()]
    [System.ComponentModel.Description('File actions that block files identified by file hash columns in the hunting-query results.')]
    [MSFT_MicrosoftGraphSecurityFileAction[]] $BlockFiles

    [DscProperty()]
    [System.ComponentModel.Description('Device actions that collect investigation packages from devices identified in the hunting-query results.')]
    [MSFT_MicrosoftGraphSecurityDeviceAction[]] $CollectInvestigationPackages

    [DscProperty()]
    [System.ComponentModel.Description('Account actions that disable users identified by account SID columns in the hunting-query results.')]
    [MSFT_MicrosoftGraphSecurityAccountSidAction[]] $DisableUsers

    [DscProperty()]
    [System.ComponentModel.Description('Account actions that force password resets for users identified by account SID columns in the hunting-query results.')]
    [MSFT_MicrosoftGraphSecurityAccountSidAction[]] $ForceUserPasswordResets

    [DscProperty()]
    [System.ComponentModel.Description('Email actions that permanently delete messages identified in the hunting-query results.')]
    [MSFT_MicrosoftGraphSecurityEmailAction[]] $HardDeleteEmails

    [DscProperty()]
    [System.ComponentModel.Description('Device actions that initiate investigations on devices identified in the hunting-query results.')]
    [MSFT_MicrosoftGraphSecurityDeviceAction[]] $InitiateInvestigations

    [DscProperty()]
    [System.ComponentModel.Description('Device actions that isolate devices identified in the hunting-query results.')]
    [MSFT_MicrosoftGraphSecurityIsolateDeviceAction[]] $IsolateDevices

    [DscProperty()]
    [System.ComponentModel.Description('Account actions that mark users as compromised when they''re identified by Microsoft Entra object ID columns in the hunting-query results.')]
    [MSFT_MicrosoftGraphSecurityAccountObjectIdAction[]] $MarkUsersAsCompromised

    [DscProperty()]
    [System.ComponentModel.Description('Email actions that move messages identified in the hunting-query results to Deleted Items.')]
    [MSFT_MicrosoftGraphSecurityEmailAction[]] $MoveEmailsToDeletedItems

    [DscProperty()]
    [System.ComponentModel.Description('Email actions that move messages identified in the hunting-query results to the Inbox.')]
    [MSFT_MicrosoftGraphSecurityEmailAction[]] $MoveEmailsToInbox

    [DscProperty()]
    [System.ComponentModel.Description('Email actions that move messages identified in the hunting-query results to Junk Email.')]
    [MSFT_MicrosoftGraphSecurityEmailAction[]] $MoveEmailsToJunk

    [DscProperty()]
    [System.ComponentModel.Description('Device actions that restrict app execution on devices identified in the hunting-query results.')]
    [MSFT_MicrosoftGraphSecurityDeviceAction[]] $RestrictAppExecutions

    [DscProperty()]
    [System.ComponentModel.Description('Device actions that run antivirus scans on devices identified in the hunting-query results.')]
    [MSFT_MicrosoftGraphSecurityDeviceAction[]] $RunAntivirusScans

    [DscProperty()]
    [System.ComponentModel.Description('Email actions that soft-delete messages identified in the hunting-query results.')]
    [MSFT_MicrosoftGraphSecurityEmailAction[]] $SoftDeleteEmails

    [DscProperty()]
    [System.ComponentModel.Description('File actions that stop running files and quarantine them on devices identified in the hunting-query results.')]
    [MSFT_MicrosoftGraphSecurityStopAndQuarantineFileAction[]] $StopAndQuarantineFiles
}

class MSFT_MicrosoftGraphSecurityFileAction
{
    [DscProperty()]
    [System.ComponentModel.Description('Names of the device groups where the file action applies.')]
    [System.String[]] $DeviceGroupNames

    [DscProperty()]
    [System.ComponentModel.Description('Name of the hunting-query result column that contains the SHA-1 hash of the targeted file.')]
    [System.String] $Sha1Column

    [DscProperty()]
    [System.ComponentModel.Description('Name of the hunting-query result column that contains the SHA-256 hash of the targeted file.')]
    [System.String] $Sha256Column
}

class MSFT_MicrosoftGraphSecurityDeviceAction
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name of the hunting-query result column that contains the device ID for the targeted device.')]
    [System.String] $DeviceIdColumn
}

class MSFT_MicrosoftGraphSecurityAccountSidAction
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name of the hunting-query result column that contains the SID of the targeted account.')]
    [System.String] $AccountSidColumn
}

class MSFT_MicrosoftGraphSecurityEmailAction
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name of the hunting-query result column that contains the network message ID of the targeted email message.')]
    [System.String] $NetworkMessageIdColumn

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name of the hunting-query result column that contains the recipient of the targeted email message.')]
    [System.String] $RecipientColumn
}

class MSFT_MicrosoftGraphSecurityIsolateDeviceAction
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name of the hunting-query result column that contains the device ID for the targeted device.')]
    [System.String] $DeviceIdColumn

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Type of isolation to apply to the device. The possible values are: full, selective.')]
    [ValidateSet('full', 'selective')]
    [System.String] $IsolationType
}

class MSFT_MicrosoftGraphSecurityAccountObjectIdAction
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name of the hunting-query result column that contains the Microsoft Entra object ID of the targeted account.')]
    [System.String] $AccountObjectIdColumn
}

class MSFT_MicrosoftGraphSecurityStopAndQuarantineFileAction
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name of the hunting-query result column that contains the device ID for the device where the file was observed.')]
    [System.String] $DeviceIdColumn

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name of the hunting-query result column that contains the SHA-1 hash of the file to stop and quarantine.')]
    [System.String] $Sha1Column
}

class MSFT_MicrosoftGraphSecurityIncidentConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Settings that control custom grouping of alerts generated by the rule. Custom alert grouping is independent of automatic incident correlation.')]
    [MSFT_MicrosoftGraphSecurityAlertGroupingConfiguration] $AlertGroupingConfiguration

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether alerts generated by the rule are excluded from automatic incident correlation. This setting is independent of custom alert grouping. The default is false. On create, null or omission defaults to false. On update, null or omission leaves the existing value unchanged.')]
    [System.Nullable[System.Boolean]] $IsExcludedFromIncidentCorrelation
}

class MSFT_MicrosoftGraphSecurityAlertGroupingConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('The alert fields used to group alerts when matchingMethod is selected. This flagged enumeration allows multiple members to be selected simultaneously. The possible values are: none, displayName, severity.')]
    [ValidateSet('none', 'displayName', 'severity')]
    [System.String[]] $GroupByAlertFields

    [DscProperty()]
    [System.ComponentModel.Description('The names of custom fields used to group alerts when matchingMethod is selected.')]
    [System.String[]] $GroupByCustomFields

    [DscProperty()]
    [System.ComponentModel.Description('The entity types used to group alerts when matchingMethod is selected. This flagged enumeration allows multiple members to be selected simultaneously. The possible values are: none, url, user, file, machine, ip, process, mailbox, mailCluster, mailMessage, securityGroup, registryValue, cloudApplication, oAuthApplication, cloudLogonSession, azureResource, amazonResource, googleCloudResource, teamsMessage, iotDevice, dns, aiAgent.')]
    [ValidateSet('none', 'url', 'user', 'file', 'machine', 'ip', 'process', 'mailbox', 'mailCluster', 'mailMessage', 'securityGroup', 'registryValue', 'cloudApplication', 'oAuthApplication', 'cloudLogonSession', 'azureResource', 'amazonResource', 'googleCloudResource', 'teamsMessage', 'iotDevice', 'dns', 'aiAgent')]
    [System.String[]] $GroupByEntities

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether custom alert grouping is enabled. The default is false. This setting doesn''t affect automatic incident correlation.')]
    [System.Nullable[System.Boolean]] $IsEnabled

    [DscProperty()]
    [System.ComponentModel.Description('The period during which alerts are considered for custom grouping. The default is five hours (PT5H). When custom grouping is enabled, the duration must be from five minutes through seven days.')]
    [System.String] $LookbackDuration

    [DscProperty()]
    [System.ComponentModel.Description('The method used to match alerts for custom grouping. The possible values are: allEntities, ruleOnly, selected. The default is allEntities.')]
    [ValidateSet('allEntities', 'ruleOnly', 'selected')]
    [System.String] $MatchingMethod
}

class MSFT_MicrosoftGraphSecurityOrganizationalScope
{
    [DscProperty()]
    [System.ComponentModel.Description('List of device groups to which the custom detection rule applies.')]
    [System.String[]] $DeviceGroups
}

class MSFT_MicrosoftGraphSecurityQueryCondition
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Contents of the query.')]
    [System.String] $QueryText
}

class MSFT_MicrosoftGraphSecurityRuleSchedule
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The recurring time interval at which the rule runs (ISO 8601 duration, for example P1D for daily, PT1H for hourly).')]
    [System.String] $Frequency

    [DscProperty()]
    [System.ComponentModel.Description('The time window evaluated by each scheduled rule run, expressed as an ISO 8601 duration, for example PT4H for four hours. Events match this window based on either event time or ingestion time. The value must be at least frequency. When omitted, the service derives the default lookback from frequency. Not supported for near-real-time rules with a zero frequency.')]
    [System.String] $Lookback
}

class MSFT_MicrosoftGraphSecurityAlertCustomDetails
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The name of the custom detail.')]
    [System.String] $Name

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The name of the detection query column that supplies the corresponding custom detail.')]
    [System.String] $Value
}
