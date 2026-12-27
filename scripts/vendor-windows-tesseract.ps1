# Assemble the portable OCR runtime from the Windows conda-forge environment.
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'download-with-retry.ps1')
$root = Split-Path -Parent $PSScriptRoot
$vendor = Join-Path $root 'app/src-tauri/vendor/tesseract'
$prefix = Join-Path $env:RUNNER_TEMP 'ocr-env'
$bin = Join-Path $prefix 'Library/bin'
$exe = Join-Path $bin 'tesseract.exe'
if (-not (Test-Path $exe)) { throw "Tesseract executable missing from $bin" }
New-Item -ItemType Directory -Force -Path $vendor | Out-Null
Copy-Item $exe $vendor
Get-ChildItem $prefix -Filter '*.dll' -File | Copy-Item -Destination $vendor
Get-ChildItem $bin -Filter '*.dll' -File | Copy-Item -Destination $vendor -Force
Invoke-DownloadWithRetry -Uri 'https://raw.githubusercontent.com/tesseract-ocr/tessdata_fast/main/eng.traineddata' -OutFile (Join-Path $vendor 'eng.traineddata')
Invoke-DownloadWithRetry -Uri 'https://raw.githubusercontent.com/tesseract-ocr/tessdata/main/osd.traineddata' -OutFile (Join-Path $vendor 'osd.traineddata')
$probe = & (Join-Path $vendor 'tesseract.exe') --tessdata-dir $vendor --version
if ($LASTEXITCODE -ne 0) { throw 'The vendored Tesseract does not run' }
Write-Host $probe
$langs = & (Join-Path $vendor 'tesseract.exe') --tessdata-dir $vendor --list-langs
if ($LASTEXITCODE -ne 0 -or $langs -notcontains 'eng') { throw 'English OCR data is missing' }
