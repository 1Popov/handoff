<!-- TEMPLATE: copy to .planning/handoff/ANSWERS.md, then fill. Strip this comment on copy.
     {SLOT} = replace with one value.  <generate>…</generate> = replace the whole block per its RULES.
     Everything else is PROTECTED VERBATIM: copy byte-identical, never retell. -->

# ANSWERS: knowledge-transfer verification

_Written by the fresh session after reading <generate id="canon-read-list">
RULES: The first round's read-list, exactly as the receiving procedure built it and in its order:
each entry as the producing procedure wrote it, its scope kept — a backticked path for a document
read whole, `path §Heading, §Heading` for one read to those sections and no further. It is that
read-list, not `INTERVIEW.md`'s. Where the list it was built from declared no canon, the exact words
`no canon document` and nothing else: an empty zone is indistinguishable from an unfilled one.
</generate>._

## Round {N}

<generate id="round-read-list">
RULES: What THIS round read, in the same entry form as the list above. On the first round, where that
list is this round's own, the exact line `As the preamble records.` and nothing else.
</generate>

<generate id="answers">
RULES: One numbered item per question THIS round answers, matching `INTERVIEW.md`'s numbering — every
question on a first round, and on a later round only the ones `/handoff unpack` sends back. A question
this round omits is not restated and not marked: the answer it last gave stands. Block shape:
`N. **{question restated in bold}**` on its own line, then the
answer prose indented under it. Keep each answer between 1 and 3 sentences.
EVERY answer cites its source as file + section, or honestly states "not in the seed docs" — a fixed
string, in which only the case of the first letter may vary. Citation
forms: `(FILE.md §2)`, `(FILE.md, Section Name)`, `(FILE.md)` when the file has no
sections; text quoted from a source goes in double quotes.
Rounds accumulate in this one file: on a later round, append a new `## Round {N}` heading
with its own three zones BELOW this round, and leave every earlier round byte-identical. The round
counter is the highest `## Round` heading in the file. There is no counter field.
</generate>

<generate id="round-defects">
RULES: One line per defect THIS round met while reading that no answer carries — a malformed or
unresolvable read-list entry, an absent master handoff, a document that contradicts itself, the
condition that sent the run down the full path. One test decides what belongs here: the thing changes
what a session would DO — a command that would fail, a number that would be used, a rule stated
backwards, a pointer to something that is gone. Two documents that agree in substance and differ in
wording, a stale phrase with nothing downstream of it, and a scope this round was not given to read are
not defects: leave them out. Where there was none, the exact line `None.` and
nothing else: an empty zone is indistinguishable from an unfilled one.
</generate>
