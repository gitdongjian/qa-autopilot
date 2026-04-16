# qa-autopilot

**AI-driven full-cycle webapp QA — one command to explore, test, and report.**

[![Version](https://img.shields.io/badge/version-1.0.0-blue)](#changelog)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![skills.sh](https://img.shields.io/badge/skills.sh-qa--autopilot-purple)](https://skills.sh/)
[![Agents](https://img.shields.io/badge/agents-Claude%20%7C%20Cursor%20%7C%20Codex%20%7C%20Windsurf%20%7C%20Gemini-orange)](#installation)

---

## The Problem

Testing a webapp today means juggling disconnected tools:

| What You Need | What Exists | The Gap |
|--------------|-------------|---------|
| Find visual/UX bugs | Exploratory testing tools | No regression scripts generated |
| Automate regression | Playwright/Cypress scripts | Miss visual/UX issues entirely |
| Plan test coverage | Test case generators | Don't actually execute tests |
| Compare with manual QA | Nothing | Manual effort to map coverage |

**You end up switching between 3-4 tools, manually bridging them, losing context at every handoff.**

## The Solution

QA Autopilot chains everything into one automated pipeline:

```
/qa-autopilot "User Management" http://localhost:3000/users
```

That single command triggers:

```
Recon ──→ Explore ──→ Plan ──→ Script ──→ Report
  │          │          │         │          │
  AI sees    AI clicks  Generates Playwright Dogfood report
  real DOM   everything test cases auto-runs  + JSON/Excel
```

## Key Highlights

### 1. AI Sees What Users See
Uses accessibility tree snapshots (not source code) to understand the real rendered page. No more "works in code, broken in browser."

### 2. Finds Bugs Playwright Can't
AI exploratory testing catches visual overflow, dirty test data, missing truncation, UX issues — things that functionally "pass" but look broken.

### 3. Adapts to Any Page Type
Not just CRUD. Auto-detects and applies the right testing strategy:

| Page Type | Testing Strategy |
|-----------|-----------------|
| CRUD / Admin | Forms, validation, field boundaries, CRUD flows |
| Dashboard | Chart rendering, filters, empty states, extreme data |
| Multi-Step Wizard | Flow completion, back navigation, step guards |
| Content / Landing | Responsive layout, links, accessibility, SEO |

### 4. API-Aware Verification
Three strategies based on your architecture:

| Backend | Strategy |
|---------|----------|
| REST API | API creates data → UI verifies display → API confirms persistence |
| GraphQL | Mutations for setup → UI interaction → Queries for verification |
| No API (SSR/BFF) | Full UI-only flow with careful state tracking |

### 5. Pilot-Validated on Real App
Validated on a real enterprise application (single-app pilot, results vary by architecture):
- **128 automated test cases** across 6 modules
- **96.9% pass rate** on first run
- **5 UI/UX issues** found that pure Playwright missed
- **Gap analysis** against 334 manual QA cases → 60% automatable

## Who Is This For?

| Audience | How QA Autopilot Helps |
|----------|----------------------|
| **Developers with no QA team** | Get professional-grade QA coverage without hiring |
| **QA engineers** | Automate repetitive regression, focus on exploratory creativity |
| **Small teams shipping fast** | One command replaces a 3-4 tool workflow |
| **Teams adding automation to manual QA** | Gap analysis shows exactly what to automate next |

**Prerequisites**: Comfort with CLI, Python, and basic web testing concepts. Playwright experience helps but isn't required — the skill generates scripts for you.

## Quick Start

```bash
# Prerequisites (all agents)
npm i -g agent-browser && agent-browser install
pip install playwright && playwright install chromium

# Install — Claude Code
npx skills add gitdongjian/qa-autopilot -g -y

# Install — Cursor / Continue / Windsurf / Codex / Gemini
# Copy SKILL.md to your agent's rules directory (see Installation below)

# Run (Claude Code)
/qa-autopilot "User Management" http://localhost:3000/users

# Run (other agents)
# Ask: "Follow qa-autopilot to test User Management at http://localhost:3000/users"
```

## Options

```
/qa-autopilot <feature> <url> [options]
```

| Option | Description | Default |
|--------|-------------|---------|
| `--mode` | `explore` / `regression` / `full` | `full` |
| `--start` | Local server start command | — |
| `--port` | Server port | — |
| `--api` | REST or GraphQL base URL | — |
| `--auth` | `"user/pass"`, `"token:xxx"`, `"state:file.json"` | — |
| `--report` | `json`, `markdown`, `excel`, `all` | `json+markdown` |
| `--manual-cases` | File for gap analysis vs manual QA | — |

## Output

Two complementary reports:

| Report | What It Catches | Format |
|--------|----------------|--------|
| **Dogfood Report** | Visual bugs, UX issues, dirty data, layout problems | Markdown + screenshots + video |
| **Regression Results** | Functional failures, validation gaps, API mismatches | JSON (default) / Excel (optional) |

See [examples/](examples/) for sample reports.

## What Dogfood Finds vs What Playwright Finds

| AI Exploratory (Dogfood) | Scripted Regression (Playwright) |
|--------------------------|----------------------------------|
| Long text overflows table layout | CRUD operations work correctly |
| Test data visible in environment | Field validation rules enforced |
| Missing text truncation | API responses match expectations |
| UX issues (generous char limits) | State transitions are valid |
| Empty identifier fields | Pagination and sorting work |

**Neither alone is sufficient. That's why this skill exists.**

## Installation

| Agent | Method |
|-------|--------|
| **Claude Code** | `npx skills add gitdongjian/qa-autopilot -g -y` |
| **Cursor** | Copy `SKILL.md` → `.cursor/rules/qa-autopilot.md` |
| **Continue** | Copy `SKILL.md` → `.continue/rules/qa-autopilot.md` |
| **Windsurf** | Copy `SKILL.md` → `.windsurfrules` |
| **Codex** | `codex --instructions-file SKILL.md` or copy to `AGENTS.md` |
| **Gemini CLI** | Copy `SKILL.md` → `.gemini/rules/qa-autopilot.md` |
| **Copilot CLI** | Copy `SKILL.md` → `.github/copilot-instructions.md` |

## Prerequisites

| Dependency | Install | Required |
|------------|---------|----------|
| [Node.js](https://nodejs.org/) 16+ | — | Yes |
| [Python](https://python.org/) 3.8+ | — | Yes |
| [agent-browser](https://github.com/anthropics/agent-browser) | `npm i -g agent-browser && agent-browser install` | Yes |
| [webapp-testing](https://skills.sh/vudovn/antigravity-kit/webapp-testing) | `npx skills add vudovn/antigravity-kit@webapp-testing -g -y` | Yes |
| [Playwright](https://playwright.dev/) | `pip install playwright && playwright install chromium` | Yes |
| [openpyxl](https://pypi.org/project/openpyxl/) | `pip install openpyxl` | Only for `--report excel` |

## CI/CD Integration

```yaml
# GitHub Actions
- name: Install
  run: |
    npm i -g agent-browser && agent-browser install
    pip install playwright && playwright install chromium

- name: Regression tests
  run: python test_suite.py
  env:
    BASE_URL: ${{ vars.STAGING_URL }}

- name: Upload reports
  uses: actions/upload-artifact@v4
  with:
    name: qa-reports
    path: ./test-output/
```

> Exploratory testing requires human review — best for pre-release QA, not CI gates.

## Limitations & Known Issues

Transparency matters. Here's what this skill **can't** do well:

| Limitation | Why | Workaround |
|-----------|-----|------------|
| **Not deterministic** | AI exploration may find different issues each run | Run multiple sessions, use `--mode regression` for repeatable tests |
| **Can't test real hardware** | Printers, Bluetooth, NFC, telephony, etc. | Keep these as manual test cases |
| **Can't test third-party OAuth flows** | Google/GitHub login pages block automation | Use saved auth state (`storage_state`) to bypass |
| **Canvas-heavy apps** | Charts/maps render as `<canvas>`, no DOM to inspect | Exploratory testing still finds visual issues via screenshots |
| **WebSocket real-time verification** | Hard to assert on live data streams | Use API polling or snapshot comparison instead |
| **Large SKILL.md on small-context agents** | 690+ lines may exceed some agent context windows | Use `--mode explore` or `--mode regression` separately |

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## Changelog

See [CHANGELOG.md](CHANGELOG.md) for version history.

## License

[MIT](LICENSE)

---

**Star if you find it useful!**
