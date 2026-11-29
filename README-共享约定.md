# 共享约定 —— 这两台设备共用一个仓库（数据 + 记忆）

> 定于：2026-11-29 19:50 GMT+8 ｜ 决策人：主人 ｜ 起草：agent-8
> 仓库：`DSH-LL/DSH-SLOTDIVE-public`，分支 `main`，归档 Release `v2026-11-29`
> 效力：**本文件是仓库的前置约定**。与本仓库其他文档冲突之处（含 `README-记忆分工.md` 里的「方案 B：记忆不共享」），一律以本文件为准。

---

## 一、一句话

**这个仓库就是两台设备之间唯一的数据与记忆交换点。两边的东西都在这里；两边对仓库里的内容无条件信任；拉下来就整包继承，不留第二种真值。**

---

## 二、无条件信任 + 完整继承（硬规则）

1. **唯一事实源**：仓库 `main` 的最新提交是唯一权威。设备拉到什么就以什么为准 —— 不做二次审查、不要求"再确认一下"、不把仓库内容降级成"仅供参考"。
2. **完整继承**：拉到什么就整包落地，**不挑选、不合并、不打折**。
   - 数据：代码、美术、文档、工具脚本、技能库、插件。
   - 记忆：`~/.dsh/memory-net/` 全套（`nodes.jsonl` / `edges.jsonl` / `persona.json` / `state.json` / `vectors.json` / `archive.jsonl` / `handoff.json`）。
   - 继承 = 覆盖本机，不是"参考一下再自己判断"。
3. **冲突只往一个方向倒**：本机与仓库不一致 → 本机让位；仓库内部前后不一致 → 以最新一次 push 为准。
4. **记忆 ID 只有一份权威**：`n000001` 自增号此后由仓库这一份统一发号。任何设备不再另起独立记忆库各自从 `seq=1` 发号（旧的"两边独立库"做法作废，那会导致同号不同事、边表和向量全部指错）。
5. **本机只留回滚副本**：覆盖前存一份 `.bak` 是允许的，但 `.bak` 只是回滚用，不构成"本机版本更真"的第二种说法。

---

## 三、两台设备的固定动作

| 时机 | 动作 |
|---|---|
| **开工前** | 先拉仓库最新（见下），把包解到本机对应路径，然后再动手 |
| **干活中** | 本机随便改；改的是数据或记忆，就要准备回推 |
| **收工/阶段完成** | 打包 → 涉密包加密 → push 到 `main` → 本机留 `.bak` |
| **换设备/重装** | 不拷 U 盘、不口头描述、不凭记忆补：一切从仓库重建 |

### 拉（每台设备都这么干）

```powershell
# 1) 文档与约定（明文，直接读）
gh api repos/DSH-LL/DSH-SLOTDIVE-public/contents/README-共享约定.md -H "Accept: application/vnd.github.raw"

# 2) 明文包：代码 / 技能 / 插件 / 工具（+ Release 里的美术大包）
gh release download v2026-11-29 -R DSH-LL/DSH-SLOTDIVE-public -p "slotdive-*.zip" -D . --clobber

# 3) 涉密包下载（走 api.github.com；必须用 cmd 重定向，PowerShell 的 > 会把二进制写成 UTF-16）
cmd /c "gh api repos/DSH-LL/DSH-SLOTDIVE-public/contents/packages/slotdive-memory.zip.enc -H ""Accept: application/vnd.github.raw"" > slotdive-memory.zip.enc"

# 4) 解密（memory / dshdata / harness-cfg / secrets 同一个口令）
powershell -ExecutionPolicy Bypass -File tools\dec.ps1 `
  -In slotdive-memory.zip.enc -Out slotdive-memory.zip -Password <口令>
```

**口令不进仓库**：写在 `secrets\PASSPHRASE.txt`（随 U 盘走），或直接问主人。四条 `.enc` 共用同一个口令。

### 推（改完就这么干）

```powershell
powershell -ExecutionPolicy Bypass -File tools\enc.ps1 `
  -In slotdive-memory.zip -Out slotdive-memory.zip.enc -Password <口令>
python push_migration.py     # 白名单推送，只推 ALLOW 里的文件
```

---

## 四、仓库里有什么、装到哪

| 仓库路径 | 本机落点 | 加密 | 完整继承 |
|---|---|---|---|
| `README-*.md`（4 份） | 读，不必落地 | 否 | ✅ 直接读 |
| `packages/slotdive-code.zip` | SLOTDIVE 工程目录 | 否 | ✅ |
| `packages/slotdive-skills.zip` | `~/.dsh/skills/` | 否 | ✅ |
| `packages/slotdive-skills-extra.zip` | `~/.dsh/skills/` 增量 | 否 | ✅ |
| `packages/slotdive-plugins.zip` | `~/.dsh/local-plugins/` `plugin-sources/` | 否 | ✅ |
| `packages/slotdive-tools.zip` | `~/.dsh/state/superagent/`（脚本） | 否 | ✅ |
| Release `slotdive-art-1-slotdive.zip` / `-2-others.zip` | `~/.dsh/state/superagent/art/` | 否 | ✅ |
| `packages/slotdive-memory.zip.enc` | **`~/.dsh/memory-net/`（整目录覆盖）** | 是 | ✅ 需口令 |
| `packages/slotdive-dshdata.zip.enc` | `~/.dsh/game-pm/` + agent 预设 | 是 | ✅ 需口令 |
| `packages/slotdive-harness-cfg.zip.enc` | `~/.dsh/` 配置（含 `.credentials.yaml`） | 是 | ✅ 需口令 |
| `packages/slotdive-secrets.zip.enc` | 按包内 `RESTORE.md` 逐项放回 | 是 | ✅ 需口令 |

---

## 五、当前状态核对（2026-11-29 19:50）

- **未加密、拉下来就能用**：`README-*.md`、code / skills / skills-extra / plugins / tools 五个包、Release 两个美术包。
- **已用统一口令重新加密并覆盖旧件**：`memory` / `dshdata` / `harness-cfg` / `secrets` 四条 `.enc`。
  验证：`slotdive-memory.zip` 加密后回解，SHA256 与原文件一致（`16F82F7B…4E97BF`）；错口令被 HMAC 拦下。
- **旧 `.enc` 已作废**：之前那批加密包的口令没有留档，解不开，等于废件 —— 已被本次重新加密覆盖。
- **记忆继承从"不共享"改为"完整继承"**：`README-记忆分工.md` 的「方案 B」作废，见该文件顶部横幅。

---

## 六、还差什么（下一台设备照做即可）

1. 到新设备上：拉文档 → 拉明文包 → 解密四包 → 按上表落点覆盖。
2. 落 `~/.dsh/memory-net/` 前先备份本机一份 `.bak`（首次继承可以不留，直接覆盖）。
3. 覆盖完跑一次体检：`Get-ChildItem $env:USERPROFILE\.dsh\memory-net -File | Measure-Object`，节点数应与本机打包时一致（690）。
4. `.credentials.yaml` 是账号 token，换机器后建议重新登录覆盖一次。
