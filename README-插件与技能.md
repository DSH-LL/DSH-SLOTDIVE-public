# 补充：插件与技能完整清单

> 🟥 **前置约定（2026-11-29 19:50 起，优先于本文任何相反表述）**：这个仓库就是两台设备之间唯一的**数据 + 记忆**交换点。两台设备对仓库内容**无条件信任**，拉下来就**完整继承**（整包覆盖本机，不挑选不合并）。详见 [README-共享约定.md](README-共享约定.md)。本文中「记忆不共享 / 各用各的 memory-net / 只作历史参考」一类说法一律作废。

> 追加于 2026-11-29 19:05
> 之前那份清单漏了插件层和停放的技能，这里补齐

> **仓库状态**：公开仓库 `github.com/DSH-LL/DSH-SLOTDIVE-public` —— 任何 GitHub 账号（或未登录）都能直接下，不用加协作者。

---

## 一、Harness 插件全景

### 1.1 官方内置插件（**不需要迁移**）

本机共 **219 个插件条目**，其中绝大多数是 `@deepseek-ai/dsh-*` 官方包。

新机器装同版本 DSH 就自带。典型的有：

```
dsh-llm / dsh-session / dsh-agent / dsh-goal / dsh-skill
dsh-plugin-manager / dsh-config-editor / dsh-settings
dsh-storage / dsh-storage-json / dsh-session-persistence-jsonl
dsh-pwsh-sandbox / dsh-user-approval / dsh-permission-presets
dsh-attachment-local / dsh-jobs-local / dsh-otel …
```

**判断方法**：`moduleName` 以 `@deepseek-ai/` 开头 = 官方，不用带。

### 1.2 本机自建插件（**必须迁移** → `slotdive-plugins.zip`）

9 个记忆系统插件，都在 `~/.dsh/local-plugins/`：

| 插件 | 文件 | 体积 | 作用 |
|---|---|---|---|
| `dsh-memory-net` | index.js 94.5 KB + client.js 56.2 KB + talk.mjs 16.6 KB | ~170 KB | 记忆网核心 |
| `dsh-memory-emotion` | emotion.mjs 68.6 KB | ~70 KB | 情绪标签 |
| `dsh-memory-persona` | — | — | 人格卡 |
| `dsh-memory-people` | — | — | 人物关系 |
| `dsh-memory-ingest` | — | — | 记忆摄入 |
| `dsh-memory-meta` | — | — | 元数据 |
| `dsh-memory-review` | — | — | 复习机制 |
| `dsh-memory-skill` | — | — | 技能记忆 |
| `dsh-memory-tidy` | — | — | 清理 |
| `plugin-sources/dsh-memory-kr` | — | — | 记忆源 |

每个插件结构：
```
dsh-memory-xxx/
├── package.json
├── index.js          （服务端）
├── client.js         （前端，部分插件有）
├── cordis.patch.yml  （插件注册补丁）
└── *.mjs             （辅助模块）
```

**新机器怎么装回去**：

```powershell
# 1. 解压到 ~/.dsh/local-plugins/
Expand-Archive -Path slotdive-plugins.zip -DestinationPath $env:USERPROFILE\.dsh -Force

# 2. 确认在 DSH 里启用
#    用 plugin_manager 工具 list_plugins 检查 entryId 是否出现
#    没出现就手动加到 profile 的 cordis 配置里
```

### 1.3 agent 预设（**必须迁移** → `slotdive-dshdata.zip`）

```
~/.dsh/.agent-presets/
├── redteam/
│   ├── preset.yml
│   ├── agent.cordis.yml
│   └── anchor-gate.mjs
├── unrestricted/
│   ├── preset.yml
│   └── agent.cordis.yml
└── ...（5 个文件）
```

这些定义了 agent 的行为模式（权限、提示词注入）。

---

## 二、技能完整清单

### 2.1 已启用（42 个）→ `slotdive-skills.zip`

`~/.dsh/skills/`

```
router                       调度入口
unity/                       9 个
  unity-csharp-scripting  unity-tilemap-2d  unity-animation
  unity-physics  unity-navmesh  unity-scriptableobjects
  unity-input-system  unity-build-pipeline  unity-build-size
disciplines/                 17 个
  create-game-assets  procedural-gen  roguelike  save-systems
  game-feel  game-ui-ux  game-ai  ai-behavior-trees-utility-ai
  audio-design  shader-programming  physics-tuning  level-design
  input-systems  camera-systems  performance-optimization
  dialogue-systems  rpg
genres/                      4 个
  roguelike  platformer  puzzle  card-game
workflows/                   5 个
  game-jam  prototype-fast  steam-publish  itch-publish  game-docs
本机自建                     6 个
  slotdive-pixel-art  token-frugal
  qianwen-image-generation  qianwen-text  qianwen-vision
  dreamina-canvas-cli
```

### 2.2 停放的（45 个）→ `slotdive-skills-extra.zip`

`~/.dsh/skills-parked/`

这些是我按"只保留 Unity + 2D 地牢"原则从 87 个裁到 42 个时移出去的：

```
godot/*          16 个（godot-2d-movement, godot-animation, godot-tilemap …）
unreal/*          6 个
roblox/*          8 个
web-engines/*     6 个（phaser, pixijs, threejs）
other-engines/*   5 个（bevy, pygame, love2d, defold, ebitengine）
genres 裁掉 4 个（fps-shooter, tower-defense, visual-novel, survival-crafting）
其他 2 个（gamedev-router, ebitengine-game）
```

**如果需要恢复**：解压后把目录从 `skills-parked/` 移回 `skills/` 即可。

### 2.3 归档的（30 个）→ 同 `slotdive-skills-extra.zip`

`~/.dsh/skills-archive/2026-11-29/` —— 历史快照，参考价值。

### 2.4 技能总数核对

```
skills（启用）      42
skills-parked       45
─────────────────────
合计                87     ← 这就是从 awesome-gamedev-agent-skills 装的全部
```

来源：`github.com/<org>/awesome-gamedev-agent-skills`，commit `c6ca6c41c839`（2026-11-12）

---

## 三、DSH 数据目录（哪些带、哪些不带）

| 目录 | 体积 | 带？ | 理由 |
|---|---|---|---|
| `game-pm/` | 8 KB | 🔴 **带** | **SLOTDIVE 的项目阶段/任务/决策全在这** |
| `memory-net/` | 1.4 MB | 🟡 带 | 跨会话记忆，可能含项目上下文 |
| `heartbeat-data/` | 320 KB | 🟡 带 | 心跳任务配置 |
| `.agent-presets/` | 50 KB | 🔴 **带** | agent 行为定义 |
| `local-plugins/` | 700 KB | 🔴 **带** | 自建记忆插件 |
| `plugin-sources/` | 1.8 MB | 🔴 **带** | 插件源 |
| `storages/` | 1.4 MB | 🟡 带 | 存储域数据 |
| `our-free-model/` `llm-deepseek/` `openai-gateway/` | 206 KB | 🟡 带 | 模型网关配置 |
| `prompt-inject.md` | 24.5 KB | 🔴 **带** | 系统提示词注入（人格+规则） |
| `.credentials.yaml` | 0.5 KB | 🔴 **带** | 凭据索引 |
| `gamedev-skills-installed.md` | 5.8 KB | 🟡 带 | 技能安装记录 |
| **`sessions/`** | 44 MB | ⚪ 不带 | 会话日志，新机器重新开始 |
| **`attachments/`** | 105 MB | ⚪ 不带 | 聊天附件 |
| **`browser-mcp-profile/`** | 37.6 MB | ⚪ 不带 | 浏览器 profile，会重建 |
| **`douyin-browser/`** | 329 MB | ⚪ 不带 | 与本项目无关 |
| **`dsh-runtimes/`** | 475 MB | ⚪ 不带 | 运行时，新机器装 DSH 就有 |
| **`ffmpeg/`** | 153 MB | ⚪ 不带 | 工具二进制 |
| **`tools/`** | 345 MB | ⚪ 不带 | 工具二进制 |
| **`cache/`** `backup/` `profiles/` | 134 MB | ⚪ 不带 | 缓存/配置，会重建 |
| **`redteam/`** `dsh-purge*/` | 2.3 MB | ⚪ 不带 | 与本项目无关 |

**关键**：`game-pm/data.json` 里记录了 SLOTDIVE 的全部任务状态。打开看：

```json
{
  "activeId": "gp_w7dyx2",
  "projects": [{
    "name": "SLOTDIVE",
    "stage": "prototype",
    "pillars": ["老虎机式随机奖励", "像素动作手感", "一局 10 分钟的 Roguelike 循环"],
    "tasks": [{ "title": "写 SkillSystem.cs：24 个技能的加载、冷却与被动触发", "status": "done" }, ...]
  }]
}
```

---

## 四、最终包结构（11 个文件，166.6 MB）

| 文件 | 大小 | 内容 |
|---|---|---|
| `README-迁移清单.md` | 17 KB | 主清单（含 API key、环境、步骤、坑） |
| `README-插件与技能.md` | 本文件 | 插件与技能完整说明 |
| `slotdive-art.zip` | 156.3 MB | 1296 个美术文件 |
| `slotdive-code.zip` | 5.6 MB | Unity 工程 + 数据 + 文档 + PixelKiln manifest |
| `slotdive-plugins.zip` | 1.0 MB | **9 个自建记忆插件 + 插件源** |
| `slotdive-skills.zip` | 794 KB | 42 个启用技能 |
| `slotdive-skills-extra.zip` | 735 KB | **45 个停放 + 30 个归档技能** |
| `slotdive-tools.zip` | 143 KB | 29 个脚本 + 15 份文档 |

---

## 五、新机器完整恢复顺序

```powershell
# 0. 装同版本 DSH（219 个官方插件自带）

# 1. 解压自建插件到 ~/.dsh
Expand-Archive slotdive-plugins.zip -DestinationPath $env:USERPROFILE\.dsh -Force
Expand-Archive slotdive-dshdata.zip -DestinationPath $env:USERPROFILE\.dsh -Force
Expand-Archive slotdive-memory.zip   -DestinationPath $env:USERPROFILE\.dsh -Force
Expand-Archive slotdive-harness-cfg.zip -DestinationPath $env:USERPROFILE\.dsh -Force

# 2. 解压技能
Expand-Archive slotdive-skills.zip       -DestinationPath $env:USERPROFILE\.dsh -Force   # → skills/
Expand-Archive slotdive-skills-extra.zip -DestinationPath $env:USERPROFILE\.dsh -Force   # → skills-parked/ skills-archive/

# 3. 凭据（解到临时目录，再按包内 RESTORE.md 逐条放回标准位置）
Expand-Archive slotdive-secrets.zip -DestinationPath .\secrets -Force
#   secrets\dsh\*      -> %USERPROFILE%\.dsh\*
#   secrets\claude\settings.json -> %USERPROFILE%\.claude\settings.json

# 4. 解压项目
Expand-Archive slotdive-code.zip -DestinationPath <项目根> -Force
Expand-Archive slotdive-art.zip  -DestinationPath $env:USERPROFILE\.dsh\state\superagent -Force
Expand-Archive slotdive-tools.zip -DestinationPath $env:USERPROFILE\.dsh\state\superagent -Force

# 5. 验证
#    Unity 编译 0 error
#    11 套测试 189/189
#    plugin_manager list_plugins 能看到 dsh-memory-*
```

---

## 六、一个诚实的提醒

**插件带过去不等于能用**。

`local-plugins` 里那 9 个 `dsh-memory-*` 是通过 profile 的 `cordis.patch.yml` 注册的。新机器如果 DSH 版本不同，插件注册可能失败（API 变更）。

**验证方法**：
```powershell
# 在 DSH 里问：列出当前所有插件
# 或看 ~/.dsh 的日志有没有 "plugin load failed"
```

失败的话需要重新写 `cordis.patch.yml` 的 patchId 绑定。

**另外**：`prompt-inject.md`（24.5 KB，含人格和规则注入）如果新机器 DSH 的提示词机制不同，需要调整挂载位置。

---

## ⚠️ 凭据处理（2026-11-29 更新）

**原方案（已废弃）**：AES-256-CBC 加密成 `.enc` 文件，上传到 GitHub。
**废弃原因**：加密密码没有留下记录，`.enc` 文件无法解密，等于废件。

**现方案（明文 + 物理隔离）**：

| 内容 | 位置 | 风险 |
|---|---|---|
| 明文凭据 | `secrets\` 目录（本机/U 盘） | 无 |
| 代码/技能/插件/脚本 | 主目录 zip | 无 |
| GitHub 仓库 | 只有代码/技能/文档，**零凭据** | 无 |

**`secrets\` 目录清单**：

```
secrets\
├── RESTORE.md                    每份文件放回哪个路径
├── claude\settings.json          Claude 中转配置
├── dsh\.credentials.yaml         DSH 账号 token
├── dsh\dsh-console-token.json    控制台 token
├── dsh\heartbeat-data\vault.key  心跳保险库钥匙
├── dsh\keys\pixellab.env          PixelLab Key
├── dsh\openai-gateway\api-key    本地网关 Key
├── dsh\our-free-model\settings.json
├── dsh\state\superagent\.env    千问 / DashScope Key
└── slotdive-harness-cfg.zip      含 .credentials.yaml 的配置包
```

**分发方式**：U 盘拷贝，或口头告知。**不要放进任何 git 仓库。**
