---
external help file: PSProfileWatcher-help.xml
Module Name: PSProfileWatcher
online version:
schema: 2.0.0
---

# Get-PSProfileSnapshot

## SYNOPSIS
Lists all snapshots of the current user's profile with metadata.

## SYNTAX

```
Get-PSProfileSnapshot [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Retrieves information about all stored profile snapshots, including timestamp, 
hash, file size, and any associated metadata.
Snapshots are sorted by creation 
time in descending order (newest first).

## EXAMPLES

### EXAMPLE 1
```
Get-PSProfileSnapshot
```

Lists all profile snapshots with their metadata.

### EXAMPLE 2
```
Get-PSProfileSnapshot | Format-Table -AutoSize
```

Displays snapshots in a formatted table.

## PARAMETERS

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
### Returns custom objects with the following properties:
### - Name: The snapshot name (custom name or timestamp-based)
### - Path: Full path to the backup file
### - Hash: The SHA256 hash value
### - FileSize: Size of the backup file in bytes
### - CreatedTime: When the snapshot was created
### - Notes: User-provided notes (if any)
## NOTES
Snapshots are identified by their .backup and .hash file pairs.
Snapshots without both files are considered incomplete.

## RELATED LINKS
