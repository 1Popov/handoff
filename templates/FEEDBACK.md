<!-- TEMPLATE: copy to .planning/handoff/FEEDBACK.md, then fill. Strip this comment on copy.
     {SLOT} = replace with one value.  <generate>…</generate> = replace the whole block per its RULES.
     Everything else is PROTECTED VERBATIM: copy byte-identical, never retell. -->

# FEEDBACK

_Graded against the old session's full conversation context. Verdicts per
question: PASS / FAIL / DOC-GAP / DOC-STALE / NO-MEMORY._

## Round {N} (graded by the old session, {DATE})

<generate id="verdicts">
RULES: One numbered item per interview question, matching `ANSWERS.md`'s numbering. Shape:
`N. {VERDICT}: <one-line reason>`, that one line whichever the verdict is, and never the correction
itself. Grade ONLY from `ANSWERS.md` plus this
session's own conversation context. Never write an answer key to disk.
FAIL means careless reading and
carries a correction addressed to the new session; DOC-GAP means the fact is genuinely missing from
the docs, and on a DOC-GAP the source document is fixed FIRST, then the correction is sent.
DOC-STALE means the document asserts something that is no longer true, and is handled exactly as
DOC-GAP. NO-MEMORY means the grading session does not hold the expected answer for that question: never
a pass, never carrying green.
Rounds accumulate in this one file: on a later round, splice a new
`## Round {N} (graded by the old session, {DATE})` heading with its own verdicts zone in BELOW every
earlier round and ABOVE the `## STATUS: ` trailer, and leave every earlier round byte-identical,
correction block included. The round counter is the highest `## Round`
heading in the file. There is no counter field.
</generate>

<generate id="summary">
RULES: One short closing paragraph for this round:
`No FAIL. No DOC-GAP surfaced` when nothing was raised; otherwise name what was raised and what it
triggered.
On a non-green round the correction block addressed to the new session closes this zone, and that block
is the correction's one home. On a capped close no correction block is written: the zone names what was
left unresolved and what this run rewrote.
</generate>

## STATUS: {GREEN | CORRECTIONS REQUIRED | CAPPED}

<generate id="status-body">
RULES: On GREEN, this line exactly and nothing else:
The whole context has been transferred correctly, you can close the session.
On CAPPED, one line stating that the loop closed at three rounds without green, naming the section this
run rewrote or that none was rewritten, and any document left unrewritten or off limits. No round is
solicited and no block is addressed to a further session: the next move is the user's.
Otherwise, one line naming the round whose summary carries the correction block addressed to the new
session.
This trailer is a FILE-LEVEL sibling of the round headings, always last, never nested inside a
round. It is rewritten in place on every round; nothing else in the file is.
</generate>
