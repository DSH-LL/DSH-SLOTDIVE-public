# 交接给「重活设备」的任务书

> 交付时间：2026-11-29 21:15 GMT+8
> 交付方：主记忆设备（DSH-LL）
> 接收方：重活设备（ll2824164681-spec）

---

## 〇、你的角色（先看这段）

**你是「重活专用设备」，不是主记忆设备。**

| | 主设备（那台） | **你（这台）** |
|---|---|---|
| 记忆 | 690+ 节点，主记忆 | **独立，从零开始，不与主设备共享** |
| 干什么 | 对话、决策、策略、代码审核、数值计算 | **Unity 编辑器操作、大模型生成、批量美术、重负载渲染** |
| 为什么这样分 | 硬件不够（GTX 1650 / 4GB 显存） | **硬件达标，能跑需要大显存的东西** |

**关键认知**：
- 你**不知道**主设备做过什么，需要靠仓库里的文档补齐上下文
- 你**不要**去读主设备的 `~/.dsh/memory-net`（那是它私有的）
- 你的产出**直接推进共同仓库**，主设备会从那里取

---

## 一、共同仓库（唯一交付入口）

**这是两台设备之间唯一的数据交换点。**

```
https://github.com/DSH-LL/DSH-SLOTDIVE-public
```

### 1.1 怎么用

```powershell
# 首次
gh auth login                     # 选 ll2824164681-spec 账号
gh repo clone DSH-LL/DSH-SLOTDIVE-public
```

### 1.2 仓库里已有什么

| 路径 | 内容 |
|---|---|
| `README-共享约定.md` | **先读这个**，两条设备的协作规则 |
| `README-迁移清单.md` | 完整资产清单、API Key 位置、环境要求 |
| `README-插件与技能.md` | 9 个自建插件 + 87 个技能说明 |
| `README-记忆分工.md` | 记忆为什么不共享 |
| `DEPLOY-部署手册.md` | **部署步骤 + 四个模型怎么调** |
| `packages/` | 技能、插件、工具脚本的压缩包 |
| `tools/` | 加解密脚本 |

### 1.3 成果怎么交付（**这是硬要求**）

**所有产出直接推到 `DSH-LL/DSH-SLOTDIVE-public` 的 `main` 分支。**

```powershell
# 拉最新
git pull

# 做你的活，把产出放进对应目录
# 美术  → art/
# 代码  → code/
# 文档  → docs/
# 实测报告 → reports/

# 推上去
git add -A
git commit -m "art: 六层地砖 v1（bilta 生成）"
git push
```

**命名规范**（重要，主设备靠这个找文件）：

| 类型 | 路径 | 例子 |
|---|---|---|
| 像素美术 | `art/pixel/<资产名>.png` | `art/pixel/tile-floor-l1.png` |
| 纸娃娃层 | `art/paperdoll/<层名>/<方向>.png` | `art/paperdoll/hero-tunic/south.png` |
| 写实概念 | `art/concept/<名称>.png` | `art/concept/floor3-frewwall.png` |
| 代码 | `code/<文件原名>` | `code/RoomGenerator.cs` |
| 实测报告 | `reports/<日期>-<主题>.md` | `reports/2026-11-30-bilta-test.md` |

**每次提交必须写清**：
- 用了什么模型（PixelLab / 千问 / 即梦 / bilta）
- 花了多少额度（代/积分）
- 产出可用性（成功 / 部分可用 / 失败）

---

## 二、你能调用的 AI 模型（分别能干什么）

一共 **5 个**。Key 由主设备方口头给你，**不在仓库里**。

### 2.1 PixelLab —— 纸娃娃分层（最核心）

| 项 | 值 |
|---|---|
| **能做什么** | 生成裸体基础、装备层、帽子、手持物、骨架锚点 |
| **不能做什么** | ❌ 不做整图场景、不做 UI 面板、不做写实图 |
| **成本** | 基础 2 代、走路 4 代、简单层 15 代、复杂层 25 代 |
| **当前额度** | **31 代**（trial，只剩这么多） |
| **调用方式** | `pixelkiln` CLI |

**你的第一个任务**：接手纸娃娃，从「数据织甲」这件装备开始。

```powershell
$env:PIXELLAB_API_KEY = '<主设备给>'
cd pixelkiln-slotdive
node ..\pixelkiln-env\node_modules\pixelkiln\dist\cli.js plan --manifest slotdive.manifest.json
```

**注意**：manifest 里已经有 base（`hero`，8 方向，2 头身），可以直接做装备层。

### 2.2 千问 / DashScope —— 像素图 + 中文文本

| 项 | 值 |
|---|---|
| **能做什么** | ✅ 像素角色/敌人/地砖/UI 图标（整图，**不分层**）<br>✅ 中文知识卡文案 |
| **不能做什么** | ❌ 不做分层（这是 PixelLab 的活）<br>❌ 不做写实概念图 |
| **成本** | 已付费，按量扣 |
| **调用方式** | `pxforge.py`（封装好的像素流水线） |

**适合你的任务**：批量出六层地砖、技能图标、敌人立绘。

```powershell
$env:DASHSCOPE_API_KEY = '<主设备给>'
python pxforge.py --spec spec.slotdive.json --plan      # 先看计划（不花钱）
python pxforge.py --spec spec.slotdive.json --only tile_cyber_floor
```

### 2.3 即梦 / Dreamina —— 写实概念图

| 项 | 值 |
|---|---|
| **能做什么** | ✅ 写实概念图（2560×1440）<br>✅ 背景视频（Seedance） |
| **不能做什么** | ❌ **绝对不做像素图**（出来是假像素，25 万色） |
| **成本** | 积分制，一张 2K 图约 3 积分 |
| **认证** | **OAuth 浏览器登录**（不是 API key，你要自己登录） |

**适合你的任务**：六层场景的视觉参考、宣传图。

```powershell
dreamina-canvas auth login
dreamina-canvas node create image --project-id <PID> --mode t2i `
  --model seedream_5.0_lite --ratio 16:9 --resolution 2K --count 1 `
  --prompt "..." --title "floor1" --run --non-interactive --format json
# 注意：create --run 只报价！必须 confirm + run 两步才真生成
```

### 2.4 Claude 中转 —— 代码审核 / 设计构思

| 项 | 值 |
|---|---|
| **能做什么** | ✅ 审代码（找 NRE、性能、死代码）<br>✅ 给视觉/UI 设计建议 |
| **不能做什么** | ❌ 不看游戏画面、不做实时调试 |
| **成本** | 按 token，余额约 $9.99 |
| **可用模型** | **只有两个**：`claude-sonnet-5-5`、`claude-opus-5-5` |

```powershell
# ~/.claude/settings.json 里三档全指向 sonnet-5-5
# （官方 opus 名带 [1m] 后缀，这个中转不认）
claude -p "读取 <文件>，找出性能问题" --allowedTools "Read"
```

### 2.5 bilta-gilata1 —— **只有你能跑的场景生成**

| 项 | 值 |
|---|---|
| **能做什么** | 像素风 2D 场景（6 种模式：sprite/character/scene/background/tileset/icon） |
| **为什么只有你能跑** | 用 FLUX.2-klein-4B，**需 8GB 模型 + ≥8GB 显存**（主设备 4GB 跑不了） |
| **成本** | 免费（本地），但慢 |
| **状态** | 已装好，**从未实测过** |

**这是你的独有价值**。主设备跑不了这个。

```powershell
bilta-gilata1 --download-model                          # 约 8GB，第一次要下
bilta-gilata1 "dark purple metal dungeon floor" --mode tileset --size 128 --output t.png
```

---

## 三、你的任务清单（按优先级）

### 🔴 第一批：必须做（主设备做不了）

| # | 任务 | 为什么是你 | 验收 |
|---|---|---|---|
| **B1** | **bilta 场景生成实测** | 需 8GB 显存 | 出 6 张六层地砖，报告实际耗时和失败率 |
| **B2** | **纸娃娃接手** | 主设备额度快用完（31 代），你有独立额度 | 把「数据织甲」这件装备做出来 |

**B1 详细步骤**：

```powershell
# 1. 下载模型（约 8GB，慢）
bilta-gilata1 --download-model

# 2. 先试最简单的
bilta-gilata1 "test" --mode sprite --size 64 --output test.png

# 3. 成功的话，跑六层地砖
bilta-gilata1 "dark purple metal dungeon floor, cyberpunk server room" --mode tileset --size 128 --output l1.png
bilta-gilata1 "pale blue data plain, glowing grid lines"              --mode tileset --size 128 --output l2.png
bilta-gilata1 "dark red firewall bricks, orange heat glow"            --mode tileset --size 128 --output l3.png
bilta-gilata1 "sterile white protocol corridor tiles"                 --mode tileset --size 128 --output l4.png
bilta-gilata1 "deep indigo archive vault floor, warm dust"            --mode tileset --size 128 --output l5.png
bilta-gilata1 "white void with pale gold cracks"                      --mode tileset --size 128 --output l6.png
```

**报告要求**：
- 每张耗时
- 是否真像素（数颜色，≤16 色才算真像素）
- 是否可无缝平铺（目视检查接缝）

### 🟡 第二批：接着做

| # | 任务 | 说明 |
|---|---|---|
| **B3** | Unity 编辑器里调手感 | 相机跟随参数、UI 布局、动画节奏——需要实际拖控件看效果 |
| **B4** | 千问批量出 22 个技能图标 | 按规格：64×64，透明底，≤16 色 |

### 🟢 第三批：有余力再做

| # | 任务 |
|---|---|
| B5 | 六层场景背景（即梦，配合 B1 的地砖） |
| B6 | 敌人/Boss 的额外动作（纸娃娃，需要额度） |

---

## 四、绝对不要做的事

| ❌ 不要 | 为什么 |
|---|---|
| 用即梦出像素图 | 出来是假像素（25 万色），不可用 |
| 读主设备的 `~/.dsh/memory-net` | 那是它的私有记忆，ID 会撞 |
| 把 API Key 提交到仓库 | 仓库是公开的 |
| 把 `DSH-SLOTDIVE-migration-old` 公开 | 它历史里有明文凭据 |
| 用 `cd` 切到主设备的工程目录 | 两台设备的路径不一样 |
| 直接改 `characters.json` 的数值 | 那是主设备在维护，先提交到仓库让它合 |

---

## 五、当前项目状态（接手时必看）

```
阶段：prototype
轮次：R5（纸娃娃进行中）
测试：12 套 199/199 通过
构建：成功
```

### 已完成

| 系统 | 状态 |
|---|---|
| 战斗循环（16 方向 Context Steering） | ✅ |
| 老虎机装备获取 | ✅ |
| 12 件道具 + 4 个被动 | ✅ |
| 27 个模块（3 件套协同） | ✅ |
| 6 层 × 5 房间 = 30 间 | ✅ |
| 6 个 Boss（4 种判定形状 + 3 种化解） | ✅ |
| HUD（分段血条 + 房间节点图） | ✅ |
| 三版主角（程序化 8 帧） | ✅ |
| 敌人美术加载 | ✅（刚修好的 bug） |

### 进行中

| 项 | 状态 |
|---|---|
| **纸娃娃** | base 已生成（2 头身，8 方向），**装备层待做** |
| 六层地砖 | 只有程序化 tint，**没有真贴图**（等你跑 bilta） |
| 老虎机符号图标 | 一半（节奏做完，图标用文字占位） |

### 已知的坑（都在 `DEPLOY-部署手册.md` 里）

1. PowerShell 拼多行 C# 会炸 `CS1010`
2. `.Replace()` 会静默失败，改完必须 `Select-String` 确认
3. 截图必须用 `PrintWindow(hwnd, hdc, 2)`，用 `ImageGrab` 会抓到别的窗口
4. `gh api` 有 1MB 隐性上限，超过报 `401`（大文件用 `gh release upload`）
5. Unity 的 Fake Null 让 `??` 失效

---

## 六、第一次接触请按这个顺序

```
1. gh auth login                        ← ll2824164681-spec 账号
2. gh repo clone DSH-LL/DSH-SLOTDIVE-public
3. 读 README-共享约定.md                ← 协作规则
4. 读 DEPLOY-部署手册.md                ← 部署步骤 + 模型调用方式
5. 按第二节装环境（Unity 6000.3.29f1 / Python / Node）
6. 找主设备要 API Key（口头）
7. 跑 B1（bilta 实测）
8. 结果推到仓库 reports/
```

---

## 七、一句话总结

**你的价值在于「主设备没有的算力」：8GB+ 显存能跑 bilta 场景生成，能和主设备并行做纸娃娃。**

**产出全部推到 `DSH-LL/DSH-SLOTDIVE-public`，命名按规范，提交信息写清模型和成本。**
