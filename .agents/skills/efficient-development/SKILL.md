---
name: efficient-development
description: Use for multi-step or repeated golfgame implementation, debugging, and release work requiring efficient context selection, concise logs, and verified results. Skip for trivial edits.
---
1. Read the concrete task and relevant AGENTS.md. Route documents using docs/TOKEN_EFFICIENCY.md.
2. Locate symbols and dependencies with targeted search; inspect only relevant ranges.
3. Confirm acceptance criteria and preserved behavior. Make a minimal, coherent diff.
4. Run targeted tests; use tools/agent_log.py for long noninteractive commands. Investigate failures using raw logs.
5. Before release, run all applicable mandatory checks from AGENTS.md. Never report unexecuted checks as passing.
6. Report changes, actual tests, build/IPA, blockers, and usage metrics if available. For a new unrelated task, start a fresh session with a short handoff.
