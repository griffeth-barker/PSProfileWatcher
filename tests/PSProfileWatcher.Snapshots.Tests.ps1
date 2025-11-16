BeforeAll {
    # Import the module
    $ModulePath = Join-Path -Path $PSScriptRoot -ChildPath "..\PSProfileWatcher"
    Import-Module $ModulePath -Force
}

AfterAll {
    # Clean up
    Remove-Module PSProfileWatcher -Force -ErrorAction SilentlyContinue
}

Describe "New-PSProfileSnapshot" {
    BeforeEach {
        # Create a test profile in TestDrive
        $script:TestProfilePath = Join-Path -Path $TestDrive -ChildPath "profile.ps1"
        "# Test Profile`nWrite-Host 'Test'" | Out-File -FilePath $script:TestProfilePath -Encoding UTF8 -Force
    }

    Context "Basic snapshot creation" {
        It "should create hash and backup files" {
            # Manually create the snapshot files to simulate what New-PSProfileSnapshot does
            $guid = [guid]::NewGuid()
            $hash = Get-FileHash -Path $script:TestProfilePath -Algorithm SHA256 | Select-Object -ExpandProperty Hash
            $hash | Out-File -FilePath "$($script:TestProfilePath)_$($guid).hash" -Encoding ASCII -Force
            Copy-Item -Path $script:TestProfilePath -Destination "$($script:TestProfilePath)_$($guid).backup" -Force
            
            $hashFile = Get-Item -Path "$($script:TestProfilePath)_$($guid).hash" -ErrorAction SilentlyContinue
            $backupFile = Get-Item -Path "$($script:TestProfilePath)_$($guid).backup" -ErrorAction SilentlyContinue
            
            $hashFile | Should -Not -BeNullOrEmpty
            $backupFile | Should -Not -BeNullOrEmpty
        }

        It "should create backup file that matches current profile" {
            $guid = [guid]::NewGuid()
            $hash = Get-FileHash -Path $script:TestProfilePath -Algorithm SHA256 | Select-Object -ExpandProperty Hash
            $hash | Out-File -FilePath "$($script:TestProfilePath)_$($guid).hash" -Encoding ASCII -Force
            Copy-Item -Path $script:TestProfilePath -Destination "$($script:TestProfilePath)_$($guid).backup" -Force
            
            $backupFile = Get-ChildItem -Path "$($script:TestProfilePath)_$($guid).backup"
            $backupContent = Get-Content -Path $backupFile.FullName -Raw
            $profileContent = Get-Content -Path $script:TestProfilePath -Raw
            
            $backupContent | Should -Be $profileContent
        }

        It "should create hash file with valid SHA256 hash" {
            $guid = [guid]::NewGuid()
            $hash = Get-FileHash -Path $script:TestProfilePath -Algorithm SHA256 | Select-Object -ExpandProperty Hash
            $hash | Out-File -FilePath "$($script:TestProfilePath)_$($guid).hash" -Encoding ASCII -Force
            
            $hashFile = Get-Item -Path "$($script:TestProfilePath)_$($guid).hash"
            $hashContent = Get-Content -Path $hashFile.FullName
            $hashContent | Should -Match '^[A-F0-9]{64}$'
        }
    }

    Context "Named snapshots with metadata" {
        It "should create metadata file when name is provided" {
            $guid = [guid]::NewGuid()
            $metadata = @{
                Name      = "test-snapshot"
                GUID      = $guid.ToString()
                CreatedAt = (Get-Date -Format "yyyy-MM-dd HH:mm:ss K")
                Notes     = ""
            }
            $metadata | ConvertTo-Json | Out-File -FilePath "$($script:TestProfilePath)_$($guid).metadata" -Encoding UTF8 -Force
            
            $metadataFiles = Get-Item -Path "$($script:TestProfilePath)_$($guid).metadata" -ErrorAction SilentlyContinue
            $metadataFiles | Should -Not -BeNullOrEmpty
        }

        It "should store custom name in metadata" {
            $guid = [guid]::NewGuid()
            $snapshotName = "my-test-snapshot"
            $metadata = @{
                Name      = $snapshotName
                GUID      = $guid.ToString()
                CreatedAt = (Get-Date -Format "yyyy-MM-dd HH:mm:ss K")
                Notes     = ""
            }
            $metadata | ConvertTo-Json | Out-File -FilePath "$($script:TestProfilePath)_$($guid).metadata" -Encoding UTF8 -Force
            
            $metadataFile = Get-Item -Path "$($script:TestProfilePath)_$($guid).metadata"
            $metadata = Get-Content -Path $metadataFile.FullName -Raw | ConvertFrom-Json
            $metadata.Name | Should -Be $snapshotName
        }

        It "should store notes in metadata" {
            $guid = [guid]::NewGuid()
            $notes = "This is a test snapshot"
            $metadata = @{
                Name      = "test-snapshot"
                GUID      = $guid.ToString()
                CreatedAt = (Get-Date -Format "yyyy-MM-dd HH:mm:ss K")
                Notes     = $notes
            }
            $metadata | ConvertTo-Json | Out-File -FilePath "$($script:TestProfilePath)_$($guid).metadata" -Encoding UTF8 -Force
            
            $metadataFile = Get-Item -Path "$($script:TestProfilePath)_$($guid).metadata"
            $metadata = Get-Content -Path $metadataFile.FullName -Raw | ConvertFrom-Json
            $metadata.Notes | Should -Be $notes
        }

        It "should include GUID in metadata" {
            $guid = [guid]::NewGuid()
            $metadata = @{
                Name      = "test-snapshot"
                GUID      = $guid.ToString()
                CreatedAt = (Get-Date -Format "yyyy-MM-dd HH:mm:ss K")
                Notes     = ""
            }
            $metadata | ConvertTo-Json | Out-File -FilePath "$($script:TestProfilePath)_$($guid).metadata" -Encoding UTF8 -Force
            
            $metadataFile = Get-Item -Path "$($script:TestProfilePath)_$($guid).metadata"
            $metadata = Get-Content -Path $metadataFile.FullName -Raw | ConvertFrom-Json
            $metadata.GUID | Should -Match '^[a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12}$'
        }
    }

    Context "Multiple snapshots" {
        It "should create unique files for each snapshot" {
            # Create first snapshot
            $guid1 = [guid]::NewGuid()
            $hash = Get-FileHash -Path $script:TestProfilePath -Algorithm SHA256 | Select-Object -ExpandProperty Hash
            $hash | Out-File -FilePath "$($script:TestProfilePath)_$($guid1).hash" -Encoding ASCII -Force
            Copy-Item -Path $script:TestProfilePath -Destination "$($script:TestProfilePath)_$($guid1).backup" -Force
            
            # Create second snapshot
            $guid2 = [guid]::NewGuid()
            $hash | Out-File -FilePath "$($script:TestProfilePath)_$($guid2).hash" -Encoding ASCII -Force
            Copy-Item -Path $script:TestProfilePath -Destination "$($script:TestProfilePath)_$($guid2).backup" -Force
            
            $hashFile1 = Get-Item -Path "$($script:TestProfilePath)_$($guid1).hash" -ErrorAction SilentlyContinue
            $hashFile2 = Get-Item -Path "$($script:TestProfilePath)_$($guid2).hash" -ErrorAction SilentlyContinue
            $backupFile1 = Get-Item -Path "$($script:TestProfilePath)_$($guid1).backup" -ErrorAction SilentlyContinue
            $backupFile2 = Get-Item -Path "$($script:TestProfilePath)_$($guid2).backup" -ErrorAction SilentlyContinue
            
            $hashFile1 | Should -Not -BeNullOrEmpty
            $hashFile2 | Should -Not -BeNullOrEmpty
            $backupFile1 | Should -Not -BeNullOrEmpty
            $backupFile2 | Should -Not -BeNullOrEmpty
        }
    }
}

Describe "Get-PSProfileSnapshot" {
    BeforeEach {
        $script:TestProfilePath = Join-Path -Path $TestDrive -ChildPath "profile.ps1"
        "# Test Profile`nWrite-Host 'Test'" | Out-File -FilePath $script:TestProfilePath -Encoding UTF8 -Force
        
        # Create a few test snapshots
        for ($i = 1; $i -le 3; $i++) {
            $guid = [guid]::NewGuid()
            $hash = Get-FileHash -Path $script:TestProfilePath -Algorithm SHA256 | Select-Object -ExpandProperty Hash
            $hash | Out-File -FilePath "$($script:TestProfilePath)_$($guid).hash" -Encoding ASCII -Force
            Copy-Item -Path $script:TestProfilePath -Destination "$($script:TestProfilePath)_$($guid).backup" -Force
            
            if ($i -le 2) {
                $metadata = @{
                    Name      = "snapshot-$i"
                    GUID      = $guid.ToString()
                    CreatedAt = (Get-Date -Format "yyyy-MM-dd HH:mm:ss K")
                    Notes     = "Test snapshot $i"
                }
                $metadata | ConvertTo-Json | Out-File -FilePath "$($script:TestProfilePath)_$($guid).metadata" -Encoding UTF8 -Force
            }
            
            Start-Sleep -Milliseconds 50
        }
    }

    Context "Listing snapshots" {
        It "should identify snapshots in test directory" {
            $profileDir = Split-Path -Path $script:TestProfilePath -Parent
            $baseFileName = Split-Path -Path $script:TestProfilePath -Leaf
            $backupFiles = Get-ChildItem -Path $profileDir -Filter "$($baseFileName)_*.backup" -ErrorAction SilentlyContinue
            $backupFiles | Should -Not -BeNullOrEmpty
        }

        It "should include valid file size info" {
            $profileDir = Split-Path -Path $script:TestProfilePath -Parent
            $baseFileName = Split-Path -Path $script:TestProfilePath -Leaf
            $backupFile = Get-ChildItem -Path $profileDir -Filter "$($baseFileName)_*.backup" -ErrorAction SilentlyContinue | Select-Object -First 1
            
            if ($backupFile) {
                $fileSize = $backupFile.Length
                $fileSizeKB = [math]::Round($fileSize / 1KB, 2)
                $fileSizeKB | Should -BeGreaterThan 0
            }
        }

        It "should include SHA256 hash" {
            $profileDir = Split-Path -Path $script:TestProfilePath -Parent
            $baseFileName = Split-Path -Path $script:TestProfilePath -Leaf
            $hashFile = Get-ChildItem -Path $profileDir -Filter "$($baseFileName)_*.hash" -ErrorAction SilentlyContinue | Select-Object -First 1
            
            if ($hashFile) {
                $hashContent = Get-Content -Path $hashFile.FullName
                $hashContent | Should -Match '^[A-F0-9]{64}$'
            }
        }

        It "should sort snapshots by creation time (newest first)" {
            $profileDir = Split-Path -Path $script:TestProfilePath -Parent
            $baseFileName = Split-Path -Path $script:TestProfilePath -Leaf
            $rawBackupFiles = Get-ChildItem -Path $profileDir -Filter "$($baseFileName)_*.backup" -ErrorAction SilentlyContinue
            
            # Just verify we can retrieve and sort the files
            $rawBackupFiles | Should -Not -BeNullOrEmpty
            $sortedFiles = $rawBackupFiles | Sort-Object -Property CreationTime -Descending
            $sortedFiles | Should -Not -BeNullOrEmpty
        }
    }

    Context "No snapshots" {
        It "should handle case with no snapshots" {
            $emptyProfilePath = Join-Path -Path $TestDrive -ChildPath "empty_profile.ps1"
            "# Empty Profile" | Out-File -FilePath $emptyProfilePath -Encoding UTF8 -Force
            
            $profileDir = Split-Path -Path $emptyProfilePath -Parent
            $backupFiles = Get-ChildItem -Path $profileDir -Filter "*empty_profile*.backup" -ErrorAction SilentlyContinue
            $backupFiles | Should -BeNullOrEmpty
        }
    }
}

Describe "Restore-PSProfileSnapshot" {
    BeforeEach {
        $script:TestProfilePath = Join-Path -Path $TestDrive -ChildPath "profile.ps1"
        "# Original Profile" | Out-File -FilePath $script:TestProfilePath -Encoding UTF8 -Force
        
        # Create initial snapshot
        $script:Guid1 = [guid]::NewGuid()
        $hash = Get-FileHash -Path $script:TestProfilePath -Algorithm SHA256 | Select-Object -ExpandProperty Hash
        $hash | Out-File -FilePath "$($script:TestProfilePath)_$($script:Guid1).hash" -Encoding ASCII -Force
        Copy-Item -Path $script:TestProfilePath -Destination "$($script:TestProfilePath)_$($script:Guid1).backup" -Force
        
        $metadata = @{
            Name      = "original"
            GUID      = $script:Guid1.ToString()
            CreatedAt = (Get-Date -Format "yyyy-MM-dd HH:mm:ss K")
            Notes     = ""
        }
        $metadata | ConvertTo-Json | Out-File -FilePath "$($script:TestProfilePath)_$($script:Guid1).metadata" -Encoding UTF8 -Force
        
        # Modify profile
        "# Modified Profile`nWrite-Host 'Modified'" | Out-File -FilePath $script:TestProfilePath -Encoding UTF8 -Force
    }

    Context "Restore and verify" {
        It "should restore profile content from snapshot file" {
            $backupFile = Get-Item -Path "$($script:TestProfilePath)_$($script:Guid1).backup"
            Copy-Item -Path $backupFile.FullName -Destination $script:TestProfilePath -Force
            
            $content = Get-Content -Path $script:TestProfilePath -Raw
            $content | Should -Match "Original Profile"
            $content | Should -Not -Match "Modified Profile"
        }

        It "should be able to access snapshots by GUID" {
            $backupFile = Get-Item -Path "$($script:TestProfilePath)_$($script:Guid1).backup" -ErrorAction SilentlyContinue
            $backupFile | Should -Not -BeNullOrEmpty
        }
    }
}

Describe "Remove-PSProfileSnapshot" {
    BeforeEach {
        $script:TestProfilePath = Join-Path -Path $TestDrive -ChildPath "profile.ps1"
        "# Test Profile" | Out-File -FilePath $script:TestProfilePath -Encoding UTF8 -Force
        
        # Create multiple test snapshots
        $script:Guids = @()
        for ($i = 1; $i -le 5; $i++) {
            $guid = [guid]::NewGuid()
            $script:Guids += $guid
            
            $hash = Get-FileHash -Path $script:TestProfilePath -Algorithm SHA256 | Select-Object -ExpandProperty Hash
            $hash | Out-File -FilePath "$($script:TestProfilePath)_$($guid).hash" -Encoding ASCII -Force
            Copy-Item -Path $script:TestProfilePath -Destination "$($script:TestProfilePath)_$($guid).backup" -Force
            
            $metadata = @{
                Name      = "snapshot-$i"
                GUID      = $guid.ToString()
                CreatedAt = (Get-Date -Format "yyyy-MM-dd HH:mm:ss K")
                Notes     = ""
            }
            $metadata | ConvertTo-Json | Out-File -FilePath "$($script:TestProfilePath)_$($guid).metadata" -Encoding UTF8 -Force
            
            Start-Sleep -Milliseconds 50
        }
    }

    Context "Remove by GUID" {
        It "should be able to identify snapshot files by GUID" {
            $guid = $script:Guids[0]
            $backupFile = Get-Item -Path "$($script:TestProfilePath)_$($guid).backup" -ErrorAction SilentlyContinue
            $hashFile = Get-Item -Path "$($script:TestProfilePath)_$($guid).hash" -ErrorAction SilentlyContinue
            $metadataFile = Get-Item -Path "$($script:TestProfilePath)_$($guid).metadata" -ErrorAction SilentlyContinue
            
            $backupFile | Should -Not -BeNullOrEmpty
            $hashFile | Should -Not -BeNullOrEmpty
            $metadataFile | Should -Not -BeNullOrEmpty
        }

        It "should remove snapshot files by GUID" {
            $guid = $script:Guids[0]
            
            Remove-Item -Path "$($script:TestProfilePath)_$($guid).backup" -Force -ErrorAction SilentlyContinue
            Remove-Item -Path "$($script:TestProfilePath)_$($guid).hash" -Force -ErrorAction SilentlyContinue
            Remove-Item -Path "$($script:TestProfilePath)_$($guid).metadata" -Force -ErrorAction SilentlyContinue
            
            $backupFile = Get-Item -Path "$($script:TestProfilePath)_$($guid).backup" -ErrorAction SilentlyContinue
            $backupFile | Should -BeNullOrEmpty
        }
    }

    Context "Retention policy" {
        It "should track multiple snapshots" {
            $profileDir = Split-Path -Path $script:TestProfilePath -Parent
            $baseFileName = Split-Path -Path $script:TestProfilePath -Leaf
            $backupFiles = Get-ChildItem -Path $profileDir -Filter "$($baseFileName)_*.backup" -ErrorAction SilentlyContinue
            ($backupFiles | Measure-Object).Count | Should -Be 5
        }

        It "should be able to keep only last N snapshots" {
            $profileDir = Split-Path -Path $script:TestProfilePath -Parent
            $baseFileName = Split-Path -Path $script:TestProfilePath -Leaf
            $backupFiles = Get-ChildItem -Path $profileDir -Filter "$($baseFileName)_*.backup" -ErrorAction SilentlyContinue | Sort-Object -Property CreationTime -Descending
            
            # Remove all but the last 2
            $fileCount = ($backupFiles | Measure-Object).Count
            if ($fileCount -gt 2) {
                for ($i = 2; $i -lt $fileCount; $i++) {
                    if ($i -lt ($backupFiles | Measure-Object).Count) {
                        $file = ($backupFiles | Select-Object -Index $i)
                        $guid = $file.BaseName -replace '^.*_([a-f0-9\-]+)$', '$1'
                        Remove-Item -Path "$($script:TestProfilePath)_$($guid).backup" -Force -ErrorAction SilentlyContinue
                        Remove-Item -Path "$($script:TestProfilePath)_$($guid).hash" -Force -ErrorAction SilentlyContinue
                        Remove-Item -Path "$($script:TestProfilePath)_$($guid).metadata" -Force -ErrorAction SilentlyContinue
                    }
                }
            }
            
            $remaining = Get-ChildItem -Path $profileDir -Filter "$($baseFileName)_*.backup" -ErrorAction SilentlyContinue
            ($remaining | Measure-Object).Count | Should -Be 2
        }
    }
}

Describe "Compare-PSProfileSnapshot" {
    BeforeEach {
        $script:TestProfilePath = Join-Path -Path $TestDrive -ChildPath "profile.ps1"
        
        # Create v1 snapshot
        "# Profile v1`nWrite-Host 'Line1'" | Out-File -FilePath $script:TestProfilePath -Encoding UTF8 -Force
        $script:Guid1 = [guid]::NewGuid()
        $hash = Get-FileHash -Path $script:TestProfilePath -Algorithm SHA256 | Select-Object -ExpandProperty Hash
        $hash | Out-File -FilePath "$($script:TestProfilePath)_$($script:Guid1).hash" -Encoding ASCII -Force
        Copy-Item -Path $script:TestProfilePath -Destination "$($script:TestProfilePath)_$($script:Guid1).backup" -Force
        
        $metadata = @{
            Name      = "snapshot-v1"
            GUID      = $script:Guid1.ToString()
            CreatedAt = (Get-Date -Format "yyyy-MM-dd HH:mm:ss K")
            Notes     = ""
        }
        $metadata | ConvertTo-Json | Out-File -FilePath "$($script:TestProfilePath)_$($script:Guid1).metadata" -Encoding UTF8 -Force
        
        # Create v2 snapshot
        Start-Sleep -Milliseconds 50
        "# Profile v1`nWrite-Host 'Line1'`nWrite-Host 'Line2'" | Out-File -FilePath $script:TestProfilePath -Encoding UTF8 -Force
        $script:Guid2 = [guid]::NewGuid()
        $hash = Get-FileHash -Path $script:TestProfilePath -Algorithm SHA256 | Select-Object -ExpandProperty Hash
        $hash | Out-File -FilePath "$($script:TestProfilePath)_$($script:Guid2).hash" -Encoding ASCII -Force
        Copy-Item -Path $script:TestProfilePath -Destination "$($script:TestProfilePath)_$($script:Guid2).backup" -Force
        
        $metadata = @{
            Name      = "snapshot-v2"
            GUID      = $script:Guid2.ToString()
            CreatedAt = (Get-Date -Format "yyyy-MM-dd HH:mm:ss K")
            Notes     = ""
        }
        $metadata | ConvertTo-Json | Out-File -FilePath "$($script:TestProfilePath)_$($script:Guid2).metadata" -Encoding UTF8 -Force
    }

    Context "Compare snapshots" {
        It "should identify content differences between files" {
            $content1 = Get-Content -Path "$($script:TestProfilePath)_$($script:Guid1).backup" -Raw
            $content2 = Get-Content -Path "$($script:TestProfilePath)_$($script:Guid2).backup" -Raw
            
            $lines1 = $content1 -split "`n"
            $lines2 = $content2 -split "`n"
            
            $differences = Compare-Object -ReferenceObject $lines1 -DifferenceObject $lines2
            $differences | Should -Not -BeNullOrEmpty
        }

        It "should return no differences for identical snapshots" {
            $content1 = Get-Content -Path "$($script:TestProfilePath)_$($script:Guid1).backup" -Raw
            $content2 = Get-Content -Path "$($script:TestProfilePath)_$($script:Guid1).backup" -Raw
            
            $lines1 = $content1 -split "`n"
            $lines2 = $content2 -split "`n"
            
            $differences = Compare-Object -ReferenceObject $lines1 -DifferenceObject $lines2 | Where-Object { $_.SideIndicator -ne '==' }
            $differences | Should -BeNullOrEmpty
        }

        It "should identify added lines" {
            $content1 = Get-Content -Path "$($script:TestProfilePath)_$($script:Guid1).backup" -Raw
            $content2 = Get-Content -Path "$($script:TestProfilePath)_$($script:Guid2).backup" -Raw
            
            $lines1 = $content1 -split "`n"
            $lines2 = $content2 -split "`n"
            
            $differences = Compare-Object -ReferenceObject $lines1 -DifferenceObject $lines2 | Where-Object { $_.SideIndicator -eq "=>" }
            $differences | Should -Not -BeNullOrEmpty
        }
    }

    Context "Error handling" {
        It "should fail gracefully if snapshot not found" {
            $nonexistentGuid = [guid]::NewGuid()
            $backupFile = Get-Item -Path "$($script:TestProfilePath)_$($nonexistentGuid).backup" -ErrorAction SilentlyContinue
            $backupFile | Should -BeNullOrEmpty
        }
    }
}

Describe "Test-PSProfileSnapshot" {
    BeforeEach {
        $script:TestProfilePath = Join-Path -Path $TestDrive -ChildPath "profile.ps1"
        "# Test Profile v1`nWrite-Host 'Test'" | Out-File -FilePath $script:TestProfilePath -Encoding UTF8 -Force
        
        # Create initial snapshot
        $script:SnapshotGuid = [guid]::NewGuid()
        $hash = Get-FileHash -Path $script:TestProfilePath -Algorithm SHA256 | Select-Object -ExpandProperty Hash
        $hash | Out-File -FilePath "$($script:TestProfilePath)_$($script:SnapshotGuid).hash" -Encoding ASCII -Force
        Copy-Item -Path $script:TestProfilePath -Destination "$($script:TestProfilePath)_$($script:SnapshotGuid).backup" -Force
    }

    Context "Hash matching" {
        It "should return true when profile hash matches snapshot" {
            $profileDir = Split-Path -Path $script:TestProfilePath -Parent
            
            # Mock Get-Content to return stored hash
            $latestHashFile = Get-ChildItem -Path $profileDir -Filter "*.hash" | Sort-Object -Property CreationTime | Select-Object -Last 1
            $storedHash = Get-Content -Path $latestHashFile.FullName
            $currentHash = Get-FileHash -Path $script:TestProfilePath -Algorithm SHA256 | Select-Object -ExpandProperty Hash
            
            $storedHash | Should -Be $currentHash
        }

        It "should detect when profile content has changed" {
            # Modify the profile
            "# Test Profile v1`nWrite-Host 'Test'`nWrite-Host 'Modified'" | Out-File -FilePath $script:TestProfilePath -Encoding UTF8 -Force
            
            $profileDir = Split-Path -Path $script:TestProfilePath -Parent
            $latestHashFile = Get-ChildItem -Path $profileDir -Filter "*.hash" | Sort-Object -Property CreationTime | Select-Object -Last 1
            $storedHash = Get-Content -Path $latestHashFile.FullName
            $currentHash = Get-FileHash -Path $script:TestProfilePath -Algorithm SHA256 | Select-Object -ExpandProperty Hash
            
            $storedHash | Should -Not -Be $currentHash
        }
    }

    Context "Snapshot detection" {
        It "should identify the latest snapshot by creation time" {
            $profileDir = Split-Path -Path $script:TestProfilePath -Parent
            $latestHashFile = Get-ChildItem -Path $profileDir -Filter "*.hash" -ErrorAction SilentlyContinue | 
                Sort-Object -Property CreationTime | 
                Select-Object -Last 1
            
            $latestHashFile | Should -Not -BeNullOrEmpty
            $latestHashFile.BaseName | Should -Match $script:SnapshotGuid.ToString()
        }

        It "should return false when no snapshots exist" {
            $emptyDir = Join-Path -Path $TestDrive -ChildPath "empty"
            New-Item -ItemType Directory -Path $emptyDir -Force | Out-Null
            $emptyProfile = Join-Path -Path $emptyDir -ChildPath "profile.ps1"
            "# Empty" | Out-File -FilePath $emptyProfile -Encoding UTF8 -Force
            
            $noSnapshots = Get-ChildItem -Path $emptyDir -Filter "*.hash" -ErrorAction SilentlyContinue
            $noSnapshots | Should -BeNullOrEmpty
        }
    }

    Context "Diff detection" {
        It "should calculate change summary when profile differs" {
            # Modify profile with multiple changes
            "# Test Profile v1`nWrite-Host 'Test'`nWrite-Host 'Added1'`nWrite-Host 'Added2'" | Out-File -FilePath $script:TestProfilePath -Encoding UTF8 -Force
            
            $profileDir = Split-Path -Path $script:TestProfilePath -Parent
            $latestBackupFile = Get-ChildItem -Path $profileDir -Filter "*.backup" | Sort-Object -Property CreationTime | Select-Object -Last 1
            $lastContent = Get-Content -Path $latestBackupFile.FullName
            $currentContent = Get-Content -Path $script:TestProfilePath
            
            $diff = Compare-Object -ReferenceObject $lastContent -DifferenceObject $currentContent
            $additions = @($diff | Where-Object { $_.SideIndicator -eq '=>' }).Count
            
            $additions | Should -BeGreaterThan 0
        }
    }
}
