---
external help file: PSProfileWatcher-help.xml
Module Name: PSProfileWatcher
online version:
schema: 2.0.0
---

# Clear-PSProfileSnapshotOrphans

## SYNOPSIS
Removes orphaned snapshot files that lack their corresponding backup file.

## SYNTAX

```
Clear-PSProfileSnapshotOrphans [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Cleans up hash and metadata files that no longer have an associated backup file.
This can happen if backup files are manually deleted or due to incomplete removal operations.

## EXAMPLES

### EXAMPLE 1
```
Clear-PSProfileSnapshotOrphans
```

Removes all orphaned snapshot files.

## PARAMETERS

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
This is a maintenance function and should be run periodically if manual deletions occur.

## RELATED LINKS
