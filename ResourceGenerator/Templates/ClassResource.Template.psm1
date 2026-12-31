using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class <ResourceName> : <BaseClassName>
{
<PropertyBlock>
<#IF ExportOnlyPropertyBlock#>

<ExportOnlyPropertyBlock>
<#ENDIF ExportOnlyPropertyBlock#>

    [<ResourceName>] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [<ResourceName>]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the <ResourceDescription> with <PrimaryKey> {$($this.<PrimaryKey>)}"

        try
        {
            if (<ExportedInstanceCondition>)
            {
                $null = $this.Connect('<Workload>')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
<#IF HasEnsure#>
                $nullResult.Ensure = 'Absent'
<#ENDIF HasEnsure#>

<GetInstanceBlock>

                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the <ResourceDescription> with <PrimaryKey> {$($this.<PrimaryKey>)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the <ResourceDescription> with <PrimaryKey> {$($this.<PrimaryKey>)}"

<#IF ComplexConversionBlock#>
<ComplexConversionBlock>

<#ENDIF ComplexConversionBlock#>
            $result = @{
<HashtableMappingBlock>
            }
<#IF AssignmentsGetBlock#>
<AssignmentsGetBlock>
<#ENDIF AssignmentsGetBlock#>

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

        Write-Verbose -Message "Setting configuration of the <ResourceDescription> with <PrimaryKey> {$($this.<PrimaryKey>)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('<Workload>')

            $currentInstance = $this.Get().ToHashtable()

<SetPreambleBlock>

<#IF HasEnsure#>
            if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating the <ResourceDescription> with <PrimaryKey> {$($this.<PrimaryKey>)}"

<NewInvocationBlock>
            }
            elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Updating the <ResourceDescription> with <PrimaryKey> {$($this.<PrimaryKey>)}"

<UpdateInvocationBlock>
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing the <ResourceDescription> with <PrimaryKey> {$($this.<PrimaryKey>)}"

<RemoveInvocationBlock>
            }
<#ELSE#>
            Write-Verbose -Message "Updating the <ResourceDescription> with <PrimaryKey> {$($this.<PrimaryKey>)}"

<UpdateInvocationBlock>
<#ENDIF HasEnsure#>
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
<#IF CompareParametersBlock#>

<CompareParametersBlock>
<#ENDIF CompareParametersBlock#>

<#IF UsesOwnWorkload#>
    hidden [System.String] GetWorkload()
    {
        return '<Workload>'
    }

<#ENDIF UsesOwnWorkload#>
    hidden [System.Object[]] GetExportInstances()
    {
<ExportGetAllBlock>
    }
<#IF ExportKeyBlock#>

<ExportKeyBlock>
<#ENDIF ExportKeyBlock#>
}
<#IF CimInstanceClassBlock#>

<CimInstanceClassBlock>
<#ENDIF CimInstanceClassBlock#>
