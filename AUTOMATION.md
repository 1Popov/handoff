# Automation Upgrades

The automation options for a reader who wants the handoff loop to run with fewer manual steps than
the default.

## The three options

**(1) A self-wakeup command inside a live session.** The bundled `/loop` skill runs a prompt or a
slash command on a recurring interval, so an old session that is still open can re-check the handoff
files on a timer instead of waiting to be told. The primitive appeared in Claude Code 2.1.71. It is
an upgrade and not the default because it exists only while the session that started it is still
running, and because of the context cost stated below.

**(2) A session-start receiver.** A `SessionStart` hook can detect a fresh interview file and turn a
new session into the receiver, running the consuming subcommand without being asked for it. The hook
event appeared in 1.0.62, and the setting that reloads skills at session start arrived in 2.1.152.
It is an upgrade and not the default because it runs only once a session already exists.

**(3) A file-watch hook inside an already-open session.** A `FileChanged` hook can watch the three
handoff files and react when one of them changes. The hook event appeared in 2.1.83. It fires only
inside an active session: it cannot wake an idle session and it cannot start an absent one. It
is an upgrade and not the default either.

This document names the primitives and their releases and stops there: it ships no configuration
example. A reader who wants one of the three configures it against the runtime's own documentation.

## What none of the three removes

**None of the three removes the "user opens the new session" step.**

## Why automation is not the default

Two reasons. First, the old session near `/clear` has little context budget left. Polling burns
exactly the resource that makes it valuable as a grader. Second, the negotiation of documentation
truth between two sessions is precisely where the user's eye is required.

## Nothing here is enabled

This skill registers no hook, writes no
hook configuration, and starts no recurring command. The loop ships manual: the user opens the new
session, runs the consuming subcommand there, triggers the grading subcommand in the old session,
and relays the green light. Anyone who wants one of the three upgrades sets it up themselves, in
their own runtime configuration, outside this skill.
