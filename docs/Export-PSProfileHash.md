---
external help file: PSProfileWatcher-help.xml
Module Name: PSProfileWatcher
online version:
schema: 2.0.0
---

# Export-PSProfileHash

## SYNOPSIS
Saves the current user's profile hash for comparison at next run.

## SYNTAX

```
Export-PSProfileHash
```

## DESCRIPTION
Saves the current user's profile hash for comparison at next run.

## EXAMPLES

### EXAMPLE 1
```
Export-PSProfileHash
```

Writes the following files to the current user's profile directory (e.g.):
    - Microsoft.VSCode_profile.ps1_83580fb6-fc89-4756-8a58-b1f4d3f3b7ff.hash
    - Microsoft.VSCode_profile.ps1_83580fb6-fc89-4756-8a58-b1f4d3f3b7ff.backup

The hash file contains the SHA256 hash of the current user's profile at that point.
The backup file contains a copy of the current user's profile at that point.

## PARAMETERS

## INPUTS

### None
## OUTPUTS

### None
## NOTES
None

## RELATED LINKS
