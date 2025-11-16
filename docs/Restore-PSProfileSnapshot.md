---
external help file: PSProfileWatcher-help.xml
Module Name: PSProfileWatcher
online version:
schema: 2.0.0
---

# Restore-PSProfileSnapshot

## SYNOPSIS
Restores the current profile from a specific snapshot.

## SYNTAX

```
Restore-PSProfileSnapshot [[-Name] <String>] [[-GUID] <Guid>] [-ProgressAction <ActionPreference>] [-WhatIf]
 [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Restores the user's PowerShell profile from a previously saved snapshot. 
The user can select a snapshot by name or by GUID.
The current profile 
is backed up before restoration in case the restore needs to be undone.

## EXAMPLES

### EXAMPLE 1
```
Restore-PSProfileSnapshot
```

Restores the profile from the most recent snapshot.

### EXAMPLE 2
```
Restore-PSProfileSnapshot -Name "before-major-change"
```

Restores the profile from a snapshot with a custom name.

### EXAMPLE 3
```
Get-PSProfileSnapshot | Where-Object Name -EQ "stable-config" | Restore-PSProfileSnapshot
```

Restores profile by piping from Get-PSProfileSnapshot.

## PARAMETERS

### -Name
The name of the snapshot to restore from.
Use Get-PSProfileSnapshot to 
list available snapshots.
If not specified, the most recent snapshot 
is used by default.
Can be piped from Get-PSProfileSnapshot.

```yaml
Type: String
Parameter Sets: (All)
Aliases: SnapshotName

Required: False
Position: 1
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -GUID
The GUID of the snapshot to restore.
Used as an alternative to Name 
for precise snapshot identification.
Format: 12345678-1234-1234-1234-123456789abc
Can be piped from Get-PSProfileSnapshot.

```yaml
Type: Guid
Parameter Sets: (All)
Aliases: SnapshotGUID

Required: False
Position: 2
Default value: None
Accept pipeline input: True (ByPropertyName)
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
A safety backup of the current profile is created before restoration.
If restoration fails, the profile remains unchanged.

## RELATED LINKS
