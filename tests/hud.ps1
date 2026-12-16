param([string]$LiveId, [string]$CloudTitle, [string]$CloudId)
$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot '..\src\hud'
$file = Join-Path $root 'overlay.ps1'
$code = Get-Content -LiteralPath $file -Raw -Encoding UTF8
$ast = [scriptblock]::Create($code).Ast
# Load the actual types and functions without starting a second HUD.
$types = $code.Substring($code.IndexOf('$sqlCs ='), $code.IndexOf('. (Join-Path $PSScriptRoot')-$code.IndexOf('$sqlCs ='))
. ([scriptblock]::Create($types))
. (Join-Path $root 'speed.ps1')
foreach ($node in $ast.EndBlock.Statements) {
    if ($node -is [Management.Automation.Language.FunctionDefinitionAst]) {
        . ([scriptblock]::Create($node.Extent.Text))
    }
}
$sessionPaths = @{}
if ($CloudTitle) {
    $id = Resolve-DocumentTitle $CloudTitle
    if (!$id -or $id -ne $CloudId -or !$script:cloudTitles.ContainsKey($id)) { throw 'Cloud title lookup failed' }
    $script:lastId = $id
    $script:activeCloud = $true
    $script:activeFile = 'stale.jsonl'
    $script:lastLogKey = "cloud|$id"
    $settings = @{billing='自动'}
    . ([scriptblock]::Create($code.Substring(0,$code.IndexOf('$sqlCs ='))))
    $form = New-Object CodexHud
    $script:popup = New-Object CostPopup
    try {
        Show-CloudSession $id 'uia'
        if ($script:activeFile -or $form.Tokens -or $form.Cache -or $form.Pct -or !$form.Model.StartsWith('云端')) { throw 'Stale usage' }
        Update-CostPopup
        $rendered = $popup.GetType().GetField('_rawRows','NonPublic,Instance').GetValue($popup)
        if (!($rendered -match '本机无 Token 明细')) {throw 'Missing cloud status'}
        "$($form.Model) / $($form.Speed)"
        $popup.GetType().GetField('_rawTitle','NonPublic,Instance').GetValue($popup)
        $script:activeCloud = $false
    } finally { $form.Dispose(); $popup.Dispose() }
}
if ($LiveId) {
    if (!$titleReader) { throw 'UI Automation failed to load' }
    $handle = (Get-Process ChatGPT | Where-Object MainWindowHandle -ne 0 | Select-Object -First 1).MainWindowHandle
    if ($handle) {
        foreach ($i in 1..4) {
            $ms = Measure-Command { $resolved = Resolve-DocumentTitle ($titleReader.Read($handle)) }
            "UIA: $resolved in $($ms.TotalMilliseconds) ms"
            Start-Sleep -Milliseconds 180
        }
    }
    $f = Get-SessionFile $LiveId
    if (!$f) { throw 'Missing rollout' }
    $summary = Read-Stats $f.FullName
    $summary
    if ($f.Extension -eq '.zst') {
        $details = Get-SessionDetail $f.FullName
        $expected = [SqliteLog]::ThreadTotal("$HOME\.codex\state_5.sqlite",[guid]$LiveId)
        if (!$details -or !$summary -or $summary.Total -ne [long]$expected) { throw 'Compressed session mismatch' }
        "Compressed detail total: $($details.Total)"
    } else { (New-Object HudActivity).Read($f.FullName,[datetime]::UtcNow) }
    $charges = [SqliteLog]::SessionCharges("$HOME\.cc-switch\cc-switch.db",[guid]$LiveId)
    Get-HudChargeRows $charges
    # Exercise the WinForms renderer off-screen, without launching the timer or replacing the installed PID.
    . ([scriptblock]::Create($code.Substring(0,$code.IndexOf('$sqlCs ='))))
    $script:activeFile = $f.FullName
    $script:lastId = $LiveId
    $settings = @{billing='CC Switch'}
    $script:popup = New-Object CostPopup
    try {
        Update-CostPopup
        $rendered = $popup.GetType().GetField('_rawRows','NonPublic,Instance').GetValue($popup)
        if ($charges.Count -and !($rendered -match '今日 Codex')) { throw 'Missing daily costs' }
        "Popup rows: $($rendered.Length)"
    } finally { $popup.Dispose() }
    function Get-HeaderTitle { '] 春 季 读 书 计 划 v' }
    Get-ActiveThreadIdByTitle
}
function Get-HeaderTitle { $sample }
function Get-ThreadIndex { $sampleNames }
$sampleNames = @(@{id='a';name='测试项目春季读书计划'},@{id='b';name='其他任务'})
$sample = '] 春 季 读 书 计 划 v'
if ((Get-ActiveThreadIdByTitle) -ne 'a') {throw 'OCR suffix'}
$sampleNames += @{id='c';name='测试项目春季读书计划'}
if (Get-ActiveThreadIdByTitle) {throw 'Duplicate title'}
$sample = '其他任务'
if ((Get-ActiveThreadIdByTitle) -ne 'b') {throw 'Exact title'}
$sample = ''
if (Get-ActiveThreadIdByTitle) {throw 'Empty title'}
$tmp = [IO.Path]::GetTempFileName()
try {
    $oldLine = '{"type":"event_msg","payload":{"type":"token_count","info":{"last_token_usage":{"input_tokens":10},"total_token_usage":{"total_tokens":42},"model_context_window":100}}}'
    Set-Content -LiteralPath $tmp -Value $oldLine -Encoding ASCII
    $item = Get-Item $tmp
    $one = Get-HudSessionEntry $item 'test' 'v1'
    if ($one.Stats.Total -ne 42 -or $one.Stats.Ctx -ne 10) {throw 'Legacy counts'}
    $two = Get-HudSessionEntry $item 'test' 'v1'
    if (![object]::ReferenceEquals($one.Stats,$two.Stats)) {throw 'Cache miss'}
    Add-Content -LiteralPath $tmp -Value ($oldLine.Replace('42','51')) -Encoding ASCII
    $three = Get-HudSessionEntry $item 'test' 'v2'
    if ($three.Stats.Total -ne 51) {throw 'Stale cache'}
    $watch = New-Object HudActivity
    $now = [DateTime]::UtcNow
    function Emit($kind,$action) {
        $event = [ordered]@{timestamp=$now.ToString("o");type=$kind;payload=[ordered]@{type=$action;call_id='x'}}
        [IO.File]::AppendAllText($tmp,($event | ConvertTo-Json -Compress) + [Environment]::NewLine)
    }
    Emit event_msg task_started
    if ($watch.Read($tmp,$now) -ne '运行 00:00') {throw 'Start'}
    if ($watch.Read($tmp,$now.AddSeconds(120)) -ne '疑似停滞 02:00') {throw 'Stall'}
    Emit response_item function_call
    if ($watch.Read($tmp,$now.AddSeconds(130)) -notlike '工具等待*') {throw 'Tool'}
    Emit response_item function_call_output
    if ($watch.Read($tmp,$now) -notlike '运行*') {throw 'Output'}
    Emit event_msg turn_aborted
    if ($watch.Read($tmp,$now)) {throw 'Interrupt'}
    Emit event_msg task_started
    Emit event_msg task_complete
    if ($watch.Read($tmp,$now)) {throw 'Complete'}
} finally { Remove-Item -LiteralPath $tmp }
'Passed HUD checks'
