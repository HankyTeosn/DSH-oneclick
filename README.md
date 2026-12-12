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

**15 个本机技能**在 `skills/`：superpowers 那一组（brainstorming、TDD、调试、代码审查、计划执行、worktree、验证）。其余 27 个由饕餮自带，装好后自动铺。

**3 个 agent 预设**在 `agent-presets/`：`superagent`（默认）、`redteam`（红队）、`unrestricted`（无限制）。红队的 23 个技能随预设一起走，落到 `$DSH_HOME/redteam/skills`。

## 装

```powershell
git clone https://github.com/HankyTeosn/DSH-oneclick.git
cd DSH-oneclick
pwsh -NoProfile -File .\install.ps1
```

默认不覆盖你已有的 `prompt-inject.md`、`dsh-skill-hub.json`、`pet.json`（那些是个人内容）。想看全套效果就加 `-Overwrite`。

常用参数：

```powershell
.\install.ps1 -ModelName deepseek-v4.1-pro     # 换默认模型
.\install.ps1 -DshHome D:\dsh                  # 数据目录不在默认位置
.\install.ps1 -Overwrite                       # 连个人配置一起覆盖
.\install.ps1 -SkipInstall                     # 只铺文件不装依赖
```

脚本做六件事：探测环境 → 备份将被覆盖的文件（`*.bak-<时间戳>`）→ 渲染模板 → 铺技能与预设 → `pnpm install` → 技能降噪 + 验收七项。验收不过会告诉你哪一项，并以非零码退出。

验收七项：YAML 可解析且没有残留占位符、profile 依赖清单与 bundle 数对得上、14 个关键包真在 `node_modules` 里、技能目录落地、红队私有技能 ≥20 个、预设引用的饕餮子路径都在 exports 里、`.credentials.yaml` 没被仓库带走。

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

要升级：换掉 `vendor/` 里的 tgz，模板里写的就是 `{{TAOTIE_SPEC}}`，install.ps1 会自动取 `vendor/` 里文件名排序最大的那个，重跑 `install.ps1` 即可。

## 红队预设：2.7.0 的断链与处理

2.7.0 把整个红队演练台删了：`lib/redteam/` 20 个模块、`presets/redteam/`、`skills/redteam/` 一起下线，`package.json` 的 exports 从 9 项缩到 5 项（`. / ./client / ./taotie / ./package.json / ./presets-plugin`）。

所以 `agent-presets/redteam/agent.cordis.yml` 里那行 `taotie-purge/redteam/tools` 在 2.7.0 上加载会报 `ERR_PACKAGE_PATH_NOT_EXPORTED`，连带整个预设挂掉。本仓库里它已经被注释掉，并留了回退说明。预设本身（人设、anchor-gate、原生工具行、23 个红队技能）照常能用，缺的只是那 56 个 `redteam_*` 工具。

真需要那层工具，就把 `vendor/` 换回 2.6.1 并把那两行取消注释——但那套工具依赖的 SQLite 资产库与右侧栏界面从来没进过 profile patch，拼回去也只有空壳。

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
profile/          模板与静态配置
skills/           15 个本机技能
agent-presets/    3 个预设（redteam 带 23 个私有技能）
vendor/           饕餮 tarball
docs/
  ARCHITECTURE.md 加载树怎么组成的、每个文件落到哪、变量有哪些
install.ps1       安装器
```

配置本身怎么组成的、为什么这么分层、变量怎么填，看 [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)。
