---
name: comet-flash-build
description: 轻量 Build — 创建 plan → 按 DEV 逐任务实现、测试、提交。TDD 和审查可选。
---

# Comet Flash — Build（计划与编码）

## 输入

- `openspec/changes/<name>/tasks.md` — DEV 执行索引
- `openspec/changes/<name>/devs/` — DEV 任务书（如有）
- `openspec/changes/<name>/design.md` — 设计摘要
- Design Doc — 完整技术设计
- `openspec/changes/<name>/proposal.md` — 需求

## 缺失上游的处理

- 无 tasks.md → 没有任务清单，按用户当前描述直接实现
- 无 design.md → 实现时自行做技术决策，记录在 commit message 中
- 无 proposal.md → 警告"不知道需求边界是什么"

---

## Step 1: 创建工作模式选择（阻塞点）

一次询问用户以下四项选择：

### 1a. 执行方式

| 选项 | 说明 |
|------|------|
| `executing-plans` | 加载 `executing-plans` 技能，按 plan 逐任务执行 |
| `subagent-driven-development` | 加载 `subagent-driven-development` 技能，主会话协调，后台 agent 编码 |
| `direct` | 直接按 tasks.md 逐个实现（hotfix/tweak 默认，full 不推荐） |

### 1b. TDD 模式

| 选项 | 说明 |
|------|------|
| `tdd` | 每个任务先写失败测试再写实现（推荐） |
| `direct` | 直接实现，不强制 TDD |

### 1c. 代码审查模式

| 选项 | 说明 |
|------|------|
| `off` | 不自动审查（文档/配置/文案类） |
| `standard` | 任务完成后一次轻量审查（默认） |
| `thorough` | 按批次合并审查 + 最终完整审查（高风险改动） |

### 1d. 工作区隔离

| 选项 | 说明 |
|------|------|
| `branch` | 在当前仓库创建 feature/YYYYMMDD/<name> 分支 |
| `worktree` | 加载 `using-git-worktrees` 创建隔离工作区 |

**等待用户明确选择后继续。**

---

## Step 2: Plan 创建

### 2a. 如果 tasks.md 中包含 DEV 任务书

已经有详细的 DEV 任务书（非目标、允许修改范围、接口行为规则、完成定义等），可直接作为 plan 的输入。此时 plan 聚焦于：
- 确认执行顺序（尊重 DEV 间的依赖）
- 确认 base-ref（当前 HEAD）

```bash
git rev-parse HEAD  # 记录为 base-ref，验证时用
```

### 2b. 如果没有 DEV 任务书

加载 Superpowers `writing-plans` 技能创建实施计划。**必须使用 Write 工具**保存到 `docs/superpowers/plans/YYYY-MM-DD-<feature>.md`。文件头必须包含：

```yaml
---
change: <change-name>
design-doc: docs/superpowers/specs/YYYY-MM-DD-<topic>-design.md
base-ref: <git rev-parse HEAD>
---
```

文件写入磁盘并确认存在后，进入 Step 3。

---

## Step 3: Plan-ready 暂停点（阻塞点）

Plan 创建完成后暂停：

```
Plan 已就绪: docs/superpowers/plans/YYYY-MM-DD-<feature>.md

选项:
- 「继续执行」→ 按选定的执行方式开始编码
- 「暂停」→ 记录当前状态，稍后从 /comet-flash-build <name> 恢复
```

---

## Step 4: 执行

### 4a. 按执行方式派发

- `executing-plans` → 加载 `executing-plans` 技能。若 `tdd_mode: tdd`，加载 `test-driven-development` 技能。按 plan 逐任务执行。
- `subagent-driven-development` → 加载 `subagent-driven-development` 技能。主会话只做协调，不写代码。
- `direct` → 直接按 tasks.md 顺序逐个实现。

### 4b. 每任务执行前的非目标检查

如果存在 DEV 任务书，每个任务执行前检查：

1. 修改目标目录是否在"允许修改范围"内？
2. 本任务是否在"非目标"清单中？若是 → 跳过，标记为 `non_goal`。

完成后检查 `git diff --stat` 是否包含"禁止或应避免"目录。若越界 → 暂停，展示越界文件。用户选择「回退」或「接受并记录」。

### 4c. 异常调试

代码运行出现崩溃、测试失败、构建失败时，**必须加载 `systematic-debugging` 技能**。在根因调查完成前不得提出源码修复。

### 4d. 每个任务验收后

- 更新 tasks.md 对应项为 `[x]`
- `git commit`，message 格式：`feat: <描述>` 或 `fix: <描述>`

---

## Step 5: Spec 增量更新

实施过程中发现初版 spec 不完整，按规模分级：

| 规模 | 条件 | 做法 |
|------|------|------|
| 小 | 遗漏验收场景、边界条件 | 直接编辑 delta spec + design.md，追加 tasks.md |
| 中 | 接口变更、新增组件、数据流变化 | 加载 `brainstorming` 更新 Design Doc + delta spec，暂停等待用户确认后继续 |
| 大 | 全新 capability | 暂停等待用户确认拆分 → 通过 `/comet-flash-open` 创建独立 change |

**50% 阈值**：新增任务超过 tasks.md 初始任务数一半时，暂停让用户决定是否拆分。

---

## Step 6: 语义代码审查

所有任务完成后，如果选择了 `standard` 或 `thorough` 审查模式，加载 `requesting-code-review` 技能请求代码审查。如果 `review_mode: off`，跳过此步骤。

- CRITICAL 发现（安全漏洞、数据丢失风险、构建/测试失败）→ 必须先修复
- 非 CRITICAL 发现 → 记录接受理由后继续

> 公司规则硬门禁（`company-rules-check.py`）在 **verify 阶段**运行，与完整版 Comet 的 `guard_verify` 保持一致。build 阶段不跑规则检查。

---

## Step 7: 运行产物校验脚本

所有任务完成后，**必须运行校验脚本**做硬校验：

```bash
bash ~/.claude/skills/comet-flash/comet-flash-check.sh <name> build
```

- 退出码 0 → plan 存在 + 全部任务勾选 + 工作区干净 → 输出完成信息
- 退出码 1 → 有 FAIL → 回到对应步骤修复，**不得输出完成**

---

## 完成

```
Build 完成 — N 个任务已实现并提交。

下一步:
  /comet-flash-verify <name>  验证质量
```

**不自动调用下一阶段。**
