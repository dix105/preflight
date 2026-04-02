---
name: preflight
description: >
  Universal coding discipline skill for OpenClaw agents. Use before ANY code change — feature, fix, refactor, or update.
  Prevents wrong-file edits, API contract drift, scope creep, unverified changes, and infinite fix loops.
  Activates on: "build X", "fix Y", "update Z", "add feature", "refactor", "change the code", or any coding task.
---

# Preflight — Agent Coding Discipline

**Mission:** Code like a senior engineer. Discovery first, implementation second, proof always, context for the next agent.

## 6 Pillars

1. **KNOW** before you touch — map the repo before editing
2. **SCOPE** before you code — write what you'll change and why
3. **VERIFY** after every edit — build/test after each file change
4. **PROVE** it works — evidence before "done"
5. **STOP** when stuck — 3 strikes, then escalate to human
6. **LEAVE A TRAIL** — the next agent should be smarter because you were here

---

## Sizing — Pick Your Path

Not every change needs the full ritual. Size the task first:

| Size | Example | Steps Required |
|------|---------|---------------|
| **XS** | Typo fix, config tweak, one-line change | Branch → Edit → Verify → Commit |
| **S** | Bug fix in 1-2 files, small refactor | Branch → Quick discovery → Scope → Implement → Verify → Commit |
| **M** | New feature, multi-file change | Full process (Steps 0-8) |
| **L** | Architecture change, new system | Full process + human checkpoint before implementing |

**Default to S.** Upgrade to M/L if discovery reveals complexity. Downgrade to XS if it's truly trivial.

---

## Step 0 — Branch Safety

```bash
git status  # Check for uncommitted changes — stash or commit first
git checkout -b feat/<short-name>
```

**Never** work directly on `main`/`master`. If already on a feature branch, confirm it's correct.

---

## Step 1 — Discovery (Pillar 1: KNOW)

**Goal:** Understand the repo BEFORE touching anything.

### Auto-detect (preferred)

```bash
bash "$(dirname "$0")/../scripts/detect-stack.sh" /path/to/repo
bash "$(dirname "$0")/../scripts/discover.sh" /path/to/repo .preflight/map.md
```

### Manual (if scripts unavailable)

Check: `package.json`, `pyproject.toml`, `go.mod`, `Cargo.toml`, `Gemfile`
Identify: language, framework, package manager, build/test/lint commands.

### Read existing context first

```bash
cat ARCHITECTURE.md docs/ARCHITECTURE.md DECISIONS.md .preflight/map.md 2>/dev/null
```

If these files exist, you're already ahead. Don't re-discover what's documented.

### Find what to reuse

```bash
# Hooks, utils, helpers — REUSE before reinventing
find . -type d \( -name "utils" -o -name "helpers" -o -name "lib" -o -name "shared" \) -not -path "*/node_modules/*" 2>/dev/null
```

### Save the map

Write findings to `.preflight/map.md` (or let `discover.sh` do it). This survives context loss.

---

## Step 2 — Scope Contract (Pillar 2: SCOPE)

Before writing any code:

```markdown
# .preflight/plan.md

## Task
[One sentence — what and why]

## Files to Edit
1. [file] — [change + reason]
2. [file] — [change + reason]

## Files NOT to Edit
- [file] — [why it looks related but shouldn't be touched]

## Patterns to Reuse
- [existing hook/util] → [how]

## Verification
- [ ] Build passes
- [ ] [specific check: curl / test / visual]
```

**Rules:**
- Plan says 2 files → you edit 2 files. Need more? Update plan first.
- Never hardcode a value the API already provides.

---

## Step 3 — Implement

Edit ONLY planned files. Reuse existing patterns. One logical change at a time.

Follow the stack's conventions (see `references/stack-conventions.md`).

---

## Step 4 — Verify Loop (Pillar 3: VERIFY)

After **every file edit**, run build/test:

```bash
bash "$(dirname "$0")/../scripts/verify.sh" /path/to/repo
# Or manually: your detected build command
```

### 3-Strike Rule (Pillar 5: STOP)

Track consecutive failures on the **same error**:

- **Strike 1:** Fix and retry
- **Strike 2:** Fix differently
- **Strike 3:** **STOP.** Report to human:

```
🛑 PREFLIGHT: Stuck after 3 attempts

Error: [exact message]
File: [failing file]
Attempted: 1) [x] 2) [y] 3) [z]
Suspected cause: [your analysis]
Suggested next step: [for human]
```

**Never** keep trying random fixes, remove code to silence errors, or claim "done" with a broken build.

### Checkpoint

After each verified edit, update `.preflight/checkpoint.md` with what's done and what remains.

---

## Step 5 — Proof of Work (Pillar 4: PROVE)

Before claiming "done", show evidence:

- **UI changes:** Screenshot (if browser tooling available) or describe expected visual state
- **API changes:** `curl` output showing correct response
- **Logic changes:** Test output (`npm test`, `pytest -v`, etc.)

Adapt to what's available on the system. No tooling? Describe what you verified and how.

---

## Step 6 — Leave a Trail (Pillar 6: CONTEXT FOR NEXT AGENT)

**This is what separates good agent work from throwaway agent work.**

The code you write will be touched by another agent (or future-you with no memory). Leave context that makes them dangerous, not confused.

### 6a. Intent Comments — WHY, Never WHAT

Bad (describes the code — useless):
```typescript
// Check if user is admin
if (user.role === 'admin') {
```

Good (explains intent + boundary):
```typescript
// INTENT: Admin bypass skips rate limiting because admin actions
// are already audited via the admin-audit middleware.
// BOUNDARY: Do NOT extend this to 'moderator' — they need rate limits.
if (user.role === 'admin') {
```

**Rules:**
- Comment the WHY and the BOUNDARY, skip the WHAT
- One intent comment per non-obvious decision — not every line
- If a future agent might reasonably make the wrong choice here, leave a comment
- If the code is straightforward, don't comment it

### 6b. Decision Log

When you choose between alternatives, log it. Create or append to `DECISIONS.md` in the project root:

```markdown
## YYYY-MM-DD — [Short Title]

**Context:** [What problem were we solving]
**Decision:** [What we chose]
**Why:** [The real reason — performance? simplicity? compatibility?]
**Rejected:** [What we didn't choose and why not]
```

Not every choice — only the ones a future agent might question or reverse.

### 6c. Architecture Doc Maintenance

If your change affects the system's structure (new service, new data flow, new API endpoint, changed dependency), update `ARCHITECTURE.md` or `docs/ARCHITECTURE.md`.

No architecture doc exists? Create a minimal one if the project has 10+ files:

```markdown
# Architecture

## Overview
[One paragraph — what this system does]

## Key Components
- [component] → [responsibility]

## Data Flow
[How data moves through the system]

## Conventions
[Patterns used — naming, file organization, error handling]
```

### 6d. The Quality Test

Before committing, ask: **"If an agent loads this codebase cold tomorrow, will my changes make them faster or slower?"**

- ✅ Intent comment on a tricky retry → faster (they won't remove it thinking it's unnecessary)
- ✅ Decision log on library choice → faster (they won't migrate away without reason)
- ❌ Comment saying `// increment counter` → noise, slower
- ❌ 30-line explanation of how a for loop works → noise, slower

**Quality = the minimum context that prevents the maximum future mistakes.**

---

## Step 7 — Logic Review

Read changed code top-to-bottom. Check:

- [ ] No copy-paste leftovers
- [ ] All states handled (loading → error → success)
- [ ] No hardcoded values that should come from config/API
- [ ] Error boundaries present (what if the API is down?)
- [ ] Edge cases covered (empty states, null, unauthorized)
- [ ] Intent comments on non-obvious decisions (Step 6a)

---

## Step 8 — Commit + PR

```bash
git add -A
git commit -m "feat: <concise summary>"  # conventional commits
git push origin feat/<short-name>
```

PR body template:

```markdown
## What Changed
[From plan.md]

## Why
[The problem this solves]

## Decisions Made
[Any entries added to DECISIONS.md — or "None"]

## Verification
- Build: [pass/fail]
- Tests: [pass/fail, count]
- Evidence: [screenshot / curl / test output]
```

---

## Definition of Done

- ✅ Discovery done (or confirmed existing docs are sufficient)
- ✅ Scope contract written before coding
- ✅ Only planned files edited
- ✅ Build passes after every edit
- ✅ No 3-strike escalation pending
- ✅ Proof of work provided
- ✅ Trail left for next agent (intent comments, decisions logged, architecture updated if needed)
- ✅ Logic review complete
- ✅ Committed on feature branch

---

## Quick Reference

```
BEFORE:  Branch → Detect stack → Map repo → Write plan
WHILE:   Edit planned files → Reuse patterns → Verify after EVERY edit → 3 strikes = stop
AFTER:   Evidence → Leave trail (intent/decisions/architecture) → Logic review → PR
```

---

## Recovery: Context Loss

If you lose context mid-task:

1. `.preflight/checkpoint.md` — your last state
2. `.preflight/map.md` — repo understanding
3. `.preflight/plan.md` — what you're doing
4. `DECISIONS.md` — why things are the way they are

These files are your memory. Trust them.

---

## Composability

- **PR-review:** Preflight creates the PR → PR-review runs review agents
- **SAMURAI:** Queen assigns "use preflight" to workers
- **Any coding skill:** Preflight is discipline, other skills are intelligence

Preflight doesn't replace your coding ability. It prevents the mistakes that waste it.
