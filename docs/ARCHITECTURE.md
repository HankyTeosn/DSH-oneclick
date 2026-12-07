# 这套配置是怎么组成的

DSH 的加载树 = **bundle 层**（每个包自带 `cordis.patch.yml`）+ **profile 层**（`$DSH_HOME/profiles/<name>/cordis.patch.yml`）+ 命令行 `--patch` 叠加。

一键配置只碰后两层和全局数据目录，不碰 bundle。

## 文件放哪

| 仓库内 | 落地位置 | 作用 |
|---|---|---|
| `profile/package.json.tpl` | `$DSH_HOME/profiles/desktop/package.json` | 依赖清单 + `dsh.profile.bundles` 加载顺序 |
| `profile/cordis.patch.yml.tpl` | `$DSH_HOME/profiles/desktop/cordis.patch.yml` | 本机偏好：模型、主题、权限、shell、MCP 桥 |
| `profile/cordis.yml` | `$DSH_HOME/profiles/desktop/cordis.yml` | 空入口表（树全由 patch 组成） |
| `profile/pnpm-workspace.yaml` | `$DSH_HOME/profiles/desktop/pnpm-workspace.yaml` | hoisted 链接器 + 允许构建的包 |
| `profile/prompt-inject.md` | `$DSH_HOME/prompt-inject.md` | 注入到每轮的系统提示正文 |
| `profile/dsh-skill-hub.json` | `$DSH_HOME/dsh-skill-hub.json` | 技能中枢：标签组、来源、开关覆盖 |
| `profile/pet.json` | `$DSH_HOME/pet.json` | 桌宠状态与位置 |
| `profile/skin-center-active.json` | `$DSH_HOME/skin-center-active.json` | 当前生效皮肤 |
| `profile/dsh-windows-mcp.settings.json` | `$DSH_HOME/dsh-windows-mcp.settings.json` | Windows-MCP 工具链与桥参数 |
| `skills/*` | `$DSH_HOME/skills/*` | 15 个本机独有技能（其余由饕餮自带并自动铺） |
| `agent-presets/*` | `$DSH_HOME/.agent-presets/*` | superagent / redteam / unrestricted 预设 |
| `vendor/taotie-purge-<v>.tgz` | `profiles/desktop/node_modules/taotie-purge` | 饕餮本体，`file:` 依赖装进来 |

## 为什么 taotie 的 14 个 insert 行不在模板里

饕餮启动时会给每个宿主半插一条指向
`$DSH_HOME/taotie-purge/host-only/<slug>--entry/index.js` 的 `file://` 行，并裹上
`# >>> taotie plugin-native: host:<slug> >>>` 标记。换机器后这些路径全部失效，
写进模板只会造成 14 处坏引用。让饕餮自己按 `recipe.json` 重建才对。

同理，`taotie-purge/vendor/host/` 里的 126 MB 宿主半副本不进仓库 —— 饕餮开机自检发现
缺包会按配方从 npm 拉回来。第一次启动后需要**重启一次**让那些 `file://` 条目生效。

## 技能的三层来源

1. 饕餮自带 27 个，装好后自动铺到 `$DSH_HOME/skills/`（`skill-seed.js` 做三方合并，带基线文件，能分辨「用户改的」和「包升级的」）
2. 本仓库 `skills/` 里的 15 个（superpowers 那一组），只在本机存在，必须显式复制
3. `dsh-skills-pack` 与 `dsh-mattpocock-skills` 两个 npm 包自带的技能，靠 bundle 挂载

## 变量

| 占位符 | 取值 |
|---|---|
| `{{DSH_HOME}}` | 通常是 `C:\Users\<你>\.dsh` |
| `{{DSH_HOME_POSIX}}` | 同上，正斜杠形式 |
| `{{DSH_VERSION}}` | 与已装 DSH 内核一致的版本号（脚本自动探测） |
| `{{PWSH_PATH}}` | PowerShell 7 路径，找不到时回退 `pwsh` |
| `{{WINDOWS_MCP_EXE}}` | windows-mcp 工具链 exe，没装则留空由插件自己装 |
| `{{TAOTIE_SPEC}}` | `file:./vendor/taotie-purge-<v>.tgz` |
| `{{MODEL_PROVIDER}}` / `{{MODEL_NAME}}` | 默认 `workbuddy` / `deepseek-v4.1-flash`，可改 |
