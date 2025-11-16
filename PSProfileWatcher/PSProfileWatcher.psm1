
<#
    .SYNOPSIS
        Removes orphaned snapshot files that lack their corresponding backup file.
    .DESCRIPTION
        Cleans up hash, metadata, and pre-restore safety backup files that no longer have 
        an associated snapshot backup file. This can happen if backup files are manually 
        deleted or due to incomplete removal operations.
        
        Pre-restore files (.backup.pre-restore) are safety backups created before restoration
        operations. Orphaned pre-restore files are those whose corresponding snapshot no longer exists.
    .INPUTS
        None
    .OUTPUTS
        None
    .EXAMPLE
        Clear-PSProfileSnapshotOrphans

        Removes all orphaned snapshot files (hash, metadata, and pre-restore backups).
    .NOTES
        This is a maintenance function and should be run periodically if manual deletions occur.
        Pre-restore files are automatically cleaned up if their corresponding snapshot backups no longer exist.
#>

function Clear-PSProfileSnapshotOrphans {
    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param()

    try {
        $profilesPath = Split-Path -Path $profile -Parent
        
        # Get all orphan candidate files
        $hashFiles = Get-ChildItem -Path $profilesPath -Filter "*.hash" -ErrorAction Stop
        $metadataFiles = Get-ChildItem -Path $profilesPath -Filter "*.metadata" -ErrorAction Stop
        $preRestoreFiles = Get-ChildItem -Path $profilesPath -Filter "*.backup.pre-restore" -ErrorAction Stop
        $backupFiles = Get-ChildItem -Path $profilesPath -Filter "*.backup" -ErrorAction Stop
        
        if (-not $hashFiles -and -not $metadataFiles -and -not $preRestoreFiles) {
            Write-Host "✅ No orphaned files found." -ForegroundColor Green
            return
        }

        # Extract all GUIDs from backup files for quick lookup (exclude pre-restore files)
        $backupGUIDs = @{}
        foreach ($backupFile in $backupFiles) {
            # Skip pre-restore files when building the backup GUID list
            if ($backupFile.Name -notlike "*.backup.pre-restore") {
                $guid = $backupFile.BaseName -replace '^.*_([a-f0-9\-]+)$', '$1'
                $backupGUIDs[$guid] = $true
            }
        }

        # Find orphaned hash files
        $orphanedHashes = @()
        foreach ($hashFile in $hashFiles) {
            $guid = $hashFile.BaseName -replace '^.*_([a-f0-9\-]+)$', '$1'
            if (-not $backupGUIDs.ContainsKey($guid)) {
                $orphanedHashes += $hashFile
            }
        }

        # Find orphaned metadata files
        $orphanedMetadata = @()
        foreach ($metadataFile in $metadataFiles) {
            $guid = $metadataFile.BaseName -replace '^.*_([a-f0-9\-]+)$', '$1'
            if (-not $backupGUIDs.ContainsKey($guid)) {
                $orphanedMetadata += $metadataFile
            }
        }

        # Find orphaned pre-restore files
        $orphanedPreRestore = @()
        foreach ($preRestoreFile in $preRestoreFiles) {
            # Extract GUID from pre-restore filename (format: profile_GUID.backup.pre-restore)
            $guid = $preRestoreFile.BaseName -replace '^.*_([a-f0-9\-]+)\.backup$', '$1'
            if (-not $backupGUIDs.ContainsKey($guid)) {
                $orphanedPreRestore += $preRestoreFile
            }
        }

        $totalOrphaned = $orphanedHashes.Count + $orphanedMetadata.Count + $orphanedPreRestore.Count

        if ($totalOrphaned -eq 0) {
            Write-Host "✅ No orphaned files found." -ForegroundColor Green
            return
        }

        $orphanSummary = @()
        if ($orphanedHashes.Count -gt 0) { $orphanSummary += "$($orphanedHashes.Count) hash file(s)" }
        if ($orphanedMetadata.Count -gt 0) { $orphanSummary += "$($orphanedMetadata.Count) metadata file(s)" }
        if ($orphanedPreRestore.Count -gt 0) { $orphanSummary += "$($orphanedPreRestore.Count) pre-restore file(s)" }
        
        Write-Host "Found $($orphanSummary -join ', ')" -ForegroundColor Yellow

        # Remove orphaned files
        $removed = 0
        foreach ($hashFile in $orphanedHashes) {
            if ($PSCmdlet.ShouldProcess($hashFile.Name, 'Remove orphaned hash file')) {
                try {
                    Remove-Item -Path $hashFile.FullName -Force -ErrorAction Stop
                    $removed++
                    Write-Host "✅ Removed: $($hashFile.Name)" -ForegroundColor Green
                }
                catch {
                    Write-Error "❌ Could not remove: $($hashFile.Name)"
                }
            }
        }

        foreach ($metadataFile in $orphanedMetadata) {
            if ($PSCmdlet.ShouldProcess($metadataFile.Name, 'Remove orphaned metadata file')) {
                try {
                    Remove-Item -Path $metadataFile.FullName -Force -ErrorAction Stop
                    $removed++
                    Write-Host "✅ Removed: $($metadataFile.Name)" -ForegroundColor Green
                }
                catch {
                    Write-Error "❌ Could not remove: $($metadataFile.Name)"
                }
            }
        }

        foreach ($preRestoreFile in $orphanedPreRestore) {
            if ($PSCmdlet.ShouldProcess($preRestoreFile.Name, 'Remove orphaned pre-restore file')) {
                try {
                    Remove-Item -Path $preRestoreFile.FullName -Force -ErrorAction Stop
                    $removed++
                    Write-Host "✅ Removed: $($preRestoreFile.Name)" -ForegroundColor Green
                }
                catch {
                    Write-Error "❌ Could not remove: $($preRestoreFile.Name)"
                }
            }
        }

        Write-Host "`n✅ Cleanup complete. Removed $removed orphaned file(s)." -ForegroundColor Green
    }
    catch {
        Write-Error "❌ An error occurred while cleaning up orphaned files."
        throw $_.Exception.Message
    }
}
<#
    .SYNOPSIS
        Compares two snapshots or a snapshot with the current profile.
    .DESCRIPTION
        Shows the differences between two snapshots, or between a snapshot and the 
        current profile state. Differences are displayed in a clear side-by-side format.
    .PARAMETER Name1
        The name of the first snapshot (or current profile if this is the only parameter).
        Can be piped from Get-PSProfileSnapshot.
    .PARAMETER Name2
        The name of the second snapshot to compare against the first. If not specified, 
        the current profile is used as the comparison target.
    .PARAMETER GUID1
        The GUID of the first snapshot (alternative to Name1).
        Can be piped from Get-PSProfileSnapshot.
    .PARAMETER GUID2
        The GUID of the second snapshot (alternative to Name2).
    .INPUTS
        None
    .OUTPUTS
        System.Management.Automation.PSCustomObject
        Returns difference objects with properties: InputObject, SideIndicator
    .EXAMPLE
        Compare-PSProfileSnapshot -Name1 "before-change" -Name2 "after-change"

        Shows differences between two named snapshots.
    .EXAMPLE
        Compare-PSProfileSnapshot -Name1 "old-config"

        Shows differences between the "old-config" snapshot and the current profile.
    .EXAMPLE
        Get-PSProfileSnapshot | Where-Object Name -EQ "my-snapshot" | Compare-PSProfileSnapshot

        Shows differences by piping snapshot from Get-PSProfileSnapshot.
    .NOTES
        Use the SideIndicator property to identify which profile each line comes from:
        - "=>" : Line exists in the second/current profile
        - "<=" : Line exists only in the first snapshot
        - "==" : Line exists in both (for reference)
#>

function Compare-PSProfileSnapshot {
    [CmdletBinding(DefaultParameterSetName = 'CompareWithCurrent')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'ByName1', ValueFromPipelineByPropertyName = $true)]
        [Alias('SnapshotName', 'SnapshotName1')]
        [string]$Name1,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByNameBoth')]
        [Alias('SnapshotName2')]
        [string]$Name2,

        [Parameter(Mandatory = $true, ParameterSetName = 'ByGUID1', ValueFromPipelineByPropertyName = $true)]
        [Alias('SnapshotGUID', 'SnapshotGUID1')]
        [guid]$GUID1,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByGUIDBoth')]
        [Alias('SnapshotGUID2')]
        [guid]$GUID2
    )

    try {
        $profilesPath = Split-Path -Path $profile -Parent
        $backupFiles = Get-ChildItem -Path $profilesPath -Filter "*.backup" -ErrorAction Stop

        # Helper function to find a snapshot by name or GUID
        function Get-SnapshotContent {
            param([string]$Name, [guid]$GUID)

            foreach ($backupFile in $backupFiles) {
                $fileGUID = $backupFile.BaseName -replace '^.*_([a-f0-9\-]+)$', '$1'
                
                if ($GUID) {
                    if ($fileGUID -eq $GUID.ToString()) {
                        return Get-Content -Path $backupFile.FullName -Raw -ErrorAction Stop
                    }
                }
                elseif ($Name) {
                    # Check metadata first for custom name
                    $metadataFileName = "$($profile)_$($fileGUID).metadata"
                    if (Test-Path -Path $metadataFileName -ErrorAction SilentlyContinue) {
                        $metadata = Get-Content -Path $metadataFileName -Raw | ConvertFrom-Json -ErrorAction SilentlyContinue
                        if ($metadata.Name -eq $Name) {
                            return Get-Content -Path $backupFile.FullName -Raw -ErrorAction Stop
                        }
                    }
                    
                    # Also check if name matches the timestamp format of CreatedTime
                    $timestampName = $backupFile.CreationTime.ToString("yyyy-MM-dd HH:mm:ss")
                    if ($timestampName -eq $Name) {
                        return Get-Content -Path $backupFile.FullName -Raw -ErrorAction Stop
                    }
                }
            }
            
            return $null
        }

        # Determine which parameter set was used
        $referenceContent = $null
        $comparisonContent = $null
        $referenceLabel = ""
        $comparisonLabel = ""

        switch ($PSCmdlet.ParameterSetName) {
            'ByName1' {
                $referenceContent = Get-SnapshotContent -Name $Name1
                $referenceLabel = "Snapshot: $Name1"
                $comparisonContent = Get-Content -Path $profile -Raw -ErrorAction Stop
                $comparisonLabel = "Current Profile"
            }

            'ByNameBoth' {
                $referenceContent = Get-SnapshotContent -Name $Name1
                $referenceLabel = "Snapshot: $Name1"
                $comparisonContent = Get-SnapshotContent -Name $Name2
                $comparisonLabel = "Snapshot: $Name2"
            }

            'ByGUID1' {
                $referenceContent = Get-SnapshotContent -GUID $GUID1
                $referenceLabel = "Snapshot: $GUID1"
                $comparisonContent = Get-Content -Path $profile -Raw -ErrorAction Stop
                $comparisonLabel = "Current Profile"
            }

            'ByGUIDBoth' {
                $referenceContent = Get-SnapshotContent -GUID $GUID1
                $referenceLabel = "Snapshot: $GUID1"
                $comparisonContent = Get-SnapshotContent -GUID $GUID2
                $comparisonLabel = "Snapshot: $GUID2"
            }
        }

        # Validate that we found the snapshots
        if (-not $referenceContent) {
            Write-Error "❌ Could not find first snapshot."
            return
        }

        if (-not $comparisonContent) {
            Write-Error "❌ Could not find second snapshot or current profile."
            return
        }

        # Split content into lines for comparison
        $referenceSplit = $referenceContent -split "`n"
        $comparisonSplit = $comparisonContent -split "`n"

        # Perform the comparison
        Write-Host "`n----- Comparison: $referenceLabel vs $comparisonLabel -----`n" -ForegroundColor Cyan
        
        $differences = Compare-Object -ReferenceObject $referenceSplit -DifferenceObject $comparisonSplit -IncludeEqual | 
            Where-Object { $_.SideIndicator -ne '==' }

        if ($differences.Count -eq 0) {
            Write-Host "✅ No differences found between the profiles." -ForegroundColor Green
        }
        else {
            Write-Host "Found $($differences.Count) difference(s):`n" -ForegroundColor Yellow
            
            foreach ($diff in $differences) {
                $sideIndicator = $diff.SideIndicator
                if ($sideIndicator -eq '<=') {
                    Write-Host "← Only in $referenceLabel" -ForegroundColor Red
                }
                else {
                    Write-Host "→ Only in $comparisonLabel" -ForegroundColor Green
                }
                Write-Host "   $($diff.InputObject)" -ForegroundColor Gray
                Write-Host ""
            }
        }

        return $differences
    }
    catch {
        Write-Error "❌ An error occurred while comparing snapshots."
        throw $_.Exception.Message
    }
}
<#
    .SYNOPSIS
        Lists all snapshots of the current user's profile with metadata.
    .DESCRIPTION
        Retrieves information about all stored profile snapshots, including timestamp, 
        hash, file size, and any associated metadata. Snapshots are sorted by creation 
        time in descending order (newest first).
    .INPUTS
        None
    .OUTPUTS
        System.Management.Automation.PSCustomObject
        Returns custom objects with the following properties:
        - Name: The snapshot name (custom name or timestamp-based)
        - Path: Full path to the backup file
        - Hash: The SHA256 hash value
        - FileSize: Size of the backup file in bytes
        - CreatedTime: When the snapshot was created
        - Notes: User-provided notes (if any)
    .EXAMPLE
        Get-PSProfileSnapshot

        Lists all profile snapshots with their metadata.
    .EXAMPLE
        Get-PSProfileSnapshot | Format-Table -AutoSize

        Displays snapshots in a formatted table.
    .NOTES
        Snapshots are identified by their .backup and .hash file pairs.
        Snapshots without both files are considered incomplete.
#>

function Get-PSProfileSnapshot {
    [CmdletBinding()]
    param()

    try {
        $profilesPath = Split-Path -Path $profile -Parent
        $backupFiles = Get-ChildItem -Path $profilesPath -Filter "*.backup" -ErrorAction Stop
        
        if (-not $backupFiles) {
            Write-Host "ℹ️  No profile snapshots found." -ForegroundColor Cyan
            return
        }

        $snapshots = @()

        foreach ($backupFile in $backupFiles) {
            # Extract the GUID from the filename (format: profilename_GUID.backup)
            $guid = $backupFile.BaseName -replace '^.*_([a-f0-9\-]+)$', '$1'
            $hashFileName = "$($profile)_$($guid).hash"
            $metadataFileName = "$($profile)_$($guid).metadata"

            # Check if hash file exists
            if (Test-Path -Path $hashFileName -ErrorAction SilentlyContinue) {
                $hashContent = Get-Content -Path $hashFileName -ErrorAction SilentlyContinue
                
                # Try to load metadata if it exists
                $metadata = $null
                if (Test-Path -Path $metadataFileName -ErrorAction SilentlyContinue) {
                    try {
                        $metadata = Get-Content -Path $metadataFileName -Raw | ConvertFrom-Json -ErrorAction SilentlyContinue
                    }
                    catch {
                        # Metadata file is corrupted or invalid JSON, continue without it
                    }
                }

                $snapshotObject = [PSCustomObject]@{
                    Name        = $metadata.Name ?? $backupFile.CreationTime.ToString("yyyy-MM-dd HH:mm:ss")
                    GUID        = [guid]$guid
                    Path        = $backupFile.FullName
                    Hash        = $hashContent ?? "N/A"
                    FileSize    = "$([math]::Round($backupFile.Length / 1KB, 2)) KB"
                    CreatedTime = $backupFile.CreationTime
                    Notes       = $metadata.Notes ?? $null
                }

                $snapshots += $snapshotObject
            }
        }

        # Sort by creation time, newest first
        $snapshots = $snapshots | Sort-Object -Property CreatedTime -Descending

        # Display results
        if ($snapshots.Count -gt 0) {
            Write-Host "✅ Found $($snapshots.Count) profile snapshot(s):" -ForegroundColor Green
        }
        else {
            Write-Host "ℹ️  No valid profile snapshots found (missing hash files)." -ForegroundColor Cyan
        }

        return $snapshots
    }
    catch {
        Write-Error "❌ Could not retrieve profile snapshots."
        throw $_.Exception.Message
    }
}
<#
    .SYNOPSIS
        Creates a new snapshot of the current user's profile.
    .DESCRIPTION
        Creates a new snapshot of the current user's profile for comparison at next run. 
        Snapshots capture both the profile content and its SHA256 hash, and can include 
        optional metadata for organization and documentation.
    .PARAMETER Name
        Optional custom name for the snapshot. If not provided, a timestamp-based name 
        is automatically generated. Examples: "before-major-change", "stable-config", "pre-update"
    .PARAMETER Notes
        Optional notes or description for the snapshot. Useful for documenting why 
        the snapshot was created or what it represents.
    .INPUTS
        None
    .OUTPUTS
        System.Management.Automation.PSCustomObject
        Returns an object with properties: SnapshotName, GUID, HashFile, BackupFile, MetadataFile
    .EXAMPLE
        New-PSProfileSnapshot

        Creates a snapshot with an auto-generated timestamp-based name:
            - Microsoft.VSCode_profile.ps1_83580fb6-fc89-4756-8a58-b1f4d3f3b7ff.hash
            - Microsoft.VSCode_profile.ps1_83580fb6-fc89-4756-8a58-b1f4d3f3b7ff.backup
    .EXAMPLE
        New-PSProfileSnapshot -Name "before-major-change" -Notes "Created before updating PowerShell modules"

        Creates a named snapshot with metadata stored in a JSON file:
            - Microsoft.VSCode_profile.ps1_83580fb6-fc89-4756-8a58-b1f4d3f3b7ff.metadata
    .NOTES
        All snapshots are stored in the same directory as the profile file.
        Use Get-PSProfileSnapshot to list all available snapshots.
#>

function New-PSProfileSnapshot {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $false)]
        [string]$Name,

        [Parameter(Mandatory = $false)]
        [string]$Notes
    )

    $guid = [guid]::NewGuid()
    $profileHashFile = "$($profile)_$($guid).hash"
    $profileBackupFile = "$($profile)_$($guid).backup"
    $metadataFile = "$($profile)_$($guid).metadata"

    try {
        $Hash = Get-FileHash -Path $profile -Algorithm SHA256 -ErrorAction Stop | Select-Object -ExpandProperty Hash 
    }
    catch {
        Write-Warning "⚠️ Could not calculate hash for profile."
        throw $_.Exception.Message
    }

    try {
        $Hash | Out-File -FilePath $profileHashFile -Encoding ASCII -Force -ErrorAction Stop
        Write-Host "✅ Profile snapshot hash saved successfully to '$profileHashFile'." -ForegroundColor Green
    }
    catch {
        Write-Error "❌ Could not write snapshot hash to file."
        throw $_.Exception.Message
    }

    try {
        Copy-Item -Path $profile -Destination $profileBackupFile -Force -ErrorAction Stop
        Write-Host "✅ Profile snapshot saved successfully to '$profileBackupFile'." -ForegroundColor Green
    }
    catch {
        Write-Error "❌ Could not save profile snapshot to '$profileBackupFile'."
        throw $_.Exception.Message
    }

    # If a custom name or notes are provided, create metadata file
    if ($PSBoundParameters.ContainsKey('Name') -or $PSBoundParameters.ContainsKey('Notes')) {
        $snapshotName = $Name ?? (Get-Date -Format "yyyy-MM-dd HH:mm:ss")
        
        $metadata = @{
            Name       = $snapshotName
            GUID       = $guid.ToString()
            CreatedAt  = (Get-Date -Format "yyyy-MM-dd HH:mm:ss K")
            Notes      = $Notes ?? ""
        }

        try {
            $metadata | ConvertTo-Json | Out-File -FilePath $metadataFile -Encoding UTF8 -Force -ErrorAction Stop
            Write-Host "✅ Snapshot metadata saved to '$metadataFile'." -ForegroundColor Green
        }
        catch {
            Write-Warning "⚠️ Could not save snapshot metadata, but snapshot files were created successfully."
        }
    }

    # Get file size in KB format for consistency with Get-PSProfileSnapshot
    $backupFileSizeKB = "$([math]::Round((Get-Item -Path $profileBackupFile).Length / 1KB, 2)) KB"
    
    # Get hash content for consistency with Get-PSProfileSnapshot
    $hashContent = Get-Content -Path $profileHashFile -ErrorAction Stop
    
    return [PSCustomObject]@{
        Name        = $Name ?? (Get-Date -Format "yyyy-MM-dd HH:mm:ss")
        GUID        = $guid
        Path        = $profileBackupFile
        Hash        = $hashContent
        FileSize    = $backupFileSizeKB
        CreatedTime = (Get-Item -Path $profileBackupFile).CreationTime
        Notes       = $Notes ?? $null
    }
}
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
<#
    .SYNOPSIS
        Removes snapshots and all associated files.
    .DESCRIPTION
        Deletes profile snapshots based on various criteria. You can remove snapshots 
        by name, GUID, or apply retention policies to automatically clean up old snapshots.
        Retention policies allow you to keep only the most recent N snapshots or 
        snapshots created within a certain timespan.
        
        When removing a snapshot, ALL associated files are deleted:
        - Backup file (.backup)
        - Hash file (.hash)
        - Metadata file (.metadata)
        - Pre-restore safety backup (.backup.pre-restore)
        
        This prevents orphaned files from accumulating on the filesystem.
    .PARAMETER Name
        The name of a specific snapshot to remove. Can be piped from Get-PSProfileSnapshot.
    .PARAMETER GUID
        The GUID of a specific snapshot to remove. Can be piped from Get-PSProfileSnapshot.
    .PARAMETER KeepLast
        Remove all snapshots except the most recent N snapshots. 
        For example, -KeepLast 3 will keep only the 3 most recent snapshots.
    .PARAMETER OlderThan
        Remove snapshots older than the specified timespan. 
        For example, -OlderThan (New-TimeSpan -Days 30) removes snapshots older than 30 days.
    .INPUTS
        None
    .OUTPUTS
        None
    .EXAMPLE
        Remove-PSProfileSnapshot -Name "old-config"

        Removes the snapshot named "old-config" and all associated files.
    .EXAMPLE
        Get-PSProfileSnapshot | Where-Object Name -EQ "old-config" | Remove-PSProfileSnapshot

        Removes snapshot by piping from Get-PSProfileSnapshot.
    .EXAMPLE
        Remove-PSProfileSnapshot -KeepLast 5

        Removes all snapshots except the 5 most recent ones.
    .EXAMPLE
        Remove-PSProfileSnapshot -OlderThan (New-TimeSpan -Days 30)

        Removes all snapshots older than 30 days.
    .NOTES
        Be cautious when using retention policies. They will remove multiple snapshots.
        Use -WhatIf to preview what would be deleted before executing.
#>

function Remove-PSProfileSnapshot {
    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High', DefaultParameterSetName = 'ByName')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'ByName', ValueFromPipelineByPropertyName = $true)]
        [Alias('SnapshotName')]
        [string]$Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'ByGUID', ValueFromPipelineByPropertyName = $true)]
        [Alias('SnapshotGUID')]
        [guid]$GUID,

        [Parameter(Mandatory = $true, ParameterSetName = 'KeepLast')]
        [int]$KeepLast,

        [Parameter(Mandatory = $true, ParameterSetName = 'OlderThan')]
        [timespan]$OlderThan
    )

    try {
        $profilesPath = Split-Path -Path $profile -Parent
        $backupFiles = Get-ChildItem -Path $profilesPath -Filter "*.backup" -ErrorAction Stop | 
            Sort-Object -Property CreationTime -Descending

        if (-not $backupFiles) {
            Write-Host "ℹ️  No snapshots found to remove." -ForegroundColor Cyan
            return
        }

        $snapshotsToRemove = @()

        switch ($PSCmdlet.ParameterSetName) {
            'ByName' {
                # Remove by snapshot name (either custom name from metadata or timestamp)
                foreach ($backupFile in $backupFiles) {
                    $guid = $backupFile.BaseName -replace '^.*_([a-f0-9\-]+)$', '$1'
                    $metadataFileName = "$($profile)_$($guid).metadata"
                    
                    # Check metadata first for custom name
                    if (Test-Path -Path $metadataFileName -ErrorAction SilentlyContinue) {
                        $metadata = Get-Content -Path $metadataFileName -Raw | ConvertFrom-Json -ErrorAction SilentlyContinue
                        if ($metadata.Name -eq $Name) {
                            $snapshotsToRemove += @{
                                BackupFile = $backupFile
                                GUID       = $guid
                            }
                            break
                        }
                    }
                    
                    # Also check if name matches the timestamp format of CreatedTime
                    $timestampName = $backupFile.CreationTime.ToString("yyyy-MM-dd HH:mm:ss")
                    if ($timestampName -eq $Name) {
                        $snapshotsToRemove += @{
                            BackupFile = $backupFile
                            GUID       = $guid
                        }
                        break
                    }
                }

                if ($snapshotsToRemove.Count -eq 0) {
                    Write-Host "⚠️  No snapshot found with name: $SnapshotName" -ForegroundColor Yellow
                    return
                }
            }

            'ByGUID' {
                # Remove by GUID
                foreach ($backupFile in $backupFiles) {
                    $guid = $backupFile.BaseName -replace '^.*_([a-f0-9\-]+)$', '$1'
                    if ($guid -eq $SnapshotGUID.ToString()) {
                        $snapshotsToRemove += @{
                            BackupFile = $backupFile
                            GUID       = $guid
                        }
                        break
                    }
                }

                if ($snapshotsToRemove.Count -eq 0) {
                    Write-Host "⚠️  No snapshot found with GUID: $SnapshotGUID" -ForegroundColor Yellow
                    return
                }
            }

            'KeepLast' {
                # Keep only the last N snapshots
                if ($KeepLast -lt 1) {
                    Write-Error "❌ KeepLast must be at least 1."
                    return
                }

                if ($backupFiles.Count -le $KeepLast) {
                    Write-Host "ℹ️  You have $($backupFiles.Count) snapshot(s); no removal needed." -ForegroundColor Cyan
                    return
                }

                # Remove all but the last N
                $snapshotsToRemove = @()
                for ($i = $KeepLast; $i -lt $backupFiles.Count; $i++) {
                    $guid = $backupFiles[$i].BaseName -replace '^.*_([a-f0-9\-]+)$', '$1'
                    $snapshotsToRemove += @{
                        BackupFile = $backupFiles[$i]
                        GUID       = $guid
                    }
                }
            }

            'OlderThan' {
                # Remove snapshots older than the specified timespan
                $cutoffTime = (Get-Date) - $OlderThan

                foreach ($backupFile in $backupFiles) {
                    if ($backupFile.CreationTime -lt $cutoffTime) {
                        $guid = $backupFile.BaseName -replace '^.*_([a-f0-9\-]+)$', '$1'
                        $snapshotsToRemove += @{
                            BackupFile = $backupFile
                            GUID       = $guid
                        }
                    }
                }

                if ($snapshotsToRemove.Count -eq 0) {
                    Write-Host "ℹ️  No snapshots found older than $($OlderThan.ToString())." -ForegroundColor Cyan
                    return
                }
            }
        }

        # Remove the identified snapshots and ALL associated files
        foreach ($snapshot in $snapshotsToRemove) {
            $backupFile = $snapshot.BackupFile
            $guid = $snapshot.GUID
            $hashFileName = "$($profile)_$($guid).hash"
            $metadataFileName = "$($profile)_$($guid).metadata"
            $preRestoreFileName = "$($profile)_$($guid).backup.pre-restore"

            $actionTarget = "$($backupFile.Name) and associated files (hash, metadata, pre-restore)"
            if ($PSCmdlet.ShouldProcess($actionTarget, 'Remove')) {
                $filesRemoved = 0
                try {
                    # Remove backup file
                    if (Test-Path -Path $backupFile.FullName -ErrorAction SilentlyContinue) {
                        Remove-Item -Path $backupFile.FullName -Force -ErrorAction Stop
                        $filesRemoved++
                    }

                    # Remove hash file if it exists
                    if (Test-Path -Path $hashFileName -ErrorAction SilentlyContinue) {
                        Remove-Item -Path $hashFileName -Force -ErrorAction Stop
                        $filesRemoved++
                    }

                    # Remove metadata file if it exists
                    if (Test-Path -Path $metadataFileName -ErrorAction SilentlyContinue) {
                        Remove-Item -Path $metadataFileName -Force -ErrorAction Stop
                        $filesRemoved++
                    }

                    # Remove pre-restore safety backup if it exists
                    if (Test-Path -Path $preRestoreFileName -ErrorAction SilentlyContinue) {
                        Remove-Item -Path $preRestoreFileName -Force -ErrorAction Stop
                        $filesRemoved++
                    }

                    Write-Host "✅ Removed snapshot and $filesRemoved associated file(s): $($backupFile.Name)" -ForegroundColor Green
                }
                catch {
                    Write-Error "❌ Could not remove snapshot: $($backupFile.Name)"
                }
            }
        }

        Write-Host "`n✅ Snapshot removal complete." -ForegroundColor Green
    }
    catch {
        Write-Error "❌ An error occurred while removing snapshots."
        throw $_.Exception.Message
    }
}
<#
    .SYNOPSIS
        Restores the current profile from a specific snapshot.
    .DESCRIPTION
        Restores the user's PowerShell profile from a previously saved snapshot. 
        The user can select a snapshot by name or by GUID. The current profile 
        is backed up before restoration in case the restore needs to be undone.
    .PARAMETER Name
        The name of the snapshot to restore from. Use Get-PSProfileSnapshot to 
        list available snapshots. If not specified, the most recent snapshot 
        is used by default. Can be piped from Get-PSProfileSnapshot.
    .PARAMETER GUID
        The GUID of the snapshot to restore. Used as an alternative to Name 
        for precise snapshot identification. Format: 12345678-1234-1234-1234-123456789abc
        Can be piped from Get-PSProfileSnapshot.
    .INPUTS
        None
    .OUTPUTS
        None
    .EXAMPLE
        Restore-PSProfileSnapshot

        Restores the profile from the most recent snapshot.
    .EXAMPLE
        Restore-PSProfileSnapshot -Name "before-major-change"

        Restores the profile from a snapshot with a custom name.
    .EXAMPLE
        Get-PSProfileSnapshot | Where-Object Name -EQ "stable-config" | Restore-PSProfileSnapshot

        Restores profile by piping from Get-PSProfileSnapshot.
    .NOTES
        A safety backup of the current profile is created before restoration.
        If restoration fails, the profile remains unchanged.
#>

function Restore-PSProfileSnapshot {
    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param(
        [Parameter(Mandatory = $false, ValueFromPipelineByPropertyName = $true)]
        [Alias('SnapshotName')]
        [string]$Name,

        [Parameter(Mandatory = $false, ValueFromPipelineByPropertyName = $true)]
        [Alias('SnapshotGUID')]
        [guid]$GUID
    )

    try {
        $profilesPath = Split-Path -Path $profile -Parent
        
        # Find the snapshot to restore
        $snapshotBackupFile = $null

        if ($GUID) {
            # Search by GUID
            $snapshotBackupFile = Get-ChildItem -Path $profilesPath -Filter "*_$($GUID).backup" -ErrorAction Stop | 
                Select-Object -First 1
            
            if (-not $snapshotBackupFile) {
                Write-Error "❌ No snapshot found with GUID: $GUID"
                return
            }
        }
        elseif ($Name) {
            # Search by name (custom name from metadata or timestamp)
            $backupFiles = Get-ChildItem -Path $profilesPath -Filter "*.backup" -ErrorAction Stop
            
            foreach ($backupFile in $backupFiles) {
                $guid = $backupFile.BaseName -replace '^.*_([a-f0-9\-]+)$', '$1'
                $metadataFileName = "$($profile)_$($guid).metadata"
                
                # Check metadata first for custom name
                if (Test-Path -Path $metadataFileName -ErrorAction SilentlyContinue) {
                    $metadata = Get-Content -Path $metadataFileName -Raw | ConvertFrom-Json -ErrorAction SilentlyContinue
                    if ($metadata.Name -eq $Name) {
                        $snapshotBackupFile = $backupFile
                        break
                    }
                }
                
                # Also check if name matches the timestamp format of CreatedTime
                $timestampName = $backupFile.CreationTime.ToString("yyyy-MM-dd HH:mm:ss")
                if ($timestampName -eq $Name) {
                    $snapshotBackupFile = $backupFile
                    break
                }
            }

            if (-not $snapshotBackupFile) {
                Write-Error "❌ No snapshot found with name: $Name"
                return
            }
        }
        else {
            # Use most recent snapshot
            $snapshotBackupFile = Get-ChildItem -Path $profilesPath -Filter "*.backup" -ErrorAction Stop | 
                Sort-Object -Property CreationTime | 
                Select-Object -Last 1
            
            if (-not $snapshotBackupFile) {
                Write-Error "❌ No snapshots available to restore from."
                return
            }
        }

        # Create a pre-restoration backup as safety measure
        $safetyBackupGUID = [guid]::NewGuid()
        $safetyBackupFile = "$($profile)_$($safetyBackupGUID).backup.pre-restore"

        $actionTarget = "profile from snapshot: $($snapshotBackupFile.Name)"
        if ($PSCmdlet.ShouldProcess($actionTarget, 'Restore')) {
            try {
                # Create safety backup
                Copy-Item -Path $profile -Destination $safetyBackupFile -Force -ErrorAction Stop
                
                # Restore from snapshot
                Copy-Item -Path $snapshotBackupFile.FullName -Destination $profile -Force -ErrorAction Stop
                
                Write-Host "✅ Profile restored successfully from snapshot: $($snapshotBackupFile.Name)" -ForegroundColor Green
                Write-Host "ℹ️  A safety backup was created at: $safetyBackupFile" -ForegroundColor Cyan
            }
            catch {
                Write-Error "❌ Could not restore profile from snapshot."
                # Clean up safety backup if restoration failed
                if (Test-Path -Path $safetyBackupFile -ErrorAction SilentlyContinue) {
                    Remove-Item -Path $safetyBackupFile -Force -ErrorAction SilentlyContinue
                }
                throw $_.Exception.Message
            }
        }
    }
    catch {
        Write-Error "❌ An error occurred during snapshot restoration."
        throw $_.Exception.Message
    }
}
function Test-PSProfileSnapshot {
    <#
    .SYNOPSIS
        Test the current user's profile against the latest snapshot
    .DESCRIPTION
        Test the current user's profile against the latest snapshot. 
        This function is designed to be called at the beginning of your PowerShell profile
        to detect if the profile file has been modified since the last snapshot export.
        
        If a mismatch is detected, the user is presented with options to:
        - Accept the new profile and update the snapshot
        - Revert to the last known-good snapshot
        - View the full diff
        - Abort profile loading
    .INPUTS
        None
    .OUTPUTS
        System.Boolean
        Returns $true if the profile hash matches the latest snapshot, $false otherwise.
    .EXAMPLE
        Test-PSProfileSnapshot

        Compares the current profile's hash against the most recently saved snapshot.
    .NOTES
        None
    #>

    try {
        $profilesPath = Split-Path -Path $profile -Parent
        $latestHashFile = Get-ChildItem -Path $profilesPath -Filter "*.hash" -ErrorAction Stop | 
            Sort-Object -Property CreationTime | 
            Select-Object -Last 1
        
        if (-not $latestHashFile) {
            Write-Warning "⚠️ No profile snapshot found. Run 'New-PSProfileSnapshot' first."
            return $false
        }

        $lastProfileHash = Get-Content -Path $latestHashFile.FullName -ErrorAction Stop
    }
    catch {
        Write-Error "❌ Could not read stored snapshot hash."
        throw $_.Exception.Message
    }

    try {
        $currentProfileHash = Get-FileHash -Path $profile -Algorithm SHA256 -ErrorAction Stop | 
            Select-Object -ExpandProperty Hash
    }
    catch {
        Write-Error "❌ Could not calculate current profile hash."
        throw $_.Exception.Message
    }

    if ($lastProfileHash -eq $currentProfileHash) {
        Write-Host "✅ Profile snapshot matches." -ForegroundColor Green
        return $true
    }
    else {
        try {
            Write-Host @"
██████╗ ███████╗██████╗ ██╗    ██╗
██╔══██╗██╔════╝██╔══██╗██║    ██║
██████╔╝███████╗██████╔╝██║ █╗ ██║
██╔═══╝ ╚════██║██╔═══╝ ██║███╗██║
██║     ███████║██║     ╚███╔███╔╝
╚═╝     ╚══════╝╚═╝      ╚══╝╚══╝ 
"@
            
            # Get snapshot metadata
            $snapshotMetadataFile = $latestHashFile.FullName -replace '\.hash$', '.metadata'
            $snapshotDate = $latestHashFile.CreationTime
            
            Write-Host "`n⚠️  PROFILE MISMATCH DETECTED" -ForegroundColor Yellow
            Write-Host "Last snapshot: $($snapshotDate.ToString('yyyy-MM-dd HH:mm:ss'))" -ForegroundColor Yellow
            
            # Get backup and current content for diff
            $latestBackupFile = Get-ChildItem -Path $profilesPath -Filter "*.backup" -ErrorAction Stop | 
                Sort-Object -Property CreationTime | 
                Select-Object -Last 1
            
            $diffAvailable = $false
            if ($latestBackupFile) {
                $lastProfileContent = Get-Content -Path $latestBackupFile.FullName -ErrorAction Stop
                $currentProfileContent = Get-Content -Path $profile -ErrorAction Stop
                $diffAvailable = $true
                
                # Show summary of changes
                $diffSummary = Compare-Object -ReferenceObject $lastProfileContent -DifferenceObject $currentProfileContent
                $additions = @($diffSummary | Where-Object { $_.SideIndicator -eq '=>' }).Count
                $removals = @($diffSummary | Where-Object { $_.SideIndicator -eq '<=' }).Count
                
                Write-Host "`nChanges: +$additions lines, -$removals lines" -ForegroundColor Yellow
            }
            
            # Interactive menu
            $validInput = $false
            while (-not $validInput) {
                Write-Host "`nWhat would you like to do?"
                Write-Host "  [A] Accept new profile (run New-PSProfileSnapshot)"
                Write-Host "  [R] Revert to last snapshot (run Restore-PSProfileSnapshot)"
                if ($diffAvailable) {
                    Write-Host "  [V] View full diff"
                }
                Write-Host "  [Q] Quit (abort profile load)"
                
                $userInput = Read-Host "`nEnter choice (A/R/$(if ($diffAvailable) { 'V/' })Q)"
                $userInput = $userInput.ToUpper()
                
                switch ($userInput) {
                    'A' {
                        Write-Host "`nAccepting new profile and creating snapshot..." -ForegroundColor Green
                        New-PSProfileSnapshot | Out-Null
                        Write-Host "✅ Snapshot updated successfully." -ForegroundColor Green
                        $validInput = $true
                        return $true
                    }
                    'R' {
                        Write-Host "`nAbout to revert profile to snapshot from $($snapshotDate.ToString('yyyy-MM-dd HH:mm:ss'))" -ForegroundColor Yellow
                        $confirmRevert = Read-Host "Continue? (y/N)"
                        if ($confirmRevert -eq 'y' -or $confirmRevert -eq 'Y') {
                            Write-Host "Reverting to snapshot..." -ForegroundColor Green
                            # Extract GUID from the hash file name (format: profile_GUID.hash)
                            $snapshotGUID = $latestHashFile.BaseName -replace '^.*_([a-f0-9\-]+)$', '$1'
                            Restore-PSProfileSnapshot -SnapshotGUID $snapshotGUID -ErrorAction Stop
                            Write-Host "✅ Profile reverted successfully." -ForegroundColor Green
                            Write-Host "`nExiting session to reload the restored profile..." -ForegroundColor Cyan
                            exit 0
                        }
                        else {
                            Write-Host "Revert cancelled." -ForegroundColor Yellow
                        }
                    }
                    'V' {
                        if ($diffAvailable) {
                            Write-Host "`n----- Full Profile Diff -----" -ForegroundColor Cyan
                            Compare-Object -ReferenceObject $lastProfileContent -DifferenceObject $currentProfileContent | 
                                Format-Table -AutoSize @{ Label = "Type"; Expression = { if ($_.SideIndicator -eq '=>') { "NEW" } else { "OLD" } } }, InputObject -Wrap |
                                Out-String | 
                                Write-Host
                            Write-Host "----- End Diff -----`n" -ForegroundColor Cyan
                        }
                        else {
                            Write-Host "No diff available." -ForegroundColor Yellow
                        }
                    }
                    'Q' {
                        Write-Host "Aborting profile load." -ForegroundColor Red
                        exit
                    }
                    default {
                        Write-Host "Invalid input. Please enter A, R, $(if ($diffAvailable) { 'V, ' })or Q." -ForegroundColor Red
                    }
                }
            }
        }
        catch {
            Write-Warning "⚠️ Could not display profile differences: $($_.Exception.Message)"
            return $false
        }
    }
}
function Unregister-PSProfileSnapshotTest {
    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
    param()
    <#
    .SYNOPSIS
        Unregisters the PSProfileWatcher snapshot test from the current user's profile.
    .DESCRIPTION
        Removes the Test-PSProfileHash function call that was added to the beginning 
        of the current user's PowerShell profile by Register-PSProfileSnapshotTest.
    .INPUTS
        None
    .OUTPUTS
        None
    .EXAMPLE
        Unregister-PSProfileSnapshotTest

        Removes the Test-PSProfileHash call from the user's profile.
    .NOTES
        None
    #>
    
    # Block components to remove from the profile: import statement and the check call
    $importLinePattern = 'Import-Module\s+PSProfileWatcher(?:\s+-ErrorAction\s+\w+)?'
    $callLinePattern = 'Test-PSProfileSnapshot'
    
    try {
        # Read the current profile content
        $profileContent = Get-Content -Path $profile -Raw -ErrorAction Stop
    }
    catch {
        Write-Error "❌ Could not read profile at '$profile'."
        throw $_.Exception.Message
    }

    # Check if the test exists in the profile
    if ($profileContent -notmatch $callLinePattern -and $profileContent -notmatch $importLinePattern) {
        Write-Host "⚠️ Profile snapshot test does not exist in profile." -ForegroundColor Yellow
        return
    }

    # Remove the import line and the check call (and any immediate blank lines)
    # Use the pattern variables (not literal strings) when calling -replace so the regex is applied
    $newProfileContent = $profileContent -replace ($importLinePattern + '\r?\n?'), ''
    $newProfileContent = $newProfileContent -replace ($callLinePattern + '\r?\n\s*'), ''

    # Trim any leading blank lines that may remain after removal
    $newProfileContent = $newProfileContent.TrimStart("`r", "`n")

    $actionTarget = "$profile"
    if ($PSCmdlet.ShouldProcess($actionTarget, 'Unregister PSProfileWatcher snapshot test')) {
        try {
            $newProfileContent | Out-File -FilePath $profile -Encoding UTF8 -Force -ErrorAction Stop
            Write-Host "✅ Profile snapshot test unregistered successfully from '$profile'." -ForegroundColor Green
        }
        catch {
            Write-Error "❌ Could not write to profile file."
            throw $_.Exception.Message
        }
    }
    else {
        continue
    }
}
Export-ModuleMember -Function *
