# File Protocol

All three subcommands (`pack`, `unpack`, and `check`) Read this file to resolve where each handoff
file lives and who is allowed to write it.

## What the skill requires

Requires Claude Code 2.1.110 or newer.

## Production paths and the one writer per file

`/handoff` produces four files. Each has exactly one writer subcommand; every other subcommand only
reads it.

| Production path | Writer | Readers | Session |
|-----------------|--------|---------|---------|
| `.planning/handoff/RESUME-HERE.md` | `pack` | `unpack` | old writes, new reads |
| `.planning/handoff/INTERVIEW.md` | `pack` | `unpack`, `check` | old writes, both read |
| `.planning/handoff/ANSWERS.md` | `unpack` | `check`, `unpack` (its own later rounds) | new writes, old reads |
| `.planning/handoff/FEEDBACK.md` | `check` | `unpack` | old writes, new reads |

`check` runs in the old session, so its DOC-GAP and DOC-STALE repairs to the canon or to
`RESUME-HERE.md`, and its archive move on a green close, are that session's own writes rather than a
second writer.

Nothing reads the archive. Every gate in the three procedures names an exact production path from the
table above and never resolves one by pattern over `.planning/handoff/`.

Every production path resolves against the packed project's root — the repository's top level, or the
directory the session was opened in where there is none — never against a subdirectory the session
happens to sit in.

## No clipboard

ALL content flows through files; nothing through the clipboard.

## Reading a file fully

`Read` caps at a default line count, so "no offset and no limit" is a first call, not a guarantee of the
whole file. Every read of a file this skill treats as whole keeps issuing offset `Read` calls until the
last line is in hand. No procedure has to say so for this to apply.

## The round number

`INTERVIEW.md` carries the round number of the cycle it opens, as its single `## Round` heading, and is
the only place that number is set. Call it R. All three subcommands take R from there rather than
deriving one of their own, and each may Grep the `## Round` heading lines it needs out of
`INTERVIEW.md`, `ANSWERS.md` and `FEEDBACK.md` before any step of its own orders those files read.

- `pack` sets R to one greater than the highest `## Round` heading across `ANSWERS.md` and
  `FEEDBACK.md` taken together, and to 1 when both are absent. A round in `ANSWERS.md` below R that
  `FEEDBACK.md` never graded is an orphan of the superseded cycle, named in the closing message rather
  than dropped.
- `unpack` answers round N: the greatest of R, one more than the highest `## Round` heading in
  `ANSWERS.md`, and one more than the highest `## Round` heading in `FEEDBACK.md`.
- `check` grades round N, the highest `## Round` heading in `ANSWERS.md`. It stops and reports rather
  than grading unless N is at least R, and unless the highest `## Round` heading in `FEEDBACK.md` is
  below N. A refusal names the state it found and the command that advances it: `/handoff unpack` in
  the new session where no round at or above R is answered, and the next round's `unpack` where round
  N is already graded — save a `CAPPED` trailer, which only a `pack` re-opens.
- This cycle's round count is the number of gradings it has had, never the number of `unpack`
  invocations: the `## Round` headings in `FEEDBACK.md` numbered at or above R, plus the round a
  grading run is grading if it is not yet among them. Three is the cap.

Throughout, an absent file has a highest `## Round` heading of zero. An `INTERVIEW.md` present without
a `## Round` heading has no R at all: the run says so in one sentence and stops, rather than
improvising one.

## The commit path

Plain `git` in every project (`git add`, then `git commit`), with no capability probe and no fallback
chain. A reader may substitute a framework's own commit verb. The four production paths above do not
branch by mode.
