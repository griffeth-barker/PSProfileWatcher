# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.1] - 2025-11-11

### Changed

- Refresh NuGet package due to corruption issue
- Add .gitignore for project
- Bump v0.1.1
- Add screenshot and demo recording

## [0.1.0] - 2025-11-11
Initial release of PSProfileWatcher module. This module provides utilities to monitor and detect changes to PowerShell profiles by maintaining hash signatures and backups.

### Added

- `Export-PSProfileHash` - Saves a SHA256 hash snapshot and backup copy of the current user's PowerShell profile
- `Test-PSProfileHash` - Compares the current profile hash against the most recently saved hash to detect unauthorized or accidental changes
- `Add-PSProfileCheck` - Adds a call to `Test-PSProfileHash` at the beginning of the user's profile to enable automatic checking on profile load
- `Remove-PSProfileCheck` - Removes the `Test-PSProfileHash` call from the user's profile
- Module manifest (`PSSecurityUtils.psd1`) with proper versioning and function exports
- Comprehensive help documentation for all public functions
