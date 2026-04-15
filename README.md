# Blueprint Skill

[![Claude Code](https://img.shields.io/badge/Claude_Code-skill-8c9bf5?style=for-the-badge&logo=data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0id2hpdGUiPjxwYXRoIGQ9Ik0xMiAyQzYuNDggMiAyIDYuNDggMiAxMnM0LjQ4IDEwIDEwIDEwIDEwLTQuNDggMTAtMTBTMTcuNTIgMiAxMiAyem0wIDE4Yy00LjQyIDAtOC0zLjU4LTgtOHMzLjU4LTggOC04IDggMy41OCA4IDgtMy41OCA4LTggOHoiLz48L3N2Zz4=)](https://docs.anthropic.com/en/docs/claude-code)
[![Natural Language](https://img.shields.io/badge/language-natural_language-cc785c?style=for-the-badge)](.)
[![AI Runtime](https://img.shields.io/badge/runtime-AI_agent-10a37f?style=for-the-badge)](.)

**[English](#what-is-a-blueprint)** · **[中文](#什么是-blueprint)**

> Structured programs written in natural language — for AI runtimes like Claude Code.

A skill is a function. A Blueprint is a **program**: it has state, control flow, typed data interfaces, orchestration logic, and can coordinate multiple agents over long-running tasks.

The relationship between a skill and a Blueprint is like the relationship between a script and a codebase.

---

## What is a Blueprint?

Blueprints bring software engineering structure to natural language programs. Instead of writing a single prompt, you decompose your task into modules with explicit contracts, shared methodology, and declared autonomy levels.

```
onboard/
├── SKILL.md                 # Entrypoint — routes commands
├── scan.md                  # Command: scan the repo
├── quiz.md                  # Command: generate onboarding questions
├── report.md                # Command: produce onboarding report
├── contracts/               # Typed data flowing between modules
│   └── facts.md
└── stdlib/                  # Shared methodology
    └── extraction-rules.md
```

### Core Concepts

| Codebase Concept | Blueprint Equivalent | Purpose |
|---|---|---|
| `main()` | Root `SKILL.md` | Handle user intent or route to commands |
| Type definitions | `contracts/` directory | Define data shapes between modules |
| Standard library | `stdlib/` directory | Reusable methodology shared across modules |
| Modules | Command `.md` files or sub-skill directories | Self-contained units of functionality |
| Control flow | Orchestration specs in stdlib | Agent lifecycle, branching, merging |
| Config | Context & precondition checks | Runtime state detection and adaptation |


## How It Works

```mermaid
graph TD
    A[User Intent] --> B{SKILL.md<br/>Entrypoint}
    B -->|parse command| C[Command Module]
    C -->|load| D[stdlib/methodology.md]
    C -->|read/write| E[contracts/data-type.md]

    C --> F{Autonomy Level}
    F -->|explicit| G[Execute precisely]
    F -->|guided| H[Goal + constraints]
    F -->|autonomous| I[Goal + values + guardrails]

    C -->|complex task| J{Split?}
    J -->|yes| K[Spawn Sub-agents]
    K --> L[Agent 1]
    K --> M[Agent 2]
    K --> N[Agent N]
    L & M & N --> O[Merge Results]
    J -->|no| P[Process Directly]

    style B fill:#8c9bf5,color:#15202b
    style F fill:#cc785c,color:#fff
    style J fill:#10a37f,color:#fff
```


## Architecture Patterns

Blueprints follow one of five proven patterns:

| Pattern | Use When | Example |
|---|---|---|
| **Command Suite** | Multiple commands sharing methodology | `build`, `check`, `update`, `render` |
| **Pipeline** | Data flows through sequential stages | ingest → classify → enrich → publish |
| **Recursive Processor** | Decompose, process in parallel, merge | Large codebase analysis |
| **Monitor / Daemon** | Periodic execution + change detection | Drift detector on cron |
| **Hybrid** | Combinations of the above | Command suite with recursive build |


## The Autonomy Spectrum

Every step in a Blueprint declares how much judgment the AI exercises:

```
┌─────────────────────────────────────────────────────┐
│  explicit        guided          autonomous          │
│  "Do this"       "Achieve this   "Achieve this       │
│                   within these    goal. Here are      │
│                   constraints"    the values"         │
│                                                       │
│  Zero variance   Low variance    High variance       │
│  Script-like     Domain work     Creative work       │
└─────────────────────────────────────────────────────┘
```

This is what makes Blueprints different from both traditional code (fully explicit) and raw prompting (fully autonomous). You choose the right level per step.


## Quick Start

### Install

Clone this repo into your Claude Code skills directory:

```bash
# Clone the repo
git clone https://github.com/waynewangyuxuan/BluePrint-Skill.git

# Copy the blueprint-creator skill into your project
cp -r BluePrint-Skill/blueprint-creator/ your-project/.claude/skills/blueprint-creator/
```

### Usage

In Claude Code, invoke the skill:

```
/blueprint-creator
```

Or describe what you need:

```
"Build me a Blueprint for a code review pipeline with 4 stages"
"Create a multi-command skill suite for managing database migrations"
"I need a recursive processor that analyzes a monorepo"
```

The skill walks you through intent capture, architecture design, contract definition, command writing, and entrypoint creation.


---


## 什么是 Blueprint？

Skill 是函数，Blueprint 是**程序**——它有状态、控制流、类型化的数据接口、编排逻辑，并能协调多个 AI Agent 执行长时间任务。

Skill 和 Blueprint 的关系，就像脚本和代码库的关系。

### 核心概念

| 代码概念 | Blueprint 等价物 | 用途 |
|---|---|---|
| `main()` 入口 | 根 `SKILL.md` | 处理用户意图或路由到命令 |
| 类型定义 | `contracts/` 目录 | 定义模块间的数据结构 |
| 标准库 | `stdlib/` 目录 | 跨模块共享的方法论 |
| 模块 | 命令 `.md` 文件或子技能目录 | 独立的功能单元 |
| 控制流 | stdlib 中的编排规范 | Agent 生命周期、分支、合并 |

### 自主性光谱

每一步都声明 AI 行使多少判断力：

- **explicit（显式）**——"照做"。零方差，类似脚本执行
- **guided（引导）**——"在约束内达成目标"。低方差，领域工作
- **autonomous（自主）**——"达成目标，这是价值观"。高方差，创造性工作

### 快速开始

```bash
# 克隆仓库
git clone https://github.com/waynewangyuxuan/BluePrint-Skill.git

# 将 blueprint-creator 复制到你的项目中
cp -r BluePrint-Skill/blueprint-creator/ your-project/.claude/skills/blueprint-creator/
```

在 Claude Code 中使用：

```
/blueprint-creator
```

或直接描述需求：

```
"帮我创建一个代码审查流水线的 Blueprint"
"构建一个管理数据库迁移的多命令技能套件"
"我需要一个递归处理器来分析 monorepo"
```


---

<p align="center"><sub>Built for AI runtimes. Written in natural language. Structured like software.</sub></p>
