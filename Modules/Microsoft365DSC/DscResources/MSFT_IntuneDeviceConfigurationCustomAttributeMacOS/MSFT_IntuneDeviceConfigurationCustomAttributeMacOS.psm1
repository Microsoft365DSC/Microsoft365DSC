using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class IntuneDeviceConfigurationCustomAttributeMacOS : M365DSCIntuneResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('Represents the assignment to the Intune policy.')]
    [MSFT_DeviceManagementConfigurationPolicyAssignments[]] $Assignments

    [DscProperty()]
    [System.ComponentModel.Description('The expected type of the custom attribute''s value. Possible values are: integer, string, dateTime. It cannot be changed after the custom attribute is created.')]
    [ValidateSet('integer', 'string', 'dateTime')]
    [System.String] $CustomAttributeType

    [DscProperty()]
    [System.ComponentModel.Description('Optional description for the device management script.')]
    [System.String] $Description

    [DscProperty(Key)]
    [System.ComponentModel.Description('Name of the device management script.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('Script file name.')]
    [System.String] $FileName

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for an entity. Read-only.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('List of Scope Tag IDs for this PowerShellScript instance.')]
    [System.String[]] $RoleScopeTagIds

    [DscProperty()]
    [System.ComponentModel.Description('Indicates the type of execution context. Possible values are: system, user.')]
    [ValidateSet('system', 'user')]
    [System.String] $RunAsAccount

    [DscProperty()]
    [System.ComponentModel.Description('The script content. Specify it in Base64.')]
    [System.String] $ScriptContent

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the attribute should exist.')]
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

    [IntuneDeviceConfigurationCustomAttributeMacOS] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [IntuneDeviceConfigurationCustomAttributeMacOS]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Intune Device Configuration Custom Attribute for macOS with Id {$($this.Id)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Id -ne $this.Id)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $getValue = $null
                if (-not [System.String]::IsNullOrEmpty($this.Id))
                {
                    $getValue = Get-MgBetaDeviceManagementDeviceCustomAttributeShellScript -DeviceCustomAttributeShellScriptId $this.Id `
                        -ErrorAction SilentlyContinue
                }

                if ($null -eq $getValue -and -not [System.String]::IsNullOrEmpty($this.DisplayName))
                {
                    $getValue = Get-MgBetaDeviceManagementDeviceCustomAttributeShellScript `
                        -Filter "displayName eq '$($this.DisplayName -replace "'", "''")'" `
                        -ErrorAction SilentlyContinue | Select-Object -First 1
                }

                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the Intune Device Configuration Custom Attribute for macOS with Id {$($this.Id)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            # Only a read by id returns the content of the script.
            $getValue = Get-MgBetaDeviceManagementDeviceCustomAttributeShellScript -DeviceCustomAttributeShellScriptId $getValue.Id `
                -ExpandProperty 'assignments' `
                -ErrorAction Stop

            Write-Verbose -Message "Found the Intune Device Configuration Custom Attribute for macOS with Id {$($this.Id)}"

            $result = @{
                CustomAttributeType = $getValue.CustomAttributeType
                Description         = $getValue.Description
                DisplayName         = $getValue.DisplayName
                FileName            = $getValue.FileName
                Id                  = $getValue.Id
                RoleScopeTagIds     = Resolve-M365DSCIntuneRoleScopeTagNames -CurrentValues $getValue.RoleScopeTagIds -DesiredValues $this.RoleScopeTagIds
                RunAsAccount        = $getValue.RunAsAccount
                ScriptContent       = $getValue.ScriptContent
                Ensure              = 'Present'
            }

            $assignmentResult = Get-M365DSCIntuneAssignments -Instance $getValue -ScriptBlock {
                $getValue.Assignments
            }
            $result.Add('Assignments', $assignmentResult)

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

        Write-Verbose -Message "Setting configuration of the Intune Device Configuration Custom Attribute for macOS with Id {$($this.Id)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            $currentInstance = $this.Get().ToHashtable()

            $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

            if ($boundParameters.ContainsKey('RoleScopeTagIds'))
            {
                $boundParameters.RoleScopeTagIds = Resolve-M365DSCIntuneRoleScopeTagIds -RoleScopeTagIds $this.RoleScopeTagIds
            }

            $boundParameters = Rename-M365DSCCimInstanceParameter -Properties $boundParameters
            $boundParameters.Remove('Id') | Out-Null
            $boundParameters.Remove('Assignments') | Out-Null

            if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating the Intune Device Configuration Custom Attribute for macOS with Id {$($this.Id)}"

                $createParameters = $boundParameters

                $createdInstance = New-MgBetaDeviceManagementDeviceCustomAttributeShellScript -BodyParameter $createParameters

                $assignmentsHash = ConvertTo-IntunePolicyAssignment -IncludeDeviceFilter:$true -Assignments $this.Assignments
                if ($createdInstance.Id)
                {
                    Update-DeviceConfigurationPolicyAssignment `
                        -DeviceConfigurationPolicyId $createdInstance.Id `
                        -Targets $assignmentsHash `
                        -Repository 'deviceManagement/deviceCustomAttributeShellScripts' `
                        -RootIdentifier 'deviceManagementScriptAssignments'
                }
            }
            elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Updating the Intune Device Configuration Custom Attribute for macOS with Id {$($this.Id)}"

                $updateParameters = $boundParameters
                foreach ($propertyName in @('CustomAttributeType', 'DisplayName'))
                {
                    $isSpecified = $updateParameters.ContainsKey($propertyName)
                    if ($isSpecified -and $updateParameters.$propertyName -ne $currentInstance.$propertyName)
                    {
                        throw "The $propertyName of the Intune Device Configuration Custom Attribute for macOS {$($this.DisplayName)} cannot be changed after creation."
                    }
                    $updateParameters.Remove($propertyName) | Out-Null
                }

                Update-MgBetaDeviceManagementDeviceCustomAttributeShellScript -DeviceCustomAttributeShellScriptId $currentInstance.Id -BodyParameter $updateParameters | Out-Null

                if ($this.GetBoundParameters().ContainsKey('Assignments'))
                {
                    $assignmentsHash = ConvertTo-IntunePolicyAssignment -IncludeDeviceFilter:$true -Assignments $this.Assignments
                    if ($currentInstance.Id)
                    {
                        Update-DeviceConfigurationPolicyAssignment `
                            -DeviceConfigurationPolicyId $currentInstance.Id `
                            -Targets $assignmentsHash `
                            -Repository 'deviceManagement/deviceCustomAttributeShellScripts' `
                            -RootIdentifier 'deviceManagementScriptAssignments'
                    }
                }
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing the Intune Device Configuration Custom Attribute for macOS with Id {$($this.Id)}"

                Remove-MgBetaDeviceManagementDeviceCustomAttributeShellScript -DeviceCustomAttributeShellScriptId $currentInstance.Id | Out-Null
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

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-MgBetaDeviceManagementDeviceCustomAttributeShellScript -All -Filter $this.Filter -ErrorAction Stop
    }
}

class MSFT_DeviceManagementConfigurationPolicyAssignments
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The type of the target assignment.')]
    [ValidateSet('#microsoft.graph.cloudPcManagementGroupAssignmentTarget', '#microsoft.graph.groupAssignmentTarget', '#microsoft.graph.allLicensedUsersAssignmentTarget', '#microsoft.graph.allDevicesAssignmentTarget', '#microsoft.graph.exclusionGroupAssignmentTarget', '#microsoft.graph.configurationManagerCollectionAssignmentTarget')]
    [System.String] $dataType

    [DscProperty()]
    [System.ComponentModel.Description('The type of filter of the target assignment i.e. Exclude or Include. Possible values are:none, include, exclude.')]
    [ValidateSet('none', 'include', 'exclude')]
    [System.String] $deviceAndAppManagementAssignmentFilterType

    [DscProperty()]
    [System.ComponentModel.Description('The Id of the filter for the target assignment.')]
    [System.String] $deviceAndAppManagementAssignmentFilterId

    [DscProperty()]
    [System.ComponentModel.Description('The display name of the filter for the target assignment.')]
    [System.String] $deviceAndAppManagementAssignmentFilterDisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The group Id that is the target of the assignment.')]
    [System.String] $groupId

    [DscProperty()]
    [System.ComponentModel.Description('The group Display Name that is the target of the assignment.')]
    [System.String] $groupDisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The collection Id that is the target of the assignment.(ConfigMgr)')]
    [System.String] $collectionId
}
