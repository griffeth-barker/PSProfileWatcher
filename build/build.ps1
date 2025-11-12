Set-Content -Path "..\PSProfileWatcher\PSProfileWatcher.psm1" -Value ''
Get-ChildItem -Path "..\PSProfileWatcher\public" -Filter *.ps1 | Get-Content | Add-Content -Path ..\PSProfileWatcher\PSProfileWatcher.psm1
Add-Content -Path "..\PSProfileWatcher\PSProfileWatcher.psm1" -Value "Export-ModuleMember -Function *"