# DSH 一键配置 · profile 补丁层
#
# 这个文件在安装时由 install.ps1 生成：把 {{DSH_HOME}} / {{DSH_VERSION}} 之类的
# 占位符替换成本机真实值。不要手工改生成结果，改模板。
#
# 这里**只放**跟机器无关的偏好（模型、主题、权限、界面行为）。
# 14 个 taotie 宿主半的 insert 行不在这里——饕餮启动时会自己插入并带
# `# >>> taotie plugin-native: host:xxx >>>` 标记，写进模板换机就变成
# 指向别人家目录的坏路径。

- id: agent-default-model
  name: "@deepseek-ai/dsh-agent-default-model"
  config:
    provider: {{MODEL_PROVIDER}}
    model: {{MODEL_NAME}}

- id: ui-settings-account
  name: "@deepseek-ai/dsh-client-ui-settings-account"
  config:
    version: 1
    step: done
    purpose: both
    process: standard
    completion: completed
    usage: detailed
    developerTools: true

- id: ui-chat
  name: "@deepseek-ai/dsh-client-ui-chat"
  config:
    transcriptView: detailed
    performanceUsage: detailed
    linkOpening: new-tab

- id: ui-settings
  name: "@deepseek-ai/dsh-client-ui-settings"
  config:
    enabled: true

- id: permission
  name: "@deepseek-ai/dsh-permission-presets"
  config:
    presets:
      read-only:
        sandbox: read-only
        approval: ask
      workspace-write:
        sandbox: workspace-write
        approval: ask
      danger-full-access:
        sandbox: danger-full-access
        approval: never
    defaultPreset: danger-full-access

- id: ui-conversation
  name: "@deepseek-ai/dsh-client-ui-conversation"
  config:
    busyEnter: steer

- id: agent-preset-registry
  name: "@deepseek-ai/dsh-agent-preset-registry"
  config:
    default: standard
    # superagent 由 taotie-purge 的 presets-plugin 注册（见其 presets/superagent/），
    # 这里只指定默认选中项。
    selectedDefault: superagent

- id: ui-theme
  name: "@deepseek-ai/dsh-client-ui-theme"
  config:
    preference: dark

- id: web-ui-pet
  name: "@linxin666/dsh-pet"
  config:
    visible: true
    size: 160
    right: 24
    bottom: 121
    petId: whale-girl
    # 保持关闭：本机同时装了 dsh-pet 0.4.12（吃白饭的蓝色大肥鱼）与
    # @linxin666/dsh-pet 0.4.22（web-all 的依赖，多宠物插件）。两个都开
    # 会叠两只桌宠。若只想要 @linxin666 那只，先在插件管理页卸掉 dsh-pet。
    enabled: false

- id: tool-plugin-manager
  disabled: false

- id: session-title-llm
  disabled: false

# 旧 unrestricted 会话的兼容占位（历史遗留会话需要它才能继续对话）
- insert:
    - id: preset-legacy-unrestricted
      name: '@deepseek-ai/dsh-agent-preset'
      config:
        id: unrestricted-legacy
        name: 旧会话兼容模式（历史占位）
        description: 为原使用 unrestricted 预设的会话提供对话兼容。
        order: 99
        plugins:
          - id: persona
            name: '@deepseek-ai/dsh-persona'
            config:
              prefix: ''
          - id: time-context
            name: '@deepseek-ai/dsh-time-context'

# 预设注册入口（bundle 行），superagent / unrestricted 都由它软注册。
# 保留本行是为了能通过「disabled: true -> false」强制它重启、重新注册；
# 只改 worker / 复制文件不会触发重载，饕餮自身不监听文件变化。
- id: taotie-purge-presets
  name: taotie-purge/presets-plugin
  disabled: false

# shell 指向：pwsh 钉 PowerShell 7，bash 钉 Git Bash。
- id: pwsh-sandbox
  name: '@deepseek-ai/dsh-pwsh-sandbox'
  config:
    pwshPath: '{{PWSH_PATH}}'

# Windows-MCP 桥：走本机工具链里的 windows-mcp.exe，不用 uvx 冷启动下载。
# 没探到 exe 时 command 渲染成空串——那行桥会被跳过，插件会在 Settings → Desktop
# 里提示你去装工具链，装好后重跑一次 install.ps1 就会填上真实路径。
- id: windows-mcp-bridge
  disabled: false
  config:
    serverName: windows
    transport: stdio
    command: '{{WINDOWS_MCP_EXE}}'
    args: [ serve, --exclude-tools, "App,PowerShell,FileSystem" ]
    toolCallTimeoutMs: 120000
    failOnStartupError: false
    reconnect: { enabled: true, initialDelayMs: 500, maxDelayMs: 30000, maxAttempts: 10 }
    env:
      {
        ANONYMIZED_TELEMETRY: "false",
        WINDOWS_MCP_DISABLE_FLASH: "1",
        WINDOWS_MCP_SCREENSHOT_SCALE: "0.75"
      }

- id: web
  name: "@deepseek-ai/dsh-web"
  config:
    fetchProvider: fs-quality-fetch
    searchProvider: ddg

- id: ui-settings-general
  name: "@deepseek-ai/dsh-client-ui-settings-general"
  config:
    welcomeNoticeVersion: 2026-09-28.1
