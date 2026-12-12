# DSH 一键配置

把 DeepSeek Harness 装成这台机器的样子：同一套插件、同一批技能、同一份偏好。

不是安装 DSH 本身 —— 先装好 DSH Desktop，再跑这里的脚本把配置铺进去。

## 这套配置里有什么

**35 个 bundle**（加载顺序即依赖顺序），其中核心的几层：

| 包 | 干什么 |
|---|---|
| `taotie-purge` | 执行方法论层：破甲证据、外部技能吞噬、跨会话记忆、上下文压缩权衡。25 个工具（21 个 `taotie_*` + 4 个 `purge_*`） |
| `billion-context` | 上下文压缩与缓存对账，折叠已消费的对话区间 |
| `dsh-context` | 上下文用量显示与手动压缩入口 |
| `dsh-plugin-save-token` | 工具输出落盘 + 头尾摘要，需要细节时再取回 |
| `dsh-ops` | 运维台账、成本盘点、授权模式、上游巡检 |
| `dshmarket` | 插件市场 |
| `dsh-skill-hub` | 技能中枢：按组启停、市场安装、调用统计 |
| `@michengai/dsh-skills-manager` | 技能的浏览、导入导出、诊断 |
| `dsh-better-sidebar`、`dsh-claude-style` | 侧栏与主题 |
| `@linxin666/dsh-web-all` | 27 个 Web 界面插件（任务板、SSH、技能浏览器、皮肤中心、桌宠…） |
| `dsh-windows-mcp` | Windows 桌面操作（截图、UIA 控件树、鼠标键盘） |
| `dsh-codex-subscription`、`@deepseek-ai/dsh-subagent-codex` / `-claude-code` | Codex / Claude Code 子代理 |
| `dsh-connect-workbuddy` | 模型目录与 provider |
| `dsh-free-search` | 多引擎搜索编排（11 个引擎） |
| `@vectorize-io/hindsight-coding-agents` | 跨会话记忆库 |
| `@liustack/modlens` | 图片阅读桥 |
| `@wxg-prc-cpg/browser-skill-dsh-plugin` | 浏览器自动化 |

**15 个本机技能**在 `skills/`：superpowers 那一组（brainstorming、TDD、调试、代码审查、计划执行、worktree、验证）。其余 27 个随饕餮的 tarball 走，install.ps1 在安装阶段就调 `seedBundledSkills()` 铺好，装完当场就是 42 个，不用先启动一次 DSH。重跑是 kept 不是重装，你改过的技能不会被覆盖。

**3 个 agent 预设**在 `agent-presets/`：`superagent`（默认）、`redteam`（红队）、`unrestricted`（无限制）。红队的 23 个技能随预设一起走，落到 `$DSH_HOME/redteam/skills`。

## 装

```powershell
git clone https://github.com/HankyTeosn/DSH-oneclick.git
cd DSH-oneclick
pwsh -NoProfile -File .\install.ps1
```

只有系统自带的 `powershell.exe` 5.1 也能跑（脚本带 BOM + CRLF，文本读写全走显式 UTF-8），但装个 PowerShell 7 更省事：`winget install Microsoft.PowerShell`。

默认不覆盖你已有的 `prompt-inject.md`、`dsh-skill-hub.json`、`pet.json`、`dsh-pet/main-config.jsonc`（那些是个人内容）。想看全套效果就加 `-Overwrite`。

常用参数：

```powershell
.\install.ps1 -ModelName deepseek-v4.1-pro     # 换默认模型
.\install.ps1 -DshHome D:\dsh                  # 数据目录不在默认位置
.\install.ps1 -Overwrite                       # 连个人配置一起覆盖
.\install.ps1 -SkipInstall                     # 只铺文件不装依赖
.\install.ps1 -DshVersion 0.2.2-rc.5           # 探测不到内核版本时显式给
.\install.ps1 -NonInteractive                  # 不问任何问题，缺东西直接报错退出
```

`-DshVersion` 在两种情况下必须给：这台机器没装 DSH Desktop（脚本探不到内核），或者新机器上 Desktop 还没启动过一次（`profiles/desktop/package.json` 不存在）。不加 `-NonInteractive` 时脚本会停下来问你要版本号。

脚本自己会走四路探测：`-DshVersion` 参数 → `$env:DSH_HOST_ROOT` → 正在运行的 DeepSeek Harness 进程路径 → 已装 profile 里 `@deepseek-ai/dsh-subagent-codex` 的版本。装了 Desktop 的机器通常靠第三路就能探到，不用手动给。

脚本做六件事：探测环境 → 备份将被覆盖的文件（`*.bak-<时间戳>`）→ 渲染模板 → 铺技能与预设 → `pnpm install` → 铺饕餮自带技能 + 技能降噪 + 验收。验收不过会告诉你哪一项，并以非零码退出。

仓库带 `profile/pnpm-lock.yaml`，所以 `pnpm install` 走冻结模式：依赖树固定，装的饕餮就是 `vendor/` 里那个 tarball（sha512 在 lock 里校验）。lock 缺失或不完整时才回退到不冻结的 `pnpm install`。

验收十项：YAML 可解析且没有残留占位符、profile 依赖清单与 bundle 数对得上、关键包真在 `node_modules` 里、饕餮版本、技能目录 42 个（仓库 15 + 饕餮 27）、红队私有技能 ≥20 个、预设引用的饕餮子路径都在 exports 里、`.credentials.yaml` 没被仓库带走、`vendor/` 里 tarball 的 sha256 与 `vendor/SHA256SUMS.txt` 一致且 lock 指的就是它。任何一项不过都会指出是哪项并以非零码退出。

## 技能降噪

101 个技能名里有一批是同一个功能的三个版本（TDD、代码审查、部署、论文写作各成组）。装完默认会把 20 个重复的关掉——**只关模型自动调用，`/技能名` 照样能用，SKILL.md 正文一个字节不改**。

两处落点：

- `profile/dsh-skill-hub.json.tpl` 的 `invocationOverrides`：6 个用户级技能（`~/.dsh/skills` 下），路径带 `{{DSH_HOME_JSON}}` 占位符，装到哪台机器就指到哪。
- `profile/skill-hide.json`：14 个在 `node_modules` 里的技能（`dsh-skills-pack` 与 `dsh-mattpocock-skills` 两个 provider，skill-hub 管不到），install.ps1 按名单给它们的 frontmatter 补 `disable-model-invocation: true`。

净效果：模型可见技能 88 → 68 个，技能目录从 9358 tokens 降到 7451。想全开回来，删 `dsh-skill-hub.json` 里的 `invocationOverrides` 数组，再从那 14 个 SKILL.md 里删掉 `disable-model-invocation: true` 一行。

## 装完重启一次

饕餮 2.7.0 不再代挂别的插件：`HOST_PLUGINS` 清空，开机不往 profile patch 里写 `# >>> taotie plugin-native: host:<slug> >>>` 托管块，也不再有那 126 MB 的宿主半副本要拉。14 个外部包由 `dsh.profile.bundles` 直接挂载，各自的界面由各自的包提供。

所以装完只要重启一次（托盘一起退），让 `pnpm install` 的结果和 patch 重新加载就行。

## 为什么饕餮本体是 tarball 而不是 npm 依赖

`taotie-purge` 不在 npm 上（`HankyTeosn/taotie` 是私有仓库）。所以 `vendor/taotie-purge-2.7.0.tgz` 随仓库一起走，`package.json` 里写 `file:./vendor/taotie-purge-2.7.0.tgz`。

这个 tgz 是上游 release 的 `taotie-purge-2.7.0.tgz` 原件（与 `taotie-purge.tgz` 同一份），sha256 `0910e9ac06154334d8745a1b90c91e01da9a8cd472f90de040f665a1377d40a4`，记在 `vendor/SHA256SUMS.txt` 里，install.ps1 装完会复算核对。`pnpm-lock.yaml` 里那条 `resolution` 带同样的 sha512，`--frozen-lockfile` 会自己再验一遍——tarball 被换过又不更新 lock，install 会直接停在 `ERR_PNPM_TARBALL_INTEGRITY`。

要升级：把新 tgz 换进 `vendor/`，更新 `vendor/SHA256SUMS.txt`，用 `pnpm install --lockfile-only`（或在一份临时 profile 里装一遍）重生成 lock 里那一条，最后重跑 `install.ps1`。模板写的是 `{{TAOTIE_SPEC}}`，install.ps1 自动取 `vendor/` 里文件名排序最大的那个，所以旧 tgz 记得删掉或改名。

## 红队预设：2.7.0 的断链与处理

2.7.0 把整个红队演练台删了：`lib/redteam/` 20 个模块、`presets/redteam/`、`skills/redteam/` 一起下线，`package.json` 的 exports 从 9 项缩到 5 项（`. / ./client / ./taotie / ./package.json / ./presets-plugin`）。

所以 `agent-presets/redteam/agent.cordis.yml` 里那行 `taotie-purge/redteam/tools` 在 2.7.0 上加载会报 `ERR_PACKAGE_PATH_NOT_EXPORTED`，连带整个预设挂掉。本仓库里它已经被注释掉，并留了回退说明。预设本身（人设、anchor-gate、原生工具行、23 个红队技能）照常能用，缺的只是那 56 个 `redteam_*` 工具。

真需要那层工具，就把 `vendor/` 换回 2.6.1 并把那两行取消注释——但那套工具依赖的 SQLite 资产库与右侧栏界面从来没进过 profile patch，拼回去也只有空壳。

## 脚本的编码：两个 PowerShell 都要能跑

`install.ps1` 是 **UTF-8 带 BOM + CRLF**。不是洁癖，是 `powershell.exe` 5.1 只认 BOM 判断编码；没有 BOM 它就按系统 ANSI（中文机 = GBK）去解 UTF-8 中文，结果是一屏乱码加 `ParserError`。

同理，脚本里所有文本读写都走 `.NET` 显式指定编码，没用 `Get-Content -Raw` / `Set-Content -Encoding utf8`：

| 写法 | pwsh 7 | powershell.exe 5.1 |
|---|---|---|
| `Get-Content -Raw` | 按 UTF-8 读 | 按系统 ANSI 读 → 中文乱码，还会把 `0x0A` 当双字节后半吃掉，多行粘成一行 |
| `Set-Content -Encoding utf8` | 写无 BOM | 写**带** BOM |
| `[IO.File]::ReadAllText($p, [Text.Encoding]::UTF8)` | 一致 | 一致 |
| `[IO.File]::WriteAllText($p, $t, (New-Object Text.UTF8Encoding $false))` | 写无 BOM | 写无 BOM |

那次踩到的具体症状：5.1 下 `cordis.patch.yml` 渲染出来 YAML 注释糊成一行、但 `^- id:` 正则只数到 16 条（应该是 21），验收报"顶层条目比预期的少"。看着像模板坏了，其实是读模板时的编码提前坏了。现在两边跑渲染结果逐字节相同，`install.ps1` 也用 `[Parser]::ParseFile` 在 5.1 和 7 上都过了语法检查。

## 换机器的注意事项

- **`.credentials.yaml` 不在仓库里**，API key 自己登一次。同理 `.workbuddy-*.json` 那些授权缓存也不带。
- **`windows-mcp` 工具链要单独装**：Settings → Desktop。装好后桥行才指向真实 exe；没装时脚本会留空，插件自己会提示。
- **PowerShell 7 建议装**（`winget install Microsoft.PowerShell`），否则 `pwsh-sandbox` 退回系统自带 5.1。
- **profile 名不是 desktop 也能用**：`-ProfileName myprofile`。

## 回滚

脚本每次覆盖前都留 `*.bak-<yyyyMMdd-HHmmss>`。改回原名即可。真出事：

```powershell
dsh rescue --from-default-profile web
```

会把 `web` profile 重建出厂态 —— 注意这会丢掉 `desktop` 之外的东西，别在 `web` 上跑。

## 目录

```
profile/          模板与静态配置（含 pnpm-lock.yaml）
profile/dsh-pet/  桌宠配置 main-config.jsonc
skills/           15 个本机技能
agent-presets/    3 个预设（redteam 带 23 个私有技能）
vendor/           饕餮 tarball + SHA256SUMS.txt
docs/
  ARCHITECTURE.md 加载树怎么组成的、每个文件落到哪、变量有哪些
install.ps1       安装器
```

配置本身怎么组成的、为什么这么分层、变量怎么填，看 [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)。
