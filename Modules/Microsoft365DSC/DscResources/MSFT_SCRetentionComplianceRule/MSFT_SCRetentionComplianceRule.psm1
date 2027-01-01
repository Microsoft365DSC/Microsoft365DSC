using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class SCRetentionComplianceRule : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The Name parameter specifies the unique name of the retention rule.')]
    [System.String] $Name

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The Policy parameter specifies the policy to contain the rule.')]
    [System.String] $Policy

    [DscProperty()]
    [System.ComponentModel.Description('Specify if this rule should exist or not.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('The Comment parameter specifies an optional comment.')]
    [System.String] $Comment

    [DscProperty()]
    [System.ComponentModel.Description('The ExpirationDateOption parameter specifies whether the expiration date is calculated from the content creation date or last modification date. Valid values are: CreationAgeInDays and ModificationAgeInDays.')]
    [ValidateSet('CreationAgeInDays', 'ModificationAgeInDays')]
    [System.String] $ExpirationDateOption

    [DscProperty()]
    [System.ComponentModel.Description('The ExcludedItemClasses parameter specifies the types of messages to exclude from the rule. You can use this parameter only to exclude items from a hold policy, which excludes the specified item class from being held. Using this parameter won''t exclude items from deletion policies. Typically, you use this parameter to exclude voicemail messages, IM conversations, and other Skype for Business Online content from being held by a hold policy.')]
    [System.String[]] $ExcludedItemClasses

    [DscProperty()]
    [System.ComponentModel.Description('The ContentMatchQuery parameter specifies a content search filter.')]
    [System.String] $ContentMatchQuery

    [DscProperty()]
    [System.ComponentModel.Description('The RetentionComplianceAction parameter specifies the retention action for the rule. Valid values are: Delete, Keep and KeepAndDelete.')]
    [ValidateSet('Delete', 'Keep', 'KeepAndDelete')]
    [System.String] $RetentionComplianceAction

    [DscProperty()]
    [System.ComponentModel.Description('The RetentionDuration parameter specifies the hold duration for the retention rule. Valid values are: An integer - The hold duration in days, Unlimited - The content is held indefinitely.')]
    [System.String] $RetentionDuration

    [DscProperty()]
    [System.ComponentModel.Description('The RetentionDurationDisplayHint parameter specifies the units that are used to display the retention duration in the Security and Compliance Center. Valid values are: Days, Months or Years.')]
    [ValidateSet('Days', 'Months', 'Years')]
    [System.String] $RetentionDurationDisplayHint

    [DscProperty()]
    [System.ComponentModel.Description('The PublishComplianceTag parameter specifies the name of the retention label that the rule publishes. The service generates the name of such a rule.')]
    [System.String] $PublishComplianceTag

    [DscProperty()]
    [System.ComponentModel.Description('The ApplyComplianceTag parameter specifies the label that''s applied to email messages or documents by the rule (which affects how long the content is retained). A valid value for this parameter is the name of an existing label. You can''t use this parameter with the PublishComplianceTag parameter. You can''t use this parameter for Teams retention rules. The service generates the name of such a rule.')]
    [System.String] $ApplyComplianceTag

    [DscProperty()]
    [System.ComponentModel.Description('The ContentContainsSensitiveInformation parameter specifies a condition for the rule that''s based on a sensitive information type match in content. The rule is applied to content that contains the specified sensitive information type. You can use this parameter with the ApplyComplianceTag parameter. You can''t use this parameter for Teams retention rules.')]
    [MSFT_SCDLPSensitiveInformation[]] $ContentContainsSensitiveInformation

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the account to authenticate with.')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Entra ID tenant used for authentication. Format contoso.onmicrosoft.com')]
    [System.String] $TenantId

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

    [SCRetentionComplianceRule] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [SCRetentionComplianceRule]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Purview Retention Compliance Rule with Name {$($this.Name)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Name -ne $this.Name)
            {
                $null = $this.Connect('SecurityComplianceCenter')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullReturn = $this.GetBoundParameters()
                $nullReturn.Ensure = 'Absent'

                $RuleObject = Invoke-M365DSCCommand -ScriptBlock { Get-RetentionComplianceRule -Identity $this.Name -ErrorAction Stop } -SuppressNotFoundError

                if (($null -eq $RuleObject -or $RuleObject.Mode -eq 'PendingDeletion') -and -not [System.String]::IsNullOrEmpty($this.PublishComplianceTag))
                {
                    $RuleObject = Invoke-M365DSCCommand -ScriptBlock { Get-RetentionComplianceRule -Policy $this.Policy -ErrorAction Stop } -SuppressNotFoundError |
                        Where-Object -FilterScript { $_.Mode -ne 'PendingDeletion' -and ($_.PublishComplianceTag -split ',', 2)[-1] -eq $this.PublishComplianceTag } |
                            Select-Object -First 1
                }
                elseif (($null -eq $RuleObject -or $RuleObject.Mode -eq 'PendingDeletion') -and -not [System.String]::IsNullOrEmpty($this.ApplyComplianceTag))
                {
                    $applyTag = Invoke-M365DSCCommand -ScriptBlock { Get-ComplianceTag -Identity $this.ApplyComplianceTag -ErrorAction Stop } -SuppressNotFoundError
                    $RuleObject = Invoke-M365DSCCommand -ScriptBlock { Get-RetentionComplianceRule -Policy $this.Policy -ErrorAction Stop } -SuppressNotFoundError |
                        Where-Object -FilterScript { $null -ne $applyTag -and $_.Mode -ne 'PendingDeletion' -and $_.ApplyComplianceTag -eq "$($applyTag.Guid)" } |
                            Select-Object -First 1
                }

                if ($null -eq $RuleObject -or $RuleObject.Mode -eq 'PendingDeletion')
                {
                    Write-Verbose -Message "Could not find the Purview Retention Compliance Rule with Name {$($this.Name)}"
                    return $this.AsResult($nullReturn)
                }
            }
            else
            {
                $RuleObject = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Purview Retention Compliance Rule with Name {$($this.Name)}"
            $AssociatedPolicy = Invoke-M365DSCCommand -ScriptBlock { Get-RetentionCompliancePolicy -Identity $RuleObject.Policy -ErrorAction Stop }
            $PublishComplianceTagValue = $null
            if (-not [System.String]::IsNullOrEmpty($RuleObject.PublishComplianceTag))
            {
                $PublishComplianceTagValue = ($RuleObject.PublishComplianceTag -split ',', 2)[-1]
            }
            $ApplyComplianceTagValue = $null
            if (-not [System.String]::IsNullOrEmpty($RuleObject.ApplyComplianceTag))
            {
                $ApplyComplianceTagValue = (Invoke-M365DSCCommand -ScriptBlock { Get-ComplianceTag -Identity $RuleObject.ApplyComplianceTag -ErrorAction Stop }).Name
            }
            $RetentionComplianceActionValue = $null
            if (-not [System.String]::IsNullOrEmpty($ruleObject.RetentionComplianceAction))
            {
                $RetentionComplianceActionValue = $RuleObject.RetentionComplianceAction
            }
            $result = @{
                Name                         = $RuleObject.Name
                Comment                      = $RuleObject.Comment
                Policy                       = $AssociatedPolicy.Name
                RetentionDuration            = $RuleObject.RetentionDuration
                RetentionComplianceAction    = $RetentionComplianceActionValue
                RetentionDurationDisplayHint = $RuleObject.RetentionDurationDisplayHint
                ExpirationDateOption         = $RuleObject.ExpirationDateOption
                PublishComplianceTag         = $PublishComplianceTagValue
                ApplyComplianceTag           = $ApplyComplianceTagValue
                Ensure                       = 'Present'
            }
            if (-not $associatedPolicy.TeamsPolicy)
            {
                $result.Add('ExcludedItemClasses', $RuleObject.ExcludedItemClasses)
                $result.Add('ContentMatchQuery', $RuleObject.ContentMatchQuery)
                $result.Add('ContentContainsSensitiveInformation', (ConvertTo-M365DSCContainsSensitiveInformation -SensitiveInformation $RuleObject.ContentContainsSensitiveInformation).SensitiveInformation)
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

        Write-Verbose -Message "Setting configuration of the Purview Retention Compliance Rule with Name {$($this.Name)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $CurrentRule = $this.Get().ToHashtable()
        $unsupportedTeamsParameters = @(
            'ApplyComplianceTag'
            'ContentContainsSensitiveInformation'
            'ContentMatchQuery'
            'ExcludedItemClasses'
            'ExpirationDateOption'
            'PublishComplianceTag'
            'RetentionDurationDisplayHint'
        )

        if ($this.Ensure -eq 'Present' -and $CurrentRule.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Purview Retention Compliance Rule with Name {$($this.Name)}"
            $CreationParams = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
            if ($CreationParams.ContainsKey('ContentContainsSensitiveInformation'))
            {
                $CreationParams.ContentContainsSensitiveInformation = @(Convert-M365DSCDRGComplexTypeToHashtable -ComplexObject $this.ContentContainsSensitiveInformation)
            }

            Write-Verbose -Message 'Checking to see if the policy is a Teams based one.'
            $RuleObject = Get-RetentionComplianceRule -Identity $this.Name `
                -ErrorAction SilentlyContinue
            $AssociatedPolicy = Get-RetentionCompliancePolicy -Identity $this.Policy -ErrorAction Stop

            if (-not [System.String]::IsNullOrEmpty($this.PublishComplianceTag))
            {
                $CreationParams = @{
                    Policy               = $this.Policy
                    PublishComplianceTag = $this.PublishComplianceTag
                }
            }
            elseif (-not [System.String]::IsNullOrEmpty($this.ApplyComplianceTag))
            {
                $CreationParams.Remove('Name')
            }
            elseif ($AssociatedPolicy.TeamsPolicy)
            {
                Write-Verbose -Message 'The current policy is a Teams based one, removing invalid parameters for Creation.'
                foreach ($parameterName in $unsupportedTeamsParameters)
                {
                    $CreationParams.Remove($parameterName)
                }
            }

            Write-Verbose -Message "Creating new RetentionComplianceRule with values:`r`n$(Convert-M365DscHashtableToString -Hashtable $CreationParams)"
            try
            {
                New-RetentionComplianceRule @CreationParams -ErrorAction Stop
            }
            catch
            {
                if ($_.Exception.Message -notlike '*failed to be deployed*')
                {
                    throw
                }

                Write-Warning -Message "The creation succeeded, but the policy failed to be deployed. The service retries the deployment later. $($_.Exception.Message)"
            }
        }
        elseif ($this.Ensure -eq 'Present' -and $CurrentRule.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Purview Retention Compliance Rule with Name {$($this.Name)}"
            if (-not [System.String]::IsNullOrEmpty($this.PublishComplianceTag))
            {
                Write-Verbose -Message "The rule publishes the retention label {$($this.PublishComplianceTag)} and has no settings to update."
                return
            }

            $CreationParams = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
            $CreationParams.Remove('Name')
            $CreationParams.Add('Identity', $CurrentRule.Name)
            $CreationParams.Remove('Policy')
            if ($CreationParams.ContainsKey('ContentContainsSensitiveInformation'))
            {
                $CreationParams.ContentContainsSensitiveInformation = @(Convert-M365DSCDRGComplexTypeToHashtable -ComplexObject $this.ContentContainsSensitiveInformation)
            }
            if ([System.String]::IsNullOrEmpty($this.ContentMatchQuery))
            {
                $CreationParams.Remove('ContentMatchQuery') | Out-Null
            }

            Write-Verbose -Message 'Checking to see if the policy is a Teams based one.'
            $RuleObject = Get-RetentionComplianceRule -Identity $CurrentRule.Name `
                -ErrorAction SilentlyContinue
            $AssociatedPolicy = Get-RetentionCompliancePolicy $RuleObject.Policy

            if ($AssociatedPolicy.TeamsPolicy)
            {
                Write-Verbose -Message 'The current policy is a Teams based one, removing invalid parameters for Update.'

                foreach ($parameterName in $unsupportedTeamsParameters)
                {
                    $CreationParams.Remove($parameterName)
                }
            }

            Write-Verbose -Message "Updating RetentionComplianceRule with values:`r`n$(Convert-M365DscHashtableToString -Hashtable $CreationParams)"

            Invoke-M365DSCDeploymentCommand -ScriptBlock { Set-RetentionComplianceRule @CreationParams -ErrorAction Stop }
        }
        elseif ($this.Ensure -eq 'Absent' -and $CurrentRule.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Purview Retention Compliance Rule with Name {$($this.Name)}"
            # If the Rule exists and it shouldn't, simply remove it;
            try
            {
                Remove-RetentionComplianceRule -Identity $CurrentRule.Name -Confirm:$false -ErrorAction Stop
            }
            catch
            {
                if ($_.Exception.Message -notlike '*failed to be deployed*')
                {
                    throw
                }

                Write-Warning -Message "The removal succeeded, but the policy failed to be deployed. The service retries the deployment later. $($_.Exception.Message)"
            }

            Invoke-M365DSCDeploymentCommand -ScriptBlock { Remove-RetentionComplianceRule -Identity $CurrentRule.Name -ForceDeletion -Confirm:$false -ErrorAction Stop }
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
                @{ Type = 'RemoveWhen'; Properties = @('Name'); When = @{ Property = 'PublishComplianceTag'; NotNullOrEmpty = $true } }
                @{ Type = 'RemoveWhen'; Properties = @('Name'); When = @{ Property = 'ApplyComplianceTag'; NotNullOrEmpty = $true } }
            )
        }
    }

    [string] Export()
    {
        if ($this.RequiresPowerShellCore())
        {
            return [string] $this.InvokeInPowerShellCore('Export')
        }

        $ConnectionMode = $this.Connect('SecurityComplianceCenter')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        try
        {
            [array]$policies = @(Get-RetentionCompliancePolicy -ErrorAction Stop | Where-Object -FilterScript { $_.Mode -ne 'PendingDeletion' })

            $j = 1
            $dscContent = [System.Text.StringBuilder]::new()
            if ($policies.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }
            foreach ($policy in $policies)
            {
                [array]$rules = @(Get-RetentionComplianceRule -Policy $policy.Name | Where-Object -FilterScript { $_.Mode -ne 'PendingDeletion' })
                Write-M365DSCHost -Message "    Policy [$j/$($policies.Length)] $($policy.Name)"
                $i = 1

                foreach ($rule in $rules)
                {
                    Write-M365DSCHost -Message "        |---[$i/$($rules.Length)] $($rule.Name)" -DeferWrite

                    $this.ExportedInstance = $rule
                    $Results = $this.GetForExport(@{ Name = $rule.Name; Policy = $rule.Policy })

                    if ($null -ne $Results)
                    {
                        if ([System.String]::IsNullOrEmpty($Results.ExpirationDateOption))
                        {
                            $Results.Remove('ExpirationDateOption') | Out-Null
                        }
                        if ([System.String]::IsNullOrEmpty($Results.PublishComplianceTag))
                        {
                            $Results.Remove('PublishComplianceTag') | Out-Null
                        }
                        else
                        {
                            foreach ($property in @('Comment', 'ContentMatchQuery', 'ExcludedItemClasses', 'RetentionComplianceAction', 'RetentionDuration', 'RetentionDurationDisplayHint'))
                            {
                                $Results.Remove($property) | Out-Null
                            }
                        }
                        if ([System.String]::IsNullOrEmpty($Results.ApplyComplianceTag))
                        {
                            $Results.Remove('ApplyComplianceTag') | Out-Null
                        }
                        else
                        {
                            foreach ($property in @('Comment', 'ExcludedItemClasses', 'RetentionDuration', 'RetentionDurationDisplayHint'))
                            {
                                $Results.Remove($property) | Out-Null
                            }
                        }
                    }
                    $complexProperties = $this.ConvertComplexProperties($Results, @('ContentContainsSensitiveInformation'))
                    $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                        -ConnectionMode $ConnectionMode `
                        -ModulePath $this.GetModulePath() `
                        -Results $Results `
                        -Credential $this.Credential `
                        -NoEscape $complexProperties `
                        -RawResults $this.RawExportResults
                    [void]$dscContent.Append($currentDSCBlock)
                    Save-M365DSCPartialExport -Content $currentDSCBlock `
                        -FileName $Global:PartialExportFileName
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

class MSFT_SCDLPSensitiveInformation
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name of the Sensitive Information Content')]
    [System.String] $name

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Sensitive Information Content')]
    [System.String] $id

    [DscProperty()]
    [System.ComponentModel.Description('Maximum Confidence level value for the Sensitive Information')]
    [System.String] $maxconfidence

    [DscProperty()]
    [System.ComponentModel.Description('Minimum Confidence level value for the Sensitive Information')]
    [System.String] $minconfidence

    [DscProperty()]
    [System.ComponentModel.Description('Type of Classifier value for the Sensitive Information')]
    [System.String] $classifiertype

    [DscProperty()]
    [System.ComponentModel.Description('Minimum Count value for the Sensitive Information')]
    [System.String] $mincount

    [DscProperty()]
    [System.ComponentModel.Description('Maximum Count value for the Sensitive Information')]
    [System.String] $maxcount
}
