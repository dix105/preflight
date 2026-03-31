---
name: preflight
description: Universal pre-flight checklist for any code repo. Use before any code change, fix, or feature — especially when asked to "add X", "fix Y", "update Z page", "check my changes", or "verify before pushing". Prevents wrong-file edits, API contract drift, undocumented mode flags, and unverified UI changes.
---

# Preflight — Repo Preflight (Refined)

Use this before marking any coding task as done.

## Core Rule

**Discovery first, implementation second.**
Do not edit code until the execution path and risk points are mapped.

## Step 0 — Start Safely

```bash
git checkout -b feat/<short-name>
```

Never work directly on `main`.

## Step 1 — Build a Quick Map (read-only, concrete)

Orient first (for unknown repos):

```bash
ls -la
[ -f README.md ] && sed -n '1,120p' README.md
```

Then run discovery scans:

```bash
# 1) Entry points (safe even if folders don't exist)
find . -type f \( -name "*page.*" -o -name "*route.*" -o -name "*controller.*" -o -name "*handler.*" \) 2>/dev/null | head -200

# 2) Feature flags / mode switches
grep -R "beta\|useSearchParams\|searchParams\|process.env\|featureFlag\|flag" -n . 2>/dev/null | head -200

# 3) API contracts / clients
grep -R "fetch(\|axios\|api\.|client\." -n . 2>/dev/null | head -200
```

Create/update:
- `docs/ARCHITECTURE.md` (canonical)
- optional branch note: `docs/arch-notes/<branch>.md`

Write at minimum:
- target URL / entrypoint
- real rendering/handler file
- mode flags affecting behavior
- API contract owner file(s)

## Step 2 — Contract Check

If backend/API provides values, use those values directly.

- Do not hardcode server-owned values (brand, commands, URLs, statuses)
- Reuse existing API clients/types before creating new ones

## Step 3 — Implement Minimal Safe Change

- Edit only mapped files
- Keep change scope tight
- Extract shared logic if same behavior appears in multiple files

## Step 4 — Build/Test

```bash
npm run build
npm test
```

### Recovery path if build/test fails

1. Read first error only (don’t fix 20 at once)
2. Classify: syntax / type / import / runtime
3. Fix root cause, rerun build
4. Repeat until green

If blocked >20 minutes, report:
- exact failing file
- exact first error
- suspected root cause

## Step 5 — UI Verification (mandatory for UI changes)

Before running browser checks, ensure the dev server is up:

```bash
# Adjust port if needed
curl -fsS http://localhost:3000 >/dev/null || { echo "Dev server not running on :3000"; exit 1; }
```

### Preferred: mini-browser

```bash
google-chrome-stable --headless --no-sandbox --disable-gpu --remote-debugging-port=9222 --window-size=1280,900 &
# Wait briefly for Chrome + app hydration
sleep 2
mb go "http://localhost:3000/<target-route>"
mb shot /tmp/verify.png
mb text "body"
mb snap --json
```

### Fallback if mini-browser unavailable

Use one of:
- Playwright script (`npx playwright test`)
- Cypress snapshot run
- Manual screenshot + selector checks documented in PR

### For auth routes

Verify both states:
- logged-out state
- logged-in state (inject session or use test account)

## Step 6 — Logic Review (human sanity pass)

Read rendered flow top-to-bottom:
- any redundant sections?
- any missing state transitions?
- mode/flag behavior consistent?
- labels/branding consistent?

## Step 7 — PR + Evidence

```bash
git add -A && git commit -m "feat/fix: <summary>"
git push origin feat/<short-name>
```

Open PR with:
1. What changed
2. Why
3. Verification evidence (build output + screenshot paths)
4. Architecture/mode impact note

---

## Definition of Done

A task is done only if all are true:

- Correct file(s) were edited based on discovery map
- API contracts respected (no hardcoded server-owned values)
- Build/tests pass
- UI verification completed (or fallback evidence attached)
- Architecture/mode docs updated if impacted
- PR opened from feature branch

---

## Optional Repo-Level Enforcement (outside per-task flow)

Use CI to enforce long-term consistency:
- architecture-impact detector
- mode-flag detector
- temp/debug code blocker
- file-length thresholds by file type
