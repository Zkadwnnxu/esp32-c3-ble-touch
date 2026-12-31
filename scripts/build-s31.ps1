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
    # The ESP32 core also exports binaries inside the temporary sketch.
    $tempRoot = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd('\', '/')
    $resolved = (Resolve-Path -LiteralPath $stage).Path
    if ((Split-Path $resolved) -ne $tempRoot -or (Split-Path -Leaf $resolved) -notmatch '^s31-build-[0-9a-f-]{36}$') {
        throw "Unexpected staging directory: $resolved"
    }
    Remove-Item -LiteralPath $resolved -Recurse -Force
}
