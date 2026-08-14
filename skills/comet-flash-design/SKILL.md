---
name: comet-flash-design
description: 轻量 Design — 分层 brainstorming → Design Doc。加载后必须实际创建文件，不得只在对话中描述。
---

# Comet Flash — Design（深度技术设计）

**此 skill 加载后必须执行以下全部步骤。Step 2 和 Step 4 的产物必须使用 Write 工具写入实际文件。**

---

## Step 0: 读取输入

必须先读取以下文件（存在则读）：
- `openspec/changes/<name>/proposal.md`
- `openspec/changes/<name>/prd.md`
- `openspec/changes/<name>/requirements-mapping.md`
- 代码库相关文件（了解技术上下文）

缺失的文件提醒用户但不阻塞。读完输入后**立即进入 Step 1**。

---

## Step 1: 架构 + 概要设计 Brainstorming

先聚焦架构层面（用户确认后再进入概要设计）：

1. **系统边界** — 本次变更涉及哪些系统/模块？
2. **模块职责** — 每个模块的职责边界是什么？
3. **技术选型** — 关键技术栈和选型理由
4. **信任边界** — 安全域划分、数据流向
5. **外部依赖** — 对每个外部依赖标记状态：
   - `ready` / `assumed_available` / `pending_confirm` / `blocked_by_q`

架构方向用户确认后，进入概要设计：

1. **模块接口** — 输入/输出/错误语义
2. **状态与业务规则** — 关键状态流转
3. **失败场景** — 依赖失败、超时、数据异常
4. **非功能约束** — 性能、安全、审计

---

## Step 2: Brainstorming + 维护检查点

加载 Superpowers `brainstorming` 技能。传入 `Language` 约束。

**必须产出**: 2-3 个候选技术方案 + 取舍/风险 + 测试策略 + Spec Patch（如有）。

**每轮澄清或方案迭代后，必须使用 Write 工具更新** `openspec/changes/<name>/.comet/handoff/brainstorm-summary.md`：

```markdown
# Brainstorm Summary — <change-name>

## 确认的技术方案
<方案摘要>

## 备选方案（已排除）
<方案 + 排除原因>

## 关键取舍与风险

## 外部依赖清单
| 依赖 | 状态 | Q-item |
|------|------|--------|
| <名称> | ready/assumed_available/pending_confirm/blocked_by_q | - |

## 测试策略

## Spec Patch（待回写的 delta spec 变更，无则写"无"）

## 待确认项
<标注为"待确认"的条目>
```

已确认的内容直接写入，未确认的标注为"待确认"或"候选"。

---

## Step 3: 用户确认设计方案（阻塞点）

brainstorming 完成后，打印摘要并**停止，等待用户回复**：

```
采用方案: <方案概述>
关键取舍: <主要 trade-off>
风险: <top risks>
外部依赖: <N 个，其中 M 个待确认>
测试策略: <概述>
Spec Patch: <待回写变更 / 无>

选项:
- 「确认」→ 创建 Design Doc
- 「调整」→ 说明方向，继续 brainstorming
```

**必须等待用户回复后才能继续。用户确认前不得创建 Design Doc。**

---

## Step 4: 创建文件

用户确认后，**必须使用 Write 工具**创建以下文件：

### 文件 1: `docs/superpowers/specs/YYYY-MM-DD-<topic>-design.md`

```markdown
---
comet_change: <change-name>
role: technical-design
canonical_prd: prd.md
architecture_version: "V0.1"
summary_design_version: "V0.1"
external_deps:
  - {name: "<名称>", status: ready|assumed_available|pending_confirm|blocked_by_q, q_item: ""}
---

# <标题> — 技术设计

## 架构概览
<系统边界、模块划分、数据流>

## 概要设计
### 模块接口
<每个模块的输入/输出/错误语义>

### 状态与业务规则
<关键状态流转>

### 失败场景
<依赖失败、超时、数据异常时的行为>

## 方案对比
<候选方案 + 选择理由>

## 关键决策
<技术选型、设计模式、trade-off>

## 外部依赖
<清单 + 状态>

## 风险与缓解

## 测试策略

## Spec Patch（如有）
<回写的 delta spec 变更>
```

### 文件 2: `openspec/changes/<name>/design.md`（高层摘要）

```markdown
# <change-name> — 高层设计摘要

- 架构决策: <关键决策>
- 方案选型: <选择 + 理由>
- 外部依赖: <摘要>
- 关联 Design Doc: docs/superpowers/specs/YYYY-MM-DD-<topic>-design.md
```

### 文件 3: delta spec（如有 Spec Patch）

如有 Spec Patch，同时使用 Write 工具创建或编辑对应的 delta spec 文件：
`openspec/changes/<name>/specs/<capability>/spec.md`

### 文件写入验证（硬校验）

三个文件全部写入磁盘后，**必须用 Glob 工具扫描验证**，然后运行校验脚本：

```bash
bash ~/.claude/skills/comet-flash/comet-flash-check.sh <name> design
```

- 退出码 0 → 全部 REQUIRED 产物存在 → 输出完成信息
- 退出码 1 → 有 FAIL → 回到对应步骤补写，**不得输出完成**

---

---

## 完成

```
Design 完成 → 已写入:

openspec/changes/<name>/
├── design.md                                    (已写入)
├── .comet/handoff/brainstorm-summary.md         (已写入)
└── specs/<capability>/spec.md                   (已写入 / 无)

docs/superpowers/specs/YYYY-MM-DD-<topic>-design.md  (已写入)

下一步:
  /comet-flash-spec-pack <name>   → 功能域归并 + 拆分 DEV
  /comet-flash-build <name>       → 直接开始编码
```

**不自动调用下一阶段。**
