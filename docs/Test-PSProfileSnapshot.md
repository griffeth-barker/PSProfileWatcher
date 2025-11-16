---
external help file: PSProfileWatcher-help.xml
Module Name: PSProfileWatcher
online version:
schema: 2.0.0
---

# Test-PSProfileSnapshot

## SYNOPSIS
Test the current user's profile against the latest snapshot

## SYNTAX

```
Test-PSProfileSnapshot
```

## DESCRIPTION
Test the current user's profile against the latest snapshot. 
This function is designed to be called at the beginning of your PowerShell profile
to detect if the profile file has been modified since the last snapshot export.

If a mismatch is detected, the user is presented with options to:
- Accept the new profile and update the snapshot
- Revert to the last known-good snapshot
- View the full diff
- Abort profile loading

## EXAMPLES

### EXAMPLE 1
```
Test-PSProfileSnapshot
```

Compares the current profile's hash against the most recently saved snapshot.

## PARAMETERS

## INPUTS

### None
## OUTPUTS

### System.Boolean
### Returns $true if the profile hash matches the latest snapshot, $false otherwise.
## NOTES
None

## RELATED LINKS
