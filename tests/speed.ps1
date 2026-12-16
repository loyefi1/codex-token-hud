$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
. "$PSScriptRoot\..\src\hud\speed.ps1"

function New-Sample($seconds, $tokens, $turn) {
    $row = [pscustomobject]@{
        ts = ([DateTimeOffset]'2026-12-16T03:13:00Z').AddSeconds($seconds).UtcDateTime.ToString('o')
        usage = @{ output_tokens = $tokens }
    }
    if ($turn) { $row | Add-Member -NotePropertyName turn_id -NotePropertyValue $turn }
    return $row
}

function Assert-Speed($name, $rows, $expected) {
    $actual = Get-HudSpeed $rows
    if ($actual -isnot [double] -or [double]::IsNaN($actual) -or [Math]::Abs($actual - $expected) -gt 1e-8) {
        throw "$name expected $expected, got $actual"
    }
    "PASS $name"
}

Assert-Speed null $null 0
Assert-Speed empty @() 0
Assert-Speed single @((New-Sample 1 999)) 0
Assert-Speed baseline @((New-Sample 2.5 50),(New-Sample 0 999)) 20
Assert-Speed weighted @((New-Sample 5 60),(New-Sample 1 40),(New-Sample 0 999)) 20
Assert-Speed pause @((New-Sample 65 60),(New-Sample 62 999),(New-Sample 2 40),(New-Sample 0 999)) 20
Assert-Speed turns @((New-Sample 5 60 b),(New-Sample 2 999 b),(New-Sample 0 999 a)) 20
Assert-Speed duplicate @((New-Sample 2 999),(New-Sample 2 40),(New-Sample 0 999)) 20
Assert-Speed reversed @((New-Sample 0 999),(New-Sample 2 40)) 0
Assert-Speed short @((New-Sample 0.1 999),(New-Sample 0 40)) 0
Assert-Speed invalid @((New-Sample 2 40),(New-Sample 0 999),[pscustomobject]@{ts='bad'}) 20
Assert-Speed window ([Collections.ArrayList]@((New-Sample 6 20),(New-Sample 5 20),(New-Sample 4 20),(New-Sample 3 20),(New-Sample 2 20),(New-Sample 1 999),(New-Sample 0 999))) 20
