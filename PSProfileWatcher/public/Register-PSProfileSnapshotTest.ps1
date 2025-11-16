<#
    .SYNOPSIS
        Registers the PSProfileWatcher snapshot test for the current user's profile.
    .DESCRIPTION
        Registers the PSProfileWatcher snapshot test for the current user's profile.
    .INPUTS
        None
    .OUTPUTS
        None
    .EXAMPLE
        Register-PSProfileSnapshotTest
    .NOTES
        This function adds Test-PSProfileHash to the beginning of your profile
        to automatically check for profile modifications on each load.
#>

function Register-PSProfileSnapshotTest {
    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
    param()
    
    # Block to insert at top of profile: import module then call the check
    $profileCheckBlock = "Import-Module PSProfileWatcher -ErrorAction SilentlyContinue`nTest-PSProfileSnapshot"
    
    try {
        # Read the current profile content
        $profileContent = Get-Content -Path $profile -Raw -ErrorAction Stop
    }
    catch {
        Write-Error "❌ Could not read profile at '$profile'."
        throw $_.Exception.Message
    }

    # Check if the check (or the import+call) is already in the profile
    if ($profileContent -match 'Test-PSProfileSnapshot' -or $profileContent -match 'Import-Module\s+PSProfileWatcher') {
        Write-Host "⚠️ Profile snapshot test or module import already exists in profile." -ForegroundColor Yellow
        return
    }

    # Add the import+call block to the beginning of the profile
    $newProfileContent = "$profileCheckBlock`n`n$profileContent"

    $actionTarget = "$profile"
    if ($PSCmdlet.ShouldProcess($actionTarget, 'Register PSProfileWatcher snapshot test')) {
        try {
            $newProfileContent | Out-File -FilePath $profile -Encoding UTF8 -Force -ErrorAction Stop
            Write-Host "✅ Profile snapshot test registered successfully at the beginning of '$profile'." -ForegroundColor Green
        }
        catch {
            Write-Error "❌ Could not write profile snapshot test to file."
            throw $_.Exception.Message
        }
    }
    else {
        continue
    }
}
