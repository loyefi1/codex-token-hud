function Get-HudSpeed {
    [OutputType([double])]
    param([object[]]$records)

    # Read-Stats 按完成时间倒序。沿用最近六条，只累计有起点的请求。
    $tokens = 0.0
    $seconds = 0.0
    if ($null -eq $records) { return 0.0 }
    $count = [Math]::Min(6, $records.Length)
    for ($i = 1; $i -lt $count; $i++) {
        $newer = $records[$i - 1]
        $older = $records[$i]
        try {
            # 可选 turn_id 用于排除跨轮等待；同轮长间隔也视为停顿。
            if ($newer.PSObject.Properties['turn_id'] -and $older.PSObject.Properties['turn_id'] -and
                $newer.turn_id -and $older.turn_id -and $newer.turn_id -ne $older.turn_id) { break }
            $dt = ([DateTimeOffset]$newer.ts - [DateTimeOffset]$older.ts).TotalSeconds
            if ($dt -le 0 -or $dt -gt 30) { continue }
            $outputTokens = [double]$newer.usage.output_tokens
            if ($outputTokens -le 0 -or [double]::IsNaN($outputTokens) -or [double]::IsInfinity($outputTokens)) { continue }
            $tokens += $outputTokens
            $seconds += $dt
        } catch {
            # 坏记录只影响相邻区间。
            continue
        }
    }
    if ($seconds -lt 1.0) { return 0.0 }
    return [double]($tokens / $seconds)
}
