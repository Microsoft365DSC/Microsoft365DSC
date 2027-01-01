using module ..\_Base\M365DSCResourceBase.psm1
<#IF UsesSharedComplexTypes#>
using module ..\_Base\M365DSCComplexTypes.psm1
<#ENDIF UsesSharedComplexTypes#>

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

<#IF HasEnsure#>
        Write-Verbose -Message "Getting configuration of the <ResourceDescription> with <PrimaryKey> {$($this.<PrimaryKey>)}"
<#ELSE#>
        Write-Verbose -Message 'Getting configuration of the <ResourceDescription>'
<#ENDIF HasEnsure#>

        try
        {
            if (<ExportedInstanceCondition>)
            {
                $null = $this.Connect('<Workload>')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

<#IF CanBeMissing#>
                $nullResult = $this.GetBoundParameters()
<#IF HasEnsure#>
                $nullResult.Ensure = 'Absent'
<#ENDIF HasEnsure#>

<#ENDIF CanBeMissing#>
<GetInstanceBlock>
<#IF CanBeMissing#>

                if ($null -eq $getValue)
                {
<#IF HasEnsure#>
                    Write-Verbose -Message "Could not find the <ResourceDescription> with <PrimaryKey> {$($this.<PrimaryKey>)}"
<#ELSE#>
                    Write-Verbose -Message 'Could not find the <ResourceDescription>'
<#ENDIF HasEnsure#>
                    return $this.AsResult($nullResult)
                }
<#ENDIF CanBeMissing#>
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

<#IF HasEnsure#>
            Write-Verbose -Message "Found the <ResourceDescription> with <PrimaryKey> {$($this.<PrimaryKey>)}"
<#ELSE#>
            Write-Verbose -Message 'Found the <ResourceDescription>'
<#ENDIF HasEnsure#>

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

<#IF HasEnsure#>
        Write-Verbose -Message "Setting configuration of the <ResourceDescription> with <PrimaryKey> {$($this.<PrimaryKey>)}"
<#ELSE#>
        Write-Verbose -Message 'Setting configuration of the <ResourceDescription>'
<#ENDIF HasEnsure#>

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('<Workload>')

<#IF UsesCurrentInstance#>
            $currentInstance = $this.Get().ToHashtable()

<#ENDIF UsesCurrentInstance#>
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
            Write-Verbose -Message 'Updating the <ResourceDescription>'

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
