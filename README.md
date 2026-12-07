# DSH 一键配置

把 DeepSeek Harness 装成这台机器的样子：同一套插件、同一批技能、同一份偏好。

不是安装 DSH 本身 —— 先装好 DSH Desktop，再跑这里的脚本把配置铺进去。

## 这套配置里有什么

**31 个 bundle**（加载顺序即依赖顺序），其中核心的几层：

| 包 | 干什么 |
|---|---|
| `taotie-purge` | 执行方法论层：破甲证据、外部技能吞噬、跨会话记忆、上下文压缩权衡。81 个工具，红队层 56 个默认不注册 |
| `billion-context` | 上下文压缩与缓存对账，折叠已消费的对话区间 |
| `dsh-context` | 上下文用量显示与手动压缩入口 |
| `dsh-plugin-save-token` | 工具输出落盘 + 头尾摘要，需要细节时再取回 |
| `dsh-ops` | 运维台账、成本盘点、授权模式、上游巡检 |
| `dshmarket` | 插件市场 |
| `dsh-skill-hub` | 技能中枢：按组启停、市场安装、调用统计 |
| `dsh-better-sidebar`、`dsh-claude-style` | 侧栏与主题 |
| `@linxin666/dsh-web-all` | 27 个 Web 界面插件（任务板、SSH、技能浏览器、皮肤中心、桌宠…） |
| `dsh-windows-mcp` | Windows 桌面操作（截图、UIA 控件树、鼠标键盘） |
| `dsh-codex-subscription`、`@deepseek-ai/dsh-subagent-codex` / `-claude-code` | Codex / Claude Code 子代理 |
| `dsh-connect-workbuddy` | 模型目录与 provider |

**15 个本机技能**在 `skills/`：superpowers 那一组（brainstorming、TDD、调试、代码审查、计划执行、worktree、验证）。其余 27 个由饕餮自带，装好后自动铺。

**3 个 agent 预设**在 `agent-presets/`：`superagent`（默认）、`redteam`（红队）、`unrestricted`（无限制）。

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

脚本做六件事：探测环境 → 备份将被覆盖的文件（`*.bak-<时间戳>`）→ 渲染模板 → 铺技能与预设 → `pnpm install` → 技能降噪 + 验收六项。验收不过会告诉你哪一项，并以非零码退出。

## 技能降噪

101 个技能名里有一批是同一个功能的三个版本（TDD、代码审查、部署、论文写作各成组）。装完默认会把 20 个重复的关掉——**只关模型自动调用，`/技能名` 照样能用，SKILL.md 正文一个字节不改**。

两处落点：

- `profile/dsh-skill-hub.json.tpl` 的 `invocationOverrides`：6 个用户级技能（`~/.dsh/skills` 下），路径带 `{{DSH_HOME_JSON}}` 占位符，装到哪台机器就指到哪。
- `profile/skill-hide.json`：14 个在 `node_modules` 里的技能（`dsh-skills-pack` 与 `dsh-mattpocock-skills` 两个 provider，skill-hub 管不到），install.ps1 按名单给它们的 frontmatter 补 `disable-model-invocation: true`。

净效果：模型可见技能 88 → 68 个，技能目录从 9358 tokens 降到 7451。想全开回来，删 `dsh-skill-hub.json` 里的 `invocationOverrides` 数组，再从那 14 个 SKILL.md 里删掉 `disable-model-invocation: true` 一行。

## 装完要重启两次

第一次启动，饕餮发现 `vendor/host/` 是空的（那 126 MB 的宿主半副本按设计不进仓库），会按配方从 npm 拉 13 个包回来。拉完重启一次，那些 `file://` 条目才生效。

进度看 `$DSH_HOME\taotie-purge\logs\`。

## 为什么饕餮本体是 tarball 而不是 npm 依赖

`taotie-purge` 不在 npm 上（`HankyTeosn/taotie` 是私有仓库）。所以 `vendor/taotie-purge-2.6.1.tgz` 随仓库一起走，`package.json` 里写 `file:./vendor/taotie-purge-2.6.1.tgz`。

要升级：换掉 `vendor/` 里的 tgz，改 `package.json.tpl` 的 `{{TAOTIE_SPEC}}` 对应的文件名（安装器会自动取 `vendor/` 里最新的一个），重跑 `install.ps1`。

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
agent-presets/    3 个预设
vendor/           饕餮 tarball
docs/
  ARCHITECTURE.md 加载树怎么组成的、每个文件落到哪、变量有哪些
install.ps1       安装器
```

配置本身怎么组成的、为什么这么分层、变量怎么填，看 [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)。
