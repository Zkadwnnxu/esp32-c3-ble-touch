[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidatePattern("^COM[0-9]+$")][string]$Port,
    [string]$Esptool = "esptool"
)
$ErrorActionPreference = "Stop"
Push-Location $PSScriptRoot
try {
    foreach ($row in (Get-Content SHA256SUMS.txt)) {
        $expected, $file = $row -split "  ", 2
        if ((Get-FileHash -Algorithm SHA256 -LiteralPath $file).Hash -ne $expected) {
            throw "Firmware checksum mismatch for $file"
        }
    }
    & $Esptool --chip esp32s31 --port $Port --baud 460800 write-flash "@flash_args"
    if ($LASTEXITCODE -ne 0) { throw "Flashing failed (exit $LASTEXITCODE)." }
} finally {
    Pop-Location
}
