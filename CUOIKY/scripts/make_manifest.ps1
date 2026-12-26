# Tao lai manifest.csv: SHA256 cua moi file cua du an (duong dan tuong doi)
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
$files = @(Get-ChildItem policies, data, results, pep, docs, scripts -Recurse -File | Where-Object { $_.Extension -ne '.pyc' }) + @(Get-Item README.md)
$files | Get-FileHash -Algorithm SHA256 | Select-Object Hash, @{n = 'Path'; e = { (Resolve-Path -Relative $_.Path) } } | Export-Csv manifest.csv -NoTypeInformation
Write-Host ("manifest.csv: " + $files.Count + " file")
