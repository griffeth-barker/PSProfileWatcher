---
external help file: PSProfileWatcher-help.xml
Module Name: PSProfileWatcher
online version:
schema: 2.0.0
---

# Test-PSProfileHash

## SYNOPSIS
Test the current user's profile hash against the expected stored hash

## SYNTAX

```
Test-PSProfileHash
```

## DESCRIPTION
Test the current user's profile hash against the expected stored hash. 
This function is designed to be called at the beginning of your PowerShell profile
to detect if the profile file has been modified since the last hash export.

## EXAMPLES

### EXAMPLE 1
```
Test-PSProfileHash
```

Compares the current profile's hash against the most recently saved hash file.

## PARAMETERS

## INPUTS

### None
## OUTPUTS

### System.Boolean
### Returns $true if the profile hash matches the stored hash, $false otherwise.
## NOTES
None

## RELATED LINKS
