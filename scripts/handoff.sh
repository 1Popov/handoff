#!/usr/bin/env bash
# The deterministic bookkeeping of /handoff; every judgment stays in ../instructions. Outside the project it writes
# nothing (its own state lives under .git), and it never publishes anything.
set -u
SKILL=$(cd "$(dirname "$0")/.." && pwd)
SELF=$SKILL/scripts/handoff.sh
if ROOT=$(git rev-parse --show-toplevel 2>/dev/null); then REPO=1; else ROOT=$PWD; REPO=0; fi
SUBDIR=$(git rev-parse --show-prefix 2>/dev/null)   # where the session sits below the root; empty at the root
cd "$ROOT" || exit 1
H=.planning/handoff
RH=$H/RESUME-HERE.md
BUDGET=1200   # lines the receiving session may be asked to read before it can act
ROOM=27000    # characters one start command prints, kept well under the Bash tool's output cap
USED=0

main() {
  case ${1:-} in
    inject) inject "${2:-}" "${3:-}" ;;
    pack-start) pack_start ;;
    pack-docs) pack_docs ;; unpack-docs) ;;
    pack-finish) shift; pack_finish "$@" ;;
    unpack-start) read_handoff ;;
    *) say "usage: handoff.sh pack-start | pack-docs | pack-finish [doc...] | unpack-start | unpack-docs"; exit 2 ;;
  esac
}

inject() {  # inject PART SUBCOMMAND: what SKILL.md inlines before the first turn, in two parts that each fit the cap
  trap 'exit 0' EXIT   # a failing injected command would abort the whole invocation
  case $1:$2 in
    1:pack) pack_start ;; 2:pack) pack_docs ;;
    # unpack's lines are split over the two parts: a part that prints nothing reaches the session as an
    # empty result, which it reads as a script that never ran
    1:unpack) say "## Unpack (handoff.sh)"; read_handoff | head -n 1 ;; 2:unpack) read_handoff | tail -n +2 ;;
    1:*) say "NO SUBCOMMAND: print the usage above and stop." ;;
  esac
}

read_handoff() {  # unpack: the new session reads the handoff and continues the work
  local when=""
  [ -f "$RH" ] || { say "STOP: no handoff to read (no $RH)." "/handoff pack in the old session writes one."; exit 0; }
  say "Read $RH and the documents its section 6 lists, then continue the work."
  # its age, so a session can tell the last pack's handoff from an older one or from a pack that never committed
  [ "$REPO" = 1 ] && git diff --quiet HEAD -- "$RH" 2>/dev/null && when=$(git log -1 --format=%cr -- "$RH")
  if [ -n "$when" ]; then say "HANDOFF COMMITTED: $when."
  elif [ "$REPO" = 1 ] && ! git check-ignore -q -- "$RH"; then say "HANDOFF NOT COMMITTED: the last commit does not hold this version, so its /handoff pack may not have finished."
  else say "HANDOFF WRITTEN: $(date -r "$RH" '+%Y-%m-%d %H:%M')."; fi
  # a handoff packed before the interview was dropped still carries the section 9 that describes its loop
  text "$RH" | grep -qxF '## 9. Control questions' &&
    say "Do not follow the interview loop its section 9 describes: write no answers file and do not stop for a green light."
  if [ -n "$SUBDIR" ]; then say "PROJECT ROOT: $ROOT. These paths, and those section 6 lists, are relative to it."; fi
  return 0
}

pack_start() {
  local m t
  m=$(manifest)
  procedure pack
  say "" "## State (handoff.sh)" "" "SCRIPT: $SELF" "PROJECT ROOT: $ROOT"
  if [ -f "$RH" ]; then say "PRIOR HANDOFF: $RH exists."; else say "FIRST RUN: there is no $RH."; fi
  [ "$REPO" = 1 ] || say "NOT A GIT REPOSITORY: the handoff is written and the commit is skipped."
  record_dirty pack
  [ "$REPO" = 1 ] && cksum "$RH" >"$(git rev-parse --git-dir)/handoff-pack-sums" 2>/dev/null
  # the template before the manifest, so a long manifest can never push the template out of the printed text
  t=$(cat "$SKILL/templates/RESUME-HERE.md"); say "" "## Template: RESUME-HERE.md" "" "$t"; USED=$((USED + ${#t}))
  if [ -z "$m" ]; then say "" "MANIFEST: empty. Section 6's Read now renders \`no canon document\`."
  else say "" "MANIFEST (read order, line counts; a directory line stands for every document under it):"; listing "$m"; fi
  return 0
}

pack_docs() {  # the prior master handoff and the manifest documents, as far as the output budget allows
  local p t left=""
  [ -f "$RH" ] || [ -n "$(manifest)" ] || { say "NO DOCUMENTS: there is no prior handoff and no manifest document."; return 0; }
  [ -f "$RH" ] && show "Prior $RH" "$(text "$RH")"
  while IFS= read -r p; do
    t=$(text "$p")
    if [ $((USED + ${#t})) -le "$ROOM" ]; then say "" "## Manifest document: $p" "" "$t"; USED=$((USED + ${#t} + ${#p} + 30))
    else left+=$p$'\n'; fi
  done < <(manifest)
  [ -z "$left" ] || { say "" "## Not printed, Read what the work needs:"; listing "${left%$'\n'}"; }
  return 0
}

listing() {  # listing PATHS: each with its line count while that fits ROOM, else each .planning/ subdirectory as one line
  local full
  full=$(printf '%s\n' "$1" | while IFS= read -r p; do printf '  %s (%s lines)\n' "$p" "$(text "$p" | wc -l)"; done)
  if [ $((USED + ${#full})) -le "$ROOM" ]; then say "$full"; USED=$((USED + ${#full})); return 0; fi
  printf '%s\n' "$1" | while IFS= read -r p; do printf '%s\t%s\n' "$p" "$(text "$p" | wc -l)"; done | awk -F'\t' '
    match($1, /^\.planning\/[^\/]+\//) { d = substr($1, 1, RLENGTH); if (!(d in n)) o[++k] = d; n[d]++; l[d] += $2; next }
    { o[++k] = $1; c[$1] = $2 }
    END { for (i = 1; i <= k; i++) if (o[i] in n) printf "  %s (%d documents, %d lines)\n", o[i], n[o[i]], l[o[i]]
          else printf "  %s (%s lines)\n", o[i], c[o[i]] }'
}

pack_finish() {  # a Write or Edit that did not land is refused here rather than committed as if it had
  local bad=0 docs p stale="" sums
  [ "$REPO" = 1 ] && sums="$(git rev-parse --git-dir)/handoff-pack-sums" && [ -s "$sums" ] &&
    stale=$(cksum "$RH" 2>/dev/null | grep -xF -f "$sums" | cut -d' ' -f3)
  [ -n "${stale:-}" ] && fix "unchanged since pack-start, so its Write did not land: $stale"
  for p in "$@"; do [ "$REPO" = 1 ] && git ls-files --error-unmatch -- "$p" >/dev/null 2>&1 && git diff --quiet HEAD -- "$p" && fix "$p shows no change, so its Edit did not land"; done
  check_resume || bad=1
  if [ "$bad" = 1 ]; then say "NOTHING COMMITTED: fix every FIX line with Edit, then run pack-finish again."; return 0; fi
  docs=$(allowed pack "$@")
  set -f; local IFS=$'\n'; set -- $docs; unset IFS; set +f
  if [ "$REPO" = 1 ] && git check-ignore -q -- "$RH"; then
    say "HANDOFF IGNORED: git ignores $RH, so it is written and left out of the commit."
    if [ $# -gt 0 ]; then commit "handoff pack" "$@"; else say "COMMIT: nothing to commit"; fi
  else commit "handoff pack" "$RH" "$@"; fi
}

check_resume() {
  local bad=0 t k n m zone line e p secs s res cost=0 path entries
  [ -f "$RH" ] || { fix "$RH is missing"; return 1; }
  t=$(text "$RH" | strip_template_comment)
  t=${t//'{DATE}'/$(date +%Y-%m-%d)}
  leftover "$t" RESUME-HERE.md
  printf '%s\n' "$t" | grep -q '^\*\*CURRENT STATE:\*\* *[^ ]' || warn "the CURRENT STATE banner line is missing or empty"
  for k in 0 1 2 3 4 5 6 7 8 9; do
    n=$(printf '%s\n' "$t" | grep -c "^## $k\. ")
    if [ "$n" = 0 ]; then fix "RESUME-HERE.md has no '## $k.' heading"; continue; fi
    section "$t" "$k" | grep -q '[^[:space:]]' || fix "section $k is empty"
  done
  [ -n "$(section "$t" 8 | awk '/^```/{f = !f; next} f && /[^[:space:]]/')" ] || fix "section 8's fenced block is empty"
  zone=$(printf '%s\n' "$t" | read_now)
  entries=$(printf '%s\n' "$zone" | grep -E '^[0-9]+\. ')
  m=$(manifest)
  if [ -z "$entries" ]; then
    if ! printf '%s\n' "$zone" | grep -q 'no canon document'; then fix "section 6's Read now list carries no numbered entry"
    elif [ -n "$m" ]; then fix "Read now declares no canon document, but the manifest holds: $(echo $m)"; fi
  fi
  set -f; local IFS=$'\n'
  for line in $entries; do
    e=$(entry "$line")
    p=${e%% §*} secs=
    case $e in *" §"*) secs=${e#* §} ;; esac
    [ -f "$p" ] || { fix "a Read now entry names no file under the project root: $p"; continue; }
    if [ -z "$secs" ]; then cost=$((cost + $(text "$p" | wc -l))); continue; fi
    while :; do
      s=${secs%%, §*}
      res=$(heading_lines "$p" "$s")
      if [ "${res% *}" = 1 ]; then cost=$((cost + ${res#* }))
      else warn "$p §$s matches ${res% *} headings, not one; the receiving session reads the whole file"; cost=$((cost + $(text "$p" | wc -l))); fi
      [ "$s" = "$secs" ] && break
      secs=${secs#*, §}
    done
  done
  local s6 d; s6=$(section "$t" 6)
  for path in $m; do   # a backticked directory in section 6 covers every document under it
    printf '%s\n' "$s6" | grep -qF -- "$path" && continue
    d=$path; while [ "${d%/*}" != "$d" ]; do d=${d%/*}; printf '%s\n' "$s6" | grep -qF -e "\`$d/\`" -e "\`$d\`" && continue 2; done
    warn "manifest document $path is under neither heading of section 6"
  done
  unset IFS; set +f
  printf '%s\n' "$t" | grep -q 'costs the receiving session [^ ]* lines' || t=$(printf '%s\n' "$t" | awk '
    /^### Read now/ {on = 1} on && /^##/ && !/^### Read now/ {print "Reading this list and this handoff costs the receiving session {N} lines."; print ""; on = 0} {print}')
  [ "$bad" = 0 ] || return 1
  cost=$((cost + $(printf '%s\n' "$t" | wc -l)))
  t=$(printf '%s\n' "$t" | awk -v c="$cost" '/costs the receiving session [^ ]* lines/{$0 = "Reading this list and this handoff costs the receiving session " c " lines."} {print}')
  say "$t" >"$RH"
  say "READ COST: $cost lines (written into section 6)"
  [ "$cost" -le "$BUDGET" ] || warn "the read cost exceeds the $BUDGET-line budget; see pack.md Step 6"
  return 0
}

leftover() {  # leftover TEXT NAME: generation zones or slots the fill left behind
  printf '%s\n' "$1" | grep -q '<generate\|</generate>' && fix "$2 still carries a <generate> zone"
  printf '%s\n' "$1" | grep -v 'costs the receiving session' | grep -qE '\{(SLOT|N|DATE)\}' && fix "$2 still carries an unfilled {SLOT}"
  return 0
}

manifest() {  # markdown at the project root (agent files, then the readme, then the rest), then .planning/ outside the handoff
  if [ "$REPO" = 1 ]; then git -c core.quotePath=false ls-files --cached --others --exclude-standard -- '*.md' '*.MD'
  else find . -name .git -prune -o -type f \( -name '*.md' -o -name '*.MD' \) -print | sed 's|^\./||'; fi |
    awk -v h="$H/" 'index($0, h) != 1 && ($0 !~ /\// || index($0, ".planning/") == 1) {
      u = toupper($0); k = $0 ~ /\// ? 3 : u ~ /^(CLAUDE|AGENTS|GEMINI)\.MD$/ ? 0 : u ~ /^README/ ? 1 : 2; print k "\t" $0 }' |
    LC_ALL=C sort -u | cut -f2
}

record_dirty() {  # record_dirty RUN: the files with uncommitted changes as this run starts, which it never stages
  [ "$REPO" = 1 ] || return 0
  local list; list="$(git rev-parse --git-dir)/handoff-dirty-$1"
  { git -c core.quotePath=false diff --name-only HEAD 2>/dev/null; git -c core.quotePath=false diff --name-only --cached 2>/dev/null
    git -c core.quotePath=false ls-files --others --exclude-standard; } |
    grep -v "^$H/" | sort -u >"$list"
  local hits; hits=$(manifest | grep -xF -f "$list")
  [ -n "$hits" ] && { say "UNCOMMITTED AT START (manifest documents never to edit or stage):"; say "$hits" | sed 's/^/  /'; }
  return 0
}

allowed() {  # allowed RUN PATH...: prints the paths this run may stage and reports the rest
  local list="" p
  [ "$REPO" = 1 ] && list="$(git rev-parse --git-dir)/handoff-dirty-$1"
  shift
  for p in "$@"; do
    p=${p//\\//} p=${p#./} p=${p#"$ROOT"/}
    if [ ! -f "$p" ]; then say "NOT STAGED: $p is no file under the project root" >&2
    elif [ -n "$list" ] && [ -f "$list" ] && grep -qxF -- "$p" "$list"; then say "NOT STAGED: $p had uncommitted changes when this run started" >&2
    else say "$p"; fi
  done
}

commit() {  # commit MESSAGE PATH...: stage exactly these paths and commit only them; a git refusal is reported, never fatal
  local msg=$1 out; shift
  [ "$REPO" = 1 ] || { say "COMMIT: skipped, not a git repository"; return 0; }
  out=$(git add -- "$@" 2>&1) || { say "COMMIT: skipped, git add refused: $out"; return 0; }
  if git diff --cached --quiet -- "$@"; then say "COMMIT: nothing to commit"; return 0; fi
  out=$(git commit -q -m "$msg" -- "$@" 2>&1) || { say "COMMIT: skipped, git commit refused: $out"; return 0; }
  say "COMMIT: $(git rev-parse --short HEAD) $msg"
}

say() { printf '%s\n' "$@"; }
procedure() { local t; t=$(cat "$SKILL/instructions/$1.md"); say "$t"; USED=$(( ${#t} + 1500 )); }
show() {  # show TITLE TEXT: print a titled block while the output stays under ROOM, else name it to be Read
  if [ $((USED + ${#2})) -le "$ROOM" ]; then say "" "## $1" "" "$2"; USED=$((USED + ${#2} + ${#1} + 8))
  else say "" "## Not printed, Read it yourself: $1"; fi
}
fix() { say "FIX: $*"; bad=1; }
warn() { say "WARN: $*"; }
text() { tr -d '\r' <"$1"; }
section() { printf '%s\n' "$1" | awk -v k="$2" '/^## /{on = ($0 ~ "^## " k "\\. "); next} on'; }
entry() {  # entry LINE: the path and scope a numbered Read now entry names, backticks and bold optional
  local e; e=$(printf '%s\n' "$1" | sed -E 's/^[0-9]+\.[[:space:]]*//; s/^\*\*//')
  case $e in
    \`*) e=${e#\`}; e=${e%%\`*} ;;
    *) e=${e%% — *}; e=${e%% - *}; e=${e%%: *}; e=${e%%\*\**} ;;
  esac
  printf '%s\n' "$e" | sed 's/[[:space:]]*$//'
}
strip_template_comment() { awk '/^<!-- TEMPLATE/{c = 1} !c {print} c && /-->/{c = 0}'; }
read_now() { awk '/^### Read now/{on = 1; next} on && /^##/{exit} on'; }
heading_lines() {  # heading_lines FILE HEADING [print]: how many headings carry that text and the first one's line count, or its text
  text "$1" | awk -v s="$2" -v p="${3:-}" '
    /^#+ / { match($0, /^#+/); l = RLENGTH; h = substr($0, l + 1); sub(/^[ \t]+/, "", h); sub(/[ \t#]+$/, "", h)
             if (on && l <= L) on = 0
             if (h == s) { n++; if (n == 1) { on = 1; L = l } } }
    on { c++; if (p) print }
    END { if (!p) print n + 0, c + 0 }'
}

main "$@"
