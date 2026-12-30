using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADFilteringPolicyRule : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Name of the rule.')]
    [System.String] $Name

    [DscProperty(Key)]
    [System.ComponentModel.Description('Name of the associated policy.')]
    [System.String] $Policy

    [DscProperty()]
    [System.ComponentModel.Description('Unique Id for the rule.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('Type of rule.')]
    [System.String] $RuleType

    [DscProperty()]
    [System.ComponentModel.Description('List of associated destinations with the rule.')]
    [MSFT_AADFilteringPolicyRuleDestination[]] $Destinations

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the instance exists, absent ensures it is removed.')]
    [ValidateSet('Absent', 'Present')]
    [System.String] $Ensure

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

    [AADFilteringPolicyRule] Get()
    {
        $instance = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADFilteringPolicyRule]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Entra ID Filtering Policy Rule with Id {$($this.Id)}, Name {$($this.Name)} and Policy {$($this.Policy)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Id -ne $this.Id)
            {
                $null = $this.Connect('MicrosoftGraph')

                #Ensure the proper dependencies are installed in the current environment.
                Confirm-M365DSCDependencies

                #region Telemetry
                $this.AddTelemetry('Get')
                #endregion

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $policyInstance = Get-MgBetaNetworkAccessFilteringPolicy -All | Where-Object -Filter { $_.Name -eq $this.Policy }
                if ($null -ne $policyInstance)
                {
                    Write-Verbose -Message "Found existing Policy {$($this.Policy)}"

                    $instance = $null
                    if (-not [System.String]::IsNullOrEmpty($this.Id))
                    {
                        Write-Verbose -Message "Retrieving Filtering Policy Rule by Id {$($this.Id)}"
                        $instance = Get-MgBetaNetworkAccessFilteringPolicyRule -FilteringPolicyId $policyInstance.Id `
                            -PolicyRuleId $this.Id -ErrorAction SilentlyContinue
                    }
                    if ($null -eq $instance)
                    {
                        Write-Verbose -Message "Retrieving Filtering Policy Rule by Name {$($this.Name)}"
                        $instance = Get-MgBetaNetworkAccessFilteringPolicyRule -FilteringPolicyId $policyInstance.Id -All | Where-Object -FilterScript { $_.Name -eq $this.Name }
                    }
                }
                if ($null -eq $instance)
                {
                    Write-Verbose -Message "Could not find the Entra ID Filtering Policy Rule with Id {$($this.Id)}, Name {$($this.Name)} and Policy {$($this.Policy)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $instance = $this.ExportedInstance
            }

            $DestinationsValue = @()
            foreach ($destination in $instance.destinations)
            {
                if ($instance.ruleType -eq 'fqdn')
                {
                    $DestinationsValue += @{
                        value = $destination.value
                    }
                }
                elseif ($instance.ruleType -eq 'webCategory')
                {
                    $DestinationsValue += @{
                        name = $destination.name
                    }
                }
            }

            Write-Verbose -Message "Found the Entra ID Filtering Policy Rule with Name {$($this.Name)} and Policy {$($this.Policy)}"
            $results = @{
                Name         = $instance.Name
                Policy       = $this.Policy
                Id           = $instance.Id
                RuleType     = $instance.ruleType
                Destinations = $DestinationsValue
                Ensure       = 'Present'
            }
            return $this.AsResult($results)
        }
        catch
        {
            $this.LogError($_, 'Error retrieving data:')

            throw
        }
    }

    [void] Set()
    {
        $instanceParams = $null
        if ($this.RequiresPowerShellCore())
        {
            $null = $this.InvokeInPowerShellCore('Set')
            return
        }

        Write-Verbose -Message "Setting configuration of the Entra ID Filtering Policy Rule with Id {$($this.Id)}, Name {$($this.Name)} and Policy {$($this.Policy)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()
        $policyInstance = Get-MgBetaNetworkAccessFilteringPolicy -All | Where-Object -Filter { $_.Name -eq $this.Policy }

        if ($this.RuleType -eq 'webCategory')
        {
            $instanceParams = @{
                '@odata.type' = '#microsoft.graph.networkaccess.webCategoryFilteringRule'
                name          = $this.Name
                ruleType      = $this.RuleType
                destinations  = @()
            }

            foreach ($destination in $this.Destinations)
            {
                $instanceParams.destinations += @{
                    '@odata.type' = '#microsoft.graph.networkaccess.webCategory'
                    name          = $destination.name
                }
            }
        }
        elseif ($this.RuleType -eq 'fqdn')
        {
            $instanceParams = @{
                '@odata.type' = '#microsoft.graph.networkaccess.fqdnFilteringRule'
                name          = $this.Name
                ruleType      = $this.RuleType
                destinations  = @()
            }

            foreach ($destination in $this.Destinations)
            {
                $instanceParams.destinations += @{
                    '@odata.type' = '#microsoft.graph.networkaccess.fqdn'
                    value         = $destination.value
                }
            }
        }

        # CREATE
        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Entra ID Filtering Policy Rule with Name {$($this.Name)} and Policy {$($this.Policy)}"
            Write-Verbose -Message "Creating new Filtering Policy Rule {$($this.Name)} with:`r`n$(ConvertTo-Json $instanceParams -Depth 10)"
            New-MgBetaNetworkAccessFilteringPolicyRule -FilteringPolicyId $policyInstance.Id `
                -BodyParameter $instanceParams
        }
        # UPDATE
        elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Entra ID Filtering Policy Rule with Name {$($this.Name)} and Policy {$($this.Policy)}"
            $instanceParams.Remove('ruleType') | Out-Null
            Write-Verbose -Message "Updating Filtering Policy Rule {$($this.Name)} with:`r`n$(ConvertTo-Json $instanceParams -Depth 10)"
            Update-MgBetaNetworkAccessFilteringPolicyRule -FilteringPolicyId $policyInstance.Id `
                -PolicyRuleId $currentInstance.Id `
                -BodyParameter $instanceParams
        }
        # REMOVE
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Entra ID Filtering Policy Rule with Name {$($this.Name)} and Policy {$($this.Policy)}"
            Remove-MgBetaNetworkAccessFilteringPolicyRule -FilteringPolicyId $policyInstance.Id `
                -PolicyRuleId $currentInstance.Id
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
            [array]$policies = Get-MgBetaNetworkAccessFilteringPolicy -All -Filter $this.Filter -ExpandProperty 'policyRules' -ErrorAction Stop

            $i = 1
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
                Write-M365DSCHost -Message "    |---[$i/$($policies.Count)] $($policy.Name)" -DeferWrite
                [array]$rules = $this.ResolveExpandedNavigation($policy, 'PolicyRules')
                if ($null -eq $rules)
                {
                    [array]$rules = Get-MgBetaNetworkAccessFilteringPolicyRule -FilteringPolicyId $policy.Id -All `
                        -ErrorAction SilentlyContinue
                }
                if ($rules.Length -eq 0)
                {
                    Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
                }
                else
                {
                    Write-M365DSCHost -Message "`r`n" -DeferWrite
                }
                $j = 1
                foreach ($rule in $rules)
                {
                    Write-M365DSCHost -Message "        |---[$j/$($rules.Count)] $($rule.Name)" -DeferWrite
                    $params = @{
                        Name   = $rule.Name
                        Policy = $policy.Name
                        Id     = $rule.Id
                    }

                    $this.ExportedInstance = $rule
                    $Results = $this.GetForExport($Params)

                    $complexProperties = $this.ConvertComplexProperties($Results)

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
                    $j++
                    Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
                }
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

class MSFT_AADFilteringPolicyRuleDestination
{
    [DscProperty()]
    [System.ComponentModel.Description('Name of the destination.')]
    [System.String] $name

    [DscProperty()]
    [System.ComponentModel.Description('FQDN value for the destination.')]
    [System.String] $value
}
