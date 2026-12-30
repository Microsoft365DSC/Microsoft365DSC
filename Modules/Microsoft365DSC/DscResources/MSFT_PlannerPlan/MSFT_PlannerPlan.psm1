using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class PlannerPlan : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The Title of the Planner Plan.')]
    [System.String] $Title

    [DscProperty(Key)]
    [System.ComponentModel.Description('Name of Id of the Azure Active Directory Group who owns the plan')]
    [System.String] $OwnerGroup

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the Plan exists, absent ensures it is removed')]
    [ValidateSet('Present', 'Absent')]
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

    [PlannerPlan] Get()
    {
        $OwnerGroupValue = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [PlannerPlan]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Planner Plan with Title {$($this.Title)} and OwnerGroup {$($this.OwnerGroup)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Title -ne $this.Title)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullReturn = $this.GetBoundParameters()
                $nullReturn.Ensure = 'Absent'

                $UsedID = $false
                $AllGroups = Get-MgGroup -GroupId $this.OwnerGroup -ErrorAction 'SilentlyContinue'
                if ($null -eq $AllGroups)
                {
                    Write-Verbose -Message "Could not get Azure AD Group {$($this.OwnerGroup)} by ID. `
                    Trying by Name."
                    [Array]$AllGroups = Get-MgGroup -Filter "displayName eq '$($this.OwnerGroup -replace "'", "''")'"
                }
                else
                {
                    Write-Verbose -Message "Found group {$($this.OwnerGroup)} by ID"
                    $UsedID = $true
                }

                if ($null -eq $AllGroups)
                {
                    Write-Verbose -Message "No Azure AD Group found for {$($this.OwnerGroup)}"
                }
                elseif ($AllGroups.Length -gt 1)
                {
                    Write-Verbose -Message "Multiple Groups with name {$($this.OwnerGroup)} found."
                }

                $plan = $null
                foreach ($group in $AllGroups)
                {
                    Write-Verbose -Message "Scanning Group {$($group.DisplayName)} for plan {$($this.Title)}"
                    $plan = Get-MgGroupPlannerPlan -GroupId $group.Id -All | Where-Object -Property Title -EQ $this.Title
                    if ($null -ne $plan)
                    {
                        Write-Verbose -Message 'Found Plan.'
                        if ($UsedID)
                        {
                            $OwnerGroupValue = $group.Id
                        }
                        else
                        {
                            $OwnerGroupValue = $group.DisplayName
                        }
                        break
                    }
                }

                if ($null -eq $plan)
                {
                    Write-Verbose -Message "Could not find the Planner Plan with Title {$($this.Title)} and OwnerGroup {$($this.OwnerGroup)}"
                    return $this.AsResult($nullReturn)
                }
            }
            else
            {
                $OwnerGroupValue = $this.OwnerGroup
            }

            Write-Verbose -Message "Found the Planner Plan with Title {$($this.Title)} and OwnerGroup {$($this.OwnerGroup)}"
            $results = @{
                Title      = $this.Title
                OwnerGroup = $OwnerGroupValue
                Ensure     = 'Present'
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
        if ($this.RequiresPowerShellCore())
        {
            $null = $this.InvokeInPowerShellCore('Set')
            return
        }

        Write-Verbose -Message "Setting configuration of the Planner Plan with Title {$($this.Title)} and OwnerGroup {$($this.OwnerGroup)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $null = $this.Connect('MicrosoftGraph')

        $currentValues = $this.Get().ToHashtable()
        $SetParams = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

        $ownerGroupId = $null
        if ($this.Ensure -eq 'Present' -or $currentValues.Ensure -eq 'Present')
        {
            [Array]$AllGroups = Get-MgGroup -GroupId $this.OwnerGroup -ErrorAction 'SilentlyContinue'
            if ($null -eq $AllGroups)
            {
                [Array]$AllGroups = Get-MgGroup -Filter "displayName eq '$($this.OwnerGroup -replace "'", "''")'"
            }

            if ($null -eq $AllGroups)
            {
                throw "Could not find the Azure AD Group {$($this.OwnerGroup)} that owns the Planner Plan {$($this.Title)}."
            }

            $ownerGroupId = $AllGroups[0].Id
        }

        if ($this.Ensure -eq 'Present' -and $currentValues.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Planner Plan with Title {$($this.Title)} and OwnerGroup {$($this.OwnerGroup)}"
            New-MgPlannerPlan -Owner $ownerGroupId -Title $this.Title | Out-Null
        }
        elseif ($this.Ensure -eq 'Present' -and $currentValues.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Planner Plan with Title {$($this.Title)} and OwnerGroup {$($this.OwnerGroup)}"
            Write-Verbose -Message "Planner Plan {$($this.Title)} already exists, but is not in the `
            Desired State. Updating it."
            $plan = Get-MgGroupPlannerPlan -GroupId $ownerGroupId -All | Where-Object -FilterScript { $_.Title -eq $this.Title }
            $SetParams.Add('Owner', $ownerGroupId)
            $SetParams.Remove('OwnerGroup') | Out-Null
            Update-MgPlannerPlan -PlannerPlanId $plan.Id -BodyParameter $SetParams
        }
        elseif ($this.Ensure -eq 'Absent' -and $currentValues.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Planner Plan with Title {$($this.Title)} and OwnerGroup {$($this.OwnerGroup)}"
            $plan = Get-MgGroupPlannerPlan -GroupId $ownerGroupId -All | Where-Object -Property Title -EQ $this.Title
            $planUri = "$((Get-MSCloudLoginConnectionProfile -Workload MicrosoftGraph).ResourceUrl)v1.0/planner/plans/$($plan.Id)"
            $etag = (Invoke-MgGraphRequest -Method GET -Uri $planUri -ErrorAction Stop).'@odata.etag'
            Remove-MgPlannerPlan -PlannerPlanId $plan.Id -IfMatch $etag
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

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        $ConnectionMode = $this.Connect('MicrosoftGraph')

        try
        {
            [array]$groups = Get-MgGroup -All -ErrorAction Stop -Filter $this.filter

            $i = 1
            $dscContent = [System.Text.StringBuilder]::new()
            Write-M365DSCHost -Message "`r`n" -DeferWrite
            foreach ($group in $groups)
            {
                Write-M365DSCHost -Message "    [$i/$($groups.Length)] $($group.DisplayName) - {$($group.Id)}"
                try
                {
                    [Array]$plans = Get-MgGroupPlannerPlan -GroupId $group.Id `
                        -All `
                        -ErrorAction 'SilentlyContinue'

                    $j = 1
                    foreach ($plan in $plans)
                    {
                        $params = @{
                            Title      = $plan.Title
                            OwnerGroup = $group.Id
                        }

                        Write-M365DSCHost -Message "        [$j/$($plans.Length)] $($plan.Title)" -DeferWrite
                        $this.ExportedInstance = $plan
                        $results = $this.GetForExport($params)
                        $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                            -ConnectionMode $ConnectionMode `
                            -ModulePath $this.GetModulePath() `
                            -Results $Results `
                            -Credential $this.Credential `
                            -RawResults $this.RawExportResults
                        [void]$dscContent.Append($currentDSCBlock)

                        Save-M365DSCPartialExport -Content $currentDSCBlock `
                            -FileName $Global:PartialExportFileName
                        $j++
                        Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
                    }
                    $i++
                }
                catch
                {
                    Write-M365DSCHost -Message $Global:M365DSCEmojiRedX -CommitWrite

                    $this.LogError($_, 'Error during Export:')
                    $this.AddExportInstanceFailure($_, $group.DisplayName)
                }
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
