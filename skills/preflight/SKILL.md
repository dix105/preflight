---
name: preflight
description: >
  Universal coding discipline skill for OpenClaw agents. Use before ANY code change — feature, fix, refactor, or update.
  Prevents wrong-file edits, API contract drift, scope creep, unverified changes, and infinite fix loops.
  Activates on: "build X", "fix Y", "update Z", "add feature", "refactor", "change the code", or any coding task.
---

# Preflight — Agent Coding Discipline

**Mission:** Make the agent code like a senior engineer. Discovery first, implementation second, proof always.

## 5 Pillars

1. **KNOW** before you touch — map the repo before editing
2. **SCOPE** before you code — write what you'll change and why
3. **VERIFY** after every edit — build/test after each file change
4. **PROVE** it works — evidence before "done"
5. **STOP** when stuck — 3 strikes, then escalate to human

---

## Step 0 — Branch Safety

```bash
git checkout -b feat/<short-name>
```

**Never** work directly on `main` or `master`. If already on a feature branch, confirm it's correct.

---

## Step 1 — Discovery (Pillar 1: KNOW)

**Goal:** Understand the repo BEFORE touching anything. Write findings to a persistent file so context survives.

### 1a. Detect the Stack

Run the detection script or do it manually:

```bash
# If detect-stack.sh is available:
bash "$(dirname "$0")/../scripts/detect-stack.sh" /path/to/repo

# Manual fallback — check these files:
ls package.json pyproject.toml requirements.txt Cargo.toml go.mod Gemfile composer.json 2>/dev/null
```

Identify:
- **Language** (TypeScript, Python, Go, Rust, Ruby, etc.)
- **Framework** (Next.js, Django, FastAPI, Express, Fastify, Rails, etc.)
- **Framework version** (especially Next.js App Router vs Pages Router)
- **Package manager** (npm, pnpm, yarn, pip, cargo, etc.)
- **Build command** (`npm run build`, `cargo build`, `python -m py_compile`, etc.)
- **Test command** (`npm test`, `pytest`, `go test ./...`, etc.)
- **Lint command** (`npm run lint`, `ruff check`, `clippy`, etc.)

### 1b. Map the Repo

**Read existing docs first:**
```bash
[ -f README.md ] && head -150 README.md
[ -f docs/ARCHITECTURE.md ] && cat docs/ARCHITECTURE.md
[ -f ARCHITECTURE.md ] && cat ARCHITECTURE.md
```

**Find entry points (stack-aware):**

For JavaScript/TypeScript:
```bash
find . -type f \( -name "page.tsx" -o -name "page.ts" -o -name "page.jsx" -o -name "page.js" \) 2>/dev/null | grep -v node_modules | head -50
find . -type f \( -name "route.ts" -o -name "route.js" \) 2>/dev/null | grep -v node_modules | head -50
grep -rn "router\.\(get\|post\|put\|delete\|patch\)" --include="*.ts" --include="*.js" 2>/dev/null | grep -v node_modules | head -50
```

For Python:
```bash
find . -type f \( -name "urls.py" -o -name "views.py" -o -name "routes.py" -o -name "main.py" \) 2>/dev/null | grep -v __pycache__ | head -50
grep -rn "@app\.\(get\|post\|put\|delete\|route\)\|@router" --include="*.py" 2>/dev/null | head -50
```

For Go:
```bash
find . -name "main.go" -o -name "handler*.go" -o -name "routes*.go" 2>/dev/null | head -50
grep -rn "HandleFunc\|Handle\|http\.\(Get\|Post\)" --include="*.go" 2>/dev/null | head -50
```

**Find shared patterns (reuse before reinvent):**
```bash
# Hooks, utilities, helpers, shared components
find . -type f \( -name "use*.ts" -o -name "use*.tsx" \) 2>/dev/null | grep -v node_modules | head -30
find . -type d \( -name "utils" -o -name "helpers" -o -name "lib" -o -name "shared" -o -name "common" \) 2>/dev/null | grep -v node_modules | head -20
find . -type f \( -name "*.utils.*" -o -name "*.helper.*" -o -name "*.service.*" \) 2>/dev/null | grep -v node_modules | head -30
```

**Find API contracts:**
```bash
# Types, interfaces, DTOs, schemas
find . -type f \( -name "*.types.*" -o -name "*.dto.*" -o -name "*.schema.*" -o -name "*.interface.*" \) 2>/dev/null | grep -v node_modules | head -30
find . -type d -name "types" -o -name "interfaces" -o -name "schemas" 2>/dev/null | grep -v node_modules | head -10
```

**Check for dead files:**
```bash
# Files that exist but aren't imported by anything — potentially dead
# For JS/TS: pick suspicious files and grep for their import
# Example: grep -rn "from.*Header.old" --include="*.ts" --include="*.tsx" .
```

### 1c. Write the Map

Save discovery results to your workspace:

```markdown
# .preflight/map.md

## Stack
- Language: [detected]
- Framework: [detected] v[version]
- Build: [command]
- Test: [command]

## Entry Points
- [file] → [what it handles]

## Shared Patterns (REUSE THESE)
- [hook/util/helper] → [what it does]

## API Contracts
- [type file] → [what it defines]

## Dead Files (DO NOT EDIT)
- [file] → not imported anywhere

## Notes
- [anything else relevant]
```

**⚠️ This file persists in your workspace. If you lose context, READ THIS FIRST.**

---

## Step 2 — Scope Contract (Pillar 2: SCOPE)

**Before writing any code**, create a plan:

```markdown
# .preflight/plan.md

## Task
[One sentence: what are we doing]

## Files to Edit
1. [file path] — [what change and why]
2. [file path] — [what change and why]

## Files NOT to Edit
- [file that looks related but shouldn't be touched, and why]

## Patterns to Reuse
- [existing hook/util from discovery] → [how we'll use it]

## API Contracts
- [any API-owned values we must NOT hardcode]

## Verification Method
- [ ] Build passes
- [ ] Tests pass
- [ ] [specific verification: screenshot / curl / test output]
```

**Rules:**
- If the plan says 2 files, you edit 2 files. Not 5, not 8.
- If you discover mid-implementation that more files need changes, UPDATE THE PLAN FIRST, then continue.
- Never hardcode a value the API already provides. Check contracts from discovery.

---

## Step 3 — Implement (Minimal, Safe)

Now you may write code. Follow these rules:

1. **Edit ONLY files listed in the plan.** If you need to touch an unlisted file, update `plan.md` first.
2. **Reuse existing patterns** found in discovery. Don't reinvent `useAuth()` if it already exists.
3. **One logical change at a time.** Don't batch 5 unrelated changes into one edit.
4. **Respect the stack conventions.** App Router project? Use App Router patterns. Django? Use Django patterns. (See `references/stack-conventions.md` if available.)
5. **Keep scope tight.** Asked to add a loading state? Add a loading state. Don't refactor the data layer.

---

## Step 4 — Verify Loop (Pillar 3: VERIFY)

**After EVERY file edit**, run verification:

```bash
# Use the commands detected in Step 1
# Example for Node.js:
npm run build 2>&1 | tail -30
npm run lint 2>&1 | tail -20

# Example for Python:
python -m py_compile <edited_file>
ruff check <edited_file>

# Example for Go:
go build ./...
go vet ./...
```

### If build/test fails:

1. Read the **first error only** (not the wall of errors)
2. Classify: syntax / type / import / runtime / logic
3. Fix the root cause
4. Re-run build
5. **Increment strike counter**

### 3-Strike Rule (Pillar 5: STOP)

Track consecutive failures on the **same error pattern**:

- **Strike 1:** Fix and retry — normal
- **Strike 2:** Fix differently and retry — concerning
- **Strike 3:** **STOP.** Do not attempt another fix.

**On Strike 3, report to human:**

```
🛑 PREFLIGHT: Stuck after 3 attempts

**Error:** [exact first error message]
**File:** [file that's failing]
**Attempted fixes:**
1. [what you tried first]
2. [what you tried second]
3. [what you tried third]

**Suspected root cause:** [your best guess]
**Suggested next step:** [what a human should look at]
```

**Do NOT:**
- Keep trying random fixes
- Rewrite large sections hoping it'll work
- Say "done" and ignore the error
- Remove the failing code to make the build pass

### Checkpoint

After each verified edit, update checkpoint:

```markdown
# .preflight/checkpoint.md

## Status: IN PROGRESS
## Last updated: [timestamp]

## Completed
- [x] [file] — [what was done] ✅ build passes

## Remaining
- [ ] [file] — [what's left]

## Current state
[brief description of where things are]
```

---

## Step 5 — Proof of Work (Pillar 4: PROVE)

Before claiming "done", provide evidence based on the type of change:

### UI Changes (mandatory)

Use mini-browser if available:
```bash
# Start headless Chrome
google-chrome-stable --headless --no-sandbox --disable-gpu \
  --remote-debugging-port=9222 --window-size=1280,900 &
sleep 2

# Navigate and screenshot
mb go "http://localhost:3000/<target-route>"
mb shot /tmp/preflight-verify.png
mb text "body"
```

If mini-browser is not available, use one of:
- `npx playwright screenshot <url> /tmp/preflight-verify.png`
- Describe the expected visual state and what build/test output confirms it
- Ask human to visually verify

**For auth-dependent routes, verify BOTH states:**
- Logged-out view
- Logged-in view

### API Changes

```bash
# Hit the endpoint, show the response
curl -s http://localhost:<port>/<endpoint> | head -50

# For authenticated endpoints
curl -s -H "Authorization: Bearer <test-token>" http://localhost:<port>/<endpoint> | head -50
```

### Logic Changes

```bash
# Run the specific test file, not the entire suite
npm test -- <test-file>
pytest <test-file> -v
go test ./path/to/package -run TestSpecific -v
```

### Evidence Format

```
✅ PREFLIGHT VERIFICATION

**Build:** pass (0 errors, 0 warnings)
**Tests:** 14/14 passing
**Visual:** [screenshot at /tmp/preflight-verify.png] or [described]
**Endpoint:** GET /api/users → 200 OK, returns array of users
```

---

## Step 6 — Logic Review

Read the changed code top-to-bottom one final time. Check for:

- [ ] Redundant sections (copy-paste leftovers?)
- [ ] Missing state transitions (loading → error → success all handled?)
- [ ] Mode/flag behavior consistent (feature flags, env vars)
- [ ] Labels and branding consistent (no hardcoded values)
- [ ] Error boundaries (what happens when the API is down?)
- [ ] Edge cases (empty states, null values, unauthorized users)

If you find issues, fix them (back to Step 4 verify loop).

---

## Step 7 — PR + Evidence

### Commit

```bash
git add -A
git commit -m "feat: <concise summary of what was added/changed>"
# or: fix: / refactor: / chore: — use conventional commits
```

### Push

```bash
git push origin feat/<short-name>
```

### PR Body (auto-generate from artifacts)

Use this template, filling in from your preflight artifacts:

```markdown
## What Changed
[Summary from plan.md — what files were edited and why]

## Why
[The problem this solves or feature this adds]

## Discovery Notes
[Key findings from map.md — architecture context for reviewers]

## Verification Evidence
- **Build:** [pass/fail]
- **Tests:** [pass/fail, count]
- **Visual:** [screenshot or description]
- **Endpoint:** [curl results if applicable]

## Architecture Impact
- [ ] No architecture changes
- [ ] Updated ARCHITECTURE.md
- [ ] New patterns introduced: [describe]
- [ ] API contract changes: [describe]

## Files Changed
[List from plan.md with one-line description each]
```

### Hand-off

If the PR-review skill is available, hand off to it for parallel review. The preflight evidence in the PR body gives reviewers full context.

---

## Definition of Done

A task is **done** only if ALL are true:

- ✅ Discovery map exists and was used to guide edits
- ✅ Scope contract was written before coding started
- ✅ Only planned files were edited (or plan was updated)
- ✅ API contracts respected (no hardcoded server-owned values)
- ✅ Build passes after every edit (not just at the end)
- ✅ No 3-strike escalation pending
- ✅ Proof of work provided (screenshot / curl / test output)
- ✅ Logic review completed (no redundant sections, missing states)
- ✅ PR opened from feature branch with evidence in body
- ✅ Checkpoint file reflects completed state

---

## Quick Reference Card

```
BEFORE coding:
  1. Branch (never main)
  2. Detect stack (language, framework, commands)
  3. Map repo (entry points, patterns, contracts, dead files)
  4. Write plan (files, changes, why, verification method)

WHILE coding:
  5. Edit only planned files
  6. Reuse existing patterns
  7. Build/test after EVERY edit
  8. 3 strikes → stop and report

AFTER coding:
  9. Screenshot / curl / test evidence
  10. Logic review (top-to-bottom read)
  11. PR with full context
```

---

## Recovery: Context Loss

If you lose context mid-task (session restart, context overflow):

1. Read `.preflight/checkpoint.md` — this is your last known state
2. Read `.preflight/map.md` — this is the repo understanding
3. Read `.preflight/plan.md` — this is what you're supposed to do
4. Continue from where checkpoint says you left off

These files are YOUR memory. Trust them over trying to re-discover everything.

---

## Composability

This skill works alongside other skills:

- **PR-review:** Preflight creates the PR → PR-review runs parallel review agents
- **SAMURAI:** Queen can assign "use preflight" to worker agents
- **Any coding skill:** Preflight is the discipline layer, other skills are the intelligence layer

Preflight doesn't replace your coding ability. It prevents the mistakes that waste your coding ability.
