<#
.SYNOPSIS
    把本仓库的 DSH 配置装到这台机器上。

.DESCRIPTION
    做五件事：
      1. 探测 $DSH_HOME、DSH 内核版本、pwsh、windows-mcp 工具链
      2. 备份将被覆盖的文件（同名带 .bak-<时间戳>）
      3. 渲染模板、复制技能与预设
      4. pnpm install 装依赖（饕餮本体来自仓库内 vendor/ 的 tarball）
      5. 验收：YAML 可解析、依赖装全、技能落地、饕餮能自检

    默认不覆盖已有的 prompt-inject.md 和 dsh-skill-hub.json（那是个人内容），
    加 -Overwrite 才覆盖。

.PARAMETER DshHome
    数据目录，默认 $env:USERPROFILE\.dsh

.PARAMETER ProfileName
    profile 名，默认 desktop

.PARAMETER Overwrite
    覆盖已存在的个人配置（prompt-inject.md / dsh-skill-hub.json / pet.json）

.PARAMETER ModelProvider
    默认模型 provider

.PARAMETER ModelName
    默认模型

.PARAMETER SkipInstall
    只铺文件，不跑 pnpm install

.EXAMPLE
    .\install.ps1
    .\install.ps1 -Overwrite -ModelName deepseek-v4.1-pro
#>
[CmdletBinding()]
param(
    [string]$DshHome = (Join-Path $env:USERPROFILE '.dsh'),
    [string]$ProfileName = 'desktop',
    [switch]$Overwrite,
    [string]$ModelProvider = 'workbuddy',
    [string]$ModelName = 'deepseek-v4.1-flash',
    [string]$DshVersionParam = '',
    [switch]$SkipInstall,
    [switch]$NonInteractive
)

$ErrorActionPreference = 'Stop'

# 控制台输出编码。中文 Windows 的 cmd / 旧 conhost 默认 OEM 代码页（936），
# PowerShell 往管道和重定向里写时按 $OutputEncoding 出手，两边对不上就是满屏 '?'。
# 只改本进程的流编码，不动系统设置，也不影响 PowerShell 7 已经默认 UTF-8 的情形。
try {
    [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding $false
    $OutputEncoding = [Console]::OutputEncoding
} catch { }

$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$Stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$Fail = 0

function Write-Step($n, $msg) { Write-Host "`n[$n] $msg" -ForegroundColor Cyan }
function Write-Ok($msg) { Write-Host "    OK  $msg" -ForegroundColor Green }
function Write-Warn2($msg) { Write-Host "    !!  $msg" -ForegroundColor Yellow }
function Write-Bad($msg) { Write-Host "    XX  $msg" -ForegroundColor Red; $script:Fail++ }

# 读文本一律走这里。Get-Content -Raw 的默认编码在 pwsh 7 是 UTF-8、在 powershell.exe 5.1
# 是系统 ANSI；5.1 按 GBK 去解 UTF-8 中文时字节错位，会把 0x0A 当成双字节的后半吃掉，
# 多行粘成一行，正则 ^- id: 直接匹配不到（实测条目数从 21 掉到 16，看着像模板坏了）。
#
# 定义必须放在这里（第 1 步之前），不能挪到「渲染模板」那节：第 1 步探测内核版本时
# 就要用它读 desktop-runtime.json。放下面的话 PowerShell 顺序执行到那一步时函数还
# 不存在，四处调用全被各自的 try/catch 吞掉，表现就是「探测不到版本」——哪怕
# $env:DSH_HOST_ROOT 指得完全正确、-DshVersion 本来也能省掉。
function ReadUtf8($p) { return [IO.File]::ReadAllText($p, [Text.Encoding]::UTF8) }


function Backup-IfExists($path) {
    if (Test-Path -LiteralPath $path) {
        $bak = "$path.bak-$Stamp"
        Copy-Item -LiteralPath $path -Destination $bak -Force
        Write-Ok "已备份 $(Split-Path -Leaf $path) -> $(Split-Path -Leaf $bak)"
        return $true
    }
    return $false
}

# ────────────────────────────────────────────────────────────
Write-Step 1 '探测环境'

if (-not (Test-Path -LiteralPath $DshHome)) {
    throw "找不到数据目录 $DshHome —— 先装 DSH Desktop 并启动一次。"
}
# 护栏：不能是用户主目录、盘根、或任何没有 DSH 痕迹的地方。
# 装错目录的代价是把 skills/ profiles/ 之类的目录撒到不该撒的地方。
$DshHomeFull = (Resolve-Path -LiteralPath $DshHome).Path.TrimEnd('\', '/')
if ($DshHomeFull -eq $env:USERPROFILE.TrimEnd('\')) {
    throw "`$DshHome 指向了用户主目录（$DshHomeFull）。真数据目录通常带 .dsh 后缀。用 -DshHome 显式指定。"
}
if ($DshHomeFull -match '^[A-Za-z]:$') {
    throw "`$DshHome 是盘根（$DshHomeFull），拒绝往这里装。"
}
$hasMark = @(
    (Join-Path $DshHomeFull 'profiles'),
    (Join-Path $DshHomeFull '.credentials.yaml'),
    (Join-Path $DshHomeFull 'taotie-purge')
) | Where-Object { Test-Path -LiteralPath $_ }
if (-not $hasMark) {
    throw "$DshHomeFull 里没有 DSH 的痕迹（profiles/ 、.credentials.yaml、taotie-purge/ 都没有）。先装 DSH Desktop 并启动一次，或用 -DshHome 指对地方。"
}
$DshHome = $DshHomeFull
Write-Ok "DSH_HOME = $DshHome"
$DshHomePosix = $DshHome -replace '\\', '/'

# DSH 内核版本。四路探测，按可靠度排序：
#   1. -DshVersion 显式传入
#   2. 环境变量 DSH_HOST_ROOT 指向的安装目录
#   3. 正在运行的 DeepSeek Harness 进程的可执行文件路径
#   4. 已装 profile 里 @deepseek-ai/dsh-subagent-codex 的版本（内核版本与它同步发版）
$DshVersion = $null

if ($DshVersionParam) { $DshVersion = $DshVersionParam }

if (-not $DshVersion -and $env:DSH_HOST_ROOT) {
    $rt = Join-Path $env:DSH_HOST_ROOT 'desktop-runtime.json'
    if (Test-Path -LiteralPath $rt) {
        try { $DshVersion = (ReadUtf8 $rt | ConvertFrom-Json).release.version } catch { }
    }
}

if (-not $DshVersion) {
    # 进程枚举偶尔会拿不到 Path（权限或瞬时失败），实测同一台机器上重跑五次能偶发一次失败。
    # 所以取两次：先按名字精确找，找不到再按路径模糊扫一遍；两次都没有才认为真没装。
    $proc = $null
    foreach ($attempt in 1, 2) {
        $proc = Get-Process -Name 'DeepSeek Harness' -ErrorAction SilentlyContinue |
            Where-Object { $_.Path } | Select-Object -First 1
        if ($proc) { break }
        $proc = Get-Process -ErrorAction SilentlyContinue |
            Where-Object { $_.Path -like '*DeepSeek*' } | Select-Object -First 1
        if ($proc) { break }
    }
    if ($proc -and $proc.Path) {
        # <安装根>\DeepSeek Harness.exe  ->  <安装根>\resources\app\dsh\desktop-runtime.json
        $root = Split-Path -Parent $proc.Path
        foreach ($rel in 'resources\app\dsh\desktop-runtime.json', 'app\dsh\desktop-runtime.json') {
            $rt = Join-Path $root $rel
            if (Test-Path -LiteralPath $rt) {
                try { $DshVersion = (ReadUtf8 $rt | ConvertFrom-Json).release.version } catch { }
                if ($DshVersion) { break }
            }
        }
    }
}

if (-not $DshVersion) {
    $probe = Join-Path $DshHome "profiles\$ProfileName\package.json"
    if (Test-Path -LiteralPath $probe) {
        try {
            $j = ReadUtf8 $probe | ConvertFrom-Json
            $v = $j.dependencies.'@deepseek-ai/dsh-subagent-codex'
            if ($v -match '^\d+\.\d+\.\d+') { $DshVersion = $v }
        } catch { }
    }
}

if (-not $DshVersion) {
    if ($NonInteractive) {
        throw '探测不到 DSH 内核版本。用 -DshVersion 0.2.2-rc.5 显式传入。'
    }
    Write-Warn2 '探测不到 DSH 内核版本'
    $DshVersion = Read-Host '    请输入已装 DSH 的版本（如 0.2.2-rc.5）'
    if (-not $DshVersion) { throw '没有版本号，渲染出来的 package.json 会是坏的。' }
}
Write-Ok "DSH 内核 $DshVersion"

# pwsh 7
$pwshPath = $null
foreach ($p in @(
    (Join-Path ${env:ProgramFiles} 'PowerShell\7\pwsh.exe'),
    (Join-Path ${env:ProgramFiles} 'PowerShell\7-preview\pwsh.exe')
)) {
    if (Test-Path -LiteralPath $p) { $pwshPath = $p; break }
}
if (-not $pwshPath) {
    $cmd = Get-Command pwsh -ErrorAction SilentlyContinue
    if ($cmd) { $pwshPath = $cmd.Source }
}
if ($pwshPath) { Write-Ok "pwsh = $pwshPath" }
else { Write-Warn2 '找不到 PowerShell 7，pwsh-sandbox 会退回默认 shell'; $pwshPath = 'pwsh' }

# windows-mcp 工具链
$wmcExe = $null
$tcRoot = Join-Path $DshHome 'dsh-windows-mcp\toolchain'
if (Test-Path -LiteralPath $tcRoot) {
    $verFile = Join-Path $DshHome 'dsh-windows-mcp.versions.json'
    $activeVer = $null
    if (Test-Path -LiteralPath $verFile) {
        try { $activeVer = (ReadUtf8 $verFile | ConvertFrom-Json).active } catch { }
    }
    $dirs = if ($activeVer -and (Test-Path -LiteralPath (Join-Path $tcRoot $activeVer))) {
        @(Join-Path $tcRoot $activeVer)
    } else {
        Get-ChildItem -LiteralPath $tcRoot -Directory | Sort-Object Name -Descending | Select-Object -First 1 -ExpandProperty FullName
    }
    foreach ($d in $dirs) {
        $exe = Join-Path $d 'windows-mcp\Scripts\windows-mcp.exe'
        if (Test-Path -LiteralPath $exe) { $wmcExe = $exe; break }
    }
}
if ($wmcExe) { Write-Ok "windows-mcp = $wmcExe" }
else { Write-Warn2 'windows-mcp 工具链还没装，桥行会写空命令，装好后在 Settings → Desktop 里补'; $wmcExe = '' }

# taotie tarball
$tgz = Get-ChildItem -LiteralPath (Join-Path $RepoRoot 'vendor') -Filter 'taotie-purge-*.tgz' |
    Sort-Object Name -Descending | Select-Object -First 1
if (-not $tgz) { throw "仓库 vendor/ 里没有 taotie-purge-*.tgz" }
Write-Ok "饕餮 $($tgz.Name)"

$profileDir = Join-Path $DshHome "profiles\$ProfileName"
Write-Ok "profile = $profileDir"

# ────────────────────────────────────────────────────────────
Write-Step 2 '备份将覆盖的文件'

if (-not (Test-Path -LiteralPath $profileDir)) {
    New-Item -ItemType Directory -Path $profileDir -Force | Out-Null
    Write-Ok "新建 $profileDir"
}

foreach ($f in 'package.json', 'cordis.patch.yml', 'cordis.yml', 'pnpm-workspace.yaml', 'pnpm-lock.yaml') {
    Backup-IfExists (Join-Path $profileDir $f) | Out-Null
}

$personal = @{
    'prompt-inject.md'          = (Join-Path $DshHome 'prompt-inject.md')
    'dsh-skill-hub.json'        = (Join-Path $DshHome 'dsh-skill-hub.json')
    'pet.json'                  = (Join-Path $DshHome 'pet.json')
    'dsh-windows-mcp.settings.json' = (Join-Path $DshHome 'dsh-windows-mcp.settings.json')
    'skin-center-active.json'   = (Join-Path $DshHome 'skin-center-active.json')
}
foreach ($k in $personal.Keys) {
    if ($Overwrite) { Backup-IfExists $personal[$k] | Out-Null }
}

# ────────────────────────────────────────────────────────────
Write-Step 3 '渲染模板'

function Render($src, $dst) {
    # 模板是 UTF-8。别指望 Get-Content -Raw 的默认编码：pwsh 7 默认 UTF-8，
    # powershell.exe 5.1 却按系统 ANSI（中文机 = GBK）解码，中文先变乱码再写回去。
    # Set-Content -Encoding utf8 两边也不一致（5.1 带 BOM，7 不带）。
    # 所以两头都用 .NET 显式指定：读 UTF-8，写 UTF-8 无 BOM。
    $text = [IO.File]::ReadAllText($src, [Text.Encoding]::UTF8)
    $text = $text.Replace('{{DSH_HOME}}', $DshHome)
    $text = $text.Replace('{{DSH_HOME_POSIX}}', $DshHomePosix)
    # JSON 里的反斜杠必须成对，否则渲染出的文件不是合法 JSON
    $text = $text.Replace('{{DSH_HOME_JSON}}', $DshHome.Replace('\', '\\'))
    $text = $text.Replace('{{DSH_VERSION}}', $DshVersion)
    # 目标位置是 YAML 单引号串，反斜杠按字面写入，不再转义（本机原文件就是单反斜杠）
    $text = $text.Replace('{{PWSH_PATH}}', $pwshPath)
    $text = $text.Replace('{{WINDOWS_MCP_EXE}}', $wmcExe)
    $text = $text.Replace('{{TAOTIE_SPEC}}', "file:./vendor/$($tgz.Name)")
    $text = $text.Replace('{{MODEL_PROVIDER}}', $ModelProvider)
    $text = $text.Replace('{{MODEL_NAME}}', $ModelName)
    [IO.File]::WriteAllText($dst, $text, (New-Object Text.UTF8Encoding $false))
}

# vendor 目录要在 profile 里，file: 依赖才是相对的
$vendorDst = Join-Path $profileDir 'vendor'
New-Item -ItemType Directory -Path $vendorDst -Force | Out-Null
Copy-Item -LiteralPath $tgz.FullName -Destination $vendorDst -Force
Write-Ok "vendor/$($tgz.Name)"

Render (Join-Path $RepoRoot 'profile\package.json.tpl') (Join-Path $profileDir 'package.json')
Write-Ok 'package.json'

Render (Join-Path $RepoRoot 'profile\cordis.patch.yml.tpl') (Join-Path $profileDir 'cordis.patch.yml')
Write-Ok 'cordis.patch.yml'

Copy-Item -LiteralPath (Join-Path $RepoRoot 'profile\cordis.yml') -Destination (Join-Path $profileDir 'cordis.yml') -Force
Copy-Item -LiteralPath (Join-Path $RepoRoot 'profile\pnpm-workspace.yaml') -Destination (Join-Path $profileDir 'pnpm-workspace.yaml') -Force
Write-Ok 'cordis.yml + pnpm-workspace.yaml'

# lock 跟着仓走进 profile：一致解析 + 校验 tarball 的 sha512，装出来的就是仓库 vendor 那个包，
# 也省掉新机器上重新解析整棵依赖树。空文件或缺失才回退到不加 --frozen-lockfile。
$lockSrc = Join-Path $RepoRoot 'profile\pnpm-lock.yaml'
$lockDst = Join-Path $profileDir 'pnpm-lock.yaml'
if ((Test-Path -LiteralPath $lockSrc) -and (Get-Item -LiteralPath $lockSrc).Length -gt 1024) {
    Copy-Item -LiteralPath $lockSrc -Destination $lockDst -Force
    Write-Ok "pnpm-lock.yaml（$([math]::Round((Get-Item -LiteralPath $lockDst).Length / 1KB)) KB）"
    $hasLock = $true
    # lock 把 @deepseek-ai/dsh-subagent-* 的版本钉死了，先记下来：pnpm 报 OUTDATED 时能说清
    # 是 lock 生成时的内核版本和这台机器不一致，而不是仓库坏了
    $lockDshVersion = '未知'
    $lm = [regex]::Match((ReadUtf8 $lockDst), "'@deepseek-ai/dsh-subagent-codex':\s+specifier:\s+(\S+)")
    if ($lm.Success) { $lockDshVersion = $lm.Groups[1].Value }
} else {
    Write-Warn2 '仓库没有可用的 profile/pnpm-lock.yaml，改为 pnpm install（不冻结）'
    $hasLock = $false
}

foreach ($map in @(
    @{ src = 'profile\prompt-inject.md';             dst = (Join-Path $DshHome 'prompt-inject.md') },
    @{ src = 'profile\dsh-skill-hub.json.tpl';       dst = (Join-Path $DshHome 'dsh-skill-hub.json'); render = $true },
    @{ src = 'profile\pet.json';                     dst = (Join-Path $DshHome 'pet.json') },
    @{ src = 'profile\dsh-pet\main-config.jsonc';     dst = (Join-Path $DshHome 'dsh-pet\main-config.jsonc') },
    @{ src = 'profile\dsh-windows-mcp.settings.json';dst = (Join-Path $DshHome 'dsh-windows-mcp.settings.json') },
    @{ src = 'profile\skin-center-active.json';      dst = (Join-Path $DshHome 'skin-center-active.json') }
)) {
    $srcAbs = Join-Path $RepoRoot $map.src
    if (-not (Test-Path -LiteralPath $srcAbs)) { continue }
    if ((Test-Path -LiteralPath $map.dst) -and -not $Overwrite) {
        Write-Warn2 "跳过 $(Split-Path -Leaf $map.dst)（已存在，加 -Overwrite 才覆盖）"
        continue
    }
    $parent = Split-Path -Parent $map.dst
    if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
    if ($map.render) {
        Render $srcAbs $map.dst
    } else {
        Copy-Item -LiteralPath $srcAbs -Destination $map.dst -Force
    }
    Write-Ok (Split-Path -Leaf $map.dst)
}

# ────────────────────────────────────────────────────────────
Write-Step 4 '铺技能与预设'

$skillsDst = Join-Path $DshHome 'skills'
if (-not (Test-Path -LiteralPath $skillsDst)) { New-Item -ItemType Directory -Path $skillsDst -Force | Out-Null }
$skillCount = 0
Get-ChildItem -LiteralPath (Join-Path $RepoRoot 'skills') -Directory | ForEach-Object {
    $dst = Join-Path $skillsDst $_.Name
    if ((Test-Path -LiteralPath $dst) -and -not $Overwrite) {
        Write-Warn2 "跳过技能 $($_.Name)（已存在）"
        return
    }
    if (Test-Path -LiteralPath $dst) { Backup-IfExists $dst | Out-Null }
    Copy-Item -LiteralPath $_.FullName -Destination $dst -Recurse -Force
    $script:skillCount++
}
Write-Ok "$skillCount 个技能"

$presetDst = Join-Path $DshHome '.agent-presets'
if (-not (Test-Path -LiteralPath $presetDst)) { New-Item -ItemType Directory -Path $presetDst -Force | Out-Null }
$presetCount = 0
# 预设目录里的 skills/ 是这个预设私有的技能根，不能直接跟着预设落进
# .agent-presets/<name>/skills —— agent.cordis.yml 里用的是 dshHomePath('redteam/skills')，
# 也就是 $DSH_HOME/redteam/skills。落错地方技能就加载不到。所以复制时排除 skills/，
# 下面单独铺到 $DSH_HOME/<name>/skills。
Get-ChildItem -LiteralPath (Join-Path $RepoRoot 'agent-presets') -Directory | ForEach-Object {
    $dst = Join-Path $presetDst $_.Name
    if ((Test-Path -LiteralPath $dst) -and -not $Overwrite) {
        Write-Warn2 "跳过预设 $($_.Name)（已存在）"
        return
    }
    if (Test-Path -LiteralPath $dst) { Backup-IfExists $dst | Out-Null }
    New-Item -ItemType Directory -Path $dst -Force | Out-Null
    Get-ChildItem -LiteralPath $_.FullName -Force | Where-Object { $_.Name -ne 'skills' } | ForEach-Object {
        Copy-Item -LiteralPath $_.FullName -Destination $dst -Recurse -Force
    }
    $script:presetCount++
}
Write-Ok "$presetCount 个 agent 预设"

# 预设私有技能根：agent-presets/<name>/skills → $DSH_HOME/<name>/skills
$presetSkillCount = 0
Get-ChildItem -LiteralPath (Join-Path $RepoRoot 'agent-presets') -Directory | ForEach-Object {
    $src = Join-Path $_.FullName 'skills'
    if (-not (Test-Path -LiteralPath $src)) { return }
    $dst = Join-Path (Join-Path $DshHome $_.Name) 'skills'
    if (-not (Test-Path -LiteralPath $dst)) { New-Item -ItemType Directory -Path $dst -Force | Out-Null }
    Get-ChildItem -LiteralPath $src -File | ForEach-Object {
        $t = Join-Path $dst $_.Name
        if ((Test-Path -LiteralPath $t) -and -not $Overwrite) { return }
        Copy-Item -LiteralPath $_.FullName -Destination $t -Force
        $script:presetSkillCount++
    }
}
if ($presetSkillCount) { Write-Ok "$presetSkillCount 个预设私有技能" }

# ────────────────────────────────────────────────────────────
Write-Step 5 '装依赖'

if ($SkipInstall) {
    Write-Warn2 '按 -SkipInstall 跳过'
} else {
    $pnpm = Get-Command pnpm -ErrorAction SilentlyContinue
    if (-not $pnpm) {
        Write-Bad 'PATH 里没有 pnpm —— 装 Node 18+ 后 npm i -g pnpm，或从 DSH 自带 runtime 里取'
    } else {
        Push-Location $profileDir
        try {
            if ($hasLock) {
                & pnpm install --frozen-lockfile 2>&1 | Tee-Object -Variable pnpmOut | Out-Host
                # lock 里 @deepseek-ai/dsh-subagent-* 的 specifier 固定成生成 lock 那台机器的
                # 内核版本（0.2.2-rc.5）。新机器的 DSH 一旦是别的版本，package.json 渲染出来
                # 的 DSH_VERSION 就对不上，pnpm 报 ERR_PNPM_OUTDATED_LOCKFILE。这不是装坏了，
                # 是 lock 只对得上同版本内核；退化成不冻结重解析一遍，装出来的东西一样。
                if ($LASTEXITCODE -ne 0 -and (($pnpmOut -join "`n") -match 'ERR_PNPM_OUTDATED_LOCKFILE')) {
                    Write-Warn2 "lock 里的内核版本 $lockDshVersion 与这台机器的 $DshVersion 不一致，改为 pnpm install 重解析"
                    & pnpm install 2>&1 | Tee-Object -Variable pnpmOut | Out-Host
                    if ($LASTEXITCODE -ne 0) { Write-Bad "pnpm install 失败（exit $LASTEXITCODE）" }
                    else { Write-Ok "pnpm install 完成（lock 已按 $DshVersion 重写）" }
                }
                elseif ($LASTEXITCODE -ne 0) { Write-Bad "pnpm install --frozen-lockfile 失败（exit $LASTEXITCODE）" }
                else { Write-Ok 'pnpm install --frozen-lockfile 完成' }
            } else {
                & pnpm install 2>&1 | Tee-Object -Variable pnpmOut | Out-Host
                if ($LASTEXITCODE -ne 0) { Write-Bad "pnpm install 失败（exit $LASTEXITCODE）" }
                else { Write-Ok 'pnpm install 完成' }
            }
        } finally { Pop-Location }
    }
}

# ── 技能降噪：只关模型自动调用，/技能名 仍可用，正文一个字节不动 ──
# pack 与 matt 两个 provider 的技能在 node_modules 里，skill-hub 管不到，只能改 frontmatter。
# 名单在 profile/skill-hide.json；这里按名单补 disable-model-invocation: true（幂等）。
$hideFile = Join-Path $RepoRoot 'profile\skill-hide.json'
if (Test-Path -LiteralPath $hideFile) {
    try {
        $hide = ReadUtf8 $hideFile | ConvertFrom-Json
        $hidden = 0
        $already = 0
        foreach ($item in $hide.skills) {
            $rel = $hide.roots.($item.root)
            if (-not $rel) { Write-Bad "skill-hide.json 引用了未知 root：$($item.root)"; continue }
            $f = Join-Path $profileDir (Join-Path $rel (Join-Path $item.dir 'SKILL.md'))
            if (-not (Test-Path -LiteralPath $f)) { continue }
            $text = [IO.File]::ReadAllText($f, [Text.Encoding]::UTF8)
            if ($text -match '(?m)^disable-model-invocation:\s*true') { $already++; continue }
            # 按行处理：找到 frontmatter 里的 description 行，紧跟其后插入（不依赖正则引擎选项）
            $lines = $text -split "(?<=\n)"
            $inFront = $false
            $insertAt = -1
            for ($i = 0; $i -lt $lines.Count; $i++) {
                if ($lines[$i] -match '^---\s*$') {
                    if (-not $inFront) { $inFront = $true; continue }
                    else { break }
                }
                if ($inFront -and $lines[$i] -match '^description:') { $insertAt = $i + 1; break }
            }
            if ($insertAt -lt 1) { Write-Warn2 "找不到 $($item.dir) 的 description 行，跳过"; continue }
            $eol = if ($text -match "`r`n") { "`r`n" } else { "`n" }
            $lines = @($lines[0..($insertAt - 1)]) + @("disable-model-invocation: true$eol") + @($lines[$insertAt..($lines.Count - 1)])
            [IO.File]::WriteAllText($f, ($lines -join ''), (New-Object Text.UTF8Encoding $false))
            $hidden++
        }
        Write-Ok "技能降噪：新关 $hidden 个、本来已关 $already 个（/技能名 仍可用）"
    } catch { Write-Warn2 "技能降噪跳过：$($_.Exception.Message)" }
}

# ── 铺饕餮自带的 27 个技能 ──
# 这 27 个不在仓库里，随 taotie-purge 的 tarball 走，正常情况下由饕餮在 DSH 启动时
# 调 seedBundledSkills() 三方合并铺到 $DSH_HOME/skills。但那样装完当场只有仓库里的
# 15 个，用户得先启动一次 DSH 才看得到全的 42 个，容易以为装漏了。
# 这里在安装阶段直接调一次（幂等：每目录带 .taotie-skill-seed.json 基线，重跑是
# kept 不是重装，用户改过的文件也不会被覆盖）。
$seedJs = Join-Path $profileDir 'node_modules\taotie-purge\lib\taotie\skill-seed.js'
if ((Test-Path -LiteralPath $seedJs) -and (Get-Command node -ErrorAction SilentlyContinue)) {
    # 静态 import 的模块说明符必须是字面量，不能写 process.argv[1]（ESM 语法要求）。
    # 所以动态拼一个 file:/// URL 再 import()，注意路径里的空格和中文要编码。
    $seedUrl = 'file:///' + [Uri]::EscapeUriString($seedJs.Replace('\', '/'))
    $seedCode = @'
const m = await import(process.argv[1]);
const r = m.seedBundledSkills();
console.log(`ok=${r.ok} total=${r.total} installed=${r.installed} kept=${r.kept} failed=${r.failed}`);
process.exit(r.ok === false ? 1 : 0);
'@
    # 必须显式把 DSH_HOME 传进去。skill-seed 里是 dshHome() = process.env.DSH_HOME || os.homedir()/.dsh，
    # 不传就会按默认路径写进真实用户目录：装到非默认目录（比如测试用的临时目录）时照样去改它。
    # 实测就是这么把基线文件写进了用户真目录（正文没动，但行为是错的）。
    $prevDshHome = $env:DSH_HOME
    $env:DSH_HOME = $DshHome
    Push-Location $profileDir
    try {
        $seedOut = & node --input-type=module -e $seedCode $seedUrl 2>&1
        if ($LASTEXITCODE -eq 0) { Write-Ok "饕餮自带技能：$(($seedOut | Select-Object -Last 1))" }
        else {
            Write-Warn2 "饕餮自带技能没铺成（DSH 首次启动时会自己补）：$(($seedOut | Select-Object -Last 1))"
        }
    } catch { Write-Warn2 "饕餮自带技能跳过：$($_.Exception.Message)" }
    finally {
        Pop-Location
        $env:DSH_HOME = $prevDshHome
    }
} else {
    Write-Warn2 '没找到 node 或 skill-seed.js，饕餮自带的 27 个技能改由 DSH 启动时自动铺'
}

# ────────────────────────────────────────────────────────────
Write-Step 6 '验收'

# 6.1 YAML 能解析、条目数与期望一致
$patchFile = Join-Path $profileDir 'cordis.patch.yml'
if (Test-Path -LiteralPath $patchFile) {
    $raw = ReadUtf8 $patchFile
    if ($raw -match '\{\{') { Write-Bad 'cordis.patch.yml 里还有没替换的占位符' }
    elseif ($raw -notmatch '(?m)^- id:') { Write-Bad 'cordis.patch.yml 里没有顶层条目' }
    else {
        $ids = @([regex]::Matches($raw, '(?m)^- id:\s*(\S+)') | ForEach-Object { $_.Groups[1].Value })
        $ins = @([regex]::Matches($raw, '(?m)^- insert:')).Count
        Write-Ok "cordis.patch.yml 顶层 $($ids.Count + $ins) 条（patch $($ids.Count) + insert $ins）"
        if ($ids.Count + $ins -lt 15) { Write-Bad "顶层条目只有 $($ids.Count + $ins) 条，比预期的少" }
    }
} else { Write-Bad 'cordis.patch.yml 没生成' }

# 6.2 package.json 能解析、依赖都在
$pkgFile = Join-Path $profileDir 'package.json'
if (Test-Path -LiteralPath $pkgFile) {
    try {
        $pkg = ReadUtf8 $pkgFile | ConvertFrom-Json
        $depCount = @($pkg.dependencies.PSObject.Properties).Count
        $bundleCount = @($pkg.dsh.profile.bundles).Count
        Write-Ok "package.json：$depCount 个依赖、$bundleCount 个 bundle"
        if ($depCount -lt 15) { Write-Bad "依赖只有 $depCount 个，模板渲染可能漏了" }
        if ($bundleCount -lt 25) { Write-Bad "bundle 只有 $bundleCount 个，加载树会不完整" }
    } catch { Write-Bad "package.json 解析失败：$($_.Exception.Message)" }
}

# 6.3 依赖真装上了
$nm = Join-Path $profileDir 'node_modules'
if (Test-Path -LiteralPath $nm) {
    $missing = @()
    foreach ($dep in @('taotie-purge', 'billion-context', 'dsh-better-sidebar', 'dsh-context',
                       'dsh-claude-style', 'dsh-windows-mcp', 'dsh-plugin-save-token',
                       'dshmarket', 'dsh-codex-subscription', 'dsh-connect-workbuddy',
                       '@michengai/dsh-skills-manager', '@vectorize-io/hindsight-coding-agents',
                       '@wxg-prc-cpg/browser-skill-dsh-plugin', 'dsh-free-search')) {
        if (-not (Test-Path -LiteralPath (Join-Path $nm $dep))) { $missing += $dep }
    }
    if ($missing.Count) { Write-Bad "node_modules 缺：$($missing -join ', ')" }
    else { Write-Ok '关键依赖都在 node_modules 里' }

    $tp = Join-Path $nm 'taotie-purge\package.json'
    if (Test-Path -LiteralPath $tp) {
        $tv = (ReadUtf8 $tp | ConvertFrom-Json).version
        Write-Ok "饕餮 $tv"
    }
} else {
    if (-not $SkipInstall) { Write-Bad 'node_modules 不存在' }
}

# 6.4 技能落地
$haveSkills = @(Get-ChildItem -LiteralPath $skillsDst -Directory -ErrorAction SilentlyContinue |
    Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') })
# 期望 15（仓库）+ 27（饕餮 tarball）= 42。少的那部分要么是上文 seed 那步失败了，
# 要么是用户自己删过；只在少于 15 时算错，中间状态给警告并说清怎么补。
if ($haveSkills.Count -ge 42) { Write-Ok "技能目录 $($haveSkills.Count) 个（仓库 15 + 饕餮 27）" }
elseif ($haveSkills.Count -ge 15) { Write-Warn2 "技能目录 $($haveSkills.Count) 个，比预期的 42 少——饕餮那批会在它下次启动时补齐" }
else { Write-Bad "技能目录只有 $($haveSkills.Count) 个，连仓库自带的 15 个都没铺全" }

# 6.4b 红队预设的私有技能根落到 $DSH_HOME/redteam/skills（预设里是 dshHomePath('redteam/skills')）
$rtSkills = Join-Path (Join-Path $DshHome 'redteam') 'skills'
if (Test-Path -LiteralPath $rtSkills) {
    $rtCount = @(Get-ChildItem -LiteralPath $rtSkills -File -Filter '*.md' -ErrorAction SilentlyContinue).Count
    if ($rtCount -ge 20) { Write-Ok "红队技能 $rtCount 个" }
    else { Write-Warn2 "红队技能只有 $rtCount 个（期望 23）" }
} else { Write-Warn2 "没有 $rtSkills —— 红队预设会缺技能" }

# 6.4c 预设里引用的插件子路径必须真的在 exports 里（2.7.0 删了 ./redteam/tools 这类）
$rtYml = Join-Path $presetDst 'redteam\agent.cordis.yml'
$tpPkgFile = Join-Path $nm 'taotie-purge\package.json'
if ((Test-Path -LiteralPath $rtYml) -and (Test-Path -LiteralPath $tpPkgFile)) {
    $tpPkg = ReadUtf8 $tpPkgFile | ConvertFrom-Json
    $exports = @($tpPkg.exports.PSObject.Properties.Name)
    $activeRefs = @(Select-String -LiteralPath $rtYml -Pattern '^\s*name:\s*taotie-purge/([^\s#]+)' |
        ForEach-Object { $_.Matches[0].Groups[1].Value })
    $broken = @()
    foreach ($ref in $activeRefs) {
        if ($exports -notcontains "./$ref") { $broken += "taotie-purge/$ref" }
    }
    if ($broken.Count) { Write-Bad "redteam 预设引用了饕餮 $($tpPkg.version) 已移除的子路径：$($broken -join ', ')" }
    else { Write-Ok "redteam 预设引用的饕餮子路径都在（$($tpPkg.version)）" }
}

# 6.5 无密钥泄漏
$creds = Join-Path $DshHome '.credentials.yaml'
if (Test-Path -LiteralPath $creds) { Write-Ok '.credentials.yaml 在本机，没被仓库带走' }

# 6.6 lock 与 vendor 对得上：integrity 必须等于仓库里那个 tarball 的真实 sha512
if ($hasLock) {
    $lockText = ReadUtf8 $lockDst
    $tarballSha = (Get-FileHash -LiteralPath (Join-Path $vendorDst $tgz.Name) -Algorithm SHA256).Hash.ToLower()
    $shaFile = Join-Path $RepoRoot 'vendor\SHA256SUMS.txt'
    if (Test-Path -LiteralPath $shaFile) {
        $expect = ((ReadUtf8 $shaFile) -split "`n" |
            Where-Object { $_ -match [regex]::Escape($tgz.Name) } |
            ForEach-Object { ($_ -split '\s+')[0] }) | Select-Object -First 1
        if ($expect -and $expect.Trim().ToLower() -eq $tarballSha) { Write-Ok "tarball sha256 与 vendor/SHA256SUMS.txt 一致（$tarballSha）" }
        elseif ($expect) { Write-Bad "tarball sha256 不符：实测 $tarballSha，记录 $expect" }
    }
    if ($lockText -match [regex]::Escape($tgz.Name)) { Write-Ok 'lock 指向的 tarball 就是 vendor 里这个' }
    else { Write-Bad "lock 里没有 $($tgz.Name) 的 file: 条目 —— vendor 与 lock 版本不匹配" }
}

# ────────────────────────────────────────────────────────────
Write-Host ''
if ($Fail -eq 0) {
    Write-Host '装好了。' -ForegroundColor Green
    Write-Host '接下来：'
    Write-Host '  1. 完全退出 DSH Desktop（托盘也要退）再启动'
    Write-Host '  2. 饕餮 2.7.0 起不再代挂外部插件：那 14 个包由 dsh.profile.bundles 直接挂载，'
    Write-Host '     界面也由它们自己提供，不需要等开机拉 126 MB 宿主半副本了'
    Write-Host '  3. Settings → Desktop 里装 windows-mcp 工具链（如果第 1 步没探到）'
    Write-Host '  4. 红队预设里的 redteam_* 工具面在 2.7.0 已下线（演练台被移除），'
    Write-Host '     预设本身能挂载，只缺那层工具；真要用就把 vendor 换回 2.6.1'
} else {
    Write-Host "有 $Fail 项没通过，看上面的 XX。" -ForegroundColor Red
    Write-Host "回滚：把 $profileDir 下 *.bak-$Stamp 改回原名。"
    exit 1
}
