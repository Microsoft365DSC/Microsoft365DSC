using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AzurePolicyAssignment : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The name of the policy assignment.')]
    [System.String] $Name

    [DscProperty(Key)]
    [System.ComponentModel.Description('The scope of the policy assignment. Supports /subscriptions/{id}, /subscriptions/{id}/resourceGroups/{name}, the ID of a resource and /providers/Microsoft.Management/managementGroups/{name}.')]
    [System.String] $ScopeId

    [DscProperty()]
    [System.ComponentModel.Description('The version of the policy definition to use.')]
    [System.String] $DefinitionVersion

    [DscProperty()]
    [System.ComponentModel.Description('This message will be part of response in case of policy violation.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('The display name of the policy assignment.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The policy assignment enforcement mode. Possible values are Default and DoNotEnforce.')]
    [ValidateSet('Default', 'DoNotEnforce')]
    [System.String] $EnforcementMode

    [DscProperty()]
    [System.ComponentModel.Description('The user identity associated with the policy in the form: ''/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.ManagedIdentity/userAssignedIdentities/{identityName}''.')]
    [System.String] $IdentityId

    [DscProperty()]
    [System.ComponentModel.Description('The identity type. This is the only required field when adding a system or user assigned identity to a resource.')]
    [ValidateSet('None', 'SystemAssigned', 'UserAssigned')]
    [System.String] $IdentityType

    [DscProperty()]
    [System.ComponentModel.Description('The location of the policy assignment. Only required when utilizing managed identity.')]
    [System.String] $Location

    [DscProperty()]
    [System.ComponentModel.Description('The policy assignment metadata as a JSON string. Metadata is an open ended object and is typically a collection of key value pairs.')]
    [System.String] $Metadata

    [DscProperty()]
    [System.ComponentModel.Description('The messages that describe why a resource is non-compliant with the policy.')]
    [MSFT_AzurePolicyNonComplianceMessage[]] $NonComplianceMessages

    [DscProperty()]
    [System.ComponentModel.Description('The policy''s excluded scopes.')]
    [System.String[]] $NotScopes

    [DscProperty()]
    [System.ComponentModel.Description('The policy property value override.')]
    [MSFT_AzurePolicyOverride[]] $Overrides

    [DscProperty()]
    [System.ComponentModel.Description('The parameter values for the assigned policy rule as a JSON string. The keys are the parameter names.')]
    [System.String] $Parameters

    [DscProperty()]
    [System.ComponentModel.Description('The display name or the ID of the policy definition or policy set definition being assigned.')]
    [System.String] $PolicyDefinition

    [DscProperty()]
    [System.ComponentModel.Description('The resource selector list to filter policies by resource properties.')]
    [MSFT_AzurePolicyResourceSelector[]] $ResourceSelectors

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

    [AzurePolicyAssignment] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AzurePolicyAssignment]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Azure Policy Assignment with Name {$($this.Name)} and ScopeId {$($this.ScopeId)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.id -ne $this.GetPolicyAssignmentId())
            {
                $null = $this.Connect('Azure')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $response = Invoke-AzRestMethod -Path "$($this.GetPolicyAssignmentId())?api-version=2023-04-01" -Method GET
                Assert-M365DSCAzureResponse -Response $response -Operation "Reading the policy assignment {$($this.Name)}" -AllowNotFound
                if ($response.StatusCode -eq 404)
                {
                    Write-Verbose -Message "Could not find the Azure Policy Assignment with Name {$($this.Name)} and ScopeId {$($this.ScopeId)}"
                    return $this.AsResult($nullResult)
                }

                $instance = ConvertFrom-Json $response.Content -DateKind String
                $this.ResourceCache['CurrentInstance'] = $instance
            }
            else
            {
                $instance = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Azure Policy Assignment with Name {$($this.Name)} and ScopeId {$($this.ScopeId)}"

            $result = @{
                Name                  = $instance.name
                ScopeId               = $this.ScopeId
                DefinitionVersion     = $instance.properties.definitionVersion
                Description           = $instance.properties.description
                DisplayName           = $instance.properties.displayName
                EnforcementMode       = $instance.properties.enforcementMode
                IdentityId            = @($instance.identity.userAssignedIdentities.PSObject.Properties.Name)[0]
                IdentityType          = $instance.identity.type
                Location              = $instance.location
                Metadata              = ConvertTo-M365DSCAzurePolicyJson -InputObject $instance.properties.metadata -DesiredJson $this.Metadata -ExcludeProperty @('createdBy', 'createdOn', 'updatedBy', 'updatedOn')
                NonComplianceMessages = $this.GetComplexValue($instance.properties, 'NonComplianceMessages')
                NotScopes             = @($instance.properties.notScopes | Where-Object -FilterScript { $_ })
                Overrides             = $this.GetComplexValue($instance.properties, 'Overrides')
                Parameters            = ConvertTo-M365DSCAzurePolicyJson -InputObject $instance.properties.parameters -DesiredJson $this.Parameters
                PolicyDefinition      = Get-M365DSCAzurePolicyName -Id $instance.properties.policyDefinitionId `
                    -DesiredReference $this.PolicyDefinition `
                    -Type @('policyDefinitions', 'policySetDefinitions') `
                    -ScopeId $this.ScopeId `
                    -Cache $this.ResourceCache `
                    -SkipUniqueCheck:($null -eq $this.ExportedInstance)
                ResourceSelectors     = $this.GetComplexValue($instance.properties, 'ResourceSelectors')
                Ensure                = 'Present'
                SubscriptionId        = $this.SubscriptionId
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

        Write-Verbose -Message "Setting configuration of the Azure Policy Assignment with Name {$($this.Name)} and ScopeId {$($this.ScopeId)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()
        $boundParameters = $this.GetBoundParameters()
        $path = "$($this.GetPolicyAssignmentId())?api-version=2023-04-01"

        # CREATE/UPDATE
        if ($this.Ensure -eq 'Present')
        {
            if ($currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating the Azure Policy Assignment with Name {$($this.Name)} and ScopeId {$($this.ScopeId)}"
            }
            else
            {
                Write-Verbose -Message "Updating the Azure Policy Assignment with Name {$($this.Name)} and ScopeId {$($this.ScopeId)}"
            }

            # The request replaces the whole policy assignment
            $properties = @{}
            foreach ($propertyName in @('definitionVersion', 'description', 'displayName', 'enforcementMode', 'metadata', 'nonComplianceMessages', 'notScopes', 'overrides', 'parameters', 'policyDefinitionId', 'resourceSelectors'))
            {
                if ($null -ne $this.ResourceCache['CurrentInstance'].properties.$propertyName)
                {
                    $properties[$propertyName] = $this.ResourceCache['CurrentInstance'].properties.$propertyName
                }
            }
            foreach ($propertyName in @('definitionVersion', 'description', 'displayName', 'enforcementMode', 'notScopes'))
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
            foreach ($propertyName in @('nonComplianceMessages', 'overrides', 'resourceSelectors'))
            {
                if ($boundParameters.ContainsKey($propertyName))
                {
                    $properties[$propertyName] = Rename-M365DSCCimInstanceParameter -Properties $boundParameters[$propertyName]
                }
            }
            if (-not [System.String]::IsNullOrEmpty($this.PolicyDefinition))
            {
                $properties.policyDefinitionId = Get-M365DSCAzurePolicyId -Reference $this.PolicyDefinition `
                    -Type @('policyDefinitions', 'policySetDefinitions') `
                    -ScopeId $this.ScopeId `
                    -Cache $this.ResourceCache
            }

            $body = @{
                properties = $properties
            }

            foreach ($propertyName in @('IdentityId', 'IdentityType', 'Location'))
            {
                if ($boundParameters.ContainsKey($propertyName))
                {
                    $currentInstance[$propertyName] = $boundParameters[$propertyName]
                }
            }
            if (-not [System.String]::IsNullOrEmpty($currentInstance.Location))
            {
                $body.location = $currentInstance.Location
            }
            if (-not [System.String]::IsNullOrEmpty($currentInstance.IdentityType))
            {
                $body.identity = @{
                    type = $currentInstance.IdentityType
                }
                if ($currentInstance.IdentityType -eq 'UserAssigned')
                {
                    $body.identity.userAssignedIdentities = @{
                        "$($currentInstance.IdentityId)" = @{}
                    }
                }
            }

            $payload = ConvertTo-Json $body -Depth 100 -Compress
            $response = Invoke-AzRestMethod -Path $path -Method PUT -Payload $payload
            Assert-M365DSCAzureResponse -Response $response -Operation "Saving the policy assignment {$($this.Name)}"
        }
        # REMOVE
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Azure Policy Assignment with Name {$($this.Name)} and ScopeId {$($this.ScopeId)}"
            $response = Invoke-AzRestMethod -Path $path -Method DELETE
            Assert-M365DSCAzureResponse -Response $response -Operation "Removing the policy assignment {$($this.Name)}"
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
        return Get-M365DSCAzurePolicyObject -Type 'policyAssignments' -ApiVersion '2023-04-01'
    }

    hidden [System.Collections.Hashtable] GetExportKey([System.Object] $Instance)
    {
        return @{
            Name        = $Instance.name
            ScopeId     = $Instance.id -replace '/providers/Microsoft\.Authorization/policyAssignments/[^/]+$'
            DisplayName = $Instance.properties.displayName
        }
    }

    hidden [System.String] GetPolicyAssignmentId()
    {
        return "$($this.ScopeId)/providers/Microsoft.Authorization/policyAssignments/$($this.Name)"
    }
}

class MSFT_AzurePolicyNonComplianceMessage
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('A message that describes why a resource is non-compliant with the policy. This is shown in ''deny'' error messages and on resource''s non-compliant compliance results.')]
    [System.String] $Message

    [DscProperty()]
    [System.ComponentModel.Description('The policy definition reference ID within a policy set definition the message is intended for. This is only applicable if the policy assignment assigns a policy set definition. If this is not provided the message applies to all policies assigned by this policy assignment.')]
    [System.String] $PolicyDefinitionReferenceId
}

class MSFT_AzurePolicySelector
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The selector kind.')]
    [ValidateSet('policyDefinitionReferenceId', 'resourceLocation', 'resourceType', 'resourceWithoutLocation')]
    [System.String] $Kind

    [DscProperty()]
    [System.ComponentModel.Description('The list of values to filter in.')]
    [System.String[]] $In

    [DscProperty()]
    [System.ComponentModel.Description('The list of values to filter out.')]
    [System.String[]] $NotIn
}

class MSFT_AzurePolicyOverride
{
    [DscProperty()]
    [System.ComponentModel.Description('The override kind.')]
    [ValidateSet('policyEffect')]
    [System.String] $Kind

    [DscProperty()]
    [System.ComponentModel.Description('The list of the selector expressions.')]
    [MSFT_AzurePolicySelector[]] $Selectors

    [DscProperty()]
    [System.ComponentModel.Description('The value to override the policy property.')]
    [System.String] $Value
}

class MSFT_AzurePolicyResourceSelector
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The name of the resource selector.')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('The list of the selector expressions.')]
    [MSFT_AzurePolicySelector[]] $Selectors
}
