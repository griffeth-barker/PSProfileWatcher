---
external help file: PSProfileWatcher-help.xml
Module Name: PSProfileWatcher
online version:
schema: 2.0.0
---

# Remove-PSProfileSnapshot

## SYNOPSIS
Removes snapshots and all associated files.

## SYNTAX

### ByName (Default)
```
Remove-PSProfileSnapshot -Name <String> [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

### ByGUID
```
Remove-PSProfileSnapshot -GUID <Guid> [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

### KeepLast
```
Remove-PSProfileSnapshot -KeepLast <Int32> [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

### OlderThan
```
Remove-PSProfileSnapshot -OlderThan <TimeSpan> [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## DESCRIPTION
Deletes profile snapshots based on various criteria.
You can remove snapshots 
by name, GUID, or apply retention policies to automatically clean up old snapshots.
Retention policies allow you to keep only the most recent N snapshots or 
snapshots created within a certain timespan.

When removing a snapshot, ALL associated files are deleted:
- Backup file (.backup)
- Hash file (.hash)
- Metadata file (.metadata)
- Pre-restore safety backup (.backup.pre-restore)

This prevents orphaned files from accumulating on the filesystem.

## EXAMPLES

### EXAMPLE 1
```
Remove-PSProfileSnapshot -Name "old-config"
```

Removes the snapshot named "old-config" and all associated files.

### EXAMPLE 2
```
Get-PSProfileSnapshot | Where-Object Name -EQ "old-config" | Remove-PSProfileSnapshot
```

Removes snapshot by piping from Get-PSProfileSnapshot.

### EXAMPLE 3
```
Remove-PSProfileSnapshot -KeepLast 5
```

Removes all snapshots except the 5 most recent ones.

### EXAMPLE 4
```
Remove-PSProfileSnapshot -OlderThan (New-TimeSpan -Days 30)
```

Removes all snapshots older than 30 days.

## PARAMETERS

### -Name
The name of a specific snapshot to remove.
Can be piped from Get-PSProfileSnapshot.

```yaml
Type: String
Parameter Sets: ByName
Aliases: SnapshotName

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -GUID
The GUID of a specific snapshot to remove.
Can be piped from Get-PSProfileSnapshot.

```yaml
Type: Guid
Parameter Sets: ByGUID
Aliases: SnapshotGUID

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -KeepLast
Remove all snapshots except the most recent N snapshots. 
For example, -KeepLast 3 will keep only the 3 most recent snapshots.

```yaml
Type: Int32
Parameter Sets: KeepLast
Aliases:

Required: True
Position: Named
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -OlderThan
Remove snapshots older than the specified timespan. 
For example, -OlderThan (New-TimeSpan -Days 30) removes snapshots older than 30 days.

```yaml
Type: TimeSpan
Parameter Sets: OlderThan
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -WhatIf
Shows what would happen if the cmdlet runs.
The cmdlet is not run.

```yaml
Type: SwitchParameter
Parameter Sets: (All)
Aliases: wi

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Confirm
Prompts you for confirmation before running the cmdlet.

```yaml
Type: SwitchParameter
Parameter Sets: (All)
Aliases: cf

Required: False
Position: Named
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

### None
## NOTES
Be cautious when using retention policies.
They will remove multiple snapshots.
Use -WhatIf to preview what would be deleted before executing.

## RELATED LINKS
