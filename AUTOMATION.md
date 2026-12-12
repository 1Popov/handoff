# Automation Upgrades

The automation options for a reader who wants the handoff to run with fewer manual steps than
the default.

## The three options

**(1) A self-wakeup command inside a live session.** The bundled `/loop` skill runs a prompt or a
slash command on a recurring interval, so a session that is still open can run a command
on a timer instead of waiting to be told. The primitive appeared in Claude Code 2.1.71. It is
an upgrade and not the default because it exists only while the session that started it is still
running.

**(2) A session-start receiver.** A `SessionStart` hook can detect a fresh handoff file and tell a
new session to read it and the documents it lists and continue the work, which is what `unpack`
asks of it. The hook
event appeared in 1.0.62, and the setting that reloads skills at session start arrived in 2.1.152.
It is an upgrade and not the default because it runs only once a session already exists.

**(3) A file-watch hook inside an already-open session.** A `FileChanged` hook can watch the
handoff files and react when one of them changes. The hook event appeared in 2.1.83. It fires only
inside an active session: it cannot start an absent one. It
is an upgrade and not the default either.

This document names the primitives and their releases and stops there: it ships no configuration
example. A reader who wants one of the three configures it against the runtime's own documentation.

## What none of the three removes

**None of the three removes the "user opens the new session" step.**

## Why automation is not the default

After `pack` the old session has nothing left to wait for, so a timer in it wakes for nothing. A
`SessionStart` hook fires in every new session of the project, including the ones that are not meant
to pick the handoff up.

## Nothing here is enabled

This skill writes no hook configuration into your
settings, carries no hook of its own and starts no recurring command. The handoff ships manual: the user runs `/handoff pack` in the old session, opens the new
session and runs `/handoff unpack` there. Anyone who wants one of the three upgrades sets it up themselves, in
their own runtime configuration, outside this skill.
