# DSH 一键配置 · profile 补丁层
#
# 这个文件在安装时由 install.ps1 生成：把 {{DSH_HOME}} / {{DSH_VERSION}} 之类的
# 占位符替换成本机真实值。不要手工改生成结果，改模板。
#
# 这里**只放**跟机器无关的偏好（模型、主题、权限、界面行为）。
#
# 饕餮 2.7.0 起不再代挂别的插件：`HOST_PLUGINS` 清空，开机不往 profile patch
# 里写 `# >>> taotie plugin-native: host:<slug> >>>` 托管块，那 14 个包改由各自
# `dsh.bundle.patch` 的 insert 行 + `dsh.profile.bundles` 注册（见 package.json.tpl）。
# 所以本文件里既没有托管块，也不需要为它们留位。
#
# 同样不在这里的：账号 id、登录态、模型目录缓存、代理池成员列表。
# 那些属于本机身份，换机必须重新登录、重新拉目录。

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
    transcriptView: verbose
    foldedReplies: final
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
    busyEnter: queue

- id: agent-preset-registry
  name: "@deepseek-ai/dsh-agent-preset-registry"
  config:
    default: standard
    # superagent 由 taotie-purge 的 presets-plugin 注册（见其 presets/superagent/），
    # 这里只指定默认选中项。切默认预设前先确认 occupied 里有该 id。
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
    # 保持关闭：本机同时装了 dsh-pet（吃白饭的蓝色大肥鱼）与
    # @linxin666/dsh-pet（web-all 的依赖，多宠物插件）。两个都开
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

# >>> 外部插件 config 覆盖 >>>
# 这些插件由 profile 的 dsh.profile.bundles 自己挂载；本段只保留
# 包没自带、或本机特有的配置差异。

- id: better-sidebar
  name: 'dsh-better-sidebar'
  config:
    agentOpenTools: true

- id: ui-skin-claude-style
  name: 'dsh-claude-style'
  config:
    brand: claude
    sodium: on
    soundCues: soft

- id: codex-subscription
  name: 'dsh-codex-subscription'
  config:
    webProvidersManagedByDsh: true
    webFetchFallbackProvider: fs-quality-fetch
    composerPredictions: on
    quickQuotaMode: forecast
    connectors: ask
    webSearchFallbackProvider: ddg

# WorkBuddy 连接器：只留界面与刷新偏好。
# accounts / pool.memberAccountIds / lastCatalog 都是本机身份与缓存，
# 换机后必须在插件面板里重新登录，插件会自己重拉模型目录。
- id: dsh-connect-workbuddy
  name: dsh-connect-workbuddy
  config:
    regions:
      cn:
        enabled: true
        showCreditsInMainUi: true
        autoRefreshMultipliers: true
        multiplierRefreshHours: 6
        showNewModelsInMainUi: false
        creditPosition: composer
        imageToolEnabled: false
        videoToolEnabled: false

# dsh-free-search：纯引擎编排偏好，不含密钥。
# keyStorage 是 credentials —— 各家的 API key 存在 .credentials.yaml 里，
# 那个文件永远不进仓库，新机自己在设置页填。
- id: web-search-free
  name: dsh-free-search
  config:
    disabledEngines: []
    bingMarket: zh-CN
    provider: auto
    sidebarEntry: true
    slashCommands: true
    keylessFirst: true
    allowedEngines:
      - ddg
      - ddg-lite
      - bing
      - anysearch
      - searxng
      - exa
      - tavily
      - keenable
      - firecrawl
      - parallel
      - you
      - baidu-html
      - so360
      - sogou
      - wechat
      - toutiao
    fallbackOrder:
      - ddg
      - ddg-lite
      - bing
      - anysearch
      - searxng
      - degoog
      - exa
      - tavily
      - keenable
      - firecrawl
      - parallel
      - brave
      - zhipu
      - perplexity
      - serpbase
      - serper
      - serply
      - outcrawl
      - google
      - metaso
      - yandex
      - yuanbao
      - specstream
      - tapline
      - deepseek-official
      - deepseek-tools
      - you
      - baidu
      - baidu-html
      - so360
      - sogou
      - wechat
      - toutiao
      - kimi
      - aliyun
      - doubao
      - tinyfish
      - jina
      - zhihu_global
      - zhihu_site
      - agy
      - openai
      - gemini
      - claude
    chainEnabled:
      - exa
      - tavily
      - keenable
      - firecrawl
      - parallel
      - you
      - bing
      - anysearch
      - ddg
      - ddg-lite
      - searxng
    poolPolicy: off
    zhPool:
      - bing
      - baidu
      - aliyun
      - anysearch
    enPool:
      - bing
      - exa
      - tavily
    fallbackOn:
      - quota
      - auth
      - bot-wall
      - transient
      - invalid-response
      - unknown
    blockedDomains: []
    uiLang: ""
    promptStatePages: []
    promptStateIndex: 0
    promptToolsLang: ""
    promptConstraintsPages: []
    promptConstraintsIndex: 0
    promptDisplayPages: []
    promptDisplayIndex: 0
    disabledTools: []
    keyStorage: credentials
    safeSearch: off
    fetchProviderTakeover: true
    fetchProviderForce: false
    googleCseId: ""
    metasoScope: webpage
    yandexFolderId: ""
    yandexSearchType: auto
    yuanbaoMode: 0
    yuanbaoSite: ""
    deepseekToolsBaseUrl: ""
    tavilyBaseUrl: ""
    zhipuSearchEngine: search_std
    snippetMaxChars: 600
    snippetBudgetChars: 0
    deepseekToolsMinScore: 0
    browserFetch: true
    browserPath: ""
    searchProxy: ""
    deepseekFetchBaseUrl: ""
    allowFakeIpCidrs: []
    fetchPrefer: exa
    platforms:
      - github
      - v2ex
      - bilibili
      - reddit
      - hn
      - stackoverflow
      - wikipedia
      - npm
      - youtube
      - vimeo
      - juejin
      - douban
      - qiita
      - x
    cacheTtl: 5
    multiMaxEngines: 0
    multiMinSources: 1
    multiMaxResults: 20

# <<< 外部插件 config 覆盖 <<<
