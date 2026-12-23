using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADNetworkAccessThreatIntelligencePolicy : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The display name of the threat intelligence policy.')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for the threat intelligence policy.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('A description of the threat intelligence policy.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('The collection of rules that define how the threat intelligence policy is applied.')]
    [MSFT_MicrosoftGraphNetworkAccessThreatIntelligenceRule[]] $PolicyRules

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the policy should exist.')]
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

    [AADNetworkAccessThreatIntelligencePolicy] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADNetworkAccessThreatIntelligencePolicy]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of Entra ID Network Access Threat Intelligence Policy {$($this.Name)}"

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            Confirm-M365DSCDependencies

            $this.AddTelemetry('Get')

            $nullResult = $this.GetBoundParameters()
            $nullResult.Ensure = 'Absent'

            if (-not $this.ExportedInstance -or $this.ExportedInstance.Name -ne $this.Name)
            {
                $getValue = $null
                if (-not [System.String]::IsNullOrEmpty($this.Id))
                {
                    $getValue = Get-MgBetaNetworkAccessThreatIntelligencePolicy -ThreatIntelligencePolicyId $this.Id `
                        -ExpandProperty 'policyRules' `
                        -ErrorAction SilentlyContinue
                }

                if ($null -eq $getValue)
                {
                    $getValue = Get-MgBetaNetworkAccessThreatIntelligencePolicy -All -ExpandProperty 'policyRules' -ErrorAction Stop |
                        Where-Object -Property Name -EQ $this.Name
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            if ($null -eq $getValue)
            {
                Write-Verbose -Message "No Entra ID Network Access Threat Intelligence Policy with Name {$($this.Name)} was found"
                return $this.AsResult($nullResult)
            }

            Write-Verbose -Message "Found Entra ID Network Access Threat Intelligence Policy with Name {$($this.Name)}"

            $complexPolicyRules = @()
            # Global Secure Access adds a default rule with the reserved priority 65000 and rejects its removal.
            $currentPolicyRules = $getValue.policyRules | Where-Object -Property priority -NE 65000
            foreach ($currentPolicyRule in $currentPolicyRules)
            {
                $complexDestinations = @()
                foreach ($currentDestination in $currentPolicyRule.matchingConditions.destinations)
                {
                    $complexDestinations += @{
                        odataType = $currentDestination.'@odata.type'
                        Values    = $currentDestination.values
                    }
                }

                $complexPolicyRules += @{
                    Name               = $currentPolicyRule.name
                    Description        = $currentPolicyRule.description
                    Priority           = $currentPolicyRule.priority
                    Action             = $currentPolicyRule.action
                    Settings           = @{
                        Status = $currentPolicyRule.settings.status
                    }
                    MatchingConditions = @{
                        Destinations = $complexDestinations
                    }
                }
            }

            $result = @{
                Name        = $getValue.Name
                Id          = $getValue.Id
                Description = $getValue.Description
                PolicyRules = $complexPolicyRules
                Ensure      = 'Present'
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

        Write-Verbose -Message "Setting configuration of Entra ID Network Access Threat Intelligence Policy {$($this.Name)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            $currentInstance = $this.Get().ToHashtable()

            $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

            $boundParameters = Rename-M365DSCCimInstanceParameter -Properties $boundParameters
            $boundParameters.Remove('Id') | Out-Null
            $desiredPolicyRules = $boundParameters.policyRules
            $boundParameters.Remove('PolicyRules') | Out-Null
            $policyId = $currentInstance.Id

            if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating new Entra ID Network Access Threat Intelligence Policy {$($this.Name)}"

                $boundParameters.Add('settings', @{ defaultAction = 'allow' })

                $policyId = (New-MgBetaNetworkAccessThreatIntelligencePolicy -BodyParameter $boundParameters).Id
            }
            elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Updating Entra ID Network Access Threat Intelligence Policy {$($this.Name)}"

                Update-MgBetaNetworkAccessThreatIntelligencePolicy -ThreatIntelligencePolicyId $policyId -BodyParameter $boundParameters | Out-Null
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing Entra ID Network Access Threat Intelligence Policy {$($this.Name)}"

                Remove-MgBetaNetworkAccessThreatIntelligencePolicy -ThreatIntelligencePolicyId $policyId | Out-Null
            }

            if ($this.Ensure -eq 'Present' -and $null -ne $desiredPolicyRules)
            {
                $currentPolicyRules = Get-MgBetaNetworkAccessThreatIntelligencePolicyRule -ThreatIntelligencePolicyId $policyId -All | Where-Object -Property priority -NE 65000

                # A priority must be free before another rule can take it.
                $remainingPolicyRules = @()
                foreach ($currentPolicyRule in $currentPolicyRules)
                {
                    $desiredPolicyRule = $desiredPolicyRules | Where-Object -FilterScript {
                        $_.name -eq $currentPolicyRule.name -and $_.priority -eq $currentPolicyRule.priority
                    }
                    if ($null -eq $desiredPolicyRule)
                    {
                        Write-Verbose -Message "Removing rule {$($currentPolicyRule.name)} from policy {$($this.Name)}"
                        Remove-MgBetaNetworkAccessThreatIntelligencePolicyRule -ThreatIntelligencePolicyId $policyId -PolicyRuleId $currentPolicyRule.id | Out-Null
                    }
                    else
                    {
                        $remainingPolicyRules += $currentPolicyRule
                    }
                }

                foreach ($policyRule in $desiredPolicyRules)
                {
                    $policyRule.'@odata.type' = '#microsoft.graph.networkaccess.threatIntelligenceRule'
                    $policyRule.matchingConditions.severity = 'high'

                    $remainingPolicyRule = $remainingPolicyRules | Where-Object -Property name -EQ $policyRule.name
                    if ($null -eq $remainingPolicyRule)
                    {
                        Write-Verbose -Message "Creating rule {$($policyRule.name)} in policy {$($this.Name)}"
                        New-MgBetaNetworkAccessThreatIntelligencePolicyRule -ThreatIntelligencePolicyId $policyId -BodyParameter $policyRule | Out-Null
                    }
                    else
                    {
                        Write-Verbose -Message "Updating rule {$($policyRule.name)} in policy {$($this.Name)}"
                        Update-MgBetaNetworkAccessThreatIntelligencePolicyRule -ThreatIntelligencePolicyId $policyId -PolicyRuleId $remainingPolicyRule.id -BodyParameter $policyRule | Out-Null
                    }
                }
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
            [array] $exportedInstances = Get-MgBetaNetworkAccessThreatIntelligencePolicy -All `
                -Filter $this.Filter `
                -ExpandProperty 'policyRules' `
                -ErrorAction Stop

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

            foreach ($exportedInstance in $exportedInstances)
            {
                if ($null -ne $Global:M365DSCExportResourceInstancesCount)
                {
                    $Global:M365DSCExportResourceInstancesCount++
                }

                Write-M365DSCHost -Message "    |---[$i/$($exportedInstances.Count)] $($exportedInstance.Name)" -DeferWrite

                $Params = @{
                    Name = $exportedInstance.Name
                    Id   = $exportedInstance.Id
                }

                $this.ExportedInstance = $exportedInstance
                $Results = $this.GetForExport($Params)

                if ($null -ne $Results.PolicyRules)
                {
                    $complexMapping = @(
                        @{
                            Name            = 'PolicyRules'
                            CimInstanceName = 'MicrosoftGraphNetworkAccessThreatIntelligenceRule'
                            IsRequired      = $false
                        }
                        @{
                            Name            = 'Settings'
                            CimInstanceName = 'MicrosoftGraphNetworkAccessThreatIntelligenceRuleSettings'
                            IsRequired      = $false
                        }
                        @{
                            Name            = 'MatchingConditions'
                            CimInstanceName = 'MicrosoftGraphNetworkAccessThreatIntelligenceMatchingConditions'
                            IsRequired      = $false
                        }
                        @{
                            Name            = 'Destinations'
                            CimInstanceName = 'MicrosoftGraphNetworkAccessThreatIntelligenceDestination'
                            IsRequired      = $false
                        }
                    )
                    $complexTypeStringResult = Get-M365DSCDRGComplexTypeToString `
                        -ComplexObject $Results.PolicyRules `
                        -CIMInstanceName 'MicrosoftGraphNetworkAccessThreatIntelligenceRule' `
                        -ComplexTypeMapping $complexMapping

                    if (-not [System.String]::IsNullOrWhiteSpace($complexTypeStringResult))
                    {
                        $Results.PolicyRules = $complexTypeStringResult
                    }
                    else
                    {
                        $Results.Remove('PolicyRules') | Out-Null
                    }
                }

                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential `
                    -NoEscape @('PolicyRules')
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
}

class MSFT_MicrosoftGraphNetworkAccessThreatIntelligenceRuleSettings
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The operational status of the threat intelligence rule that determines whether it is enforced. The possible values are: enabled (rule is active and enforced), disabled (rule is inactive).')]
    [ValidateSet('enabled', 'disabled')]
    [System.String] $Status
}

class MSFT_MicrosoftGraphNetworkAccessThreatIntelligenceDestination
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The type of the entity.')]
    [ValidateSet('#microsoft.graph.networkaccess.threatIntelligenceFqdnDestination')]
    [System.String] $odataType

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('A collection of fully qualified domain names (FQDNs) associated with potential security threats.')]
    [System.String[]] $Values
}

class MSFT_MicrosoftGraphNetworkAccessThreatIntelligenceMatchingConditions
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('A collection of destinations that are considered potential threats for network access evaluation.')]
    [MSFT_MicrosoftGraphNetworkAccessThreatIntelligenceDestination[]] $Destinations
}

class MSFT_MicrosoftGraphNetworkAccessThreatIntelligenceRule
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The display name of the threat intelligence rule.')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('A description of the threat intelligence rule.')]
    [System.String] $Description

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The priority of the rule which determines the order of rule evaluation. Lower values indicate higher priority.')]
    [System.Nullable[System.Int64]] $Priority

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The action to take when network traffic matches this rule''s conditions. The possible values are: allow, block.')]
    [ValidateSet('allow', 'block')]
    [System.String] $Action

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Settings that define how the threat intelligence rule operates and is enforced.')]
    [MSFT_MicrosoftGraphNetworkAccessThreatIntelligenceRuleSettings] $Settings

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Conditions that define what network traffic should be evaluated by this rule.')]
    [MSFT_MicrosoftGraphNetworkAccessThreatIntelligenceMatchingConditions] $MatchingConditions
}
