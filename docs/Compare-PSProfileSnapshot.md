---
external help file: PSProfileWatcher-help.xml
Module Name: PSProfileWatcher
online version:
schema: 2.0.0
---

# Compare-PSProfileSnapshot

## SYNOPSIS
Compares two snapshots or a snapshot with the current profile.

## SYNTAX

### CompareWithCurrent (Default)
```
Compare-PSProfileSnapshot [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### ByName1
```
Compare-PSProfileSnapshot -Name1 <String> [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### ByNameBoth
```
Compare-PSProfileSnapshot [-Name2 <String>] [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### ByGUID1
```
Compare-PSProfileSnapshot -GUID1 <Guid> [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### ByGUIDBoth
```
Compare-PSProfileSnapshot [-GUID2 <Guid>] [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Shows the differences between two snapshots, or between a snapshot and the 
current profile state.
Differences are displayed in a clear side-by-side format.

## EXAMPLES

### EXAMPLE 1
```
Compare-PSProfileSnapshot -Name1 "before-change" -Name2 "after-change"
```

Shows differences between two named snapshots.

### EXAMPLE 2
```
Compare-PSProfileSnapshot -Name1 "old-config"
```

Shows differences between the "old-config" snapshot and the current profile.

### EXAMPLE 3
```
Get-PSProfileSnapshot | Where-Object Name -EQ "my-snapshot" | Compare-PSProfileSnapshot
```

Shows differences by piping snapshot from Get-PSProfileSnapshot.

## PARAMETERS

### -Name1
The name of the first snapshot (or current profile if this is the only parameter).
Can be piped from Get-PSProfileSnapshot.

```yaml
Type: String
Parameter Sets: ByName1
Aliases: SnapshotName, SnapshotName1

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -Name2
The name of the second snapshot to compare against the first.
If not specified, 
the current profile is used as the comparison target.

```yaml
Type: String
Parameter Sets: ByNameBoth
Aliases: SnapshotName2

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -GUID1
The GUID of the first snapshot (alternative to Name1).
Can be piped from Get-PSProfileSnapshot.

```yaml
Type: Guid
Parameter Sets: ByGUID1
Aliases: SnapshotGUID, SnapshotGUID1

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -GUID2
The GUID of the second snapshot (alternative to Name2).

```yaml
Type: Guid
Parameter Sets: ByGUIDBoth
Aliases: SnapshotGUID2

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

### System.Management.Automation.PSCustomObject
### Returns difference objects with properties: InputObject, SideIndicator
## NOTES
Use the SideIndicator property to identify which profile each line comes from:
- "=\>" : Line exists in the second/current profile
- "\<=" : Line exists only in the first snapshot
- "==" : Line exists in both (for reference)

## RELATED LINKS
