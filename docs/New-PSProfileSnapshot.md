---
external help file: PSProfileWatcher-help.xml
Module Name: PSProfileWatcher
online version:
schema: 2.0.0
---

# New-PSProfileSnapshot

## SYNOPSIS
Creates a new snapshot of the current user's profile.

## SYNTAX

```
New-PSProfileSnapshot [[-Name] <String>] [[-Notes] <String>] [-ProgressAction <ActionPreference>]
 [<CommonParameters>]
```

## DESCRIPTION
Creates a new snapshot of the current user's profile for comparison at next run. 
Snapshots capture both the profile content and its SHA256 hash, and can include 
optional metadata for organization and documentation.

## EXAMPLES

### EXAMPLE 1
```
New-PSProfileSnapshot
```

Creates a snapshot with an auto-generated timestamp-based name:
    - Microsoft.VSCode_profile.ps1_83580fb6-fc89-4756-8a58-b1f4d3f3b7ff.hash
    - Microsoft.VSCode_profile.ps1_83580fb6-fc89-4756-8a58-b1f4d3f3b7ff.backup

### EXAMPLE 2
```
New-PSProfileSnapshot -Name "before-major-change" -Notes "Created before updating PowerShell modules"
```

Creates a named snapshot with metadata stored in a JSON file:
    - Microsoft.VSCode_profile.ps1_83580fb6-fc89-4756-8a58-b1f4d3f3b7ff.metadata

## PARAMETERS

### -Name
Optional custom name for the snapshot.
If not provided, a timestamp-based name 
is automatically generated.
Examples: "before-major-change", "stable-config", "pre-update"

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: 1
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Notes
Optional notes or description for the snapshot.
Useful for documenting why 
the snapshot was created or what it represents.

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: 2
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -ProgressAction
{{ Fill ProgressAction Description }}

```yaml
Type: ActionPreference
Parameter Sets: (All)
Aliases: proga

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### CommonParameters
This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable, -InformationAction, -InformationVariable, -OutVariable, -OutBuffer, -PipelineVariable, -Verbose, -WarningAction, and -WarningVariable. For more information, see [about_CommonParameters](http://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

### None
## OUTPUTS

### System.Management.Automation.PSCustomObject
### Returns an object with properties: SnapshotName, GUID, HashFile, BackupFile, MetadataFile
## NOTES
All snapshots are stored in the same directory as the profile file.
Use Get-PSProfileSnapshot to list all available snapshots.

## RELATED LINKS
