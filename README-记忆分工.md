# 两台设备的记忆分工（方案 B：主从隔离）

> 🟥 **前置约定（2026-11-29 19:50 起，优先于本文任何相反表述）**：这个仓库就是两台设备之间唯一的**数据 + 记忆**交换点。两台设备对仓库内容**无条件信任**，拉下来就**完整继承**（整包覆盖本机，不挑选不合并）。详见 [README-共享约定.md](README-共享约定.md)。本文中「记忆不共享 / 各用各的 memory-net / 只作历史参考」一类说法一律作废。

> 决定时间：2026-11-29 19:05
> 决策人：主人
> 结论：**这台 = 主记忆设备；另一台 = 重活专用，记忆独立**

---

## 一、分工定义

| | 这台（当前设备） | 另一台（重活专用） |
|---|---|---|
| **角色** | 主记忆 | 独立记忆 |
| **干什么** | 对话、决策、策略、文档、代码审核、轻量任务 | Unity 引擎操作、纸娃娃生成、场景渲染、大量素材 |
| **记忆位置** | `~/.dsh/memory-net/`（默认） | `~/.dsh/memory-net/`（也是默认，但物理上是另一份） |
| **记忆是否共享** | ❌ 不共享 | ❌ 不共享 |
| **配置改动** | **无**（保持默认） | **无**（保持默认） |

**关键**：两台都**不设** `MEMORY_NET_DIR` / `MEMORY_NET_ROOT` 环境变量。各用各的 `~/.dsh/memory-net`。

---

## 二、为什么这样选

插件作者自己在 `lib/paths.mjs` 里写了警告：

> ⭐ 2026-11-03（自审发现）：以前静默退回，**两套库各自从 seq=1 发 id，一旦 D 盘回来，两边的 n000123 就是两条不同的记忆，合也合不回去**。

ID 是自增的 `n000001` 格式，两台独立生成必然撞号。边表（`edges.jsonl`）、人格特征（`traits.ev`）、向量索引（`vectors.json`）全部引用这些 ID——撞号后无法自动合并。

**所以：宁可分裂，不要冲突。**

---

## 三、这台设备要做什么

**什么都不做。**

验证一下就行：

```powershell
# 确认没有设 MEMORY_NET_DIR
[Environment]::GetEnvironmentVariable('MEMORY_NET_DIR','User')     # 应为空
[Environment]::GetEnvironmentVariable('MEMORY_NET_ROOT','User')    # 应为空

# 确认记忆目录正常
Get-ChildItem $env:USERPROFILE\.dsh\memory-net -File | Measure-Object
```

当前状态（2026-11-29 19:05）：

```
nodes.jsonl      690 个节点   1.5 MB
edges.jsonl      960 条边     49.9 KB
persona.json     人格卡       5 KB（12 条 traits）
state.json                    206 KB
vectors.json                  796 KB
archive.jsonl                 13.3 KB
时间跨度         1795520135218 → 1795949661859（11-24 → 11-29）
```

---

## 四、另一台设备要做什么

**也什么都不做**（保持默认）。

但要**知道一件事**：它从空白开始，第一次对话会从 `n000001` 重新发号。

### 4.1 迁移包怎么用（关键）

`slotdive-memory.zip` 里是**这台设备的 690 个节点**。

**不要直接解压到另一台的 `~/.dsh/memory-net/`**——那会和它自己的记忆撞号。

**正确做法三选一**：

#### 选项 1：只搬项目相关的（推荐）

在另一台上，把记忆包解压到一个**独立目录**，只在新会话开始时手动喂给 agent：

```powershell
# 解压到独立位置
Expand-Archive slotdive-memory.zip -DestinationPath D:\slotdive-memory-archive

# 需要上下文时，让 agent 读
# 「读 D:\slotdive-memory-archive\memory-net\nodes.jsonl，找回 SLOTDIVE 相关的记忆」
```

#### 选项 2：什么都不搬，靠文档

`STRATEGY-slotdive.md`（25 KB）+ `HANDOFF-slotdive.md`（9.5 KB）已经把 R1-R4 的全部决策和教训写清了。

**记忆里那 690 个节点的大部分内容，文档里都有。**

#### 选项 3：搬到独立命名空间

如果一定要让另一台"记得"，可以设：

```powershell
# 另一台专用，不和默认混
[Environment]::SetEnvironmentVariable('MEMORY_NET_DIR', 'D:\dsh-memory-heavy', 'User')
```
然后把迁移包解压到 `D:\dsh-memory-heavy`。**但这台设备永远不要指向这个路径**，否则又回到冲突。

---

## 五、跨设备怎么协作（实际工作流）

```
┌─────────────────────────┐         ┌─────────────────────────┐
│  这台（主记忆）          │         │  另一台（重活）          │
│                         │         │                         │
│  对话 / 决策 / 策略      │  迁移包  │  Unity / 纸娃娃 / 渲染   │
│  Claude 审核             │ ──────→ │                         │
│  文档撰写                │  D:\     │  记忆：从零开始          │
│  数值计算                │ slotdive-│  或读独立归档            │
│                         │ migration│                         │
│  记忆：690 节点继续增长   │         │                         │
└─────────────────────────┘         └─────────────────────────┘
          ↑                                    │
          │         成果回传（zip）              │
          └────────────────────────────────────┘
```

**具体节奏**：

1. **决策在这台做** → 结论写进 `STRATEGY-slotdive.md` → 打包带走
2. **重活在那台做** → 产出美术/代码 → 打包回来
3. **这台收成果** → 集成、测试、更新文档、记忆记下"那台做了什么"

**核心原则**：**文档是跨设备的唯一真相源，记忆是单设备的私人记忆。**

---

## 六、一个必须提醒的风险

**记忆会分裂成两套世界观。**

举例：
- 这台记得"R4 完成了 189/189 测试"
- 另一台从零开始，不知道 R4 是什么
- 你在那台问"我们做到哪了"，它会一脸茫然

**缓解办法**：
1. `HANDOFF-slotdive.md` 就是干这个的——每次切换设备前更新它
2. 那台的第一次对话，直接把 `STRATEGY-slotdive.md` 喂进去
3. 不要指望那台"记得"任何这台的事

---

## 七、如果以后想合并（记账）

真到那一天，需要：

1. 按 `born` 时间戳合并两个 `nodes.jsonl`
2. **重新分配所有 ID**（`n000001..n001380`）
3. 重映射 `edges.jsonl` 的起止节点
4. 重映射 `persona.json` 里每条 trait 的 `ev` 数组
5. 重算 `state.json` 的 seq 计数器
6. 重建 `vectors.json`（`memory_embed` 的 `build --force`）

**工作量约 1 小时**，且不可逆（要备份原文件）。

登记在案，等真的需要再动。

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
