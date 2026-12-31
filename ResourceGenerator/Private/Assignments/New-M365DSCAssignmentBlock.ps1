<#
    Emitter blocks for the Intune Assignments property, following the shipped class-based
    resources (e.g. MSFT_IntuneWindowsUpdateForBusinessDriverUpdateProfileWindows10): read via
    Get-M365DSCIntuneAssignments, write via
    ConvertTo-IntunePolicyAssignment + Update-DeviceConfigurationPolicyAssignment.
#>

<#
.SYNOPSIS
    Renders the assignments retrieval appended after the Get() result hashtable.
#>
function New-M365DSCAssignmentsGetBlock
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Object]
        $ResourceModel
    )

    if (-not $ResourceModel.HasAssignments)
    {
        return ''
    }

    $indent = ' ' * 12
    $cmdlets = $ResourceModel.Cmdlets
    $builder = [System.Text.StringBuilder]::new()

    $sourceArgument = ' -Instance $getValue'
    if ($ResourceModel.AssignmentKind -eq 'MobileApp')
    {
        $sourceArgument = ' -MobileApp'
    }

    $assignmentSource = '$getValue.Assignments'
    if (-not [System.String]::IsNullOrEmpty($cmdlets.AssignmentCmdlet))
    {
        $assignmentSource = "$($cmdlets.AssignmentCmdlet) -$($cmdlets.AssignmentKeyParameter) `$getValue.Id -ErrorAction SilentlyContinue"
    }

    $null = $builder.AppendLine('')
    $null = $builder.AppendLine("$indent`$assignmentResult = Get-M365DSCIntuneAssignments$sourceArgument -ScriptBlock {")
    $null = $builder.AppendLine("$indent    $assignmentSource")
    $null = $builder.AppendLine("$indent}")
    $null = $builder.Append("$indent`$result.Add('Assignments', `$assignmentResult)")

    return $builder.ToString()
}

<#
.SYNOPSIS
    Renders the assignment update appended to a Set() create or update branch.

.PARAMETER PolicyIdExpression
    Specifies the expression holding the policy id, e.g. '$createdInstance.Id' or '$this.Id'.

.PARAMETER RequireBoundAssignments
    Wraps the block in a check that Assignments is part of the configuration. Used for the
    update branch, which must keep the assignments of the policy when Assignments is not specified.
#>
function New-M365DSCAssignmentsSetBlock
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Object]
        $ResourceModel,

        [Parameter(Mandatory = $true)]
        [System.String]
        $PolicyIdExpression,

        [Parameter()]
        [System.Management.Automation.SwitchParameter]
        $RequireBoundAssignments
    )

    $outerIndent = ' ' * 16
    $indent = $outerIndent
    if ($RequireBoundAssignments)
    {
        $indent = ' ' * 20
    }
    $cmdlets = $ResourceModel.Cmdlets
    $builder = [System.Text.StringBuilder]::new()

    $null = $builder.AppendLine('')
    if ($RequireBoundAssignments)
    {
        $null = $builder.AppendLine("${outerIndent}if (`$this.GetBoundParameters().ContainsKey('Assignments'))")
        $null = $builder.AppendLine("$outerIndent{")
    }

    if ($ResourceModel.AssignmentKind -eq 'MobileApp')
    {
        $null = $builder.AppendLine("$indent`$assignmentsHash = ConvertTo-IntuneMobileAppAssignment -IncludeDeviceFilter:`$true -Assignments `$this.Assignments")
        $null = $builder.AppendLine("${indent}if ($PolicyIdExpression)")
        $null = $builder.AppendLine("$indent{")
        $null = $builder.AppendLine("$indent    Update-DeviceAppManagementPolicyAssignment ``")
        $null = $builder.AppendLine("$indent        -AppManagementPolicyId $PolicyIdExpression ``")
        $null = $builder.AppendLine("$indent        -Assignments `$assignmentsHash")
    }
    else
    {
        $null = $builder.AppendLine("$indent`$assignmentsHash = ConvertTo-IntunePolicyAssignment -IncludeDeviceFilter:`$true -Assignments `$this.Assignments")
        $null = $builder.AppendLine("${indent}if ($PolicyIdExpression)")
        $null = $builder.AppendLine("$indent{")
        $null = $builder.AppendLine("$indent    Update-DeviceConfigurationPolicyAssignment ``")
        $null = $builder.AppendLine("$indent        -DeviceConfigurationPolicyId $PolicyIdExpression ``")
        $null = $builder.AppendLine("$indent        -Targets `$assignmentsHash ``")
        if ([System.String]::IsNullOrEmpty($cmdlets.AssignmentRootIdentifier))
        {
            $null = $builder.AppendLine("$indent        -Repository '$($cmdlets.AssignmentRepository)'")
        }
        else
        {
            $null = $builder.AppendLine("$indent        -Repository '$($cmdlets.AssignmentRepository)' ``")
            $null = $builder.AppendLine("$indent        -RootIdentifier '$($cmdlets.AssignmentRootIdentifier)'")
        }
    }

    if ($RequireBoundAssignments)
    {
        $null = $builder.AppendLine("$indent}")
        $null = $builder.Append("$outerIndent}")
    }
    else
    {
        $null = $builder.Append("$indent}")
    }

    return $builder.ToString()
}
