param([string]$Apk, [string]$Dex, [string]$Html)
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [System.IO.Compression.ZipFile]::Open($Apk, 'Update')
[System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $Dex, 'classes.dex', [System.IO.Compression.CompressionLevel]::Optimal) | Out-Null
[System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $Html, 'assets/www/index.html', [System.IO.Compression.CompressionLevel]::Optimal) | Out-Null
$zip.Dispose()
Write-Output 'dex + assets attached'