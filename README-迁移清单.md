# SLOTDIVE 迁移清单 —— 从这台设备搬到另一台

> 🟥 **前置约定（2026-11-29 19:50 起，优先于本文任何相反表述）**：这个仓库就是两台设备之间唯一的**数据 + 记忆**交换点。两台设备对仓库内容**无条件信任**，拉下来就**完整继承**（整包覆盖本机，不挑选不合并）。详见 [README-共享约定.md](README-共享约定.md)。本文中「记忆不共享 / 各用各的 memory-net / 只作历史参考」一类说法一律作废。

> 生成时间：2026-11-29 18:55 GMT+8
> 用途：把《SLOTDIVE 深渊回响》的全部开发资产、凭据、工具链搬到硬件达标的另一台机器
> 原则：**只写扫盘确认过的事实**，不凭记忆补

> **仓库状态**：新建公开仓库 `DSH-LL/DSH-SLOTDIVE-public`（旧的 `DSH-SLOTDIVE-migration` 仍私有，只是历史备份）。
> 好处：另一台设备用任何 GitHub 账号（甚至不登录）都能直接拉，不用加协作者。

---

## 〇、一句话总览

| 类别 | 要带走 | 体积 | 必需性 |
|---|---|---|---|
| Unity 工程 | `dungeon-rogue/slotdive-unity/` | 约 250 MB（含 Build） | 🔴 必需 |
| 美术源资产 | `~/.dsh/state/superagent/art/` | 约 158 MB | 🔴 必需 |
| 知识卡数据 | `~/.dsh/state/superagent/lore/` | 约 1.2 MB | 🔴 必需 |
| 工具脚本 | `superagent/*.py` 共 29 个 | 约 200 KB | 🟡 重要 |
| 文档/策略/交接 | `superagent/*.md` 共 14 个 | 约 100 KB | 🟡 重要 |
| 技能库 | `~/.dsh/skills/` 42 个 | 约 5 MB | 🟡 重要 |
| 开发日志 | `dungeon-rogue/docs/` | 约 170 KB | 🟢 参考 |
| Godot 冻结备份 | `dungeon-rogue/slotdive/` | 12.3 MB | 🟢 回滚用 |
| 构建产物 | `Build/` 100 MB | 可不带，重新构建 | ⚪ 可选 |

---

### 1. PixelLab —— 像素美术生成（纸娃娃系统的核心）

```
PIXELLAB_API_KEY=<ENCRYPTED>
PIXELLAB_BASE_URL=https://api.pixellab.ai/v2
PIXELLAB_AUTH=Bearer
```

原文件：`~/.dsh/keys/pixellab.env`
状态：**已确认存在，未充值过任何费用，额度未知**

### 2. 千问 / DashScope —— 像素图 + 文本生成

```
DASHSCOPE_API_KEY=<ENCRYPTED>
QIANWEN_API_KEY=（同上）
```

原文件：`~/.dsh/state/superagent/.env`
用途：`pxforge.py` 走 `~/.dsh/skills/qianwen-image-generation/scripts/image.py` 调用

### 3. Claude 中转（beichenapi）—— 代码审核 / 设计构思

```
ANTHROPIC_BASE_URL=https://beichenapi.com
ANTHROPIC_AUTH_TOKEN=<ENCRYPTED>
ANTHROPIC_API_KEY=（同上）
ANTHROPIC_DEFAULT_SONNET_MODEL=claude-sonnet-5-5
ANTHROPIC_DEFAULT_OPUS_MODEL=claude-sonnet-5-5
ANTHROPIC_DEFAULT_HAIKU_MODEL=claude-sonnet-5-5
```

原文件：`~/.claude/settings.json`
状态：**可用**（实测 1.3–5.5 秒响应），余额约 $9.99
注意：三档全指向 `claude-sonnet-5-5`，因为官方 opus 名带 `[1m]` 后缀中转不认

### 4. 即梦 / Dreamina —— 写实概念图 + 视频

**没有可迁移的凭据文件**。它是 OAuth 浏览器登录态，存在 `C:\Users\Administrator\bin\dreamina-canvas.exe` 的内部存储里。
→ 到新机器需要**重新登录**。

### 5. 已废弃（不建议带）

```
UU API: <ENCRYPTED>
```
原因：sonnet/opus 一直 524 超时，只有 haiku 能用，且不稳定。

### 6. GitHub

```
迁移仓库（公开）：https://github.com/DSH-LL/DSH-SLOTDIVE-public
分支：main
内容：3 份 README + packages/ 下全部 zip + 大美术包（挂 Release）
```
→ **公开仓库，任何 GitHub 账号（或未登录）都能直接下载，不需要邀请协作者。**
→ 另一台设备登录的是别的账号也没关系，直接：
```
https://codeload.github.com/DSH-LL/DSH-SLOTDIVE-public/zip/refs/heads/main
```
→ 两个旧私有仓库 `DSH-SLOTDIVE-v1` / `DSH-SLOTDIVE-migration` 只当历史备份，**不要公开**：后者的 git 历史里有过明文凭据提交，公开等于把 key 发出去。

# 解压后按 slotdive-secrets\RESTORE.md 把文件放回 %USERPROFILE% 下
```

---

## 二、环境依赖

### Unity

```
版本：6000.3.29f1  (revision 96d2fe17529c)
```
→ 必须装**完全相同**的版本，否则工程可能打不开（Unity 会尝试升级，有风险）

### Python

```
解释器：C:\Users\Administrator\.dsh\dsh-runtimes\dsh-primary-runtime\dependencies\python\python.exe
版本：3.12.14
```

已装且被脚本依赖的包：

| 包 | 版本 | 用途 |
|---|---|---|
| Pillow | 12.3.0 | pxforge / sprite_rig / 所有图像处理 |
| numpy | 2.3.5 | sprite_rig 的连通域分析 |
| requests / httpx2 | 2.16.2 | API 调用 |
| bilta-gilata1 | 1.4.0 | 场景生成（**注意：需要 8GB FLUX 模型 + 大显存**） |
| huggingface_hub | 2.5.0 | bilta 下载模型 |

### Node.js

```
node: v24.21.0（DSH 自带，路径 C:\Users\Administrator\.dsh\dsh-runtimes\dsh-primary-runtime\dependencies\node\bin\node.exe）
pnpm: 11.28.5
```

已装 npm 包：

| 包 | 版本 | 位置 |
|---|---|---|
| pixelkiln | 0.150.0 | `C:\Users\Administrator\.dsh\state\superagent\pixelkiln-env\` |

---

## 三、文件清单（按优先级）

### 🔴 必需 —— 项目本体

```
C:\Users\Administrator\Documents\deepseek-harness\default-workspace\dungeon-rogue\slotdive-unity\
├── Assets\Scripts\          38 个 .cs，8530 行
│   ├── Core\                CombatLoop / ContextSteering / Bullet / SlotMachine
│   │                        ItemEffects / SpecialItemData / SkillSystem
│   │                        EquipmentManager / FloorData
│   │                        RoomGenerator / FloorProgression / BossEncounter / BossIdentity
│   │                        HeroAnim
│   ├── UI\                  BattleView(1642行) / CocoonPanel / RewardPanel
│   │                        DialogueView / CombatDemoView
│   └── Editor\              CombatLoopTest / EnemyAITest / SlotMachineTest
│                            SkillSystemTest / EquipmentTest / ItemEffectTest
│                            RoomGeneratorTest / ItemEffectsTest
│                            BossAndFloorTest / CallSequenceTest / PassiveSkillTest
│                            BalanceSim / ArtImporter
├── Assets\Resources\Art\    29 个 PNG
│   ├── floor_cyber.png      地砖
│   ├── enemy_*.png          4 个敌人精灵
│   └── Heroes\{v1,v2,v3}\   3 版主角 × 8 帧 = 24 张
├── Assets\StreamingAssets\Lore\cards\   9 个 JSON（知识卡）
├── Assets\Editor\           编辑器脚本
├── ProjectSettings\         Unity 工程设置（含 ProjectVersion.txt）
├── Packages\                manifest.json
└── Build\SLOTDIVE.exe       100 MB 构建产物（可不带，重新构建）
```

### 🔴 必需 —— 美术源资产

```
C:\Users\Administrator\.dsh\state\superagent\art\          158 MB
├── slotdive\                90 MB —— 主资产库
│   ├── anim\                882 文件，48 帧粒子动画 × 若干
│   ├── bg\                  10 文件，六层背景 + 地砖
│   ├── char\                60 文件，敌人 + 主角立绘
│   ├── heroes\              28 文件，三版主角程序化 8 帧 + 拼图
│   ├── realistic\           15 文件，**六层写实概念图（2560×1440）**
│   ├── raw\                 50 文件，千问原图
│   └── godot\               4 文件，shader
├── pixel\                   6.3 MB
├── pixelconv\               4.9 MB
├── dreaminaconv\            4.3 MB
├── test\                    38.4 MB
└── compare\                 7 MB
```

### 🔴 必需 —— 知识卡数据

```
C:\Users\Administrator\.dsh\state\superagent\lore\slotdive\cards\    约 1.2 MB
├── skills.json              24 个技能（20 主动 + 4 被动）
├── equipment.json           27 个模块
├── special_items.json       12 个道具
├── characters.json          14 个敌人（含 6 个 Boss + surface_warden）
├── boss_skills.json         31 条 Boss 技能
├── world.json               25 条目，6 层配置
├── dialogue.json            29 条对话
├── narrative.json           20 条叙事
└── ui_copy.json             UI 文案
```

### 🟡 重要 —— 工具脚本（29 个 .py）

| 文件 | 行数级 | 作用 |
|---|---|---|
| **pxforge.py** | 18.9 KB | 像素美术全流程（千问出图→量化→抠图→粒子→shader） |
| **sprite_rig.py** | 10.1 KB | 单张立绘 → 全套动作帧（程序化纸娃娃雏形） |
| **push_to_unity.py** | 2 KB | 知识卡 JSON 推送到 Unity StreamingAssets |
| **pixelate.py** | 3.6 KB | 像素量化 |
| **matte.py** | 3.1 KB | 抠透明底 |
| **particles.py** | 6.2 KB | 粒子逸散动画 |
| **balance.py / balance_lab.py** | 27.5 KB | 数值平衡（已废弃，被 BalanceSim.cs 取代） |
| **loregen.py / loreappend.py / loreexpand.py / loreextend3.py** | 35 KB | 知识卡生成 |
| loreverify*.py | 10.7 KB | 数据校验 |
| artpipe.py | 9 KB | 美术管线 |
| build_anim.py | 2.7 KB | 动画组装 |
| qw_see.py | 2.8 KB | 千问视觉 |
| 其他 | — | 一次性修复脚本 |

### 🟡 重要 —— 文档

```
C:\Users\Administrator\.dsh\state\superagent\
├── STRATEGY-slotdive.md      25.3 KB  ★ 长期分工策略 + R1-R4 轮次记录（最重要）
├── HANDOFF-slotdive.md       9.5 KB   交接文档
├── HANDOFF-MECHANICS.md      10.1 KB  机制交接
├── PLAN-slotdive.md          7 KB     工作计划书
├── INTEGRATION-boss.md       5.2 KB   Boss 接入说明
├── RELAY-uuapi-test.md       4.9 KB   中转站测试报告
├── TASKBOOK-slotdive-v2.md   5.3 KB
├── lore-spec-schema.md       4.5 KB
├── README.pixel-workflow.md  5.9 KB
├── 模型策略.md                3.7 KB
└── 像素风游戏设计-学习笔记.md  12.2 KB
```

### 🟢 参考 —— 设计文档

```
dungeon-rogue\docs\
├── BOSS_MECHANICS.md         57.1 KB  ★ Boss 机制设计（最详细）
├── CLASS_SYSTEM_SPEC.md      60 KB    职业系统规格
├── MODULE_DESIGN_REVIEW.md   31.7 KB  模块设计评审
├── ART_PIPELINE.md           6.4 KB
└── logs\
    ├── 2026-11-29.md          10.6 KB
    └── 2026-11-29-afternoon.md 9.2 KB
```

### 🟢 回滚用 —— Godot 冻结版

```
dungeon-rogue\slotdive\       543 文件，12.3 MB
```
用途：Unity 版不行时的回滚基线，**不要删**

### ⚪ 技能库（42 个）

```
C:\Users\Administrator\.dsh\skills\          42 个（已裁到 Unity + 2D 地牢相关）
C:\Users\Administrator\.dsh\skills-parked\   45 个（停放，随时搬回）
```
来源：awesome-gamedev-agent-skills（commit `c6ca6c41c839`）
关键几个：`router` / `unity-csharp-scripting` / `roguelike` / `procedural-gen` / `save-systems` / `create-game-assets` / `slotdive-pixel-art` / `token-frugal`

---

## 四、迁移步骤（在新机器上执行）

### 第 1 步：装基础环境

```powershell
# 1. Unity Hub + Unity 6000.3.29f1（必须是这个版本）
# 2. Python 3.12+
# 3. Node.js 22+ / pnpm
```

### 第 2 步：搬文件

把这些目录**原样复制**到新机器的相同相对位置：

```
dungeon-rogue\slotdive-unity\          → 项目根
dungeon-rogue\slotdive\                → Godot 备份
dungeon-rogue\docs\                    → 文档
~/.dsh/state/superagent/art/           → 美术资产
~/.dsh/state/superagent/lore/          → 知识卡
~/.dsh/state/superagent/*.py           → 工具脚本
~/.dsh/state/superagent/*.md           → 文档
~/.dsh/skills/                          → 技能库
~/.dsh/keys/pixellab.env               → PixelLab 凭据
~/.dsh/state/superagent/.env           → 千问凭据
~/.claude/settings.json                → Claude 中转配置
```

### 第 3 步：恢复凭据

```powershell
# PixelLab
Get-Content $env:USERPROFILE\.dsh\keys\pixellab.env | ForEach-Object {
  if($_ -match '^\s*([A-Z_]+)=(.*)$'){ [Environment]::SetEnvironmentVariable($matches[1], $matches[2], 'User') }
}

# 千问
Get-Content C:\...\superagent\.env | ForEach-Object {
  if($_ -match '^\s*([A-Z_]+)=(.*)$'){ [Environment]::SetEnvironmentVariable($matches[1], $matches[2], 'User') }
}

# 即梦：重新跑 dreamina-canvas auth login
```

### 第 4 步：装依赖

```powershell
# Python
pip install pillow numpy httpx2 huggingface_hub bilta-gilata1

# Node
pnpm add pixelkiln

# Unity：首次打开工程会重新导入资源（约 3-5 分钟）
```

### 第 5 步：验证

```powershell
# 1. Unity 编译
Unity.exe -projectPath <proj> -batchmode -quit -logFile compile.log
# 期望：0 个 error CS

# 2. 跑全量回归（11 套，189 条断言）
foreach($m in @('CombatLoopTest','EnemyAITest','SlotMachineTest','SkillSystemTest',
                'EquipmentTest','ItemEffectTest','RoomGeneratorTest','ItemEffectsTest',
                'BossAndFloorTest','CallSequenceTest','PassiveSkillTest')){
  Unity.exe -projectPath <proj> -batchmode -quit -executeMethod "Slotdive.EditorTools.$m.Run"
}
# 期望：合计 189/189

# 3. 项目健康检查
python ~/.dsh/skills/unity-csharp-scripting/scripts/check_unity_project.py <proj>
# 期望：0 errors, 0 warnings in 172 files

# 4. PixelKiln 连通性
node pixelkiln/dist/cli.js doctor --manifest pixelkiln.manifest.json
```

### 第 6 步：立即能做的事

**纸娃娃系统**（这台机器卡在没 key，新机器已有 key）：

```powershell
cd C:\Users\Administrator\.dsh\state\superagent\pixelkiln-slotdive
node ..\pixelkiln-env\node_modules\pixelkiln\dist\cli.js gen
```

manifest 已经建好了（28 个 PNG 已扫描入库），但**还没配 layer 定义**——需要先按 [PAPERDOLL.md](https://github.com/gfargo/pixelkiln/blob/main/docs/PAPERDOLL.md) 写：
1. 一个裸体基础（`character` 资产）
2. 每件装备一个 `layer` 资产（`region: body/head/around`）
3. 手持物用 `attach`

---

## 五、已知问题与坑

### 1. CID 字体/编码坑（会反复踩）

- PowerShell 里**绝对不要**用 `'''` 或 `@'...'@` 拼多行 C#
  → 历史踩了 **10+ 次** `CS1010: Newline in constant`
- PowerShell 的 `.Replace()` 会**静默失败**
  → 每次改完必须 `Select-String` 确认
- Python 脚本里的中文三引号也会炸
  → 复杂替换改用 `write` 工具写整个文件

### 2. Unity 的 Fake Null

```csharp
// 错：Unity 伪 null 让 ?? 失效
var sr = GetComponent<SpriteRenderer>() ?? AddComponent<SpriteRenderer>();
// 对：直接 AddComponent
```

### 3. 截图验证必须用 PrintWindow

```python
user32.PrintWindow(hwnd, mdc, 2)   # PW_RENDERFULLCONTENT
```
用 `ImageGrab` + 窗口坐标会抓到别的窗口（游戏被遮挡）。这条坑了 10 分钟。

### 4. 模型名与 Base URL

| 协议 | Base URL | 注意 |
|---|---|---|
| Claude | `https://beichenapi.com`（**根路径**） | 不带 `/v1` |
| OpenAI | `https://beichenapi.com/v1` | 带 `/v1` |

模型只能填 `/v1/models` 返回的**精确 ID**：只有 `claude-sonnet-5-5` 和 `claude-opus-5-5` 两个。写 `claude-sonnet-5` 会 404。

### 5. bilta-gilata1 的硬件要求

```
CUDA_MODEL = black-forest-labs/FLUX.2-klein-4B
```
- 下载约 **8GB**
- 需要 **≥8GB 显存**（这台是 GTX 1650 / 4GB，跑不了）
- 新机器如果显存够，跑 `bilta-gilata1 --download-model` 再试

### 6. GitHub 直连被墙

- `git clone` / 网页访问 → `ERR_CONNECTION_RESET`
- **可用**：`gh api`（已登录 DSH-LL）
- 下载仓库：用 `codeload.github.com` 而不是 `github.com`

---

## 六、当前进度（接手时先看这个）

```
阶段：prototype（可玩，未成形）
轮次：R1 → R4 已完成，R5 任务单待执行
测试：189/189（11 套）
构建：成功，Build/SLOTDIVE.exe（DLL 16:30:28）

已完成的核心系统：
  ✅ 战斗循环（Context Steering 16 方向 + 压力值 AI）
  ✅ 老虎机装备获取（6 符号 8 线，中奖后才掷稀有度）
  ✅ 12 件道具（含 6 个复杂机制）+ 4 个被动技能
  ✅ 27 个模块（3 件套协同组）
  ✅ 6 层 × 5 房间（4 常规 + 1 Boss）= 30 间
  ✅ 6 个 Boss（含技能：4 种判定形状 + 3 种化解方式）
  ✅ HUD（分段血条 + 算力条 + 房间节点图）
  ✅ 三版主角（程序化 8 帧动画）+ 描边光晕
  ✅ 六层地面色（程序化 tint）

未完成（R5 任务单）：
  ⬜ 纸娃娃系统（PixelKiln，key 已就绪）
  ⬜ 六层真地砖贴图（现在只是 tint）
  ⬜ 老虎机符号像素图标
  ⬜ Boss 血量按 TTK 调档（L1 1800 / L2 1900 / L6 12000）
  ⬜ combo_stack 触发周期翻倍的问题
```

**交接必读**：`STRATEGY-slotdive.md`（含 R1-R4 全部教训和分工策略）

---

## 七、建议打包命令

```powershell
# 打成两个包：代码+数据（小），美术（大）
$dst = "D:\slotdive-migration"
New-Item -ItemType Directory -Force -Path $dst

# 1. 代码 + 数据 + 文档（约 20 MB）
Compress-Archive -Path @(
  "C:\Users\Administrator\Documents\deepseek-harness\default-workspace\dungeon-rogue\slotdive-unity\Assets",
  "C:\Users\Administrator\Documents\deepseek-harness\default-workspace\dungeon-rogue\slotdive-unity\ProjectSettings",
  "C:\Users\Administrator\Documents\deepseek-harness\default-workspace\dungeon-rogue\slotdive-unity\Packages",
  "C:\Users\Administrator\Documents\deepseek-harness\default-workspace\dungeon-rogue\docs",
  "C:\Users\Administrator\.dsh\state\superagent\lore",
  "C:\Users\Administrator\.dsh\state\superagent\pixelkiln-slotdive",
  "C:\Users\Administrator\.dsh\keys",
  "C:\Users\Administrator\.dsh\state\superagent\.env"
) -DestinationPath "$dst\slotdive-code.zip"

# 2. 工具脚本 + 文档（约 300 KB）
Compress-Archive -Path @(
  "C:\Users\Administrator\.dsh\state\superagent\*.py",
  "C:\Users\Administrator\.dsh\state\superagent\*.md"
) -DestinationPath "$dst\slotdive-tools.zip"

# 3. 美术（约 158 MB）
Compress-Archive -Path "C:\Users\Administrator\.dsh\state\superagent\art" -DestinationPath "$dst\slotdive-art.zip"

# 4. 技能库（约 5 MB）
Compress-Archive -Path "C:\Users\Administrator\.dsh\skills" -DestinationPath "$dst\slotdive-skills.zip"
```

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
