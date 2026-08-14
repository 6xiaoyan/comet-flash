---
name: comet-flash-hotfix
description: 轻量 Hotfix — Bug 修复快速通道。跳过 design 和 spec-pack。open → build → verify → archive。
---

# Comet Flash — Hotfix（快速修复）

## 适用条件（全部满足）

1. 修复已有功能的 bug，不新增 capability
2. 不涉及接口变更或架构调整
3. 改动范围建议 ≤ 3 个文件

## 流程

```
open（精简版）→ build → verify（精简版）→ archive
```

---

## Step 1: 精简 Open

需求澄清从简但不跳过：
- 描述现象 + 根因分析 + 修复目标
- **Change 名称确认**：展示推荐的 kebab-case 名称，等待用户确认。

用户确认名称后，**必须使用 Write 工具**创建以下文件：
- `openspec/changes/<name>/proposal.md` — 问题 + 根因 + 修复方案
- `openspec/changes/<name>/design.md` — 修复说明（1 个方案即可）
- `openspec/changes/<name>/tasks.md` — ≤ 3 个修复任务

**三个文件全部写入磁盘后，必须用 Glob 验证**：

```
Glob: openspec/changes/<name>/proposal.md
Glob: openspec/changes/<name>/design.md
Glob: openspec/changes/<name>/tasks.md
```

三个文件全部存在后，进入 Step 2。缺失任一回到写文件步骤补写。

---

## Step 2: Build

默认 `direct` 模式、`review_mode: off`。

按 tasks.md 逐任务执行。每个任务完成后：
- 更新 tasks.md `[x]`
- `git commit`：`fix: <描述>`

**异常调试**：出现崩溃/测试失败必须加载 `systematic-debugging` 技能。

**根因消除检查**（build 完成前）：
1. 重新阅读 proposal.md 的 bug 描述和根因
2. 搜索确认问题代码不再存在
3. 根因未消除 → 回到编码继续修复

任务超过 3 个时转入完整 `/comet-flash-build` 的执行方式选择。

---

## Step 3: Verify

加载 `comet-flash-verify` 技能。通常走轻量验证路径。

验证失败时暂停，列出失败项等用户决策。

---

## Step 4: Archive

加载 `comet-flash-archive` 技能。归档前确认。

---

## 升级条件（满足任一 → 升级为完整流程）

| 条件 | 说明 |
|------|------|
| 改动涉及 3+ 文件 | 超出单点修复 |
| 架构变更 | 新模块、新接口、新依赖 |
| 数据库 schema 变更 | 结构性调整 |
| 引入新的 public API | 修复产生新对外接口 |
| 修复范围超出单一函数/模块 | 多处协调修改 |

触发升级条件时**暂停等待用户确认**。不强制——用户决定是否升级。

如果升级：按完整流程补充 Design Doc（`/comet-flash-design` → 继续 build）。
