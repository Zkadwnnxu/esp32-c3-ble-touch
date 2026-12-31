param(
    [string]$ArduinoCli = "arduino-cli",
    [string]$Board = "esp32:esp32:esp32s31",
    [string]$Output = (Join-Path $PSScriptRoot "../build-s31"),
    [string[]]$BuildProperty = @()
)
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot
$stage = Join-Path ([IO.Path]::GetTempPath()) ("s31-build-" + [guid]::NewGuid())
$sketch = Join-Path $stage "S31Touch"
New-Item -ItemType Directory -Path $sketch | Out-Null
try {
    Set-Content (Join-Path $sketch "S31Touch.ino") "// setup() and loop() live in main.cpp."
    Copy-Item (Join-Path $root "src/main.cpp"),(Join-Path $root "include/touch_report.h") $sketch
    $options = @()
    foreach ($property in $BuildProperty) {
        $options += "--build-property", $property
    }
    & $ArduinoCli compile --jobs 6 --fqbn "${Board}:FlashSize=16M,PartitionScheme=default_8MB" --output-dir $Output @options $sketch
    if ($LASTEXITCODE -ne 0) { throw "S31 compilation failed (exit $LASTEXITCODE)." }
} finally {
    # Delete only the two staged source copies and the empty sketch.
    foreach ($name in "S31Touch.ino", "main.cpp", "touch_report.h") {
        $file = Join-Path $sketch $name
        if (Test-Path -LiteralPath $file) { Remove-Item -LiteralPath $file }
    }
    [IO.Directory]::Delete($sketch)
    [IO.Directory]::Delete($stage)
}
