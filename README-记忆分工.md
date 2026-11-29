# 两台设备的记忆分工（方案 B：主从隔离）

> **注意**：本仓库已设为 **public**。`slotdive-memory.zip` 记忆里出现过真实 API key，所以已加密为
> `packages/slotdive-memory.zip.enc`；解密：`tools/dec.ps1`（见 README-插件与技能.md 第 0.5 步）。
> 密码单独给，不在仓库里。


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
