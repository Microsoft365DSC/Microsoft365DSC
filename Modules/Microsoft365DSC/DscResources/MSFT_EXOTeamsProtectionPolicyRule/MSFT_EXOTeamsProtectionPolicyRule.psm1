using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class EXOTeamsProtectionPolicyRule : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Only valid value is ''Yes''.')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty()]
    [System.ComponentModel.Description('The Comments parameter specifies informative comments for the rule, such as what the rule is used for or how it has changed over time. The length of the comment can''t exceed 1024 characters.')]
    [System.String] $Comments

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfRecipientDomainIs parameter specifies an exception to ZAP for Teams protection that looks for recipients of Teams messages with email addresses in the specified domains.')]
    [System.String[]] $ExceptIfRecipientDomainIs

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfSentTo parameter specifies an exception to ZAP for Teams protection that looks for recipients of Teams messages.')]
    [System.String[]] $ExceptIfSentTo

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfSentToMemberOf parameter specifies an exception to ZAP for Teams protection that looks for Teams messages sent to members of distribution groups or mail-enabled security groups.')]
    [System.String[]] $ExceptIfSentToMemberOf

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the Exchange Global Admin')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID tenant used for authentication.')]
    [System.String] $TenantId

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

    [System.Management.Automation.PSCredential] $ApplicationSecret

    [EXOTeamsProtectionPolicyRule] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [EXOTeamsProtectionPolicyRule]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of EXO Teams Protection Policy Rule {$($this.IsSingleInstance)}"

        try
        {
            $null = $this.Connect('ExchangeOnline')

            Confirm-M365DSCDependencies

            $this.AddTelemetry('Get')

            $nullResult = @{
                IsSingleInstance          = 'Yes'
                Comments                  = $null
                ExceptIfRecipientDomainIs = $null
                ExceptIfSentTo            = $null
                ExceptIfSentToMemberOf    = $null
            }

            if (-not $this.ExportedInstance)
            {
                $getValue = Get-TeamsProtectionPolicyRule -ErrorAction SilentlyContinue
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            if ($null -eq $getValue)
            {
                Write-Verbose -Message "No EXO Teams Protection Policy Rule with IsSingleInstance {$($this.IsSingleInstance)} was found"
                return $this.AsResult($nullResult)
            }

            Write-Verbose -Message "Found EXO Teams Protection Policy Rule with IsSingleInstance {$($this.IsSingleInstance)}"

            $result = @{
                Comments                  = $getValue.Comments
                ExceptIfRecipientDomainIs = $getValue.ExceptIfRecipientDomainIs
                ExceptIfSentTo            = $getValue.ExceptIfSentTo
                ExceptIfSentToMemberOf    = $getValue.ExceptIfSentToMemberOf
                IsSingleInstance          = 'Yes'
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

        Write-Verbose -Message "Setting configuration of EXO Teams Protection Policy Rule {$($this.IsSingleInstance)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('ExchangeOnline')

            $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

            $boundParameters.Remove('IsSingleInstance') | Out-Null

            $currentRule = Get-TeamsProtectionPolicyRule -ErrorAction SilentlyContinue
            if ($null -eq $currentRule)
            {
                $policy = Get-TeamsProtectionPolicy

                # Exchange reports a default policy with an empty GUID until the real policy exists.
                # A policy created by name alone has ZAP turned off, unlike that default.
                if ($policy.Guid -eq [System.Guid]::Empty)
                {
                    Write-Verbose -Message 'Creating the Teams Protection Policy that the rule belongs to'
                    $policy = New-TeamsProtectionPolicy -Name 'Teams Protection Policy' `
                        -ZapEnabled $policy.ZapEnabled `
                        -MalwareQuarantineTag $policy.MalwareQuarantineTag `
                        -HighConfidencePhishQuarantineTag $policy.HighConfidencePhishQuarantineTag `
                        -ErrorAction Stop
                }

                Write-Verbose -Message 'Creating new EXO Teams Protection Policy Rule'
                New-TeamsProtectionPolicyRule -Name 'Teams Protection Policy Rule' `
                    -TeamsProtectionPolicy $policy.Identity `
                    @boundParameters `
                    -ErrorAction Stop | Out-Null
            }
            else
            {
                Write-Verbose -Message 'Updating EXO Teams Protection Policy Rule'
                Set-TeamsProtectionPolicyRule -Identity $currentRule.Identity @boundParameters -ErrorAction Stop | Out-Null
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

    [string] Export()
    {
        if ($this.RequiresPowerShellCore())
        {
            return [string] $this.InvokeInPowerShellCore('Export')
        }

        $ConnectionMode = $this.Connect('ExchangeOnline')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        try
        {
            [array] $exportedInstances = Get-TeamsProtectionPolicyRule `
                -ErrorAction Stop

            $dscContent = [System.Text.StringBuilder]::new()
            $i = 1

            if ($exportedInstances.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }

            foreach ($exportedInstance in $exportedInstances)
            {
                if ($null -ne $Global:M365DSCExportResourceInstancesCount)
                {
                    $Global:M365DSCExportResourceInstancesCount++
                }

                Write-M365DSCHost -Message "    |---[$i/$($exportedInstances.Count)] $($exportedInstance.Name)" -DeferWrite

                $Params = @{
                    IsSingleInstance = 'Yes'
                }

                $this.ExportedInstance = $exportedInstance
                $Results = $this.GetForExport($Params)

                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential
                [void]$dscContent.Append($currentDSCBlock)
                Save-M365DSCPartialExport -Content $currentDSCBlock `
                    -FileName $Global:PartialExportFileName

                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
                $i++
            }

            return $dscContent.ToString()
        }
        catch
        {
            Write-M365DSCHost -Message $Global:M365DSCEmojiRedX

            $this.LogError($_, 'Error during Export:')

            throw
        }
    }
}
