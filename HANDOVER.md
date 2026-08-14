# Comet Flash — 维护者交接文档

> 写给接手 Comet Flash 的开发者。覆盖架构、设计决策、维护操作和已知坑。

---

## 1. 一句话定义

Comet Flash 是完整版 Comet 的轻量替代品：**把 2MB 的状态机 + guard 脚本 + 自动推进系统，压缩成 ~500KB 的 "文件系统即状态" 模型**。用户通过 9 个 slash command 手动推进阶段，产物文件的存在与否就是状态。工作流严谨性（brainstorming 深度、验收分层、确认点）+ 规范硬门禁完整保留。

---

## 2. 仓库地图

```
comet-flash/
│
├── skills/                              ← 核心：9 个 slash command 的 SKILL.md
│   ├── comet-flash/                     ← 路由器（纯诊断，只读，不写文件）
│   ├── comet-flash-open/                ← 需求澄清：proposal.md + prd.md + 需求映射
│   ├── comet-flash-design/              ← 技术设计：brainstorming → Design Doc + design.md
│   ├── comet-flash-spec-pack/           ← 规格拆分：FSP 归并 + DEV 任务书 + tasks.md
│   ├── comet-flash-build/               ← 最复杂的 skill：4 选 1 工作模式 + TDD + 审查
│   ├── comet-flash-verify/              ← 4 层验收：规模评估 → L1-L4 → 硬门禁 → 分支处理
│   ├── comet-flash-archive/             ← 归档：完整性检查 → spec 合并 → 目录移动
│   ├── comet-flash-hotfix/              ← Bug 修快捷：跳过 design/spec-pack，精简流程
│   └── comet-flash-tweak/               ← 小改快捷：跳过 design/spec-pack/plan，精简流程
│
├── superpowers/                         ← 通用技能库（非 Comet 专属，从 Superpowers 插件导出）
│   ├── brainstorming/                   ← design 阶段加载，方案头脑风暴
│   ├── executing-plans/                 ← build 执行方式之一
│   ├── subagent-driven-development/     ← build 执行方式之一（后台 agent 编码）
│   ├── test-driven-development/         ← TDD 方法论
│   ├── systematic-debugging/            ← 根因追踪（崩溃/测试失败时强制加载）
│   ├── writing-plans/                   ← 实现计划创建
│   ├── verification-before-completion/  ← verify 阶段加载
│   ├── requesting-code-review/          ← 代码审查
│   ├── using-git-worktrees/             ← worktree 隔离
│   ├── finishing-a-development-branch/  ← 分支合并/PR
│   ├── dispatching-parallel-agents/     ← 并行 agent 调度
│   ├── writing-skills/                  ← skill 编写方法
│   ├── receiving-code-review/           ← 接收审查反馈
│   ├── using-superpowers/               ← Superpowers 通用指南
│   └── openspec-*/                      ← OpenSpec 集成（6 个：explore/new/continue/apply/verify/archive）
│
├── rules/                               ← 4 条每轮注入的规则（软保险层）
│   ├── comet-phase-guard.md             ← 阶段感知 + 空跳检测（完整版也用）
│   ├── company-rules.md                 ← C++/Qt/SQLite/Git 规范清单
│   ├── cpp-qt-check-hard-gate.md        ← 规范双保险：写代码自检 + commit 阻断 + verify 硬门禁
│   └── local-first.md                   ← 技术栈选择优先扫本地
│
├── company-rules-check.py               ← 硬门禁脚本：全树扫描 C++/Qt + git log（1022 行）
├── comet-flash-check.sh                 ← 产物可追溯校验：ls 扫描文件系统（167 行）
├── install.ps1                          ← Windows 一键安装器（331 行）
└── README.md                            ← 用户文档
```

### 依赖关系速查

```
comet-flash (路由器，纯诊断)
    └── 读文件 → 判断阶段 → 推荐下一步

comet-flash-open
    └── 加载 openspec-explore + openspec-new-change → 写 proposal/prd/需求映射

comet-flash-design
    └── 加载 brainstorming → 写 Design Doc/design.md/brainstorm-summary

comet-flash-spec-pack
    └── 纯 comet-flash 逻辑 → 写 FSP/DEV/tasks.md（不加载外部 skill）

comet-flash-build
    ├── 加载 writing-plans（创建 plan）
    ├── 加载 executing-plans 或 subagent-driven-development（执行）
    ├── 加载 test-driven-development（如选 TDD）
    ├── 加载 systematic-debugging（异常时）
    └── 加载 requesting-code-review（审查时）

comet-flash-verify
    ├── 加载 verification-before-completion
    ├── 运行 company-rules-check.py（硬门禁）
    └── 加载 finishing-a-development-branch

comet-flash-archive
    └── 纯 comet-flash 逻辑 → openspec archive + mv + git commit

comet-flash-hotfix
    └── 跳过 design/spec-pack → 精简 open → build → verify → archive

comet-flash-tweak
    └── 跳过 design/spec-pack/plan → 精简 open → build → verify → archive
```

---

## 3. 核心架构三机制

### 3.1 文件系统即状态

完整版 Comet 用 `.comet.yaml` 状态机管理阶段（`phase: open|design|build|verify|archive`），guard 脚本做自动推进。Flash 把这个全部去掉：

- **没有 `.comet.yaml`** — 不记录 phase，不写状态
- **产物文件存在 = 阶段完成** — 有 `proposal.md` 就是 open 完成，有 `tasks.md` + Design Doc 就是 design/spec-pack 完成
- **删除即回退** — 删掉 `design.md` 就相当于退回到 open
- **不阻止跳阶段** — 用户跳过 design 直接 build，AI 提醒但不拦截

这意味着一件事：**`comet-flash-check.sh` 的 ls 扫描是整个系统唯一的 "状态源"**。

### 3.2 软硬双保险

| | 软保险 | 硬保险 |
|---|---|---|
| **机制** | 4 条 `.md` 规则每轮注入 system prompt | `company-rules-check.py` 全树机械扫描 |
| **执行者** | AI（自觉遵守） | Python 脚本（机械规则） |
| **时机** | 每次对话 | verify 阶段 |
| **阻断方式** | 无强制力 | 退出码 1 → 验证失败 → 必须修 |
| **覆盖范围** | C++/Qt/SQLite/Git 全部规则 | 22 条规则 × 全树源码 + 最近 30 条 commit |

脚本的核心是**先掩码后匹配**：`mask_code()` 把字符串、注释、字符字面量替换为占位符，然后在掩码后的内容上跑正则。这避免了 "注释里的 Tab" 或 "字符串里的 `reinterpret_cast`" 误报。

### 3.3 Skill 调用链

Flash 的 skill 不包含具体工作逻辑——它们只是 **入口 + 流程编排**。实际工作由 Superpowers skill 完成：

- **写代码** → `executing-plans` / `subagent-driven-development`
- **设计方案** → `brainstorming`
- **调试** → `systematic-debugging`
- **验证** → `verification-before-completion`
- **审查** → `requesting-code-review`

这意味着：**Superpowers skill 的质量直接影响 Flash 的质量**。如果某个 Superpowers skill 被更新或损坏，对应的 Flash 阶段会出问题。

---

## 4. 与完整版 Comet 的关系

### 4.1 对比表

| 维度 | 完整版 Comet | Comet Flash |
|------|-------------|-------------|
| **skill 前缀** | `comet-*` | `comet-flash-*` |
| **状态管理** | `.comet.yaml` + `comet-state` 脚本 | 文件系统（产物存在 = 状态） |
| **阶段推进** | `comet-guard --apply` 自动 | 用户手动执行下一个 `/comet-flash-xxx` |
| **阶段守卫** | guard 脚本硬拦截（不允许跨阶段操作） | 提醒但不拦截 |
| **handoff** | `comet-handoff <name> design --write` | 无（brainstorm-summary 替代） |
| **上下文恢复** | `comet-state check --recover` | 无（文件系统本身就是状态） |
| **自动决策** | auto 模式：GLM 决策 19 个自动点 | 无 auto 模式 |
| **阶段数量** | open/design/spec-pack/build/verify/archive | 相同 6 个 |
| **安装体积** | ~2MB | ~500KB |
| **共存** | 可以 | skill 前缀不同，完全共存不冲突 |

### 4.2 什么场景用哪个

| 场景 | 推荐 |
|------|------|
| 严格流程审计、需要不可篡改的阶段追踪 | 完整版 Comet |
| 小团队、快速迭代、不想被流程绑住 | Comet Flash |
| CI/CD 集成、自动化流水线 | 完整版 Comet |
| 个人项目、原型开发 | Comet Flash |
| 已有完整版 Comet 的项目 | 可以在同一个项目混用（skill 名不冲突） |

### 4.3 规则共享

完整版和 Flash 共享同一套规则文件（`comet-phase-guard.md`、`company-rules.md`、`local-first.md`、`cpp-qt-check-hard-gate.md`）。更新规则时需要确认两边的 CLAUDE.md `@` 引用路径一致。

---

## 5. 关键设计决策

### 5.1 为什么不做状态机

**设计哲学：用户可控 > 流程严谨。** 完整版的状态机在严格项目中是优势，但对小团队和个人开发是负担。Flash 选择 "文件删了就回退，文件写了就前进" 的极简模型，代价是放弃了 guard 脚本的硬拦截和 auto 模式的自动决策。

### 5.2 为什么 skill 前缀用 `comet-flash-*`

避免和完整版的 `comet-*` 冲突。两个版本可以同时安装在同一个 `~/.claude/skills/` 下，互不干扰。用户可以在同一个项目中混用两个版本（虽然不推荐）。

### 5.3 为什么 superpowers 是本地导出而非走插件市场

因为 **DeepSeek API 的兼容性问题**导致 Claude Code 插件市场在部分环境下不可用。安装脚本（`install.ps1` Step 3）直接从本地 `superpowers/` 目录拷贝到 `~/.claude/skills/`，跳过插件市场。

这意味着：**要更新 Superpowers skill，需要更新 `superpowers/` 目录并重新打包分发**。

### 5.4 为什么 build 阶段不跑 company-rules-check.py

硬门禁统一放到 verify 阶段。build 阶段只做语义审查（`requesting-code-review`），不做机械规则扫描。这样 build 可以快速迭代，verify 再一次性做硬检查。如果 build 阶段就跑 checker，频繁的中断会打乱编码节奏。

### 5.5 为什么 checker 脚本放在 `skills/comet-flash/` 下

安装时 `install.ps1` Step 5 把它们拷到 `~/.claude/skills/comet-flash/`，方便 skill 用固定路径引用（`bash ~/.claude/skills/comet-flash/comet-flash-check.sh`）。这个路径硬编码在所有 9 个 skill 的 SKILL.md 中。如果要改路径，需要同步改 9 个文件 + install.ps1。

---

## 6. 维护指南

### 6.1 新增一个阶段 skill

1. 在 `skills/` 下建目录：`skills/comet-flash-<新阶段>/`
2. 写 `SKILL.md`：
   - yaml frontmatter: `name` + `description`
   - 正文：分步指令，明确每一步的输入、操作、产物
   - 阻塞点标注 `（阻塞点）`
   - 最后一步必须运行 `comet-flash-check.sh`
   - 结尾写 "下一步" 建议，但标注 **不自动调用下一阶段**
3. 把新 skill 名加到 `install.ps1` 的 `$flashSkills` 数组（Step 6 自检）
4. 如果新阶段有产物，在 `comet-flash-check.sh` 的 `case "$PHASE"` 中加新的 phase 分支
5. 更新本文件的仓库地图

### 6.2 修改一个现有 skill

1. 找到 `skills/comet-flash-<阶段>/SKILL.md`
2. 改分步逻辑
3. 如果改了产物要求，同步更新 `comet-flash-check.sh` 对应 phase 的 `required()` / `recommended()` 调用
4. 如果改了依赖的 Superpowers skill，确认 `superpowers/` 目录里有那个 skill

### 6.3 更新公司规则

场景：产品要求加一条新规范（比如 "禁止使用 `goto`"）。

1. **软保险**：在 `rules/company-rules.md` 和 `rules/cpp-qt-check-hard-gate.md` 中加条目
2. **硬保险**：在 `company-rules-check.py` 中：
   - `_build_rules()` 加一条 rule（`id`、`detector`、`message` 等）
   - 写对应的 `_detect_xxx()` 函数
   - 在 `LINE_DETECTORS` 或 `PROJECT_DETECTORS` 注册
3. 测试：找一段有 `goto` 的代码跑 `python company-rules-check.py --format text`

### 6.4 测试改动

```bash
# 测试产物校验（6 个阶段各跑一次）
bash comet-flash-check.sh <测试-change> open
bash comet-flash-check.sh <测试-change> design
bash comet-flash-check.sh <测试-change> spec-pack
bash comet-flash-check.sh <测试-change> build
bash comet-flash-check.sh <测试-change> verify
bash comet-flash-check.sh <测试-change> archive

# 测试代码规范检查
python company-rules-check.py --format text          # 文本输出
python company-rules-check.py --format json          # JSON 输出（给 AI 消费）
python company-rules-check.py --severity block       # 只看 block 级别

# 测试安装脚本
powershell -ExecutionPolicy Bypass -File install.ps1
powershell -ExecutionPolicy Bypass -File install.ps1 -SkipDeps  # 跳过依赖安装
```

### 6.5 打包发布

1. 确认所有 skill + superpowers + rules + 脚本的最新版本在仓库里
2. 整个目录打 zip（不要包含 `.git` 如果有的话）
3. 用户解压后跑 `install.ps1` 即可
4. 如果已安装过，install.ps1 会自动覆盖旧版本（Step 2-3 的 `Remove-Item` + `Copy-Item`）

---

## 7. 硬编码路径清单

以下路径硬编码在多个文件中，改动时需要全局搜索替换：

| 路径 | 出现位置 |
|------|---------|
| `~/.claude/skills/comet-flash/comet-flash-check.sh` | 9 个 SKILL.md 的 Step 5/6 |
| `~/.claude/skills/comet-flash/company-rules-check.py` | `comet-flash-verify/SKILL.md` |
| `openspec/changes/<name>/` | 所有 9 个 SKILL.md + `comet-flash-check.sh` |
| `docs/superpowers/specs/` | `comet-flash-design/SKILL.md` + `comet-flash-check.sh` |
| `docs/superpowers/plans/` | `comet-flash-build/SKILL.md` + `comet-flash-check.sh` |
| `docs/superpowers/reports/` | `comet-flash-verify/SKILL.md` + `comet-flash-check.sh` |
| `openspec/changes/archive/` | `comet-flash-archive/SKILL.md` + `comet-flash-check.sh` |

---

## 8. 已知坑

### 8.1 Bash 依赖

`comet-flash-check.sh` 是 Bash 脚本，Windows 上需要 Git Bash 或 WSL。如果用户的 Bash 不可用，所有阶段的最后一步校验都会失败。`install.ps1` Step 0 会检测但只 warn 不 block。

### 8.2 Python + PyYAML

`company-rules-check.py` 需要 Python 3 + PyYAML。虽然 PyYAML 目前只用于 JSON 输出的 `json.dumps`（标准库），但 `install.ps1` 也会尝试安装它。未来如果 checker 加了 YAML 配置读取就需要它。

### 8.3 Superpowers skill 覆盖

`install.ps1` Step 3 会把 `superpowers/` 目录下的 skill 覆盖安装到 `~/.claude/skills/`。如果用户已经通过插件市场安装了同名的 Superpowers skill，Flash 的本地版本会覆盖它。反过来，如果用户后来通过插件市场更新了 Superpowers，Flash 的旧版本还在 `superpowers/` 目录里没有同步。

### 8.4 comet-flash-check.sh 的 glob 在 Windows 上的行为

脚本使用了 `ls $pattern` 做 glob 匹配（第 56 行）。这在 Git Bash 上通常正常，但在某些 Windows Bash 实现中可能因为路径分隔符 `/` vs `\` 或中文文件名（`任务书.md`）编码问题失败。

### 8.5 company-rules-check.py 的 base_ref 读取

Checker 从 `.comet.yaml` 读取 `base_ref` 来确定 git log 范围（`base_ref..HEAD`）。但 Flash 项目没有 `.comet.yaml`——这是完整版 Comet 的概念。如果 Flash 的 build skill 写了 plan 文件（yaml frontmatter 含 `base-ref`），checker 不会读 plan 文件，只会找 `.comet.yaml`。这意味着 **Flash 的 git commit 检查可能扫描不到基准范围，退化为扫描最近 30 条**。

### 8.6 中文文件名

DEV 任务书的文件名是 `dev-001-任务书.md`（包含中文）。`comet-flash-check.sh` 的 glob 模式 `$CHANGE_DIR/devs/dev-"*"任务书.md` 在部分 shell 环境下可能匹配不到。这是目前已知最脆弱的路径。

### 8.7 没有 "继续上次" 机制

Flash 没有完整版的 `comet-state check --recover`。如果 AI 对话上下文被压缩，之前做到哪一步了全靠文件系统上的产物来推断——`/comet-flash` 路由器会扫描产物来推荐。但如果用户手动改了文件（比如删了 `tasks.md` 但保留了 devs/），路由器会认为缺失 tasks.md 建议跑 spec-pack，而实际上 devs 已经有了。

---

## 9. 文件大小参考

| 文件 | 行数 | 说明 |
|------|------|------|
| `company-rules-check.py` | ~1022 | 最大的单文件，12 节，22 条规则 |
| `install.ps1` | ~331 | Windows 安装器，6 步 |
| `comet-flash-check.sh` | ~167 | 产物校验，6 个 phase case |
| 每个 SKILL.md | 150-260 | comet-flash-build 最长（~180 行） |
| 每个 Superpowers SKILL.md | 各异 | brainstorming 最大（含子文件） |

---

## 10. 快速排查

| 症状 | 先查 |
|------|------|
| 某个阶段结束后 checker 报 FAIL | `comet-flash-check.sh` 对应 phase 的 `required()` 文件是否真的存在 |
| 公司规则检查没拦到违规代码 | `company-rules-check.py` 对应 detector 的正则是否正确，NOLINT 是否误抑制 |
| 安装后 skill 不生效 | `~/.claude/skills/comet-flash-*/SKILL.md` 是否存在，yaml frontmatter `name` 是否正确 |
| Superpowers skill 行为异常 | `~/.claude/skills/<skill-name>/SKILL.md` 是否被 Flash 的旧版覆盖了 |
| build 阶段的 git commit 检查不准确 | plan 文件里有没有 `base-ref`，checker 能不能找到 `.comet.yaml` |
| Windows 上 checker 脚本报错 | 是否用了 Git Bash，中文文件名是否乱码 |
