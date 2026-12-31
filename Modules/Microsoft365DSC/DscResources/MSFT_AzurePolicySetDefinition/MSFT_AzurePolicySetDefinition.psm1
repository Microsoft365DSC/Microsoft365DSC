using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AzurePolicySetDefinition : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The name of the policy set definition.')]
    [System.String] $Name

    [DscProperty(Key)]
    [System.ComponentModel.Description('The scope of the policy set definition. Supports /subscriptions/{id} and /providers/Microsoft.Management/managementGroups/{name}.')]
    [System.String] $ScopeId

    [DscProperty()]
    [System.ComponentModel.Description('The display name of the policy set definition.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The policy set definition description.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('The policy set definition metadata as a JSON string. Metadata is an open ended object and is typically a collection of key value pairs.')]
    [System.String] $Metadata

    [DscProperty()]
    [System.ComponentModel.Description('The policy set definition parameters that can be used in policy definition references as a JSON string.')]
    [System.String] $Parameters

    [DscProperty()]
    [System.ComponentModel.Description('The metadata describing groups of policy definition references within the policy set definition.')]
    [MSFT_AzurePolicyDefinitionGroup[]] $PolicyDefinitionGroups

    [DscProperty()]
    [System.ComponentModel.Description('An array of policy definition references.')]
    [MSFT_AzurePolicyDefinitionReference[]] $PolicyDefinitions

    [DscProperty()]
    [System.ComponentModel.Description('The policy set definition version in #.#.# format.')]
    [System.String] $Version

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the instance exists, absent ensures it is removed.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('The Azure subscription to connect to if the access is restricted on subscription level.')]
    [System.String] $SubscriptionId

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

    [AzurePolicySetDefinition] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AzurePolicySetDefinition]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Azure Policy Set Definition with Name {$($this.Name)} and ScopeId {$($this.ScopeId)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.id -ne $this.GetPolicySetDefinitionId())
            {
                $null = $this.Connect('Azure')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $response = Invoke-AzRestMethod -Path "$($this.GetPolicySetDefinitionId())?api-version=2023-04-01" -Method GET
                Assert-M365DSCAzureResponse -Response $response -Operation "Reading the policy set definition {$($this.Name)}" -AllowNotFound
                if ($response.StatusCode -eq 404)
                {
                    Write-Verbose -Message "Could not find the Azure Policy Set Definition with Name {$($this.Name)} and ScopeId {$($this.ScopeId)}"
                    return $this.AsResult($nullResult)
                }

                $instance = ConvertFrom-Json $response.Content -DateKind String
                $this.ResourceCache['CurrentInstance'] = $instance
            }
            else
            {
                $instance = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Azure Policy Set Definition with Name {$($this.Name)} and ScopeId {$($this.ScopeId)}"

            $policyDefinitionsValue = @()
            foreach ($reference in $instance.properties.policyDefinitions)
            {
                $desiredReference = $this.PolicyDefinitions | Where-Object -Property PolicyDefinitionReferenceId -EQ $reference.policyDefinitionReferenceId
                $policyDefinitionsValue += @{
                    DefinitionVersion           = $reference.definitionVersion
                    GroupNames                  = @($reference.groupNames | Where-Object -FilterScript { $_ })
                    Parameters                  = ConvertTo-M365DSCAzurePolicyJson -InputObject $reference.parameters -DesiredJson $desiredReference.Parameters
                    PolicyDefinition            = Get-M365DSCAzurePolicyName -Id $reference.policyDefinitionId `
                        -DesiredReference $desiredReference.PolicyDefinition `
                        -Type 'policyDefinitions' `
                        -ScopeId $this.ScopeId `
                        -Cache $this.ResourceCache `
                        -SkipUniqueCheck:($null -eq $this.ExportedInstance)
                    PolicyDefinitionReferenceId = $reference.policyDefinitionReferenceId
                }
            }

            $result = @{
                Name                   = $instance.name
                ScopeId                = $this.ScopeId
                DisplayName            = $instance.properties.displayName
                Description            = $instance.properties.description
                Metadata               = ConvertTo-M365DSCAzurePolicyJson -InputObject $instance.properties.metadata -DesiredJson $this.Metadata -ExcludeProperty @('createdBy', 'createdOn', 'updatedBy', 'updatedOn')
                Parameters             = ConvertTo-M365DSCAzurePolicyJson -InputObject $instance.properties.parameters -DesiredJson $this.Parameters
                PolicyDefinitionGroups = $this.GetComplexValue($instance.properties, 'PolicyDefinitionGroups')
                PolicyDefinitions      = $policyDefinitionsValue
                Version                = $instance.properties.version
                Ensure                 = 'Present'
                SubscriptionId         = $this.SubscriptionId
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

        Write-Verbose -Message "Setting configuration of the Azure Policy Set Definition with Name {$($this.Name)} and ScopeId {$($this.ScopeId)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()
        $boundParameters = $this.GetBoundParameters()
        $path = "$($this.GetPolicySetDefinitionId())?api-version=2023-04-01"

        # CREATE/UPDATE
        if ($this.Ensure -eq 'Present')
        {
            if ($currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating the Azure Policy Set Definition with Name {$($this.Name)} and ScopeId {$($this.ScopeId)}"
            }
            else
            {
                Write-Verbose -Message "Updating the Azure Policy Set Definition with Name {$($this.Name)} and ScopeId {$($this.ScopeId)}"
            }

            # The request replaces the whole policy set definition
            $properties = @{
                policyType = 'Custom'
            }
            foreach ($propertyName in @('description', 'displayName', 'metadata', 'parameters', 'policyDefinitionGroups', 'policyDefinitions', 'version'))
            {
                if ($null -ne $this.ResourceCache['CurrentInstance'].properties.$propertyName)
                {
                    $properties[$propertyName] = $this.ResourceCache['CurrentInstance'].properties.$propertyName
                }
            }
            foreach ($propertyName in @('description', 'displayName', 'version'))
            {
                if ($boundParameters.ContainsKey($propertyName))
                {
                    $properties[$propertyName] = $boundParameters[$propertyName]
                }
            }
            foreach ($propertyName in @('metadata', 'parameters'))
            {
                if ($boundParameters.ContainsKey($propertyName))
                {
                    $properties[$propertyName] = ConvertFrom-Json $boundParameters[$propertyName] -DateKind String
                }
            }
            if ($boundParameters.ContainsKey('PolicyDefinitionGroups'))
            {
                $properties.policyDefinitionGroups = Rename-M365DSCCimInstanceParameter -Properties $this.PolicyDefinitionGroups
            }
            if ($boundParameters.ContainsKey('PolicyDefinitions'))
            {
                $properties.policyDefinitions = @()
                foreach ($policyDefinition in $this.PolicyDefinitions)
                {
                    $reference = @{
                        policyDefinitionId          = Get-M365DSCAzurePolicyId -Reference $policyDefinition.PolicyDefinition `
                            -Type 'policyDefinitions' `
                            -ScopeId $this.ScopeId `
                            -Cache $this.ResourceCache
                        policyDefinitionReferenceId = $policyDefinition.PolicyDefinitionReferenceId
                    }
                    $currentReference = $this.ResourceCache['CurrentInstance'].properties.policyDefinitions |
                        Where-Object -Property policyDefinitionReferenceId -EQ $policyDefinition.PolicyDefinitionReferenceId
                    foreach ($propertyName in @('definitionVersion', 'groupNames', 'parameters'))
                    {
                        if ($null -ne $currentReference.$propertyName)
                        {
                            $reference[$propertyName] = $currentReference.$propertyName
                        }
                    }
                    if ($null -ne $policyDefinition.GroupNames)
                    {
                        $reference.groupNames = $policyDefinition.GroupNames
                    }
                    if (-not [System.String]::IsNullOrEmpty($policyDefinition.DefinitionVersion))
                    {
                        $reference.definitionVersion = $policyDefinition.DefinitionVersion
                    }
                    if (-not [System.String]::IsNullOrEmpty($policyDefinition.Parameters))
                    {
                        $reference.parameters = ConvertFrom-Json $policyDefinition.Parameters -DateKind String
                    }
                    $properties.policyDefinitions += $reference
                }
            }

            $payload = ConvertTo-Json @{ properties = $properties } -Depth 100 -Compress
            $response = Invoke-AzRestMethod -Path $path -Method PUT -Payload $payload
            Assert-M365DSCAzureResponse -Response $response -Operation "Saving the policy set definition {$($this.Name)}"
        }
        # REMOVE
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Azure Policy Set Definition with Name {$($this.Name)} and ScopeId {$($this.ScopeId)}"
            $response = Invoke-AzRestMethod -Path $path -Method DELETE
            Assert-M365DSCAzureResponse -Response $response -Operation "Removing the policy set definition {$($this.Name)}"
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    [System.Collections.Hashtable] GetCompareParameters()
    {
        return @{
            ExcludedProperties = @('SubscriptionId')
        }
    }

    hidden [System.String] GetWorkload()
    {
        return 'Azure'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-M365DSCAzurePolicyObject -Type 'policySetDefinitions' -ApiVersion '2023-04-01'
    }

    hidden [System.Collections.Hashtable] GetExportKey([System.Object] $Instance)
    {
        return @{
            Name        = $Instance.name
            ScopeId     = $Instance.id -replace '/providers/Microsoft\.Authorization/policySetDefinitions/[^/]+$'
            DisplayName = $Instance.properties.displayName
        }
    }

    hidden [System.String] GetPolicySetDefinitionId()
    {
        return "$($this.ScopeId)/providers/Microsoft.Authorization/policySetDefinitions/$($this.Name)"
    }
}

class MSFT_AzurePolicyDefinitionGroup
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The name of the group.')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('A resource ID of a resource that contains additional metadata about the group.')]
    [System.String] $AdditionalMetadataId

    [DscProperty()]
    [System.ComponentModel.Description('The group''s category.')]
    [System.String] $Category

    [DscProperty()]
    [System.ComponentModel.Description('The group''s description.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('The group''s display name.')]
    [System.String] $DisplayName
}

class MSFT_AzurePolicyDefinitionReference
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The display name or the ID of the policy definition.')]
    [System.String] $PolicyDefinition

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('A unique id (within the policy set definition) for this policy definition reference.')]
    [System.String] $PolicyDefinitionReferenceId

    [DscProperty()]
    [System.ComponentModel.Description('The version of the policy definition to use.')]
    [System.String] $DefinitionVersion

    [DscProperty()]
    [System.ComponentModel.Description('The name of the groups that this policy definition reference belongs to.')]
    [System.String[]] $GroupNames

    [DscProperty()]
    [System.ComponentModel.Description('The parameter values for the referenced policy rule as a JSON string. The keys are the parameter names.')]
    [System.String] $Parameters
}
