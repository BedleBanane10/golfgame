# Token Efficiency Mode

Goal: more verified working code per token, never fewer tests or weaker correctness.

## Context routing

Start with the task and symbol search (`rg -n`, `rg --files`, or equivalent). Read targeted ranges. Load additional context when needed:
| Question | Source |
|---|---|
| Current milestone / next task | ROADMAP.md, CODEX_TASKS.md (relevant section) |
| Implemented behavior / release | ../CHANGELOG.md |
| Game design | GDD.md, DESIGN_PILLARS.md (relevant section) |
| Code boundaries / content | ARCHITECTURE.md, CONTENT_GUIDE.md |
| Tests | TESTING.md, affected tests |
| Build and distribution | BUILD_AND_RELEASE.md, affected workflow |
| Review | ../AGENTS.md, git diff, relevant tests |

Never recursively load all docs by default. Respect nested AGENTS.md and investigate dependencies when uncertain.

## Codex task format

```text
Goal: <one outcome>
Scope: <known paths/symbols; discover if unknown>
Preserve: <existing behavior/constraints>
Acceptance: <observable criteria>
Verify: <targeted tests; required release checks>
Deliver: minimal diff; concise evidence; blockers.
```

Plan and resolve creative tradeoffs before handing off implementation. One coherent task per session; batch tightly related edits. Use a fresh session for unrelated tasks, or native context compaction if available. Handoff: branch/commit, goal, changed paths, decisions, tests/results, remaining work. Never include secrets or private user data.

## Reasoning selection

Low: text, routine content. Medium: scoped bugs and UI. High: physics, difficult debugging, architecture. Extra high only when complexity warrants and the interface supports it. Escalate when uncertain. Set effort in the Codex interface when available; this document cannot change model settings.

## Logs and builds

Run `python3 tools/agent_log.py -- <command> [args...]` for long noninteractive commands. It retains a full local temporary log, prints bounded output and returns the original exit status (signals mapped to shell convention). Inspect the raw log for unexpected failures; do not pass secret-bearing commands. Use `git diff --stat`, targeted diff and CI failed-step excerpts. Do not repeatedly download successful logs. CI remains authoritative; no paid builds or weakened checks. Preserve the full IPA/artifact pipeline for releases.

## Optional tools

RTK: use only if installed and verified in the actual Codex environment; prefer pinned releases and official instructions. Compare exit status and failure output to raw command. No remote install script or mandatory dependency. Serena MCP: optional symbol navigation after confirming compatible Godot/GDScript support and environment access; built-in search remains the default. Do not send private repository material to third-party services without authorization. Use native compact/skills only when supported. Repo skill: .agents/skills/efficient-development/SKILL.md; load for complex or repeated work, not routine tasks.

## Measure

Record comparable tasks with task class, model/effort, input/output/cached tokens if exposed, elapsed time, changed paths, tests, outcome and usage-limit delta if visible. Use unavailable rather than estimates. Do not treat cached tokens or usage windows as equivalent to billed tokens. Compare median total tokens and acceptance rate across at least five comparable tasks per group; separate failed/retried runs and include their cost. No telemetry service, credentials, or private data committed. Initial target 30–50% reduction is a hypothesis, not a guarantee.

Report format: changes; tests with actual results; build/IPA status; blocker/risk; measured usage or unavailable.
