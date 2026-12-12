---
name: handoff
description: >
  Hands one session's knowledge to a fresh session. pack (old session) writes the
  handoff and commits it; unpack (new session) reads the handoff and continues the work.
argument-hint: "pack | unpack"
disable-model-invocation: true
allowed-tools: Read, Write, Edit, Glob, Grep, Bash(bash *scripts/handoff.sh*), Bash(git add:*), Bash(git commit:*), Bash(git status:*), Bash(git ls-files:*), Bash(git rev-parse:*)
---

You received: `/handoff $ARGUMENTS`

The skill's script, `scripts/handoff.sh` under the skill's base directory (`${CLAUDE_SKILL_DIR}`), has run
for that subcommand. Its output closes this message: for `pack` the procedure, then the state and files it needs;
for `unpack` the lines under `## Unpack (handoff.sh)`.
Follow it exactly; where it prints `STOP:`, say so in one sentence and stop. Where that output is missing
or says shell execution is disabled, and the subcommand is `pack` or `unpack`, run
`bash "<base directory>/scripts/handoff.sh" <subcommand>-start` yourself, plus `<subcommand>-docs` in the same message.

Where the subcommand is not `pack` or `unpack`, do NOT guess one. Print this usage and stop:

  **`/handoff` needs one subcommand:**
  - **pack** (old session): write the handoff and commit it.
  - **unpack** (new session): read the handoff and continue the work.

!`bash '${CLAUDE_SKILL_DIR}/scripts/handoff.sh' inject 1 $ARGUMENTS`
!`bash '${CLAUDE_SKILL_DIR}/scripts/handoff.sh' inject 2 $ARGUMENTS`
