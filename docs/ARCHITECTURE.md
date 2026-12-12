# 这套配置是怎么组成的

DSH 的加载树 = **bundle 层**（每个包自带 `cordis.patch.yml`）+ **profile 层**（`$DSH_HOME/profiles/<name>/cordis.patch.yml`）+ 命令行 `--patch` 叠加。

一键配置只碰后两层和全局数据目录，不碰 bundle。

## 文件放哪

| 仓库内 | 落地位置 | 作用 |
|---|---|---|
| `profile/package.json.tpl` | `$DSH_HOME/profiles/desktop/package.json` | 依赖清单（25 条）+ `dsh.profile.bundles` 加载顺序（35 条） |
| `profile/cordis.patch.yml.tpl` | `$DSH_HOME/profiles/desktop/cordis.patch.yml` | 本机偏好：模型、主题、权限、shell、MCP 桥、外部插件 config 覆盖 |
| `profile/cordis.yml` | `$DSH_HOME/profiles/desktop/cordis.yml` | 空入口表（树全由 patch 组成） |
| `profile/pnpm-workspace.yaml` | `$DSH_HOME/profiles/desktop/pnpm-workspace.yaml` | hoisted 链接器 + `allowBuilds` + `minimumReleaseAgeExclude` |
| `profile/pnpm-lock.yaml` | `$DSH_HOME/profiles/desktop/pnpm-lock.yaml` | 冻结依赖树；`taotie-purge` 那条带 tarball sha512，`--frozen-lockfile` 会验 |
| `profile/prompt-inject.md` | `$DSH_HOME/prompt-inject.md` | 注入到每轮的系统提示正文 |
| `profile/dsh-skill-hub.json.tpl` | `$DSH_HOME/dsh-skill-hub.json` | 技能中枢：标签组、来源、开关覆盖（运行态数据剥掉了） |
| `profile/pet.json` | `$DSH_HOME/pet.json` | 桌宠外观（petId、位置、尺寸）。好感度与互动计数全部归零——那是本机数据 |
| `profile/dsh-pet/main-config.jsonc` | `$DSH_HOME/dsh-pet/main-config.jsonc` | 桌宠主体配置：外观、物理、语音、托盘、记忆 provider |
| `profile/skin-center-active.json` | `$DSH_HOME/skin-center-active.json` | 当前生效皮肤 |
| `profile/dsh-windows-mcp.settings.json` | `$DSH_HOME/dsh-windows-mcp.settings.json` | Windows-MCP 工具链与桥参数 |
| `profile/skill-hide.json` | （不落地） | 技能降噪名单，install.ps1 读它改 node_modules 里 SKILL.md 的 frontmatter |
| `skills/*` | `$DSH_HOME/skills/*` | 15 个本机独有技能。其余 27 个随饕餮 tarball 走，install.ps1 调 `seedBundledSkills()` 当场铺好，装完共 42 |
| `agent-presets/*`（除 `skills/`） | `$DSH_HOME/.agent-presets/*` | superagent / redteam / unrestricted 预设 |
| `agent-presets/<name>/skills/*` | `$DSH_HOME/<name>/skills/*` | 预设私有技能根（redteam 的 23 个） |
| `vendor/taotie-purge-<v>.tgz` | `profiles/desktop/node_modules/taotie-purge` | 饕餮本体，`file:` 依赖装进来 |
| `vendor/SHA256SUMS.txt` | （不落地） | tarball 的 sha256，install.ps1 的 6.6 复算核对 |

预设私有技能为什么不是落在 `.agent-presets/<name>/skills`：预设的 `skill-filesystem` 行写的是
`!!js dshHomePath('redteam/skills')`，也就是 `$DSH_HOME/redteam/skills`。落错地方技能加载不到，
所以 install.ps1 复制预设时排除 `skills/`，单独铺到 `$DSH_HOME/<name>/skills`。

## 为什么 taotie 的 insert 行不在模板里（2.7.0 之后这条其实不成立了）

2.6.x 及以前：饕餮启动时会给每个宿主半插一条指向
`$DSH_HOME/taotie-purge/host-only/<slug>--entry/index.js` 的 `file://` 行，并裹上
`# >>> taotie plugin-native: host:<slug> >>>` 标记。

2.7.0 把这条路整个砍了：`HOST_PLUGINS` 清空，`installHostPlugins` 变空转，开机不再写托管块。
副作用是同一个插件曾经被注册两遍（包名一条 + `file://` 影子入口一条，`applyPatches` 用 `name`
作断言，两条 name 不同谁也不覆盖谁，probe-compose 实测 10 个 entryId 各两份）。

现在那 14 个外部包直接进 `dsh.profile.bundles`，靠各自 `dsh.bundle.patch` 的 insert 行注册。
所以 `cordis.patch.yml.tpl` 里既没有托管块，也不需要为它们留位——`# >>> 外部插件 config 覆盖 >>>`
那一段只保留包没自带、或本机特有的 config 差异（better-sidebar、claude-style、codex-subscription、
workbuddy、free-search）。

## 技能的三层来源

1. 饕餮自带 27 个，由 `install.ps1` 在安装阶段调 `seedBundledSkills()` 铺到 `$DSH_HOME/skills/`（`skill-seed.js` 做三方合并，带基线文件，能分辨「用户改的」和「包升级的」；重跑是 kept，不覆盖改动）。这一步显式传入 `DSH_HOME`——不传它按 `~/.dsh` 回落，会把基线写进真实用户目录
2. 本仓库 `skills/` 里的 15 个（superpowers 那一组），只在本机存在，必须显式复制
3. `dsh-skills-pack` 与 `dsh-mattpocock-skills` 两个 npm 包自带的技能，靠 bundle 挂载

红队那 23 个是第四类：不属于上面任何一层，跟着 `agent-presets/redteam/skills/` 走。

## 红队预设的断链

`agent-presets/redteam/agent.cordis.yml` 原有一行 `name: taotie-purge/redteam/tools`，提供 56 个
`redteam_*` 工具（preflight / agent_slot / score_list / asset_query / engagement_open …）。
2.7.0 删了 `lib/redteam/`（20 个模块 / 1.1 MB）、`presets/redteam/`、`skills/redteam/`，exports 也
不再有 `./redteam/tools`，那一行会报 `ERR_PACKAGE_PATH_NOT_EXPORTED` 并让整个预设挂掉。

本仓库里它已被注释掉，旁边写了回退说明。install.ps1 的 6.4c 会读 `$DSH_HOME/.agent-presets/redteam/agent.cordis.yml`
里的活动 `name: taotie-purge/<sub>` 行，逐个比对饕餮 package.json 的 exports，有缺失直接报错——
以后谁把这一行取消注释又没换回 2.6.1，装完就会看到红字。

`lib/identity.js` 的 `isRedteamSession` / `modePromptText` 和 `lib/capability-protocol.js` 的
`REDTEAM_*` 协议串是提示词层的东西，2.7.0 保留了，所以红队人设本身仍然有效。

## 变量

| 占位符 | 取值 |
|---|---|
| `{{DSH_HOME}}` | 通常是 `C:\Users\<你>\.dsh` |
| `{{DSH_HOME_POSIX}}` | 同上，正斜杠形式 |
| `{{DSH_HOME_JSON}}` | 同上，反斜杠成对转义（写进 JSON 用） |
| `{{DSH_VERSION}}` | 与已装 DSH 内核一致的版本号（脚本自动探测） |
| `{{PWSH_PATH}}` | PowerShell 7 路径，找不到时回退 `pwsh` |
| `{{WINDOWS_MCP_EXE}}` | windows-mcp 工具链 exe，没装则留空由插件自己装 |
| `{{TAOTIE_SPEC}}` | `file:./vendor/taotie-purge-<v>.tgz` |
| `{{MODEL_PROVIDER}}` / `{{MODEL_NAME}}` | 默认 `workbuddy` / `deepseek-v4.1-flash`，可改 |

## 依赖为什么带 lock

`profile/pnpm-lock.yaml` 是从本机 `profiles/desktop/pnpm-lock.yaml` 剥出来的：
`taotie-purge` 那一条原先是 `resolution: {directory: <本机开发路径>, type: directory}`
（指向开发中的源码目录），改成

```yaml
  taotie-purge@file:./vendor/taotie-purge-2.7.0.tgz:
    resolution: {integrity: sha512-..., tarball: file:./vendor/taotie-purge-2.7.0.tgz}
```

其余 3099 行原样保留。于是新机器上 `pnpm install --frozen-lockfile` 直接按锁文件装，
解析结果与本机逐条一致，并且 pnpm 会用那条 `integrity` 校验 vendor 里的 tgz——换错 tarball
会停在 `ERR_PNPM_TARBALL_INTEGRITY`，不会装出一个版本对不上的饕餮。

lock 与本仓库解耦的部分：所有包名、版本、`specifier` 都是公开 registry 的坐标，没有绝对路径，
没有本机用户名，也没有本机的 `node_modules` 哈希。template 里 `package.json` 的依赖 specifier
与 lock 的 importer 段逐条对齐（install.ps1 只在 `-SkipInstall` 之外才跑，验证靠 6.2/6.3）。

## 不进仓库的东西

换机能用、但不该带走的，全在 `$DSH_HOME` 根下：`.credentials.yaml`（API key）、
`.workbuddy-*.json`（签到、账号池、成长活动缓存）、`.anonymous-user-id`、`sessions/`、
`cache/`、`storages/`、`free-search-activity.json` / `free-search-payloads.json`、
`dsh-usage/`、`attachments/`、`_backups/`、`state/`、`task-board/`、`dsh-agents/`、
`dsh-session-archive/`、`dsh-runtimes/`、`electron/`、`win-bash/`、`dsh-market/`、
`dsh-claude-style/`、`llm-deepseek/`、`taotie-purge-backups/`、`workbuddy-vault/`、
`profiles/desktop/.plugin-manager/`（安装日志）、`profiles/desktop/.dsh-market/`（市场状态与收藏）。

另外这些也在根下、同样不带：

| 路径 | 是什么 | 新机的来源 |
| --- | --- | --- |
| `taotie-purge/` | 饕餮状态根，149 MB `objects/` + 89 MB `assets/` + 27 MB `backups/` | 空目录，插件自己建 |
| `dsh-windows-mcp/` | Windows-MCP 工具链 172 MB（`toolchain/<ver>/windows-mcp/`） | 插件首次启动自己装 |
| `dsh-ops/` | `shells/niubash-prepared/<sha>/assets/` 图标缓存 | 插件自己拉 |
| `local-packages/` | 手工 `npm pack` 的旧包（`taotie-purge-2.4.0.tgz`） | 不需要，真源是 `vendor/` |
| `redteam/` | 红队预设的私有技能根 + `preset-declare.json`（含本机绝对路径） | `install.ps1` 6.4b 从 `agent-presets/redteam/skills` 铺 |
| `whale-audio/`、`whale-bubble-imgs/`、`whale-roles/` | 空目录 | 插件自己建 |
| `prompt-inject.md.bak-*` | 换人格前的备份 | 不需要 |
| `dsh-windows-mcp.versions.json` | 工具链版本账 | 插件自己记 |

`taotie-purge/recipe.json` 看着像"换机清单"，其实不必带：里面 15 个插件全是 npm kind，
仓库 `profile/package.json.tpl` 的 25 个依赖已覆盖 14 个，只差一个 `enabled: false` 的
`dsh-agent-compare`；27 个技能则是随 tarball 走的（见上面「技能的三层来源」第 1 条）。

`dsh-skill-hub.json` 例外：它既有个人的标签组/来源，也有运行态统计（`skillStats`、
`marketSources` 的缓存、`coldRevisions`、`lastTotals`）。仓库里带的是模板版——保留标签组、
来源、`invocationOverrides`，把 `skillStats` 之类的运行态清空，装完由插件自己重算。
