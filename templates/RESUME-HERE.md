<!-- TEMPLATE: copy to .planning/handoff/RESUME-HERE.md, then fill. Strip this comment on copy.
     {SLOT} = replace with one value.  <generate>…</generate> = replace the whole block per its RULES.
     Everything else is PROTECTED VERBATIM: copy byte-identical, never retell. -->

# RESUME HERE: master entry point (read this FIRST, fully, in a clean session)

**CURRENT STATE:** <generate id="current-state-banner">
RULES: One short banner line naming where the work stands right now. Freshly generated every handoff.
</generate>

## 0. The user's operating rules: VERBATIM (do not paraphrase, do not soften). These are the requirements.

<generate id="operating-rules">
RULES: Copy the user's operating rules VERBATIM from the project's canon, and name the canon document
each block was copied from.
</generate>

## 1. CURRENT STATUS ({DATE}): read before anything else

<generate id="current-status">
RULES: Where the work stands right now. Freshly generated every handoff.
</generate>

## 2. The GOAL: the main task (the user's own words, kept exactly)

<generate id="goal">
RULES: The goal in the user's own words, kept exactly: used maximally directly, with at most one
maximally-close-in-meaning paraphrase, at first capture only, then frozen and copied verbatim.
</generate>

## 3. The full plan

<generate id="plan">
RULES: The full plan.
</generate>

## 4. Results (the numbers, committed)

<generate id="results">
RULES: Results and committed numbers, copied as exact strings, never restated from memory.
</generate>

## 5. Operational learnings this session (durable, do not re-derive)

<generate id="learnings">
RULES: Durable operational learnings. What must NOT be done, traps, and things the new session
should not re-derive. A learning belongs to the project, not to the conversation: what the session
merely passed through on its way to the work earns no line here, however much of the session it took.
Open with `BLOCKING —` every entry whose violation destroys work or produces
a false green. Those are the entries the interview must test, so marking one that is merely useful
spends a question and makes the mark worthless.
</generate>

## 6. Where everything lives (all verified)

### Read now

<generate id="read-now">
RULES: What the next session reads before it answers anything, each entry at the scope that entry
names, as a numbered markdown list in
read order, repo-relative paths only and never an absolute machine path. Repo-relative means relative
to the packed project's root, the root this handoff sits two levels below in `.planning/handoff/`, and
that root is what the receiving session resolves every entry against — never its own workspace. One
clause per entry saying what the next session needs from it.
A document earns a place on this list by still mattering when the work resumes, and so does each of
its sections. Name the sections that still matter rather than the document holding them:
`path §Heading, §Heading`
is read to those sections and no further, and a section stands for its own subsections. Each heading
named must identify ONE heading of that document. A bare path is read whole. That is the form to
justify, not the form to default to: write one only where the whole document still matters, and let
the scoped form be the ordinary case. The list carries a line budget, which `pack`'s own self-check
enforces: what the next session must read before it can act belongs here, and what is wanted only when
one particular piece of work is touched belongs under the second heading. Never a directory: it
belongs under the other heading.
Where the manifest holds no document at all, this zone renders the exact words `no canon document` in
place of the numbered entries: the bare state is DECLARED, never left as an absent list, and the
receiving procedure reads that declaration rather than treating the list as malformed.
This list is re-decided every handoff, not inherited.
Close the list with one line on its own, in this exact form:
`Reading this list and this handoff costs the receiving session {N} lines.`
</generate>

### Where to look when you need it

<generate id="where-to-look">
RULES: Everything else worth naming — directories, classes of artifact, and documents that matter
when one particular piece of work is touched rather than at every handoff. One line each: the path,
repo-relative and never an absolute machine path, and what it holds. The receiving procedure does NOT
read these.
</generate>

## 7. How to continue in a clean session

<generate id="how-to-continue">
RULES: How to continue. The exact next step. Then whatever the new session cannot do for itself —
an action only the user can take, a process left running, an external job still in flight — or the
exact words `Nothing is pending on anyone else.` where there is none.
</generate>

## 8. Ready-to-paste starting prompt for a fresh session

```
<generate id="paste-prompt">
RULES: What the user does to start the fresh session, in English. Its FIRST line is the command the
user types and nothing else, which is the line the closing step prints; anything further this zone
carries follows that line. It stays inside this
fenced block. The fence is protected verbatim; only this zone is replaced.
The subcommand is a command the USER types, never an instruction addressed to the new session:
`disable-model-invocation: true` means a session cannot fire the skill, so a prompt telling it to
"run /handoff unpack" makes it try and fail.
</generate>
```

## 9. Control questions

The control questions are not here. They live in `.planning/handoff/INTERVIEW.md`, whose only writer
is `pack`.

The loop: the new session runs `/handoff unpack`, reads section 6's "Read now" list at the scopes that
list declares, plus `.planning/handoff/INTERVIEW.md` in full, writes its answers to
`.planning/handoff/ANSWERS.md`, tells the user it is ready, and then STOPS until the user relays the
green light from the old session. The user relays those answers back, and the old session runs
`/handoff check`, which grades them into `.planning/handoff/FEEDBACK.md`. Where that grading does not
close green, the document that was wrong or missing is repaired at its source and the new session runs
`/handoff unpack` again against the repaired documents — up to three rounds, after which the loop is
capped.
