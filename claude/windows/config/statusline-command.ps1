$json = [Console]::In.ReadToEnd() | ConvertFrom-Json

# ponytail active-mode marker (existing behavior)
$ClaudeDir = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $HOME ".claude" }
$Flag = Join-Path $ClaudeDir ".ponytail-active"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Esc = [char]27
$prefix = ""
if (Test-Path $Flag) {
    $mode = (Get-Content $Flag -ErrorAction SilentlyContinue | Select-Object -First 1).Trim()
    $color = switch ($mode) { "lite" { 244 } "ultra" { 203 } default { 108 } }
    $prefix = "${Esc}[38;5;${color}m$([char]0x25CF)${Esc}[0m "
}

# logged-in account email (from ~/.claude.json; regex not full parse — file is multi-MB)
# ponytail: raw-read + scoped regex, cache only if it measurably lags
$account = ""
$cfg = Join-Path $HOME ".claude.json"
if (Test-Path $cfg) {
    $raw = Get-Content $cfg -Raw -ErrorAction SilentlyContinue
    if ($raw -match '"oauthAccount"\s*:\s*\{[^}]*?"emailAddress"\s*:\s*"([^"]+)"') {
        $account = $matches[1]
    }
}

# "Opus 5.5 (1M context)" -> "O5.5"
$model = $json.model.display_name -replace '\s*\(.*\)' -replace '^(\w)\w*\s+', '$1'
$used = $json.context_window.used_percentage

# reasoning effort; absent on models that don't support it
$effort = ""
# prompt cache countdown from prompt_cache.expires_at; space after glyph (renders double-width)
$pc = $json.prompt_cache
$left = "--"
if ($null -ne $pc.expires_at) {
    $rem = $pc.expires_at - [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    $left = if ($rem -gt 0 -and $pc.warm) { "$([Math]::Ceiling($rem / 60))m" } else { "cold" }
}
$effort = "${Esc}[2m$([char]0x23F1) $left${Esc}[0m "
if ($json.effort.level) {
    $short = switch ($json.effort.level) { "medium" { "med" } "xhigh" { "xhi" } default { $json.effort.level } }
    $effort += "${Esc}[2m$short${Esc}[0m "
}

# capsule bar: label + percent painted on a solid background, filled left-to-right
function Get-PillText($label, $pct) {
    $num = if ($null -eq $pct) { "  --" } else { "{0,3}%" -f [Math]::Round($pct) }
    return " $label $num "
}
function Get-Pill($label, $pct, $width) {
    $text = Get-PillText $label $pct
    if ($text.Length -lt $width) { $text = $text.PadRight($width) }

    if ($null -eq $pct) {
        $bg = 236; $fg = 250; $filled = 0
    } else {
        $bg = if ($pct -ge 90) { 174 } elseif ($pct -ge 70) { 186 } else { 151 }
        $fg = 16
        $filled = [Math]::Min($text.Length, [Math]::Max(0, [Math]::Round($pct / 100 * $text.Length)))
    }

    $on = "${Esc}[48;5;${bg};38;5;${fg}m"
    $off = "${Esc}[48;5;236;38;5;250m"
    $r = "${Esc}[0m"
    $capL = if ($filled -gt 0) { $bg } else { 236 }
    $capR = if ($filled -ge $text.Length) { $bg } else { 236 }

    return "${Esc}[38;5;${capL}m$([char]0x2590)$r" +
           "$on$($text.Substring(0, $filled))$r" +
           "$off$($text.Substring($filled))$r" +
           "${Esc}[38;5;${capR}m$([char]0x258C)$r"
}

$BranchGlyph = [char]0x2387

$pills = @(, @($model, $used))

$fiveHour = $json.rate_limits.five_hour.used_percentage
if ($null -ne $fiveHour) {
    $resetsAt = $json.rate_limits.five_hour.resets_at
    $label = if ($null -ne $resetsAt) {
        ([DateTimeOffset]::FromUnixTimeSeconds($resetsAt)).ToLocalTime().ToString("h:mmtt").ToLower()
    } else { "5h" }
    $pills += , @($label, $fiveHour)
}

$sevenDay = $json.rate_limits.seven_day.used_percentage
if ($null -ne $sevenDay) {
    $weekResetsAt = $json.rate_limits.seven_day.resets_at
    $weekLabel = if ($null -ne $weekResetsAt) {
        ([DateTimeOffset]::FromUnixTimeSeconds($weekResetsAt)).ToLocalTime().ToString("MMM d")
    } else { "7d" }
    $pills += , @($weekLabel, $sevenDay)
}

$width = ($pills | ForEach-Object { (Get-PillText $_[0] $_[1]).Length } | Measure-Object -Maximum).Maximum
$bars = ($pills | ForEach-Object { Get-Pill $_[0] $_[1] $width }) -join " "
$line = "$prefix$effort$bars"

# session cost
$cost = $json.cost.total_cost_usd
if ($null -ne $cost) {
    $line += (" ${Esc}[2;38;5;180m`$$(([double]$cost).ToString("F2", [Globalization.CultureInfo]::InvariantCulture))${Esc}[0m")
}

if ($account) {
    $line += (" ${Esc}[2m$($account.Split('@')[0])${Esc}[0m")
}

# git branch (falls back to short SHA on detached HEAD; silent if not a repo)
$dir = $json.workspace.current_dir
$branch = (git -C $dir branch --show-current 2>$null)
if (-not $branch) { $branch = (git -C $dir rev-parse --short HEAD 2>$null) }
$tail = if ($branch) { " $BranchGlyph $branch" } else { "" }

# folder: the path (home as ~), else its last 3, 2 or 1 segments, the longest that fits;
# on a second line, with the branch, when not even the name fits on the first.
# Claude Code gives the width in COLUMNS and cuts a line wider than COLUMNS - 4.
$path = $dir -replace ('^' + [regex]::Escape($HOME) + '(?=[\\/]|$)'), '~'
$seg = @($path -split '[\\/]' | Where-Object { $_ })
$forms = @($path) + @(3..1 | Where-Object { $_ -lt $seg.Count } | ForEach-Object { $seg[(-$_)..-1] -join '\' })
$max = [int]$env:COLUMNS - 4
$room = $max - ("$line$tail" -replace "$Esc\[[\d;]*m").Length - 1
$folder = $forms | Where-Object { $_.Length -le $room } | Select-Object -First 1
if ($folder) {
    $line += " ${Esc}[2;38;5;110m$folder${Esc}[0m$tail"
} else {
    $folder = $forms | Where-Object { $_.Length -le $max - $tail.Length } | Select-Object -First 1
    if (-not $folder) { $folder = $forms[-1] }
    $line += "`n${Esc}[2;38;5;110m$folder${Esc}[0m$tail"
}
[Console]::Write($line)
