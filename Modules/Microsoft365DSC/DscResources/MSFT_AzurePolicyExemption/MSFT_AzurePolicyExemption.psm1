using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AzurePolicyExemption : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The name of the policy exemption.')]
    [System.String] $Name

    [DscProperty(Key)]
    [System.ComponentModel.Description('The scope of the policy exemption. Supports /subscriptions/{id}, /subscriptions/{id}/resourceGroups/{name}, the ID of a resource and /providers/Microsoft.Management/managementGroups/{name}.')]
    [System.String] $ScopeId

    [DscProperty()]
    [System.ComponentModel.Description('The option whether validate the exemption is at or under the assignment scope.')]
    [ValidateSet('Default', 'DoNotValidate')]
    [System.String] $AssignmentScopeValidation

    [DscProperty()]
    [System.ComponentModel.Description('The description of the policy exemption.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('The display name of the policy exemption.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The policy exemption category. Possible values are Waiver and Mitigated.')]
    [ValidateSet('Mitigated', 'Waiver')]
    [System.String] $ExemptionCategory

    [DscProperty()]
    [System.ComponentModel.Description('The expiration date and time (in UTC ISO 8601 format yyyy-MM-ddTHH:mm:ssZ) of the policy exemption.')]
    [System.String] $ExpiresOn

    [DscProperty()]
    [System.ComponentModel.Description('The policy exemption metadata as a JSON string. Metadata is an open ended object and is typically a collection of key value pairs.')]
    [System.String] $Metadata

    [DscProperty()]
    [System.ComponentModel.Description('The display name or the ID of the policy assignment that is being exempted.')]
    [System.String] $PolicyAssignment

    [DscProperty()]
    [System.ComponentModel.Description('The policy definition reference ID list when the associated policy assignment is an assignment of a policy set definition.')]
    [System.String[]] $PolicyDefinitionReferenceIds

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

    [AzurePolicyExemption] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AzurePolicyExemption]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Azure Policy Exemption with Name {$($this.Name)} and ScopeId {$($this.ScopeId)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.id -ne $this.GetPolicyExemptionId())
            {
                $null = $this.Connect('Azure')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $response = Invoke-AzRestMethod -Path "$($this.GetPolicyExemptionId())?api-version=2022-07-01-preview" -Method GET
                Assert-M365DSCAzureResponse -Response $response -Operation "Reading the policy exemption {$($this.Name)}" -AllowNotFound
                if ($response.StatusCode -eq 404)
                {
                    Write-Verbose -Message "Could not find the Azure Policy Exemption with Name {$($this.Name)} and ScopeId {$($this.ScopeId)}"
                    return $this.AsResult($nullResult)
                }

                $instance = ConvertFrom-Json $response.Content -DateKind String
                $this.ResourceCache['CurrentInstance'] = $instance
            }
            else
            {
                $instance = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Azure Policy Exemption with Name {$($this.Name)} and ScopeId {$($this.ScopeId)}"

            $result = @{
                Name                         = $instance.name
                ScopeId                      = $this.ScopeId
                AssignmentScopeValidation    = $instance.properties.assignmentScopeValidation
                Description                  = $instance.properties.description
                DisplayName                  = $instance.properties.displayName
                ExemptionCategory            = $instance.properties.exemptionCategory
                ExpiresOn                    = [M365DSCResourceBase]::FormatDateTime($instance.properties.expiresOn)
                Metadata                     = ConvertTo-M365DSCAzurePolicyJson -InputObject $instance.properties.metadata -DesiredJson $this.Metadata
                PolicyAssignment             = Get-M365DSCAzurePolicyName -Id $instance.properties.policyAssignmentId `
                    -DesiredReference $this.PolicyAssignment `
                    -Type 'policyAssignments' `
                    -ScopeId $this.ScopeId `
                    -Cache $this.ResourceCache `
                    -SkipUniqueCheck:($null -eq $this.ExportedInstance)
                PolicyDefinitionReferenceIds = @($instance.properties.policyDefinitionReferenceIds | Where-Object -FilterScript { $_ })
                ResourceSelectors            = $this.GetComplexValue($instance.properties, 'ResourceSelectors')
                Ensure                       = 'Present'
                SubscriptionId               = $this.SubscriptionId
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

        Write-Verbose -Message "Setting configuration of the Azure Policy Exemption with Name {$($this.Name)} and ScopeId {$($this.ScopeId)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()
        $boundParameters = $this.GetBoundParameters()
        $path = "$($this.GetPolicyExemptionId())?api-version=2022-07-01-preview"

        # CREATE/UPDATE
        if ($this.Ensure -eq 'Present')
        {
            if ($currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating the Azure Policy Exemption with Name {$($this.Name)} and ScopeId {$($this.ScopeId)}"
            }
            else
            {
                Write-Verbose -Message "Updating the Azure Policy Exemption with Name {$($this.Name)} and ScopeId {$($this.ScopeId)}"
            }

            # The request replaces the whole policy exemption
            $properties = @{}
            foreach ($propertyName in @('assignmentScopeValidation', 'description', 'displayName', 'exemptionCategory', 'expiresOn', 'metadata', 'policyAssignmentId', 'policyDefinitionReferenceIds', 'resourceSelectors'))
            {
                if ($null -ne $this.ResourceCache['CurrentInstance'].properties.$propertyName)
                {
                    $properties[$propertyName] = $this.ResourceCache['CurrentInstance'].properties.$propertyName
                }
            }
            foreach ($propertyName in @('assignmentScopeValidation', 'description', 'displayName', 'exemptionCategory', 'expiresOn', 'policyDefinitionReferenceIds'))
            {
                if ($boundParameters.ContainsKey($propertyName))
                {
                    $properties[$propertyName] = $boundParameters[$propertyName]
                }
            }
            if ($boundParameters.ContainsKey('Metadata'))
            {
                $properties.metadata = ConvertFrom-Json $this.Metadata -DateKind String
            }
            if ($boundParameters.ContainsKey('ResourceSelectors'))
            {
                $properties.resourceSelectors = Rename-M365DSCCimInstanceParameter -Properties $this.ResourceSelectors
            }
            if (-not [System.String]::IsNullOrEmpty($this.PolicyAssignment))
            {
                $properties.policyAssignmentId = Get-M365DSCAzurePolicyId -Reference $this.PolicyAssignment `
                    -Type 'policyAssignments' `
                    -ScopeId $this.ScopeId `
                    -Cache $this.ResourceCache
            }

            $payload = ConvertTo-Json @{ properties = $properties } -Depth 100 -Compress
            $response = Invoke-AzRestMethod -Path $path -Method PUT -Payload $payload
            Assert-M365DSCAzureResponse -Response $response -Operation "Saving the policy exemption {$($this.Name)}"
        }
        # REMOVE
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Azure Policy Exemption with Name {$($this.Name)} and ScopeId {$($this.ScopeId)}"
            $response = Invoke-AzRestMethod -Path $path -Method DELETE
            Assert-M365DSCAzureResponse -Response $response -Operation "Removing the policy exemption {$($this.Name)}"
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
            CompareRules       = @(
                @{ Type = 'SameInstant'; Path = 'ExpiresOn' }
            )
        }
    }

    hidden [System.String] GetWorkload()
    {
        return 'Azure'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-M365DSCAzurePolicyObject -Type 'policyExemptions' -ApiVersion '2022-07-01-preview'
    }

    hidden [System.Collections.Hashtable] GetExportKey([System.Object] $Instance)
    {
        return @{
            Name        = $Instance.name
            ScopeId     = $Instance.id -replace '/providers/Microsoft\.Authorization/policyExemptions/[^/]+$'
            DisplayName = $Instance.properties.displayName
        }
    }

    hidden [System.String] GetPolicyExemptionId()
    {
        return "$($this.ScopeId)/providers/Microsoft.Authorization/policyExemptions/$($this.Name)"
    }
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

class MSFT_AzurePolicyResourceSelector
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The name of the resource selector.')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('The list of the selector expressions.')]
    [MSFT_AzurePolicySelector[]] $Selectors
}
