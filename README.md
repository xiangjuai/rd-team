# 🏗️ 研发团队 (Dev Team)

> **把 8 个 AI Agent 编排成强矩阵开发团队**——输入一句话需求，8 步全流程，契约驱动开发，交付完整软件产品。

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Claude Code](https://img.shields.io/badge/Claude%20Code-Skill-orange)](https://claude.ai/code)

[特性](#-核心特性) · [快速开始](#-快速开始) · [安装](#-安装) · [开发流程](#-开发流程) · [FAQ](#-faq)

---

## ✨ 核心特性

| 特性 | 说明 |
|------|------|
| 🔗 **契约驱动开发** | API 契约、DB Schema、技术规范三份文件是"法律"，所有代码严格对齐，不偏不倚 |
| 🔄 **任务级 QA 验证** | 每完成一个 API / 一个页面，立即由 QA agent 逐项核对，通过才进入下一个任务 |
| 🎨 **自动原型** | 从需求直接生成可交互原型，前端从原型提取设计 token，1:1 还原 |
| 🛡️ **全链路安全检查** | OWASP Top 10 + STRIDE 威胁建模，上线前自动审计 |
| 🔁 **断点恢复** | 中断后重启自动检测进度，从上次中断处继续，不重复工作 |
| 🚦 **重试上限保护** | 每个环节最多重试 3 次，防止死循环，超限后主动向用户报告 |

---

## 👥 开发团队

| 角色 | Agent | 职责 | 口头禅 |
|------|-------|------|--------|
| 🎯 项目经理 | `project-commander` | 需求拆解、任务分发、进度管控 | *"按契约交付，用证据说话。"* |
| 📋 产品经理 | `product-manager` | PRD + 可交互原型 | *"定义清楚做什么，比怎么做更重要。"* |
| 🏗️ 软件架构师 | `software-architect` | 技术选型、API 契约、DB Schema | *"契约文件即法律。"* |
| 🗄️ 数据库工程师 | `database-optimizer` | Schema 验证、DDL 产出 | *"表结构错了，代码写得再好也是白搭。"* |
| ⚙️ 后端工程师 | `backend-architect` | 逐接口实现 API + 业务逻辑 | *"API_SPEC.md 怎么定义，我就怎么写。"* |
| 🖥️ 前端工程师 | `frontend-developer` | 页面还原 + 接口联调 | *"像素对齐设计稿，字段对齐契约档。"* |
| 🔍 QA 工程师 | `testing-evidence-collector` | 逐任务验证、证据收集 | *"没证据就是没验证。"* |
| 🛡️ 安全工程师 | `security-engineer` | 安全审计、漏洞评估 | *"信任用户输入是最大的漏洞。"* |
| ✅ 验收官 | `reality-checker` | 最终验收、上线裁决 | *"上线不是目的，交付合格的才叫上线。"* |

---

## 🔄 开发流程

```mermaid
graph TD
    S1[步骤一: 项目初始化] --> S2[步骤二: PRD + 原型]
    S2 -->|🔴 用户确认| S3[步骤三: API 契约 + DB Schema + 技术规范]
    S3 -->|🔴 用户确认| S4[步骤四: DB Schema 验证 + DDL]
    S4 --> S5[步骤五: 后端逐接口开发 + QA]
    S5 --> S6[步骤六: 前端页面还原 + 接口联调 + QA]
    S6 --> S7[步骤七: 安全审计 + 修复]
    S7 --> S8[步骤八: 最终验收]
    S8 -->|✅ READY| DONE[🎉 交付]
    S8 -->|❌ NEEDS_WORK| S5
```

8 个步骤，2 个用户确认节点（步骤二 + 步骤三），3 个 QA 循环（后端 → 前端 → 安全），最终验收合格后交付。

---

## 📦 安装

### 前置条件

- [Claude Code](https://claude.ai/code) 已安装
- Git

### Step 1：克隆项目

```bash
git clone <repo-url> rd-team
cd rd-team
```

### Step 2：安装（任选一种方式）

#### 方式 A：install.sh 一键安装（推荐）

```bash
# 自动检测已安装的工具并安装
./install.sh

# 或者指定目标工具
./install.sh --tool claude-code    # 仅安装到 Claude Code
./install.sh --tool codex          # 仅安装到 Codex

# 查看帮助
./install.sh --help
```

`install.sh` 支持以下选项：

| 选项 | 说明 |
|------|------|
| `--tool claude-code` | 安装 Agent→`~/.claude/agents/rd-team/`，Skill→`~/.claude/skills/rd-team/` |
| `--tool codex` | 转换并安装到 `~/.codex/skills/rd-team/` |
| `--interactive` | 交互式选择安装目标 |
| `--no-interactive` | 非交互模式，自动检测已安装工具 |
| `--help` | 查看帮助 |


#### 方式 B：手动复制

```bash
# 安装 Skill
cp -r skills/rd-team ~/.claude/skills/rd-team

# 安装 Agents
cp -r agents ~/.claude/agents/rd-team
```

### Step 3：验证安装

在 Claude Code 中输入：

```
/发财
```

如果看到项目经理的响应，说明安装成功。

---

## 🚀 快速开始

### 触发一个项目

在 Claude Code 中输入以下任一命令：

```
/帮我召唤高级项目团队
/帮我开发一个软件项目
```

然后描述你的需求，例如：

> 帮我开发一个在线书店，用户可以浏览图书、加入购物车、下单购买，管理员可以管理图书和订单。

### 接下来会发生什么

1. **项目经理**接手你的需求，创建项目骨架
2. **产品经理**产出 PRD 和可交互原型 → 暂停等你确认
3. **架构师**产出技术契约 → 暂停等你确认
4. 之后自动推进：DB 验证 → 逐个接口开发+QA → 安全审计 → 最终验收
5. 验收通过，项目交付

### 指定技术栈

如果想指定技术栈（如 Java + MySQL）：

> 帮我开发一个在线书店，要求用 Java SpringBoot + MySQL + React

### 跳过确认

如果不想在步骤二/三暂停：

> 帮我开发一个在线书店，跳过 PRD 确认和技术文档确认

---

## 📂 目录结构

```
rd-team/
├── README.md                       # 本文件
├── install.sh                      # 安装脚本
├── skills/
│   └── rd-team/
│       └── SKILL.md                # 项目经理 Skill 定义（核心编排逻辑）
└── agents/
    ├── product-manager.md          # 产品经理 Agent 定义
    ├── software-architect.md       # 软件架构师 Agent 定义
    ├── database-optimizer.md       # 数据库工程师 Agent 定义
    ├── backend-architect.md        # 后端工程师 Agent 定义
    ├── frontend-developer.md       # 前端工程师 Agent 定义
    ├── testing-evidence-collector.md # QA 工程师 Agent 定义
    ├── security-engineer.md        # 安全工程师 Agent 定义
    ├── reality-checker.md          # 验收官 Agent 定义
    └── templates/
        ├── API_SPEC_TEMPLATE.md
        ├── DATABASE_SCHEMA_SPEC_TEMPLATE.md
        └── TECH_DESIGN_SPEC_TEMPLATE.md
```

### 运行时项目骨架

当项目经理启动一个项目后，会在当前目录创建：

```
<项目目录>/
├── frontend/                       # 前端代码
├── backend/                        # 后端代码
├── docs/                           # 所有契约文件与报告
│   ├── PRD.md                      # 产品需求文档
│   ├── API_SPEC.md                 # API 契约（接口定义）
│   ├── DATABASE_SCHEMA_SPEC.md     # 数据库 Schema 定义
│   ├── TECH_DESIGN_SPEC.md         # 技术规范

│   ├── DATABASE_SCHEMA_SPEC_DDL.sql # 建表 DDL
│   ├── API_INTERFACE_CHECKLIST.md   # 接口调度清单
│   ├── BACKEND_WORK_PROGRESS.md    # 后端进度跟踪
│   ├── FRONTEND_WORK_PROGRESS.md   # 前端进度跟踪
│   ├── TEST_REPORT.md              # QA 验证报告
│   ├── SECURITY_REPORT.md          # 安全审计报告
│   └── ACCEPTANCE_REPORT.md        # 最终验收报告
└── product-design/                 # 原型文件
    ├── frontend/                   # 前台原型
    └── backend/                    # 后台原型
```

---

## 📋 中间产物一览

| 步骤 | 产物 | 产出者 |
|------|------|--------|
| 二 | `docs/PRD.md` + 可交互原型 | product-manager |
| 三 | `docs/API_SPEC.md` | software-architect |
| 三 | `docs/DATABASE_SCHEMA_SPEC.md` | software-architect |
| 三 | `docs/TECH_DESIGN_SPEC.md` | software-architect |
| 3.5 | `docs/API_INTERFACE_CHECKLIST.md` | project-commander |
| 四 | `docs/DATABASE_SCHEMA_SPEC_DDL.sql` | database-optimizer |
| 五 | `docs/BACKEND_WORK_PROGRESS.md` | backend-architect |
| 六 | `docs/FRONTEND_WORK_PROGRESS.md` | frontend-developer |
| 五/六 | `docs/TEST_REPORT.md` | testing-evidence-collector |
| 七 | `docs/SECURITY_REPORT.md` | security-engineer |
| 八 | `docs/ACCEPTANCE_REPORT.md` | reality-checker |

---

## 🔧 断点恢复

如果项目中途中断（如 Claude Code 重启），再次触发后会**自动检测进度**并从断点继续：

1. 读取 `BACKEND_WORK_PROGRESS.md` 和 `FRONTEND_WORK_PROGRESS.md`，找到第一个未完成的任务
2. 如果步骤五/六有未完成任务 → 从对应任务继续
3. 如果缺少 `ACCEPTANCE_REPORT.md` → 从步骤七继续
4. 如果缺少 API 契约 → 从步骤三继续
5. 如果缺少 PRD → 从步骤二继续

无需手动指定从哪开始。

---


## ❓ FAQ

<details>
<summary><strong>重试 3 次都失败了怎么办？</strong></summary>

项目经理会暂停并向你报告具体失败原因（哪个 agent、哪个任务、什么错误）。你需要根据报告判断是需求问题还是环境问题，修正后可以重新触发继续。
</details>

<details>
<summary><strong>可以修改中间产物（PRD / API 契约）吗？</strong></summary>

可以。在步骤二和步骤三的用户确认节点，你可以提出修改意见，项目经理会调用对应 agent 做最小化修改。你也可以在任何时候直接编辑 `docs/` 下的文件，但注意下游产物可能需要同步更新。
</details>

<details>
<summary><strong>怎么只做部分步骤？</strong></summary>

在触发时明确说明即可。例如：
- "只帮我产出 PRD 和原型" （只执行到步骤二）
- "已有了 API 契约，直接开始后端开发" （从步骤五开始）
</details>

<details>
<summary><strong>支持哪些技术栈？</strong></summary>

架构师会根据 PRD 的产品形态自动推荐技术栈（前端 React/Vue/Next.js，后端 Node.js/Go/Python/Java，数据库 PostgreSQL/MySQL），你也可以在需求中指定具体技术栈。
</details>

<details>
<summary><strong>Agent 会不会自己写代码？项目经理写代码吗？</strong></summary>

**会。** 后端、前端 agent 会实际编写业务代码，数据库 agent 编写 DDL。**项目经理不写代码**——它只负责调度和任务分发。

如果 agent 调度失败（模型不可用等），项目经理会向你报告，绝不会自己替代 agent 写代码。
</details>

---

## 📄 License

MIT
