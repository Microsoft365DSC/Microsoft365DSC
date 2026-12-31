using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class IntuneDeviceConfigurationBiosPolicyWindows10 : M365DSCIntuneResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('Represents the assignment to the Intune policy.')]
    [MSFT_DeviceManagementConfigurationPolicyAssignments[]] $Assignments

    [DscProperty()]
    [System.ComponentModel.Description('The file content contains custom hardware settings that will be applied to the assigned devices'' BIOS. Max allowed file size is 5KB. Represented as bytes. Required. Specify it in Base64.')]
    [System.String] $ConfigurationFileContent

    [DscProperty()]
    [System.ComponentModel.Description('The description of the hardware configuration. Use this to provide context, purpose, applications, etc of the BIOS configuration profile for your organization''s admins. Max length is 1000 characters. Optional.')]
    [System.String] $Description

    [DscProperty(Key)]
    [System.ComponentModel.Description('The name of the hardware BIOS configuration profile. It serves as user-friendly name to identify hardware BIOS configuration profiles. Max length is 150 characters. Required. Read-Only.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The file name for the BIOS configuration profile''s ConfigurationFileContent. Max length is 150 characters. Required.')]
    [System.String] $FileName

    [DscProperty()]
    [System.ComponentModel.Description('The OEM type associated with BIOS configuration profile''s custom hardware settings. All devices that adheres to profile must be from the same selected OEM. Possible values are Dell, Surface, and Surface dock. Required. Possible values are: dell, surface, surfaceDock. It cannot be changed after the profile is created.')]
    [ValidateSet('dell', 'surface', 'surfaceDock')]
    [System.String] $HardwareConfigurationFormat

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for an entity. Read-only.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('When TRUE, indicates whether the policy-assigned devices'' passwords are disabled. When FALSE, indicates they are enabled. Default is FALSE. Required.')]
    [System.Nullable[System.Boolean]] $PerDevicePasswordDisabled

    [DscProperty()]
    [System.ComponentModel.Description('A list of unique Scope Tag IDs associated with the hardware configuration. Optional.')]
    [System.String[]] $RoleScopeTagIds

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the policy should exist.')]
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

    [IntuneDeviceConfigurationBiosPolicyWindows10] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [IntuneDeviceConfigurationBiosPolicyWindows10]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Intune Device Configuration Bios Policy for Windows10 with Id {$($this.Id)}"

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
                    $getValue = Get-MgBetaDeviceManagementHardwareConfiguration -HardwareConfigurationId $this.Id `
                        -ErrorAction SilentlyContinue
                }

                if ($null -eq $getValue -and -not [System.String]::IsNullOrEmpty($this.DisplayName))
                {
                    $getValue = Get-MgBetaDeviceManagementHardwareConfiguration `
                        -Filter "displayName eq '$($this.DisplayName -replace "'", "''")'" `
                        -ErrorAction SilentlyContinue | Select-Object -First 1
                }

                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the Intune Device Configuration Bios Policy for Windows10 with Id {$($this.Id)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            # Only a read by id returns the content of the configuration file.
            $getValue = Get-MgBetaDeviceManagementHardwareConfiguration -HardwareConfigurationId $getValue.Id `
                -ExpandProperty 'assignments' `
                -ErrorAction Stop

            Write-Verbose -Message "Found the Intune Device Configuration Bios Policy for Windows10 with Id {$($this.Id)}"

            $result = @{
                ConfigurationFileContent    = $getValue.ConfigurationFileContent
                Description                 = $getValue.Description
                DisplayName                 = $getValue.DisplayName
                FileName                    = $getValue.FileName
                HardwareConfigurationFormat = $getValue.HardwareConfigurationFormat
                Id                          = $getValue.Id
                PerDevicePasswordDisabled   = $getValue.PerDevicePasswordDisabled
                RoleScopeTagIds             = Resolve-M365DSCIntuneRoleScopeTagNames -CurrentValues $getValue.RoleScopeTagIds -DesiredValues $this.RoleScopeTagIds
                Ensure                      = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Intune Device Configuration Bios Policy for Windows10 with Id {$($this.Id)}"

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
                Write-Verbose -Message "Creating the Intune Device Configuration Bios Policy for Windows10 with Id {$($this.Id)}"

                $createParameters = $boundParameters

                $createdInstance = New-MgBetaDeviceManagementHardwareConfiguration -BodyParameter $createParameters

                $assignmentsHash = ConvertTo-IntunePolicyAssignment -IncludeDeviceFilter:$true -Assignments $this.Assignments
                if ($createdInstance.Id)
                {
                    Update-DeviceConfigurationPolicyAssignment `
                        -DeviceConfigurationPolicyId $createdInstance.Id `
                        -Targets $assignmentsHash `
                        -Repository 'deviceManagement/hardwareConfigurations' `
                        -RootIdentifier 'hardwareConfigurationAssignments'
                }
            }
            elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Updating the Intune Device Configuration Bios Policy for Windows10 with Id {$($this.Id)}"

                $updateParameters = $boundParameters
                $isSpecified = $updateParameters.ContainsKey('HardwareConfigurationFormat')
                if ($isSpecified -and $this.HardwareConfigurationFormat -ne $currentInstance.HardwareConfigurationFormat)
                {
                    throw "The HardwareConfigurationFormat of the Intune Device Configuration Bios Policy for Windows10 {$($this.DisplayName)} cannot be changed after creation."
                }
                $updateParameters.Remove('HardwareConfigurationFormat') | Out-Null

                Update-MgBetaDeviceManagementHardwareConfiguration -HardwareConfigurationId $currentInstance.Id -BodyParameter $updateParameters | Out-Null

                if ($this.GetBoundParameters().ContainsKey('Assignments'))
                {
                    $assignmentsHash = ConvertTo-IntunePolicyAssignment -IncludeDeviceFilter:$true -Assignments $this.Assignments
                    if ($currentInstance.Id)
                    {
                        Update-DeviceConfigurationPolicyAssignment `
                            -DeviceConfigurationPolicyId $currentInstance.Id `
                            -Targets $assignmentsHash `
                            -Repository 'deviceManagement/hardwareConfigurations' `
                            -RootIdentifier 'hardwareConfigurationAssignments'
                    }
                }
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing the Intune Device Configuration Bios Policy for Windows10 with Id {$($this.Id)}"

                Remove-MgBetaDeviceManagementHardwareConfiguration -HardwareConfigurationId $currentInstance.Id | Out-Null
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
        return Get-MgBetaDeviceManagementHardwareConfiguration -All -Filter $this.Filter -ErrorAction Stop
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
