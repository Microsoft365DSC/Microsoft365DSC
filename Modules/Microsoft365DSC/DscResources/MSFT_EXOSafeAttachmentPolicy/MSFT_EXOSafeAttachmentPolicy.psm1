using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class EXOSafeAttachmentPolicy : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The Identity parameter specifies the name of the SafeAttachmentpolicy that you want to modify.')]
    [System.String] $Identity

    [DscProperty()]
    [System.ComponentModel.Description('The Action parameter specifies the action for the Safe Attachments policy.')]
    [ValidateSet('Block', 'Replace', 'Allow', 'DynamicDelivery')]
    [System.String] $Action

    [DscProperty()]
    [System.ComponentModel.Description('The AdminDisplayName parameter specifies a description for the policy.')]
    [System.String] $AdminDisplayName

    [DscProperty()]
    [System.ComponentModel.Description('Specify if this policy should be enabled. Default is $true.')]
    [System.Nullable[System.Boolean]] $Enable

    [DscProperty()]
    [System.ComponentModel.Description('The EnableBlockingEncryptedAttachments parameter specifies whether to quarantine messages that contain encrypted (password-protected) attachments when Safe Attachments can''t scan or detonate them. This setting applies only when Action is set to Block.')]
    [System.Nullable[System.Boolean]] $EnableBlockingEncryptedAttachments

    [DscProperty()]
    [System.ComponentModel.Description('The ExcludedTypesFromBlockingEncryptedAttachments parameter specifies the attachment types to exclude from EnableBlockingEncryptedAttachments. Valid values are: Acrobat (pdf), Archive (zip, gzip, 7z, rar, tar only), Office (doc, docx, xls, xlsx, ppt, pptx only), Others (all other file types).')]
    [System.String[]] $ExcludedTypesFromBlockingEncryptedAttachments

    [DscProperty()]
    [System.ComponentModel.Description('The QuarantineTag specifies the quarantine policy that''s used on messages that are quarantined as malware by Safe Attachments.')]
    [System.String] $QuarantineTag

    [DscProperty()]
    [System.ComponentModel.Description('The QuarantineTagForBlockingEncryptedAttachments parameter specifies the quarantine policy that''s used on messages that are quarantined by EnableBlockingEncryptedAttachments.')]
    [System.String] $QuarantineTagForBlockingEncryptedAttachments

    [DscProperty()]
    [System.ComponentModel.Description('The Redirect parameter specifies whether to send detected malware attachments to another email address. Valid values are: $true: Malware attachments are sent to the email address specified by the RedirectAddress parameter. $false: Malware attachments aren''t sent to another email address. This is the default value.')]
    [System.Nullable[System.Boolean]] $Redirect

    [DscProperty()]
    [System.ComponentModel.Description('The RedirectAddress parameter specifies the email address where detected malware attachments are sent when the Redirect parameter is set to the value $true.')]
    [System.String] $RedirectAddress

    [DscProperty()]
    [System.ComponentModel.Description('Specify if this policy should exist or not.')]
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

    [EXOSafeAttachmentPolicy] Get()
    {
        Write-Verbose -Message "Getting configuration of the Exchange Online Safe Attachment Policy with Identity {$($this.Identity)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Identity -ne $this.Identity)
            {
                $null = $this.Connect('ExchangeOnline')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullReturn = $this.GetBoundParameters()
                $nullReturn.Ensure = 'Absent'

                $SafeAttachmentPolicy = Invoke-M365DSCCommand -ScriptBlock { Get-SafeAttachmentPolicy -Identity $this.Identity -ErrorAction Stop } -SuppressNotFoundError
                if ($null -eq $SafeAttachmentPolicy)
                {
                    Write-Verbose -Message "Could not find the Exchange Online Safe Attachment Policy with Identity {$($this.Identity)}"
                    return $this.AsResult($nullReturn)
                }
            }
            else
            {
                $SafeAttachmentPolicy = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Exchange Online Safe Attachment Policy with Identity {$($this.Identity)}"

            $result = @{
                Ensure                                        = 'Present'
                Identity                                      = $this.Identity
                Action                                        = $SafeAttachmentPolicy.Action
                AdminDisplayName                              = $SafeAttachmentPolicy.AdminDisplayName
                Enable                                        = $SafeAttachmentPolicy.Enable
                EnableBlockingEncryptedAttachments            = $SafeAttachmentPolicy.EnableBlockingEncryptedAttachments
                ExcludedTypesFromBlockingEncryptedAttachments = $SafeAttachmentPolicy.ExcludedTypesFromBlockingEncryptedAttachments
                QuarantineTag                                 = $SafeAttachmentPolicy.QuarantineTag
                QuarantineTagForBlockingEncryptedAttachments  = $SafeAttachmentPolicy.QuarantineTagForBlockingEncryptedAttachments
                Redirect                                      = $SafeAttachmentPolicy.Redirect
                RedirectAddress                               = $SafeAttachmentPolicy.RedirectAddress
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
        Write-Verbose -Message "Setting configuration of the Exchange Online Safe Attachment Policy with Identity {$($this.Identity)}"
        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $null = $this.Connect('ExchangeOnline')

        $SafeAttachmentPolicyParams = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
        $SafeAttachmentPolicyParams.Remove('TenantId') | Out-Null

        $SafeAttachmentPolicy = Invoke-M365DSCCommand -ScriptBlock { Get-SafeAttachmentPolicy -Identity $this.Identity -ErrorAction Stop } -SuppressNotFoundError
        if ($this.Ensure -eq 'Present')
        {
            if ($this.Redirect -eq $true)
            {
                if ([System.String]::IsNullOrEmpty($this.RedirectAddress))
                {
                    throw "RedirectAddress must be specified for the Safe Attachment Policy {$($this.Identity)} because Redirect is set to true."
                }
            }
            else
            {
                $SafeAttachmentPolicyParams.Remove('RedirectAddress') | Out-Null
            }

            if (-not $SafeAttachmentPolicy)
            {
                Write-Verbose -Message "Creating SafeAttachmentPolicy $($this.Identity)."
                $SafeAttachmentPolicyParams += @{
                    Name = $SafeAttachmentPolicyParams.Identity
                }

                $SafeAttachmentPolicyParams.Remove('Identity') | Out-Null
                try
                {
                    New-SafeAttachmentPolicy @SafeAttachmentPolicyParams
                }
                catch
                {
                    try
                    {
                        $this.LogError($_, 'Error updating data:')
                    }
                    catch
                    {
                        Write-Verbose -Message $_
                    }

                    throw
                }
            }
            else
            {
                Write-Verbose -Message "Setting SafeAttachmentPolicy $($this.Identity) with values: $(Convert-M365DscHashtableToString -Hashtable $SafeAttachmentPolicyParams)"
                try
                {
                    Set-SafeAttachmentPolicy @SafeAttachmentPolicyParams
                }
                catch
                {
                    try
                    {
                        $this.LogError($_, 'Error updating data:')
                    }
                    catch
                    {
                        Write-Verbose -Message $_
                    }

                    throw
                }
            }
        }
        elseif ($this.Ensure -eq 'Absent' -and $null -ne $SafeAttachmentPolicy)
        {
            Write-Verbose -Message "Removing SafeAttachmentPolicy $($this.Identity) "
            Remove-SafeAttachmentPolicy -Identity $this.Identity -Confirm:$false -Force
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.String] GetWorkload()
    {
        return 'ExchangeOnline'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        if ($this.SkipMissingCommand('Get-SafeAttachmentPolicy', 'The current tenant doesn''t have access to Safe Attachment Policy APIs.'))
        {
            return @()
        }

        return Get-SafeAttachmentPolicy -ErrorAction Stop
    }
}
