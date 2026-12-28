<#
.SYNOPSIS
    Returns the Intune configuration policy templates each resource pins.

.DESCRIPTION
    The binding is a literal assignment in the resource module, spelled templateReferenceId in some
    resources and policyTemplateId in others. A resource with several baseline versions returns them
    from its GetBaselineTemplates method. The argument of GetSettingsCatalogPolicies counts too.
    A mention in a comment or inside a string does not count.

.PARAMETER ResourcePath
    Specifies the folder containing the MSFT_<Name> resource folders.

.OUTPUTS
    Objects with Resource and TemplateId, ordered by resource name. A resource with several baseline
    versions has one object per version, the newest one last.
#>
function Get-M365DSCIntuneTemplateBinding
{
    [CmdletBinding()]
    [OutputType([System.Object[]])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $ResourcePath
    )

    $names = @('templateReferenceId', 'policyTemplateId')
    $exportMethodName = 'GetSettingsCatalogPolicies'
    $methodName = 'GetBaselineTemplates'
    $bindings = [System.Collections.Generic.List[System.Object]]::new()

    foreach ($file in (Get-ChildItem -Path $ResourcePath -Filter '*.psm1' -Recurse -File | Sort-Object -Property FullName))
    {
        $content = Get-Content -Path $file.FullName -Raw
        if ($null -eq $content -or ($names + $methodName + $exportMethodName | Where-Object -FilterScript { $content -match $_ }).Count -eq 0)
        {
            continue
        }

        $parseErrors = $null
        $ast = [System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref] $null, [ref] $parseErrors)
        if ($parseErrors.Count -gt 0)
        {
            throw "'$($file.FullName)' does not parse: $($parseErrors[0].Message)"
        }

        $resource = $file.BaseName -replace '^MSFT_', ''

        $method = $ast.Find({
                param ($node)
                return $node -is [System.Management.Automation.Language.FunctionMemberAst] -and $node.Name -eq $methodName
            }, $true)
        if ($null -ne $method)
        {
            $versions = $method.Find({
                    param ($node)
                    return $node -is [System.Management.Automation.Language.HashtableAst]
                }, $true)
            foreach ($pair in $versions.KeyValuePairs)
            {
                $bindings.Add([PSCustomObject]@{
                        Resource   = $resource
                        TemplateId = $pair.Item1.Value
                    })
            }
            continue
        }

        $found = [System.Collections.Generic.HashSet[System.String]]::new([System.StringComparer]::OrdinalIgnoreCase)

        foreach ($assignment in $ast.FindAll({
                    param ($node)
                    return $node -is [System.Management.Automation.Language.AssignmentStatementAst] -and
                        $node.Left -is [System.Management.Automation.Language.VariableExpressionAst] -and
                        $node.Right.Expression -is [System.Management.Automation.Language.StringConstantExpressionAst]
                }, $true))
        {
            if ($assignment.Left.VariablePath.UserPath -notin $names)
            {
                continue
            }

            $null = $found.Add($assignment.Right.Expression.Value)
        }

        foreach ($methodCall in $ast.FindAll({
                    param ($node)
                    return $node -is [System.Management.Automation.Language.InvokeMemberExpressionAst] -and
                        $node.Member.Value -eq $exportMethodName -and
                        $node.Arguments[0] -is [System.Management.Automation.Language.StringConstantExpressionAst]
                }, $true))
        {
            $null = $found.Add($methodCall.Arguments[0].Value)
        }

        if ($found.Count -eq 0)
        {
            continue
        }

        if ($found.Count -gt 1)
        {
            throw "'$resource' pins more than one template: $(@($found) -join ', ')."
        }

        $bindings.Add([PSCustomObject]@{
                Resource   = $resource
                TemplateId = @($found)[0]
            })
    }

    return [System.Object[]] @($bindings | Sort-Object -Property @{ Expression = { $_.Resource } } -Stable)
}
