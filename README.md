# Comet Flash — 轻量版 Comet

> 你把控节奏，AI 负责执行。文件系统即状态 — 不锁流程，不绑阶段。

---

## 30 秒上手

```
/comet-flash                          → 看看现在做到哪了
/comet-flash-open 做一个用户登录功能   → 写需求
/comet-flash-design login              → 做设计
/comet-flash-build login               → 写代码
```

每个命令独立运行。你可以从任何一个阶段开始，也可以跳过任何一个阶段。缺失上游时 AI 会提醒但不会阻止。

---

## 安装

解压后，在解压目录下运行：

```powershell
powershell -ExecutionPolicy Bypass -File install.ps1
```

安装器自动完成（6 步）：
- **依赖检测+自动安装** — Git/Bash/Node.js/Python 3，缺失时自动装 OpenSpec CLI (npm) + PyYAML (pip)，走公司镜像源
- **9 个 Comet Flash 技能** — 重装时自动覆盖旧版
- **20 个 Superpowers + OpenSpec 技能** — 从本地导出，不走插件市场（避免 DeepSeek API 兼容问题导致 Code 崩溃）
- **4 条规则** — `company-rules.md`(C++/Qt/SQLite/Git)、`cpp-qt-check-hard-gate.md`(规范双保险)、`comet-phase-guard.md`(阶段防漂移)、`local-first.md`(本地优先)
- **2 个校验脚本** — `comet-flash-check.sh`(产物可追溯) + `company-rules-check.py`(代码规范硬门禁)
- **自检** — 安装后自动验证 9+13=22 个关键 skill + 4 条规则 + 2 个脚本 + checker 功能

与完整版 Comet 不冲突（skill 名字前缀不同：`comet-flash-*` vs `comet-*`）。

---

## 命令速查

### 路由器

```
/comet-flash
```

扫描项目下所有 change，打印状态表，建议下一步。

### 六个阶段

| 命令 | 做什么 | 关键产物 |
|------|--------|---------|
| `/comet-flash-open <需求>` | 结构化需求澄清 + 创建 change | `proposal.md`, `prd.md`(推荐), `requirements-mapping.md`(推荐) |
| `/comet-flash-design <名称>` | 架构+概要分层 brainstorming → Design Doc | `design.md`, Design Doc, `brainstorm-summary.md` |
| `/comet-flash-spec-pack <名称>` | FSP 功能域归并 → DEV 拆分 → tasks.md | `specs/fsp-*.md`, `devs/dev-*.md`, `tasks.md` |
| `/comet-flash-build <名称>` | Plan 创建 → 按 DEV 逐任务实现 → 审查 | 源代码 + git commits |
| `/comet-flash-verify <名称>` | 4 层验收 → 分支处理 → 验证报告 | `docs/.../verify.md` |
| `/comet-flash-archive <名称>` | 产物完整性检查 → 合并 spec → 归档 | 归档目录 |

### 两个快捷键

| 命令 | 什么时候用 | 跳过哪些 |
|------|-----------|---------|
| `/comet-flash-hotfix <bug>` | 修 Bug | design, spec-pack |
| `/comet-flash-tweak <描述>` | 改文案、调配置、修文档 | design, spec-pack, plan |

---

## 完整版 vs Flash 对比

| | Comet 完整版 | Comet Flash |
|---|---|---|
| **架构重量** | 状态机(.comet.yaml) + guard 脚本 + handoff + 自动推进 | 文件系统即状态，无状态机 |
| **阶段守卫** | comet-guard --apply 强制校验 | 自检 + 用户确认 |
| **Open** | openspec-explore + PRD + 需求映射 + 4 个确认点 | openspec-explore + PRD + 需求映射 + 2 个确认点 |
| **Design** | handoff + 分层 brainstorming + brainstorm-summary + 确认 | 分层 brainstorming + brainstorm-summary + 确认 |
| **Spec-pack** | FSP(10 要素) + DEV(10 节) + 2 个确认点 | FSP(10 要素) + DEV(10 节) + 2 个确认点 |
| **Build** | 4 选 1 工作模式 + TDD + 审查 + 非目标检查 | 4 选 1 工作模式 + TDD + 审查 + 非目标检查 |
| **Verify** | 4 层验收 + scale 评估 + spec 漂移处理 | 4 层验收 + scale 评估 + spec 漂移处理 |
| **工作流严谨性** | 相同 | 相同 |
| **规范检查** | guard + company-rules-check.py（硬阻断） | 同款 company-rules-check.py（硬阻断） |
| **C++/Qt 双保险** | 规则注入 + guard 门禁 | 规则注入（cpp-qt-check-hard-gate.md）+ checker 硬阻断 |
| **产物校验** | comet-guard --apply（Bash） | comet-flash-check.sh（Bash，6 阶段全覆盖） |
| **依赖管理** | Step 0 自动检测+安装（npm/pip 镜像源） | 同款 Step 0 自动检测+安装 |
| **Superpowers** | 自带（36 个 skill） | 本地导出，不走插件市场（打包到 zip） |
| **安装大小** | ~2MB | ~500KB（含 29 个 skill + 规则 + 脚本） |

Flash 去掉的是状态机、脚本依赖和自动推进。工作流本身的严谨性（brainstorming 深度、设计分层、验收分层、用户确认点）+ 规范硬门禁完整保留。

---

## 典型场景

### 从头做新功能

```
/comet-flash-open 实现角色权限管理
# → 结构化澄清 → proposal.md + prd.md

/comet-flash-design add-role-permission
# → 架构 brainstorming → 概要设计 → Design Doc

/comet-flash-spec-pack add-role-permission
# → FSP 归并 → 确认 → DEV 拆分 → 确认 → tasks.md

/comet-flash-build add-role-permission
# → 选执行方式/TDD/审查模式 → plan → 逐 DEV 实现

/comet-flash-verify add-role-permission
# → 规模评估 → 4 层验收 → 用户确认 → 分支处理

/comet-flash-archive add-role-permission
# → 产物完整性检查 → 确认 → 合并 spec → 归档
```

### 已有设计文档直接写代码

```
/comet-flash-build add-xxx
# AI 读取已有 proposal + design + tasks，直接开始编码
```

### 紧急修 Bug

```
/comet-flash-hotfix 修复导出 PDF 内存溢出
# 精简 open → 修复 → 根因消除检查 → 验证 → 归档
```

### 做到一半关了，回来继续

```
/comet-flash
# 扫描所有 change，告诉你精确位置和建议下一步
```

---

## 文件约定

```
用户目录/
└── .claude/
    ├── skills/
    │   └── comet-flash/
    │       ├── comet-flash-check.sh        ← 产物可追溯校验
    │       └── company-rules-check.py      ← 代码规范硬门禁
    └── rules/
        ├── company-rules.md                ← C++/Qt/SQLite/Git 规范
        ├── comet-phase-guard.md            ← 阶段防漂移规则
        └── local-first.md                  ← 本地技术栈检测

项目/
├── openspec/
│   └── changes/
│       ├── add-xxx/
│       │   ├── proposal.md          ← open
│       │   ├── prd.md               ← open（推荐）
│       │   ├── requirements-mapping.md ← open（推荐）
│       │   ├── design.md            ← design（高层摘要）
│       │   ├── .comet/handoff/
│       │   │   └── brainstorm-summary.md ← design（检查点）
│       │   ├── specs/
│       │   │   ├── fsp-001-认证.md   ← spec-pack（FSP）
│       │   │   └── fsp-002-授权.md
│       │   ├── devs/
│       │   │   ├── dev-001-任务书.md ← spec-pack（DEV）
│       │   │   └── dev-002-任务书.md
│       │   ├── tasks.md             ← spec-pack（索引）
│       │   └── verify-report.md     ← verify
│       └── archive/
│           └── add-xxx-20260101/    ← archive
└── docs/
    └── superpowers/
        ├── specs/
        │   └── YYYY-MM-DD-<topic>-design.md  ← Design Doc
        ├── plans/
        │   └── YYYY-MM-DD-<feature>.md       ← Plan
        └── reports/
            └── YYYY-MM-DD-<name>-verify.md   ← 验证报告
```

---

## 原理

**没有状态机、没有 guard 脚本、没有自动推进。**

核心循环：**读文件 → 判断阶段 → 做事 → 产出物 → 用户确认 → 运行 `comet-flash-check.sh` → 校验通过 → 继续或暂停**

每个阶段结束时，`comet-flash-check.sh <name> <phase>` 做硬校验——用 `ls` 扫描文件系统确认所有可追溯产物实际存在。不是 AI "觉得"存在，是操作系统告诉你存在。这替代了完整版 Comet 的 `comet-guard --apply`，但只有 1/20 的体积。

所以：

- 删除 `proposal.md` → 相当于回到 open
- 创建 `design.md` → 相当于完成 design
- 跳过 design 直接 build → AI 提醒但不阻止

**你删什么就退回到什么，你写什么就前进到什么。**
