---
name: qa-autopilot
description: "AI-driven full-cycle webapp QA: auto-explores pages like a human tester, generates test cases, writes Playwright scripts, and reports — all from one command."
version: 1.0.0
user_invocable: true
tags: [testing, e2e, exploratory, playwright, qa, dogfood, regression, autopilot, automation]
compatible_agents: [claude-code, cursor, codex, continue, windsurf, gemini-cli, copilot-cli]
repository: https://github.com/gitdongjian/qa-autopilot
prerequisites:
  - agent-browser (npm i -g agent-browser && agent-browser install)
  - webapp-testing skill (npx skills add vudovn/antigravity-kit@webapp-testing)
---

# QA Autopilot — AI-Driven Full-Cycle Webapp Testing

## ⛔ MANDATORY EXECUTION GATES — Read Before Anything Else

This skill orchestrates **two CLI tools** (agent-browser + Playwright). Reading these docs is NOT the same as running them. If you skip the gates below and jump straight to writing Playwright tests, the pipeline has failed — even if your tests pass.

The gates are checkpoint **files** you must produce in order. At every phase, ask yourself: "Does the expected evidence file exist?" If not, you haven't done that phase.

### Gate 1 — agent-browser CLI is reachable

```bash
agent-browser --version
```
Must print a version. If `command not found`, run `npm i -g agent-browser && agent-browser install` and retry. Do NOT fall back to pure Playwright — the Recon/Explore phases depend on agent-browser.

### Gate 2 — Phase 1 Recon evidence

After Phase 1, these files MUST exist in the output directory (default `./test-output`):

- `recon.png` — annotated screenshot of the target page
- `recon-snapshot.txt` — accessibility tree from `snapshot -i`

**Shortcut**: run the bundled preflight script to produce both in one shot:
```bash
bash {SKILL_DIR}/scripts/preflight.sh <URL> [OUTPUT_DIR]
```
If `recon.png` is missing when you reach Phase 3, you skipped Recon. Restart from Phase 1.

### Gate 3 — Phase 2 Explore evidence

After Phase 2, this file MUST exist:

- `dogfood-report.md` — exploratory bug list from agent-browser dogfood session

If missing when you reach Phase 4, the Explore phase was skipped. Do NOT write Playwright scripts yet.

### Gate 4 — Final self-check before declaring "done"

Before telling the user the task is complete, output this checklist with actual file checks:

- [ ] `./test-output/recon.png` exists
- [ ] `./test-output/recon-snapshot.txt` exists
- [ ] `./test-output/dogfood-report.md` exists (unless `--mode regression`)
- [ ] `./test-output/test-cases.md` exists
- [ ] `./test-output/results.json` exists

If any box is unchecked, state which phase was skipped and why — do not claim success.

> **Why these gates exist**: This skill previously failed in practice because the AI read the docs, then skipped agent-browser entirely and wrote Playwright tests directly. The evidence files make the skipped phases visible.

---

One command. AI explores your app like a human tester, finds bugs, generates test cases, writes Playwright scripts, and delivers a full report.

Works with **any AI coding agent**: Claude Code, Cursor, Codex, Continue, Windsurf, Gemini CLI, Copilot CLI.

Orchestrates two battle-tested tools:

- **agent-browser** (dogfood skill) — AI sees the real page via accessibility tree, clicks around, judges quality, captures evidence
- **webapp-testing** — Playwright scripted regression tests with server lifecycle management

> **Why this skill?** Existing testing skills do ONE thing (only explore, or only script, or only plan). QA Autopilot chains them into a complete pipeline: Recon → Explore → Plan → Script → Report → Gap Analysis.

## Quick Start

How you invoke depends on your agent:

| Agent | Invocation |
|-------|-----------|
| **Claude Code** | `/qa-autopilot User Management http://localhost:3000/users` |
| **Cursor / Continue / Windsurf** | Paste this skill into your project rules, then ask: `"Run qa-autopilot on User Management at http://localhost:3000/users"` |
| **Codex / Copilot CLI** | Reference the skill file, then prompt: `"Follow qa-autopilot skill to test User Management at http://localhost:3000/users"` |
| **Gemini CLI** | `activate_skill qa-autopilot`, then prompt with feature + URL |

```bash
# Examples (Claude Code slash command syntax)
/qa-autopilot User Management http://localhost:3000/users
/qa-autopilot Order CRUD http://localhost:5173/orders --mode explore
/qa-autopilot Login Flow http://localhost:3000/login --start "npm run dev" --port 3000
/qa-autopilot Analytics Dashboard http://localhost:3000/dashboard --mode explore
```

## Input Format

```
/qa-autopilot <feature_description> <url> [options]
```

| Option | Description | Default |
|--------|-------------|---------|
| `--mode explore` | Exploratory testing only (agent-browser dogfood) | |
| `--mode regression` | Regression testing only (Playwright scripts) | |
| `--mode full` | Explore first, then regression | `full` |
| `--start <cmd>` | Local server start command | |
| `--port <port>` | Server port | |
| `--api <base>` | Backend API base URL (REST or GraphQL endpoint) | |
| `--auth <method>` | Auth method (see [Authentication](#authentication)) | |
| `--output <dir>` | Output directory | `./test-output` |
| `--report <format>` | Report format: `json`, `markdown`, `junit-xml`, `excel`, `all` | `json+markdown` |
| `--manual-cases <file>` | Manual QA cases for gap analysis | |

## Installation by Agent

| Agent | Install Method |
|-------|---------------|
| **Claude Code** | `npx skills add gitdongjian/qa-autopilot -g -y` — auto-registers as `/qa-autopilot` slash command |
| **Cursor** | Copy `SKILL.md` to `.cursor/rules/qa-autopilot.md` in your project |
| **Continue** | Copy `SKILL.md` to `.continue/rules/qa-autopilot.md` |
| **Windsurf** | Copy `SKILL.md` to `.windsurfrules` or project rules directory |
| **Codex** | Copy `SKILL.md` to `AGENTS.md` or reference via `codex --instructions-file SKILL.md` |
| **Gemini CLI** | Copy `SKILL.md` to `.gemini/rules/qa-autopilot.md` |
| **Copilot CLI** | Copy `SKILL.md` to `.github/copilot-instructions.md` |

All agents share the same prerequisites:
```bash
npm i -g agent-browser && agent-browser install
pip install playwright && playwright install chromium
```

## Pipeline Overview

```
Phase 1: Recon ──→ Phase 2: Explore ──→ Phase 3: Plan ──→ Phase 4: Script ──→ Phase 5: Report
     │                   │                   │                  │                  │
  snapshot            dogfood            test cases         Playwright          dual report
  + screenshot        find bugs          structured         automated           + optional
  real DOM            + evidence         + prioritized      + API verify        gap analysis
```

---

## Phase 1: Reconnaissance — See the Real Page

**Do NOT guess selectors from source code.** Use agent-browser to see the actual rendered page.

### Recommended: one-shot preflight script

The bundled `scripts/preflight.sh` runs every required recon step and verifies the evidence files exist:

```bash
bash {SKILL_DIR}/scripts/preflight.sh <URL> [./test-output]
```

`{SKILL_DIR}` is the qa-autopilot skill base directory. The script produces:

- `./test-output/recon.png` — annotated screenshot (required by Gate 2)
- `./test-output/recon-snapshot.txt` — accessibility tree (required by Gate 2)
- `./test-output/recon-errors.txt` — console errors

It exits non-zero if agent-browser is missing or if the evidence files weren't produced — use it to fail fast.

### Or run the steps manually

```bash
# 1. Load agent-browser skill (required every time)
agent-browser skills get agent-browser

# 2. Open target page
agent-browser --session qa-recon open {URL}
agent-browser --session qa-recon wait --load networkidle

# 3. Accessibility tree snapshot — get real buttons, inputs, table structure
agent-browser --session qa-recon snapshot -i > ./test-output/recon-snapshot.txt
# Output: @e1 [button] "Create", @e2 [input placeholder="Search"], @e3 [table]...

# 4. Annotated screenshot — see what the page actually looks like
agent-browser --session qa-recon screenshot --annotate ./test-output/recon.png

# 5. Check console errors
agent-browser --session qa-recon errors > ./test-output/recon-errors.txt

# 6. Close
agent-browser --session qa-recon close
```

Extract from snapshot output:
- All buttons and their labels
- All input fields and placeholders
- Table / chart / card structure
- Tab / navigation / routing structure
- Modal / dialog / drawer form fields

If project source code is available, **also** scan for supplementary info:
- Search code for: validation rules, maxlength, API endpoints, GraphQL schema
- Read entity/model files for field constraints

> Use your agent's built-in tools: `Grep`/`Read` in Claude Code, `grep`/`cat` in Codex, Search/File tools in Cursor.

> **Key insight**: The snapshot shows the deployed page, not the source code. This solves the "source ≠ actual UI" problem.

### Page Type Classification

After recon, classify the page to guide subsequent phases:

| Page Type | Characteristics | Example |
|-----------|----------------|---------|
| **CRUD Management** | Table + Create/Edit/Delete buttons + forms | User list, order management |
| **Dashboard / Data Viz** | Charts, metrics cards, date range filters | Analytics, monitoring |
| **Multi-Step Wizard** | Step indicators, next/back buttons, progress bar | Registration, checkout |
| **Content / Landing** | Static text, images, responsive layout, CTA buttons | Marketing pages, docs |
| **Real-Time / Collaborative** | WebSocket indicators, live updates, multi-user state | Chat, collaborative editor |

This classification determines which checklist to use in Phase 3.

---

## Phase 2: Exploratory Testing — AI as QA Tester

```bash
# Load dogfood skill
agent-browser skills get dogfood
```

Each exploration session follows a **charter + time box** model:
- **Charter**: A focused goal (e.g., "Explore all CRUD operations on User page")
- **Time box**: Limit each charter to a bounded scope — complete one page/module before moving to the next
- **Exit criteria**: Stop when all interactive elements have been exercised and no new issues found in the last pass

Follow the dogfood skill's complete workflow:

1. **Initialize** — Create session + output directory + report file
2. **Health check** — Verify the target URL is reachable and returns expected content before proceeding
3. **Orient** — Snapshot + annotated screenshot to understand page structure
4. **Explore** — Systematically operate every feature (adapt to page type):

**For CRUD pages:**
- Click every button, fill every form, test every action
- Check empty states, error handling, boundary inputs
- Walk through complete CRUD flows

**For Dashboard / Data Viz:**
- Verify all charts render without errors
- Test date range / filter controls
- Check responsive behavior at different viewports
- Verify data refresh / loading states

**For Multi-Step Wizards:**
- Walk through happy path start to finish
- Test back navigation (does state persist?)
- Skip steps (are guards enforced?)
- Submit with partial data

**For Content / Landing:**
- Check all links and CTAs
- Test responsive layout (mobile / tablet / desktop)
- Verify images load, animations play
- Check accessibility (contrast, alt text, keyboard nav)

**Common to all types:**
- Periodically check console errors
- Test at different viewport sizes if relevant

4. **Document** — Record issues immediately (screenshot + video + repro steps)
5. **Wrap up** — Output dogfood report

Dogfood report produces:
- Severity levels (critical / high / medium / low)
- Categories (functional / visual / ux / content / performance / console)
- Repro steps + screenshot + video evidence

---

## Phase 3: Test Case Planning

Based on Phase 1-2 findings, generate structured test cases.

### Case Structure (each case MUST include)

| Field | Description |
|-------|-------------|
| ID | Globally unique, module prefix (e.g., `tc-USR001`) |
| Priority | P0 (blocks release — core user journey fails) / P1 (high risk — data integrity or security) / P2 (low risk — edge case or cosmetic) |
| Category | Happy path / Negative / Field boundary / List features / API verify / Security |
| Precondition | Required data state |
| Steps | Step-by-step description |
| Expected | Precise expectation per step |

### Checklist by Page Type

#### CRUD Management Pages

**P0 — Core Flows:**
- [ ] Page load — table visible, data loaded, no console errors
- [ ] Create — full happy path + default value verification
- [ ] Edit — modal pre-fill verification + save changes
- [ ] Delete — confirmation dialog + data disappears from list

**P1 — Important Validations:**
- [ ] Cancel doesn't persist — fill form → cancel → verify no new record
- [ ] Required field validation — submit empty → error message shown
- [ ] Field boundaries — each input: normal / empty / over-limit
- [ ] Search/filter — has results / no results / clear restores all
- [ ] Pagination — page navigation / page size change
- [ ] State transitions — each valid state change

**P2 — Edge Cases:**
- [ ] XSS injection — `<script>alert(1)</script>` is escaped in display
- [ ] Uniqueness conflict — duplicate value → error message
- [ ] Protected resources — system-level items cannot be deleted/edited
- [ ] Data cleanup — all test data removed after tests

#### Dashboard / Data Viz Pages

**P0 — Core Flows:**
- [ ] Page load — all charts / cards render, no JS errors
- [ ] Data display — numbers and charts match expected data source
- [ ] Date range filter — default range correct, custom range works

**P1 — Important Validations:**
- [ ] Empty state — no data scenario shows meaningful message, not broken chart
- [ ] Filter combinations — multiple filters interact correctly
- [ ] Refresh / real-time — data updates without manual reload (if applicable)
- [ ] Export — download report (CSV/PDF) contains correct data

**P2 — Edge Cases:**
- [ ] Extreme data — very large numbers, zero values, negative values render correctly
- [ ] Slow network — loading states shown, no broken layout during fetch
- [ ] Responsive — charts resize correctly on viewport change

#### Multi-Step Wizard Pages

**P0 — Core Flows:**
- [ ] Happy path — complete all steps start to finish
- [ ] Final submission — data persisted correctly
- [ ] Confirmation — success message or redirect after completion

**P1 — Important Validations:**
- [ ] Back navigation — previous step data preserved
- [ ] Step validation — cannot advance with invalid/missing data
- [ ] Required fields — per-step validation messages
- [ ] Browser back/refresh — state handled gracefully (preserved or warned)

**P2 — Edge Cases:**
- [ ] Direct URL access to middle step — redirected to start or handled
- [ ] Timeout/session expiry — user informed, data not silently lost
- [ ] Duplicate submission — prevented (button disabled after click)

#### Content / Landing Pages

**P0 — Core Flows:**
- [ ] Page load — all content visible, images loaded, no console errors
- [ ] CTA buttons — navigate to correct destinations
- [ ] Responsive — layout works at 375px, 768px, 1280px widths

**P1 — Important Validations:**
- [ ] All links — no broken links (404)
- [ ] Forms (if any) — submission works, validation present
- [ ] Media — images have alt text, videos play

**P2 — Edge Cases:**
- [ ] Accessibility — keyboard navigation works, screen reader compatible
- [ ] Performance — page loads within reasonable time
- [ ] SEO basics — title, meta description, heading hierarchy

### Quantity Standards

| Metric | Minimum |
|--------|---------|
| Per CRUD module | 10-20 cases |
| Per dashboard view | 6-12 cases |
| Per wizard flow | 8-15 cases |
| Per input field | 3 boundary cases (normal / empty / over-limit) |
| Per CRUD operation | 1+ negative scenario |
| API verification | 2+ (create+read, update+verify) |

---

## Phase 4: Regression Scripts — Playwright

Use webapp-testing patterns to implement Phase 3 cases.

### Test Execution Principles

**Isolation**: Each test must be independent — create its own data, verify, then clean up. Never depend on another test's output.

**Ordering**: Tests within a module run sequentially (create → read → update → delete). Modules run independently and can be parallelized.

**Idempotency**: Running the same test twice must produce the same result. Use unique identifiers (timestamps, UUIDs) for test data.

**Health check**: Before running any test, verify the target is reachable:
```python
# Health check — fail fast if target is down
resp = page.request.get(f"{BASE_URL}/api/health")
assert resp.ok, f"Target not reachable: {BASE_URL} returned {resp.status}"
```

### Test Data Management

```python
# Pattern: Setup → Act → Assert → Teardown
test_data_ids = []

def setup():
    """Create test data via API (fast, reliable)"""
    resp = page.request.post(f"{API_BASE}/resource", data={
        "name": f"test-{uuid4().hex[:8]}",  # Unique name avoids conflicts
    }).json()
    test_data_ids.append(resp["data"]["id"])
    return resp["data"]

# Tip: For fields with format validation (email, phone, URL),
# use faker to generate realistic data:
#   from faker import Faker
#   fake = Faker()
#   {"name": fake.name(), "email": fake.email(), "phone": fake.phone_number()}

def teardown():
    """Clean up ALL test data, even if test failed"""
    for rid in test_data_ids:
        page.request.delete(f"{API_BASE}/resource/{rid}")
    test_data_ids.clear()

# Always run teardown — use try/finally
try:
    data = setup()
    # ... test actions and assertions ...
finally:
    teardown()
```

### Local Server

Use `with_server.py` for server lifecycle management:
```bash
python {SKILL_DIR}/scripts/with_server.py --help  # Check usage first
python {SKILL_DIR}/scripts/with_server.py \
  --server "{start_cmd}" --port {port} \
  -- python test_xxx.py
```

`{SKILL_DIR}` = webapp-testing skill's base directory.

### Remote Server

Run scripts directly:
```bash
python3 test_xxx.py
```

### Script Pattern

Follow webapp-testing's reconnaissance-then-action approach:

```python
from playwright.sync_api import sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(headless=True)
    page = browser.new_page(viewport={"width": 1280, "height": 900})

    # 1. Navigate and wait
    page.goto(url, wait_until="domcontentloaded", timeout=30000)
    page.wait_for_load_state("networkidle", timeout=30000)

    # 2. Reconnaissance (if needed)
    page.screenshot(path="./test-output/recon.png", full_page=True)

    # 3. Execute test actions
    # ... use selectors discovered from Phase 1 snapshot

    browser.close()
```

### Data Verification Strategies

Choose based on your app's architecture:

#### Strategy A: Dual Verification (REST API available)

The most reliable approach: **API for data, UI for interaction**.

```python
# API creates data (fast, stable)
resp = page.request.post(f"{API_BASE}/resource", data={...}).json()
resource_id = resp["data"]["id"]

# UI verifies display
page.goto(url)
assert "expected_text" in page.locator(".table").text_content()

# UI executes action
page.locator("button").filter(has_text="Delete").click()

# API verifies persistence
resp = page.request.get(f"{API_BASE}/resource/{resource_id}")
assert resp.status == 404  # Deleted
```

#### Strategy B: GraphQL Dual Verification

```python
# GraphQL mutation to create data
query = """mutation { createUser(input: {name: "Test"}) { id name } }"""
resp = page.request.post(f"{API_BASE}/graphql", data={"query": query}).json()
user_id = resp["data"]["createUser"]["id"]

# UI verifies + operates, then GraphQL query to verify
```

#### Strategy C: UI-Only Verification (no API access)

When the backend is not directly accessible (SSR, BFF, or no API):

```python
# UI creates data
page.locator("button", has_text="Create").click()
page.locator("#name-input").fill("Test Item")
page.locator("button", has_text="Submit").click()
page.wait_for_selector("text=Created successfully")

# UI verifies display
row = page.locator(".table-row", has_text="Test Item")
assert row.is_visible(), "Created item should appear in table"

# UI deletes and verifies — use row-scoped selector (not parent traversal)
row.locator("button", has_text="Delete").click()
page.locator("button", has_text="Confirm").click()
page.wait_for_timeout(500)  # Wait for re-render
assert not page.locator(".table-row", has_text="Test Item").is_visible(), \
    "Deleted item should no longer appear in table"
```

> **Assert message rule**: Every `assert` must include a human-readable failure message. Bare `assert x` produces useless error output.

### Authentication

#### Username/Password (most common)
```python
page.goto(f"{BASE_URL}/login")
page.locator("#username").fill(username)
page.locator("#password").fill(password)
page.locator("button[type=submit]").click()
page.wait_for_url("**/dashboard**")
```

#### Token-Based (API key, JWT)
```python
# Inject token into browser context
context = browser.new_context(
    storage_state=None,
    extra_http_headers={"Authorization": f"Bearer {token}"}
)
page = context.new_page()
```

#### Cookie / Session (pre-authenticated)
```python
# Load saved auth state
context = browser.new_context(storage_state="auth-state.json")
# To save auth state after login:
# context.storage_state(path="auth-state.json")
```

#### OAuth / SSO
```python
# Option 1: Bypass OAuth in test environment via direct token
# Option 2: Save auth state after manual login, reuse in tests
context = browser.new_context(storage_state="oauth-state.json")
# To create: login manually once, then save:
# context.storage_state(path="oauth-state.json")
```

### Common UI Framework Pitfalls

When testing apps built with component libraries (Element Plus, Ant Design, MUI, etc.):

| Pitfall | Symptom | Solution |
|---------|---------|----------|
| Hidden tab-pane buttons | `display:none` elements can't be clicked | Find visible instance or switch tab first |
| Fixed table column buttons | Shadow DOM duplicates in sticky columns | Use `evaluate()` for JS click, or operate via API |
| Popconfirm/popover | Confirmation buttons render at `<body>` level, not inside the component | Use broad selector: `page.locator(".popconfirm-class button")` |
| Date picker overlay | Picker popover covers other elements | Dismiss picker before next action |
| Heavy SPA bundle | First navigation on complex SPA (React/Vue/Angular/Svelte/Next.js) may timeout | Add retry logic with increased timeout |
| Enum values | Status fields may use English internally ("PUBLISHED") while displaying localized text | Probe API first to discover actual values |
| Chart canvas | Charts render as `<canvas>`, no DOM elements inside | Use screenshot comparison or verify chart container exists |
| Virtual scroll / lazy load | Not all rows exist in DOM | Scroll to trigger loading before asserting |

### Handling Flaky Tests

E2E tests are inherently flaky. Use these strategies:

```python
# 1. Explicit waits over arbitrary timeouts
page.locator(".table-row").first.wait_for(state="visible", timeout=5000)  # GOOD
page.wait_for_timeout(3000)  # BAD — arbitrary, slow, still flaky

# 2. Retry pattern for known flaky operations
def retry(fn, attempts=3):
    for i in range(attempts):
        try:
            return fn()
        except Exception:
            if i == attempts - 1:
                raise
            page.wait_for_timeout(1000)

retry(lambda: page.locator("button", has_text="Save").click())

# 3. Network idle before assertions
page.wait_for_load_state("networkidle")
```

If a test fails intermittently, **fix the root cause** (missing wait, race condition) rather than adding retries.

---

## Phase 5: Output Reports

Two complementary reports:

| Report | Source | Content | Format |
|--------|--------|---------|--------|
| **dogfood-report.md** | agent-browser dogfood | Exploratory issue list + screenshots + video + repro steps | Markdown (always) |
| **results.json** | Playwright regression | Structured test cases + pass rate + failure details | JSON (default) |
| **results.xlsx** | Playwright regression | Same data, formatted for teams | Excel (optional, `--report excel`) |
| **results.xml** | Playwright regression | JUnit XML for CI integration (Jenkins, GitHub Actions, GitLab CI) | XML (optional, `--report junit-xml`) |

### JSON Report Schema

```json
{
  "summary": {
    "total": 20,
    "passed": 18,
    "failed": 2,
    "pass_rate": "90.0%",
    "duration_seconds": 45
  },
  "modules": [
    {
      "name": "User Management",
      "cases": [
        {
          "id": "tc-USR001",
          "name": "Create user — happy path",
          "priority": "P0",
          "status": "PASS",
          "duration_ms": 1200
        }
      ]
    }
  ],
  "failures": [
    {
      "id": "tc-USR005",
      "name": "Delete protected user",
      "expected": "Error message shown",
      "actual": "User deleted without warning",
      "screenshot": "screenshots/tc-USR005-fail.png"
    }
  ]
}
```

When `--report excel` or `--report all` is specified, generate Excel with 3 sheets:
1. **Test Cases** — All cases with status colors
2. **Module Summary** — Pass/fail/rate per module
3. **Failed Cases** — Expected vs actual

When `--report junit-xml` is specified, generate JUnit XML compatible with CI test result parsers:
```xml
<testsuites tests="20" failures="2" time="45">
  <testsuite name="User Management" tests="20">
    <testcase name="tc-USR001: Create user — happy path" time="1.2"/>
    <testcase name="tc-USR005: Delete protected user" time="0.8">
      <failure message="User deleted without warning">Expected: Error message shown</failure>
    </testcase>
  </testsuite>
</testsuites>
```

> Excel generation requires `openpyxl`. Install with: `pip install openpyxl`

---

## Phase 6: Gap Analysis (Optional)

When manual QA cases are available for comparison:

1. Extract manual cases by module and count
2. Map automated cases to manual cases
3. Classify gaps:
   - **High feasibility** — CRUD, API, field validation → Playwright scripts
   - **Medium feasibility** — Complex interactions → agent-browser exploratory coverage
   - **Low feasibility** — Real hardware, third-party integrations → keep manual
4. Report coverage rate and priority recommendations

Activate with: `--manual-cases <file>`

---

## Tool Selection Decision Tree

```
What do you need to test?
├─ First time seeing a page, unknown structure
│  └─ agent-browser snapshot -i → accessibility tree
│
├─ Exploratory testing, find bugs
│  └─ agent-browser dogfood → screenshots + video + report
│
├─ Stable feature regression
│  └─ webapp-testing Playwright scripts → JSON + Excel
│
├─ Local dev, need server management
│  └─ webapp-testing with_server.py → server lifecycle
│
├─ Page structure doesn't match source code
│  └─ agent-browser snapshot → see real DOM, not source
│
└─ API-only verification (no browser needed)
   └─ Playwright page.request or curl → pure API tests
```

## CI/CD Integration

```yaml
# GitHub Actions example
- name: Install dependencies
  run: |
    npm i -g agent-browser && agent-browser install
    pip install playwright && playwright install chromium

- name: Run regression tests
  run: python test_suite.py
  env:
    BASE_URL: ${{ vars.STAGING_URL }}
    API_BASE: ${{ vars.API_URL }}

- name: Upload reports
  uses: actions/upload-artifact@v4
  with:
    name: test-reports
    path: ./test-output/
```

> **Note**: Exploratory testing (agent-browser dogfood) requires human review of the report. Best suited for pre-release manual QA rounds, not automated CI gates.

## Troubleshooting

| Problem | Cause | Fix |
|---------|-------|-----|
| `agent-browser: command not found` | Not installed globally | `npm i -g agent-browser && agent-browser install` |
| `browser.launch()` fails in CI | No Chromium installed | `playwright install chromium` |
| Page timeout on first navigation | Heavy SPA (React/Vue/Angular/Svelte) with slow initial bundle | Increase timeout: `page.goto(url, timeout=60000)` + add retry |
| `snapshot -i` returns empty tree | Page not fully loaded | Add `wait --load networkidle` before snapshot |
| Popconfirm button not found | Rendered outside component at `<body>` level | Use `page.locator(".el-popconfirm button")` or similar global selector |
| Video recording fails | ffmpeg not installed or misconfigured | Non-blocking — screenshots still captured. Install ffmpeg if video needed |
| Excel report error | openpyxl not installed | `pip install openpyxl` or use `--report json` instead |
| SKILL.md too long for agent context | Some agents have smaller context windows | Use `--mode explore` or `--mode regression` separately instead of `--mode full` |
