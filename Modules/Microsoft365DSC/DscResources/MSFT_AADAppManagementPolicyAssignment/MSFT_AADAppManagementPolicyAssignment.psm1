using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADAppManagementPolicyAssignment : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The display name or the application id of the application or service principal that the policy is assigned to. The application id is required when several objects have the same display name.')]
    [System.String] $Target

    [DscProperty(Key)]
    [System.ComponentModel.Description('The type of the object that the policy is assigned to.')]
    [ValidateSet('Application', 'ServicePrincipal')]
    [System.String] $TargetType

    [DscProperty()]
    [System.ComponentModel.Description('The display name or the id of the app management policy. Required when Ensure is Present. The id is required when several policies have the same display name.')]
    [System.String] $PolicyDisplayName

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures that the policy is assigned, absent ensures that no app management policy is assigned.')]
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

    [AADAppManagementPolicyAssignment] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADAppManagementPolicyAssignment]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Entra ID App Management Policy Assignment with Target {$($this.Target)} and TargetType {$($this.TargetType)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Target -ne $this.Target -or $this.ExportedInstance.TargetType -ne $this.TargetType)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $targetObjects = $this.GetTargetObjects($this.TargetType, $this.Target)
                if ($targetObjects.Count -gt 1)
                {
                    throw "Found $($targetObjects.Count) objects of type $($this.TargetType) with display name {$($this.Target)}. Specify one of the application ids {$($targetObjects.AppId)} as Target."
                }

                $assignedPolicy = $null
                if ($targetObjects.Count -eq 1)
                {
                    $collectionName = 'applications'
                    if ($this.TargetType -eq 'ServicePrincipal')
                    {
                        $collectionName = 'servicePrincipals'
                    }
                    $assignmentUri = "/beta/$collectionName/$($targetObjects[0].Id)/appManagementPolicies"
                    $assignedPolicy = (Invoke-M365DSCCommand -ScriptBlock {
                            Invoke-M365DSCGraphRequest -Uri $assignmentUri -ErrorAction Stop
                        } -RetryOnNotFoundError -MaxRetries 5).value | Select-Object -First 1

                    $this.ResourceCache['AssignmentUri'] = $assignmentUri
                    $this.ResourceCache['PolicyId'] = $assignedPolicy.id
                }

                if ($null -eq $assignedPolicy)
                {
                    Write-Verbose -Message "Could not find the Entra ID App Management Policy Assignment with Target {$($this.Target)} and TargetType {$($this.TargetType)}"
                    return $this.AsResult($nullResult)
                }

                $policyName = $assignedPolicy.displayName
                if ($assignedPolicy.id -eq $this.PolicyDisplayName)
                {
                    $policyName = $assignedPolicy.id
                }
            }
            else
            {
                $policyName = $this.ExportedInstance.PolicyDisplayName
            }

            Write-Verbose -Message "Found the Entra ID App Management Policy Assignment with Target {$($this.Target)} and TargetType {$($this.TargetType)}"

            $result = @{
                Target            = $this.Target
                TargetType        = $this.TargetType
                PolicyDisplayName = $policyName
                Ensure            = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Entra ID App Management Policy Assignment with Target {$($this.Target)} and TargetType {$($this.TargetType)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            $currentInstance = $this.Get().ToHashtable()

            $assignmentUri = $this.ResourceCache['AssignmentUri']
            $currentPolicyId = $this.ResourceCache['PolicyId']
            $newPolicyId = ''
            if ($this.Ensure -eq 'Present')
            {
                if ([System.String]::IsNullOrEmpty($assignmentUri))
                {
                    throw "Could not find an object of type $($this.TargetType) with display name or application id {$($this.Target)}."
                }

                $policyName = $this.PolicyDisplayName
                $search = @{ Policies = @() }
                $null = Wait-M365DSCCondition -Description "the app management policy {$policyName}" -ScriptBlock {
                    $search.Policies = @(Get-MgBetaPolicyAppManagementPolicy -All -ErrorAction Stop | Where-Object -FilterScript { $_.DisplayName -eq $policyName -or $_.Id -eq $policyName })
                    return $search.Policies.Count -gt 0
                }
                if ($search.Policies.Count -ne 1)
                {
                    throw "Found $($search.Policies.Count) app management policies with display name or id {$policyName}. Specify an existing unique display name or the id."
                }
                $newPolicyId = $search.Policies[0].Id
            }

            if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating the Entra ID App Management Policy Assignment with Target {$($this.Target)} and TargetType {$($this.TargetType)}"

                $this.AddPolicy($assignmentUri, $newPolicyId)
            }
            elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present' -and $newPolicyId -ne $currentPolicyId)
            {
                Write-Verbose -Message "Updating the Entra ID App Management Policy Assignment with Target {$($this.Target)} and TargetType {$($this.TargetType)}"

                # Graph refuses a second policy on the same object.
                Invoke-M365DSCGraphRequest -Method DELETE -Uri "$assignmentUri/$currentPolicyId/`$ref" -ErrorAction Stop | Out-Null
                try
                {
                    $this.AddPolicy($assignmentUri, $newPolicyId)
                }
                catch
                {
                    try
                    {
                        $this.AddPolicy($assignmentUri, $currentPolicyId)
                    }
                    catch
                    {
                        Write-Warning -Message "Could not assign the previous app management policy {$($currentInstance.PolicyDisplayName)} to {$($this.Target)} again. No policy is assigned: $($_.Exception.Message)"
                    }
                    throw
                }
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing the Entra ID App Management Policy Assignment with Target {$($this.Target)} and TargetType {$($this.TargetType)}"

                Invoke-M365DSCGraphRequest -Method DELETE -Uri "$assignmentUri/$currentPolicyId/`$ref" -ErrorAction Stop | Out-Null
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

    hidden [System.String] GetWorkload()
    {
        return 'MicrosoftGraph'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        $instances = @()
        $policies = Get-MgBetaPolicyAppManagementPolicy -Filter $this.Filter -All -ErrorAction Stop
        foreach ($policy in $policies)
        {
            $uri = "/beta/policies/appManagementPolicies/$($policy.Id)/appliesTo?`$select=id,appId,displayName"
            $assignedObjects = (Invoke-M365DSCGraphRequest -Uri $uri -All -ErrorAction Stop).value
            foreach ($assignedObject in $assignedObjects)
            {
                $instance = @{
                    Target            = $assignedObject.displayName
                    TargetType        = 'Application'
                    PolicyDisplayName = $policy.DisplayName
                }
                if (@($policies | Where-Object -Property DisplayName -EQ $policy.DisplayName).Count -gt 1)
                {
                    $instance.PolicyDisplayName = $policy.Id
                }
                if ($assignedObject.'@odata.type' -eq '#microsoft.graph.servicePrincipal')
                {
                    $instance.TargetType = 'ServicePrincipal'
                }

                if ($this.GetTargetObjects($instance.TargetType, $instance.Target).Count -ne 1)
                {
                    $instance.Target = $assignedObject.appId
                }
                $instances += $instance
            }
        }

        return $instances
    }

    hidden [System.Object[]] GetTargetObjects([System.String] $ObjectType, [System.String] $NameOrAppId)
    {
        $filterProperty = 'displayName'
        if ([System.Guid]::TryParse($NameOrAppId, [ref] [System.Guid]::Empty))
        {
            $filterProperty = 'appId'
        }

        $parameters = @{
            Filter      = "$filterProperty eq '$($NameOrAppId -replace "'", "''")'"
            Property    = @('id', 'appId', 'displayName')
            All         = $true
            ErrorAction = 'Stop'
        }
        if ($ObjectType -eq 'ServicePrincipal')
        {
            return @(Get-MgBetaServicePrincipal @parameters)
        }

        return @(Get-MgBetaApplication @parameters)
    }

    hidden [void] AddPolicy([System.String] $AssignmentUri, [System.String] $PolicyId)
    {
        $policyReference = @{
            '@odata.id' = (Get-MSCloudLoginConnectionProfile -Workload MicrosoftGraph).ResourceUrl + "beta/policies/appManagementPolicies/$PolicyId"
        }
        Invoke-M365DSCCommand -ScriptBlock {
            Invoke-M365DSCGraphRequest -Method POST -Uri "$AssignmentUri/`$ref" -Body $policyReference -ErrorAction Stop
        } -RetryOnNotFoundError -MaxRetries 5 | Out-Null
    }
}
