# preflight

Universal pre-flight skill for coding tasks across repositories.

## Skill

- Path: `skills/preflight/SKILL.md`
- Name: `preflight`

## What it enforces

- Discovery-first workflow before edits
- Route/component and API contract mapping
- Build + test + UI verification before completion
- PR evidence and architecture impact checks

## Browser verification tool

This skill uses mini-browser for UI verification:

- GitHub: https://github.com/runablehq/mini-browser
- npm: https://www.npmjs.com/package/@runablehq/mini-browser

## Install mini-browser

```bash
npm install -g @runablehq/mini-browser
```

## Quick usage

```bash
mb go "http://localhost:3000/<route>"
mb shot /tmp/verify.png
mb text "body"
mb snap --json
```
