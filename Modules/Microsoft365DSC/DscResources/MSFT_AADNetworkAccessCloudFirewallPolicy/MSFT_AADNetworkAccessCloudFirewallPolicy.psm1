using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADNetworkAccessCloudFirewallPolicy : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('A unique display name for the policy. Required.')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('A unique identifier for the policy. Key. Not nullable. Read-only.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('A description of the policy. Optional.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('Configuration settings for the cloud firewall policy, including the default action. Required.')]
    [MSFT_MicrosoftGraphNetworkAccessCloudFirewallPolicySettings] $Settings

    [DscProperty()]
    [System.ComponentModel.Description('The rules that define specific firewall behaviors within this policy.')]
    [MSFT_MicrosoftGraphNetworkAccessCloudFirewallRule[]] $PolicyRules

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

    [AADNetworkAccessCloudFirewallPolicy] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADNetworkAccessCloudFirewallPolicy]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of Entra ID Network Access Cloud Firewall Policy {$($this.Name)}"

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
                    $getValue = Get-MgBetaNetworkAccessCloudFirewallPolicy -CloudFirewallPolicyId $this.Id `
                        -ExpandProperty 'policyRules' `
                        -ErrorAction SilentlyContinue
                }

                if ($null -eq $getValue)
                {
                    $getValue = Get-MgBetaNetworkAccessCloudFirewallPolicy -All -ExpandProperty 'policyRules' -ErrorAction Stop |
                        Where-Object -Property Name -EQ $this.Name
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            if ($null -eq $getValue)
            {
                Write-Verbose -Message "No Entra ID Network Access Cloud Firewall Policy with Name {$($this.Name)} was found"
                return $this.AsResult($nullResult)
            }

            Write-Verbose -Message "Found Entra ID Network Access Cloud Firewall Policy with Name {$($this.Name)}"

            $complexPolicyRules = @()
            foreach ($currentPolicyRule in $getValue.policyRules)
            {
                $complexSourceAddresses = @()
                foreach ($currentAddress in $currentPolicyRule.matchingConditions.sources.addresses)
                {
                    $complexSourceAddresses += @{
                        odataType = $currentAddress.'@odata.type'
                        Values    = $currentAddress.values
                    }
                }

                $complexDestinationAddresses = @()
                foreach ($currentAddress in $currentPolicyRule.matchingConditions.destinations.addresses)
                {
                    $complexDestinationAddresses += @{
                        odataType = $currentAddress.'@odata.type'
                        Values    = $currentAddress.values
                    }
                }

                $complexProtocols = @()
                if (-not [System.String]::IsNullOrEmpty($currentPolicyRule.matchingConditions.destinations.protocols))
                {
                    $complexProtocols = $currentPolicyRule.matchingConditions.destinations.protocols.Split(',')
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
                        Sources      = @{
                            Addresses = $complexSourceAddresses
                            Ports     = $currentPolicyRule.matchingConditions.sources.ports
                        }
                        Destinations = @{
                            Addresses = $complexDestinationAddresses
                            Ports     = $currentPolicyRule.matchingConditions.destinations.ports
                            Protocols = $complexProtocols
                        }
                    }
                }
            }

            $result = @{
                Name        = $getValue.Name
                Id          = $getValue.Id
                Description = $getValue.Description
                Settings    = @{
                    DefaultAction = $getValue.settings.defaultAction
                }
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

        Write-Verbose -Message "Setting configuration of Entra ID Network Access Cloud Firewall Policy {$($this.Name)}"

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
                Write-Verbose -Message "Creating new Entra ID Network Access Cloud Firewall Policy {$($this.Name)}"

                $policyId = (New-MgBetaNetworkAccessCloudFirewallPolicy -BodyParameter $boundParameters).Id
            }
            elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Updating Entra ID Network Access Cloud Firewall Policy {$($this.Name)}"

                Update-MgBetaNetworkAccessCloudFirewallPolicy -CloudFirewallPolicyId $policyId -BodyParameter $boundParameters | Out-Null
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing Entra ID Network Access Cloud Firewall Policy {$($this.Name)}"

                Remove-MgBetaNetworkAccessCloudFirewallPolicy -CloudFirewallPolicyId $policyId | Out-Null
            }

            if ($this.Ensure -eq 'Present' -and $null -ne $desiredPolicyRules)
            {
                $currentPolicyRules = Get-MgBetaNetworkAccessCloudFirewallPolicyRule -CloudFirewallPolicyId $policyId -All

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
                        Remove-MgBetaNetworkAccessCloudFirewallPolicyRule -CloudFirewallPolicyId $policyId -PolicyRuleId $currentPolicyRule.id | Out-Null
                    }
                    else
                    {
                        $remainingPolicyRules += $currentPolicyRule
                    }
                }

                foreach ($policyRule in $desiredPolicyRules)
                {
                    $policyRule.'@odata.type' = '#microsoft.graph.networkaccess.cloudFirewallRule'
                    if ($null -ne $policyRule.matchingConditions.destinations.protocols)
                    {
                        $policyRule.matchingConditions.destinations.protocols = $policyRule.matchingConditions.destinations.protocols -join ','
                    }

                    $remainingPolicyRule = $remainingPolicyRules | Where-Object -Property name -EQ $policyRule.name
                    if ($null -eq $remainingPolicyRule)
                    {
                        Write-Verbose -Message "Creating rule {$($policyRule.name)} in policy {$($this.Name)}"
                        New-MgBetaNetworkAccessCloudFirewallPolicyRule -CloudFirewallPolicyId $policyId -BodyParameter $policyRule | Out-Null
                    }
                    else
                    {
                        Write-Verbose -Message "Updating rule {$($policyRule.name)} in policy {$($this.Name)}"
                        Update-MgBetaNetworkAccessCloudFirewallPolicyRule -CloudFirewallPolicyId $policyId -PolicyRuleId $remainingPolicyRule.id -BodyParameter $policyRule | Out-Null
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
            [array] $exportedInstances = Get-MgBetaNetworkAccessCloudFirewallPolicy -All `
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

                if ($null -ne $Results.Settings)
                {
                    $complexTypeStringResult = Get-M365DSCDRGComplexTypeToString `
                        -ComplexObject $Results.Settings `
                        -CIMInstanceName 'MicrosoftGraphNetworkAccessCloudFirewallPolicySettings'

                    if (-not [System.String]::IsNullOrWhiteSpace($complexTypeStringResult))
                    {
                        $Results.Settings = $complexTypeStringResult
                    }
                    else
                    {
                        $Results.Remove('Settings') | Out-Null
                    }
                }

                if ($null -ne $Results.PolicyRules)
                {
                    $complexMapping = @(
                        @{
                            Name            = 'PolicyRules'
                            CimInstanceName = 'MicrosoftGraphNetworkAccessCloudFirewallRule'
                            IsRequired      = $false
                        }
                        @{
                            Name            = 'Settings'
                            CimInstanceName = 'MicrosoftGraphNetworkAccessCloudFirewallRuleSettings'
                            IsRequired      = $false
                        }
                        @{
                            Name            = 'MatchingConditions'
                            CimInstanceName = 'MicrosoftGraphNetworkAccessCloudFirewallMatchingConditions'
                            IsRequired      = $false
                        }
                        @{
                            Name            = 'Sources'
                            CimInstanceName = 'MicrosoftGraphNetworkAccessCloudFirewallSourceMatching'
                            IsRequired      = $false
                        }
                        @{
                            Name            = 'Destinations'
                            CimInstanceName = 'MicrosoftGraphNetworkAccessCloudFirewallDestinationMatching'
                            IsRequired      = $false
                        }
                        @{
                            Name            = 'Addresses'
                            CimInstanceName = 'MicrosoftGraphNetworkAccessCloudFirewallAddress'
                            IsRequired      = $false
                        }
                    )
                    $complexTypeStringResult = Get-M365DSCDRGComplexTypeToString `
                        -ComplexObject $Results.PolicyRules `
                        -CIMInstanceName 'MicrosoftGraphNetworkAccessCloudFirewallRule' `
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
                    -NoEscape @('Settings', 'PolicyRules')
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

class MSFT_MicrosoftGraphNetworkAccessCloudFirewallPolicySettings
{
    [DscProperty()]
    [System.ComponentModel.Description('The default action applied when no matching rules are found. The possible values are: allow, block. Only allow is currently supported. Required.')]
    [ValidateSet('allow', 'block')]
    [System.String] $DefaultAction
}

class MSFT_MicrosoftGraphNetworkAccessCloudFirewallRuleSettings
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The status of the rule. The possible values are: enabled, disabled.')]
    [ValidateSet('enabled', 'disabled')]
    [System.String] $Status
}

class MSFT_MicrosoftGraphNetworkAccessCloudFirewallAddress
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The type of the entity.')]
    [ValidateSet('#microsoft.graph.networkaccess.cloudFirewallSourceIpAddress', '#microsoft.graph.networkaccess.cloudFirewallDestinationIpAddress', '#microsoft.graph.networkaccess.cloudFirewallDestinationFqdnAddress')]
    [System.String] $odataType

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('A collection of IP addresses. Supports IPv4, IPv6, CIDR notation (for example, 192.168.0.0/16), and IP ranges (for example, 172.16.0.0-172.16.255.255). For #microsoft.graph.networkaccess.cloudFirewallDestinationFqdnAddress, a collection of FQDNs for destination address matching (for example, example.com, api.contoso.com). The collection must not be empty. Required.')]
    [System.String[]] $Values
}

class MSFT_MicrosoftGraphNetworkAccessCloudFirewallSourceMatching
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The source addresses to match. An empty collection means don''t filter by source addresses (match all). Required.')]
    [MSFT_MicrosoftGraphNetworkAccessCloudFirewallAddress[]] $Addresses

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The source ports to match, for example, 80, 443, 1024-2048. An empty collection means don''t filter by source ports (match all). Required.')]
    [System.String[]] $Ports
}

class MSFT_MicrosoftGraphNetworkAccessCloudFirewallDestinationMatching
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The destination addresses to match. An empty collection means don''t filter by destination addresses (match all). Required.')]
    [MSFT_MicrosoftGraphNetworkAccessCloudFirewallAddress[]] $Addresses

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The destination ports to match, for example, 80, 443, 1024-2048. An empty collection means don''t filter by destination ports (match all). Required.')]
    [System.String[]] $Ports

    [DscProperty()]
    [System.ComponentModel.Description('The network protocols to match. This is a flagged enumeration that allows multiple values to be selected simultaneously, for example, tcp, udp. An empty collection means don''t filter by protocol (match all). The possible values are: tcp, udp. Required.')]
    [ValidateSet('tcp', 'udp')]
    [System.String[]] $Protocols
}

class MSFT_MicrosoftGraphNetworkAccessCloudFirewallMatchingConditions
{
    [DscProperty()]
    [System.ComponentModel.Description('Source address and port matching criteria. null means don''t match on source. Optional.')]
    [MSFT_MicrosoftGraphNetworkAccessCloudFirewallSourceMatching] $Sources

    [DscProperty()]
    [System.ComponentModel.Description('Destination address, port, and protocol matching criteria. null means don''t match on destination. Optional.')]
    [MSFT_MicrosoftGraphNetworkAccessCloudFirewallDestinationMatching] $Destinations
}

class MSFT_MicrosoftGraphNetworkAccessCloudFirewallRule
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('A unique display name for the rule. Required.')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('A human-readable description of the rule''s purpose. Optional.')]
    [System.String] $Description

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('A unique priority value that determines the rule evaluation order; lower values are evaluated first. Required.')]
    [System.Nullable[System.Int64]] $Priority

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The action to take when traffic matches the rule conditions. The possible values are: allow, block. Required.')]
    [ValidateSet('allow', 'block')]
    [System.String] $Action

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Configuration settings for the rule, including the enabled or disabled status. Required.')]
    [MSFT_MicrosoftGraphNetworkAccessCloudFirewallRuleSettings] $Settings

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The conditions that network traffic must match for the rule to apply. Required.')]
    [MSFT_MicrosoftGraphNetworkAccessCloudFirewallMatchingConditions] $MatchingConditions
}
