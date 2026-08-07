# handoff

**`/handoff` does not ask the next session to read your project. It asks it to prove that it did.**

Verified knowledge transfer between Claude Code sessions: the old session writes an exam, the new
session takes it, and the old session marks it — before anything is called transferred. What ends
the transfer is not a document you hope was enough. It is a graded record of what the next session
actually knew, and a green light some session had to earn.

You end a long session and open a fresh one. It reads the handoff document, says it has the picture,
and sounds right. Then it proposes the thing the last session ruled out, for a reason nobody wrote
down. A document read closely looks exactly like one that was skimmed, and nothing in an ordinary
handoff tells the two apart: you do not always write everything down and sometimes — even if rarely
— important information is lost on every transfer.

So this one does not stop at writing it down. The old session writes control questions out of what
it actually knows. The new session answers them from the project's own documents and cites a source
for every answer, or says plainly that the answer is not there. The old session grades those answers
against its own memory. Nothing counts as transferred until it has been answered correctly, with a
source.

It is not another summarizer. A summary is what you already have, and it is the thing that failed:
nothing about one tells you whether it was read, whether it was enough, or whether the fact that
mattered was in it. A summary is graded by the next mistake. This is graded before the work starts.

| An ordinary handoff | `/handoff` |
| --- | --- |
| writes a document | writes a document, then examines its reader |
| assumes it was understood | measures whether it was |
| you find out when the work goes wrong | you find out before the work starts |
| leaves your documents as they already were | repairs them where the exam proves them wrong |
| one-way | the answers come back while the old session still remembers |

## Install

Requires Claude Code 2.1.110 or newer. Either route below needs read access to the repository.

The repository is the skill, so cloning it into your personal skills directory is the whole install:

```bash
git clone https://github.com/1Popov/handoff.git ~/.claude/skills/handoff
```

Windows PowerShell does not expand a leading `~` in an argument it hands to `git`. It exits zero,
prints nothing, and creates a directory named `~` beside you, so write `$HOME` out:

```powershell
git clone https://github.com/1Popov/handoff.git "$HOME\.claude\skills\handoff"
```

Then type `/handoff` with no argument. It answers with its three subcommands, which is how you know
the install took. A running session picks up a newly installed skill without a restart; if yours
does not, `/reload-skills` re-scans.

What is installed is the clone, so updating is pulling it and nothing else:

```bash
git -C ~/.claude/skills/handoff pull
```

```powershell
git -C "$HOME\.claude\skills\handoff" pull
```

If that directory already holds an older copy that was downloaded rather than cloned, remove it
first. `git clone` refuses to write into a directory that is not empty.

### The plugin route

There is a second route for people who keep their tools as plugins. It needs Claude Code 2.1.142 or
newer, and it names the command `/handoff:handoff` rather than `/handoff`. Both lines are typed
inside Claude Code:

```
/plugin marketplace add 1Popov/handoff
/plugin install handoff@handoff-skill
```

Installed that way it updates through `/plugin`, never through `git`:

```
/plugin marketplace update
/plugin update
```

Take one route or the other. Both at once leaves two copies of the same skill on your machine, under
two different names.

## Use it

The two sessions are two Claude Code windows, open at the same time on the same project folder. The
old one has been doing the work and is running out of room. The new one is the window you just
opened to carry on. They never talk to each other: everything passes through four files in your
repository, which is also what lets you read the whole exchange afterwards.

In the session that holds the knowledge, run `/handoff pack`. It writes the handoff and the
interview, commits them, and prints the prompt to paste into the next session.

Open a second window in the same project, paste that prompt, and run `/handoff unpack`. It reads
what the handoff names, writes its answers, and stops.

Back in the first window, run `/handoff check`. It grades. On green you are done. Otherwise it names
what to repair and you run the second step again — three rounds at most.

`/clear` is not the move here. Clearing or closing the old window destroys the grader, and `check`
then grades from an empty context and prints a green light over nothing. Keep that window open until
it prints the light.

## The loop

```
OLD SESSION                          NEW SESSION

  /handoff pack ──── writes ────►  RESUME-HERE.md
                                   INTERVIEW.md
                                        │
                                        ▼
                                   /handoff unpack
                                     reads what the handoff names,
                                     answers with a source, stops
                                        │
                                   ANSWERS.md
                                        │
  /handoff check ◄──────────────────────┘
    one verdict per answer:
    PASS / FAIL / DOC-GAP / DOC-STALE / NO-MEMORY
        │
        ├── not green ──► repairs the DOCUMENT, then round 2, three at most
        └── green ──────► STATUS: GREEN
```

## What a verdict means

PASS is a correct answer. FAIL is careless reading, and it is the only verdict that blames the
session answering. DOC-GAP means the fact is genuinely missing from the documents; the session that
reported it did nothing wrong, and the document is repaired before the correction goes back.
DOC-STALE means a document asserts something that is no longer true. NO-MEMORY means the grader does
not hold the expected answer itself — never a pass, and never carrying a green light.

An honest "not in the seed docs" is graded as a defect in the documents, not in the reader. A
confident guess with no source is what fails. Admitting a gap is always cheaper than covering one.

Here is a real round from this project's own history. The old session asked about a measurement it
had made itself, one whose result had gone into a project document weeks earlier. The new session
found that document, read it correctly, and answered with the citation. The grade came back:

> **DOC-STALE** — the answer is a faithful reading of `.planning/STATE.md`, and that entry is no
> longer true. […] Nothing is wrong with the reading. The document was wrong. Repaired before this
> correction was written.

Read that again. The new session did nothing wrong. A later measurement had overturned that entry
and nobody had updated it, so the document had been quietly lying to every session that read it.
Nothing about the answer could have revealed that, and no summary or checklist would have caught it.
The only thing that could was a question whose real answer one session still held in memory, asked
while it still held it.

That is what the return path buys. Most handoffs are one-way: you write the document, the next
session reads it or does not, and you find out which when something goes wrong. Here the answers
come back while the old session still remembers, a misreading is corrected before it reaches the
work, and a wrong document is fixed at its source. Every cycle leaves the project's own documents
more correct than it found them, audited against a memory that was about to disappear.

## What the new session reads

Not your whole project. The handoff names what to read and what to merely know the location of, and
an entry can name three sections of a fifty-page log instead of the log. The old session decides
that, because it is the one that knows, and it reports what the list will cost before you spend it.

A second round is cheaper still: it reads the corrections and the documents they name, answers again
only what did not pass, and carries the rest forward untouched.

Scope it too tightly and the missing fact comes back as a documentation gap, repaired by the same
loop that catches everything else.

## Boundaries

Six places this will not help you, named here rather than left for you to find.

- **It grades what it thought to ask.** At most ten questions, written from one session's memory.
  What that session forgot it knew, it cannot ask about, and no verdict covers it.
- **The green light is the grader's assertion, and nothing on disk can check it.** The expected
  answers exist only in the old session's context, deliberately: a key in a file is a key the new
  session can read instead of reading the documents. The cost of that choice is that a PASS is
  exactly as good as the grader's memory, and there is no way to audit one after the fact.
- **Grading spends the old session's remaining context**, the resource that makes it a grader. Run
  `pack` while there is enough of it left. If that session has already been auto-compacted, its
  memory is thinner than it looks and nothing here measures that.
- **You open the new session and you relay the green light.** No hook does it for you: a file-change
  hook fires only inside a session that is already running, so it can neither wake an idle session
  nor start one that does not exist.
- **Three rounds maximum.** Still not green after three means the failing section of the document
  gets rewritten, rather than the new session being questioned a fourth time.
- **The tool closes nothing.** The green light reports that the context transferred and says you can
  close the old session. Closing it is yours to do.

## Where the files go

Four files under `.planning/handoff/`: `RESUME-HERE.md`, the master handoff; `INTERVIEW.md`;
`ANSWERS.md`; and `FEEDBACK.md`, which carries the verdicts and the green light. Each has exactly
one writer.

A project that already keeps its documents in `.planning/` gets them written into; a project without
one gets the directory created. The skill needs no framework, and outside Claude Code it needs only
`git`. It commits exactly the files it wrote or repaired, named one by one, never the working tree
wholesale, and it never pushes.

`pack` also edits documents you wrote yourself. On its way through it reads the ones the handoff will
name, and where a fact in them is demonstrably wrong it repairs that document at its source. Those
edits are staged one by one and committed, so each is visible in the commit and can be undone.

Why none of this runs by itself, and the three automation options you could add:
[AUTOMATION.md](AUTOMATION.md).

## License

MIT. See [LICENSE](LICENSE).
