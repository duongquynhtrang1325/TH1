Add-Type -AssemblyName System.IO.Compression.FileSystem

$docxPath = Get-ChildItem "c:\Users\Minh Trang\Downloads\*.docx" | Select-Object -First 1 -ExpandProperty FullName
$zip = [System.IO.Compression.ZipFile]::OpenRead($docxPath)
$entry = $zip.Entries | Where-Object { $_.Name -eq 'document.xml' }
$stream = $entry.Open()
$reader = New-Object System.IO.StreamReader($stream)
$content = $reader.ReadToEnd()
$reader.Close()
$zip.Dispose()

# Remove XML tags and clean up
$text = $content -replace '<[^>]+>','' -replace '\s+', ' '
Write-Output $text
