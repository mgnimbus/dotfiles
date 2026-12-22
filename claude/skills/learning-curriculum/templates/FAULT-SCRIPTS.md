# Fault scripts: inject, check, reset

Skeletons for the scripts behind the challenge gate (SKILL.md §3b) and the drill harness (§6). They work as written with one harmless sample fault, so you can run them before you add your own.

| Use | Files | Faults |
|---|---|---|
| Drills | `lab/drills/faults.sh`, `inject.sh`, `check.sh`, `reset.sh` | random, from finished phases |
| Challenge | `challenge/<N>-faults.sh`, `<N>-setup.sh` (from `inject.sh`), `<N>-reset.sh` | a fixed list; the challenge's own Verify commands do the grading |

**Rules**

- Faults and the answer key are sealed (SKILL.md §0). No script prints a fault's name or cause. `check.sh` reports by number only.
- Inject only on a disposable lab: keep the flag, and add a guard that recognises the lab (host name, cluster context, instance tag).
- Refuse to inject twice. A second run would mix two sets of faults and lose the first key.
- Write each fault to the key **before** injecting it, so a run that dies halfway can still be reset.
- `check.sh` is read-only. Each check tests the outcome the user needs **and** rejects the lazy fix (`chmod 777`, a deleted policy, a disabled control).
- `reset.sh` is safe to run again, and removes only what the scripts created.
- Test on the lab before relying on them: check fails after inject, passes after the real fix, still fails after the lazy fix, and reset runs twice without errors.

**For a challenge,** copy `faults.sh`, `inject.sh` and `reset.sh` under the names above, then change four things: the `source` line in both scripts, `STATE_DIR` and `LAB_ROOT` (so a drill can't collide with it), the selection (a fixed list), and the closing message (it has no `check.sh`).

## faults.sh

One fault is one line in `FAULTS` plus three functions: `inject_<id>`, `check_<id>` and `undo_<id>`.

```bash
#!/usr/bin/env bash
# faults.sh: fault library, sourced by the other scripts. SEALED: learners don't read it.
# shellcheck disable=SC2034   # the variables are used by the scripts that source this

STATE_DIR="${DRILL_STATE:-$HOME/.local/state/course-drill}"   # use a separate one per challenge
LAB_ROOT="${DRILL_ROOT:-$HOME/drill-lab}"                     # sandbox the faults live in
KEY="$STATE_DIR/answer-key"

die() { printf '%s: ERROR: %s\n' "${0##*/}" "$*" >&2; exit 1; }

FAULTS=(            # "<id> <phase>"
  "page_mode 01"
)

setup_sandbox() {   # the healthy state, before any fault
  mkdir -p "$LAB_ROOT"
  touch "$LAB_ROOT/.drill-sandbox"          # reset only deletes a directory with this marker
  printf 'OK\n' > "$LAB_ROOT/index.html"
  chmod 0644 "$LAB_ROOT/index.html"
}

# Sample fault: the page can't be read. Lazy fix to reject: making it world-writable.
inject_page_mode() { chmod 0000 "$LAB_ROOT/index.html"; }
check_page_mode() {
  local mode
  mode="$(stat -c %a "$LAB_ROOT/index.html" 2>/dev/null)" || return 1
  (( (8#$mode & 8#444) == 8#444 && (8#$mode & 8#002) == 0 ))
}
undo_page_mode() { chmod 0644 "$LAB_ROOT/index.html"; }
```

## inject.sh

```bash
#!/usr/bin/env bash
# usage: ./inject.sh --i-am-on-a-disposable-lab [--topics 01,02] [--random 3]
set -euo pipefail
# shellcheck source=/dev/null
source "$(dirname "${BASH_SOURCE[0]}")/faults.sh"

confirmed=0 topics="" count=1
while (( $# )); do
  case "$1" in
    --i-am-on-a-disposable-lab) confirmed=1; shift ;;
    --topics) topics="${2:?--topics needs a list}"; shift 2 ;;
    --random) count="${2:?--random needs a number}"; shift 2 ;;
    *) die "unknown argument: $1" ;;
  esac
done
(( confirmed )) || die "add --i-am-on-a-disposable-lab"
# Add a guard for this lab here, e.g.: [[ "$(hostname)" == cp ]] || die "not the lab host"
[[ ! -e "$KEY" ]] || die "faults are already active: run reset.sh first"

candidates=()
for entry in "${FAULTS[@]}"; do
  read -r id phase <<<"$entry"
  if [[ -z "$topics" || ",$topics," == *",$phase,"* ]]; then candidates+=("$id"); fi
done
(( ${#candidates[@]} )) || die "no faults for topics: $topics"
mapfile -t selected < <(printf '%s\n' "${candidates[@]}" | shuf -n "$count")
# Challenge: drop --topics/--random and set a fixed list instead: selected=(id1 id2)

mkdir -p "$STATE_DIR"
: > "$KEY"
chmod 0600 "$KEY"
setup_sandbox
for id in "${selected[@]}"; do
  printf '%s\n' "$id" >> "$KEY"      # before injecting, so reset covers a failed run
  "inject_$id"
done

printf '%d fault(s) active. Symptom: %s\n' "${#selected[@]}" "users report the page is broken"
printf 'Grade: ./check.sh   Undo: ./reset.sh   Do not open %s\n' "$KEY"
```

## check.sh

```bash
#!/usr/bin/env bash
# usage: ./check.sh    (read-only; run it as often as you like)
set -uo pipefail
# shellcheck source=/dev/null
source "$(dirname "${BASH_SOURCE[0]}")/faults.sh"
[[ -s "$KEY" ]] || die "no active faults: run inject.sh first"

n=0 fail=0
while read -r id; do
  n=$((n + 1))
  if "check_$id"; then
    printf '  PASS  fault %d\n' "$n"
  else
    printf '  FAIL  fault %d\n' "$n"
    fail=$((fail + 1))
  fi
done < "$KEY"
printf 'Result: %d of %d fixed\n' "$((n - fail))" "$n"
(( fail == 0 ))
```

## reset.sh

```bash
#!/usr/bin/env bash
# usage: ./reset.sh    (safe to run again)
set -uo pipefail
# shellcheck source=/dev/null
source "$(dirname "${BASH_SOURCE[0]}")/faults.sh"

if [[ -e "$KEY" ]]; then
  while read -r id; do "undo_$id" 2>/dev/null || true; done < "$KEY"
fi
if [[ -e "$LAB_ROOT/.drill-sandbox" ]]; then rm -rf -- "$LAB_ROOT"; fi
rm -f -- "$KEY"
echo "lab reset"
```
