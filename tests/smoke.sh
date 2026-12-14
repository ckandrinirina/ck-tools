#!/usr/bin/env bash
# tests/smoke.sh — drives ck-tools' shell scripts (bin/ck-disk, bin/ck-tools-report,
# bin/ck-guide-render, scripts/format.sh) against throwaway repositories. Docker is a generated stub that answers
# from files, so no daemon is ever touched.
# Bash 3.2, no deps beyond git, awk, sed.

set -uo pipefail

ROOT="$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd -P)"
WORK="$(CDPATH='' cd -- "$(mktemp -d "${TMPDIR:-/tmp}/ck-tools-smoke.XXXXXX")" && pwd -P)"
trap 'rm -rf "$WORK"' EXIT
PASS=0; FAIL=0
US="$(printf '\037')"

ok()   { printf 'ok      %s\n' "$1"; PASS=$((PASS + 1)); }
bad()  { printf 'FAIL    %s\n' "$1"; [ -n "${2:-}" ] && printf '%s\n' "$2" | sed 's/^/        /'; FAIL=$((FAIL + 1)); }
has()  { case "$3" in *"$2"*) ok "$1" ;; *) bad "$1" "expected to contain: $2"$'\n'"got: $3" ;; esac; }
lacks(){ case "$3" in *"$2"*) bad "$1" "expected NOT to contain: $2"$'\n'"got: $3" ;; *) ok "$1" ;; esac; }
eq()   { [ "$2" = "$3" ] && ok "$1" || bad "$1" "expected: $2"$'\n'"got:      $3"; }
gitq() { git -c user.email=t@t -c user.name=t "$@"; }

# ---- stub docker -----------------------------------------------------------------------
# $STUB/up present = the daemon answers. $STUB/containers: id|working_dir|state per line.
# $STUB/orphans: rows of `docker ps -a --format` (id, state, working_dir, project, name).
# $STUB/inspect: rows of `docker inspect --format` as ck-disk asks for them; $STUB/stats: of
# `docker stats`. $STUB/stopfail present = `docker stop` fails. $STUB/images: local image ids;
# $STUB/vols/<volume>/: what a volume holds (no folder = it cannot be read); $STUB/mounts: the
# volumes of the containers ck-disk removes; $STUB/sysdf: `docker system df -v`.
# Every call is appended to $STUB/calls.
STUB="$WORK/stub"; mkdir -p "$STUB/bin"
cat >"$STUB/bin/docker" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$*" >>"$STUB/calls"
[ -f "$STUB/up" ] || exit 1
case "$1" in
  version) echo 27.0.0 ;;
  inspect)
    case "$*" in
      *Destination*) ;;                                      # a probe's own volumes: none
      *"--format {{range .Mounts}}"*) cat "$STUB/mounts" 2>/dev/null ;;
      *) cat "$STUB/inspect" 2>/dev/null ;;
    esac ;;
  image) case "$2" in ls) cat "$STUB/images" 2>/dev/null ;; inspect) echo 0 ;; esac ;;
  container) for a in "$@"; do case "$a" in *:/ckv:ro) echo "probe:${a%%:/ckv:ro}" ;; esac; done ;;
  cp) v="${2#probe:}"; v="${v%%:/ckv}"; [ -d "$STUB/vols/$v" ] || exit 1; tar -cf - -C "$STUB/vols/$v" . ;;
  system) [ "$2 ${3:-}" = "df -v" ] && cat "$STUB/sysdf" 2>/dev/null ;;
  stats) cat "$STUB/stats" 2>/dev/null ;;
  stop) [ ! -f "$STUB/stopfail" ] || exit 1; shift; for a in "$@"; do echo "$a"; done ;;
  ps)
    [ "$*" != "ps -aq --no-trunc" ] || { cut -d"$(printf '\037')" -f1 "$STUB/inspect" 2>/dev/null; exit 0; }
    wd=""; run=""; fmt=""
    for a in "$@"; do
      case "$a" in
        label=com.docker.compose.project.working_dir=*) wd="${a#label=com.docker.compose.project.working_dir=}" ;;
        status=running) run=1 ;;
        --format) fmt=1 ;;
      esac
    done
    if [ -n "$fmt" ]; then cat "$STUB/orphans" 2>/dev/null; exit 0; fi
    [ -n "$wd" ] || exit 0
    awk -F'|' -v wd="$wd" -v run="$run" '$2 == wd && (run == "" || $3 == "running") { print $1 }' "$STUB/containers" 2>/dev/null ;;
  rm) shift; for a in "$@"; do case "$a" in -*) ;; *) echo "$a" ;; esac; done ;;
  volume)
    case "$2" in
      ls) cat "$STUB/volumes" 2>/dev/null ;;
      rm) grep -qx -- "$3" "$STUB/volfail" 2>/dev/null && exit 1 ;;
    esac ;;
  context) [ "$2" = show ] && cat "$STUB/context" 2>/dev/null ;;
esac
exit 0
EOF
chmod +x "$STUB/bin/docker"
export STUB
mkdir -p "$WORK/home"
DISK() { env -u DOCKER_HOST HOME="$WORK/home" PATH="$STUB/bin:$PATH" "$ROOT/bin/ck-disk" "$@"; }

# ---- ck-disk: worktrees ------------------------------------------------------------------
echo "=== ck-disk worktrees ==="
R="$WORK/roots/repo"; mkdir -p "$R" && cd "$R" && git init -q -b main . && echo a >a && printf 'node_modules/\n.env\n' >.gitignore && gitq add a .gitignore && gitq commit -qm init
# a finished worktree: its branch has a commit of its own, and that commit landed in main
mkdone() { gitq worktree add -q "$WORK/roots/wt-$1" -b "$1" && echo "$1" >"$WORK/roots/wt-$1/$1.txt" && gitq -C "$WORK/roots/wt-$1" add "$1.txt" && gitq -C "$WORK/roots/wt-$1" commit -qm "$1" && gitq -C "$R" merge -q --ff-only "$1"; }
mkdone 'done'; mkdone busy
# fast-forwarded onto main without a commit of its own: not finished work
gitq -C "$R" branch -q ffonly "$(git -C "$R" rev-parse HEAD~1)" && gitq -C "$R" worktree add -q "$WORK/roots/wt-ffonly" ffonly && gitq -C "$WORK/roots/wt-ffonly" merge -q --ff-only main
# finished, but holding a non-rebuildable ignored file; its node_modules alone would not block
mkdone precious; echo SECRET >"$WORK/roots/wt-precious/.env"; mkdir -p "$WORK/roots/wt-precious/node_modules"; echo x >"$WORK/roots/wt-precious/node_modules/f"
for w in dirty broken fresh; do gitq worktree add -q "$WORK/roots/wt-$w" -b "$w"; done
echo x >"$WORK/roots/wt-dirty/new"
# a fresh worktree: clean, on the main branch's own commit, with an ignored file nobody committed
echo SECRET >"$WORK/roots/wt-fresh/.env"
# a worktree whose index is garbage: `git status` fails there, so nothing can prove it clean
printf 'garbage' >"$(git -C "$WORK/roots/wt-broken" rev-parse --absolute-git-dir)/index"
touch "$STUB/up"
printf 'c-done|%s|exited\nc-busy|%s|running\n' "$WORK/roots/wt-done" "$WORK/roots/wt-busy" >"$STUB/containers"
: >"$STUB/calls"
out="$(DISK clean worktrees --root "$WORK/roots" 2>&1)"
has "clean worktrees: only the finished, idle one goes" "removed 1 finished worktree(s)" "$out"
[ ! -d "$WORK/roots/wt-done" ] && ok "clean worktrees: the finished worktree is removed" || bad "clean worktrees: the finished worktree is removed"
eq  "clean worktrees: its merged branch is deleted" "" "$(git branch --list "done")"
[ -d "$WORK/roots/wt-ffonly" ] && ok "clean worktrees: a fast-forwarded branch with no commit of its own is kept" || bad "clean worktrees: a fast-forwarded branch with no commit of its own is kept"
[ -f "$WORK/roots/wt-precious/.env" ] && ok "clean worktrees: a done worktree holding an ignored .env is kept" || bad "clean worktrees: a done worktree holding an ignored .env is kept"
has "scan: names the ignored files that block removal" "holds ignored files: .env" "$(DISK scan --root "$WORK/roots" 2>&1)"
[ -d "$WORK/roots/wt-fresh" ] && ok "clean worktrees: a fresh worktree (no commit of its own) is kept" || bad "clean worktrees: a fresh worktree (no commit of its own) is kept"
[ -f "$WORK/roots/wt-fresh/.env" ] && ok "clean worktrees: the fresh worktree's ignored file survives" || bad "clean worktrees: the fresh worktree's ignored file survives"
has "scan: the fresh worktree's ignored files are named" "no commits of its own yet (ignored files: .env)" "$(DISK scan --root "$WORK/roots" 2>&1)"
[ -d "$WORK/roots/wt-dirty" ] && ok "clean worktrees: uncommitted work is kept" || bad "clean worktrees: uncommitted work is kept"
[ -d "$WORK/roots/wt-broken" ] && ok "clean worktrees: a failing git status is never read as clean" || bad "clean worktrees: a failing git status is never read as clean"
[ -d "$WORK/roots/wt-busy" ] && ok "clean worktrees: a worktree with a running container is kept" || bad "clean worktrees: a worktree with a running container is kept"
has "clean worktrees: names the worktree kept for its running container" "kept 1 with a running container" "$out"
has "clean worktrees: a stopped container of the removed worktree goes" "rm c-done" "$(cat "$STUB/calls")"
lacks "clean worktrees: never with -v (its volumes go only when they hold no database)" "rm -v c-done" "$(cat "$STUB/calls")"
lacks "clean worktrees: never force-removes a container" "rm -f" "$(cat "$STUB/calls")"
rm -f "$STUB/up"; : >"$STUB/calls"
mkdone done2
out="$(DISK clean worktrees --root "$WORK/roots" 2>&1)"
has "clean worktrees: without Docker nothing is running, both finished ones go" "removed 2 finished worktree(s)" "$out"
[ -d "$WORK/roots/wt-fresh" ] && ok "clean worktrees: the fresh one is still kept" || bad "clean worktrees: the fresh one is still kept"

# worktree-builds: build output of a kept worktree goes, unless a file changed in the last hour
mkdir -p "$WORK/roots/wt-dirty/node_modules/x" && echo y >"$WORK/roots/wt-dirty/node_modules/x/f"
out="$(DISK clean worktree-builds --root "$WORK/roots" 2>&1)"
[ -d "$WORK/roots/wt-dirty/node_modules" ] && ok "worktree-builds: a worktree touched within the hour is skipped" || bad "worktree-builds: a worktree touched within the hour is skipped"
find "$WORK/roots/wt-dirty" -name .git -prune -o -type f -exec touch -t 202001010000 {} +
out="$(DISK clean worktree-builds --root "$WORK/roots" 2>&1)"
[ ! -d "$WORK/roots/wt-dirty/node_modules" ] && ok "worktree-builds: a long-idle kept worktree loses its build output" || bad "worktree-builds: a long-idle kept worktree loses its build output" "$out"

# a linked worktree has no .git directory: the pentest exclusion line must still land
gitq -C "$R" worktree add -q "$WORK/roots/wt-pt" -b pt
( cd "$WORK/roots/wt-pt" && eval "$(sed -n '/^EXC=\$(git rev-parse/,/^grep -qxF .*"exclude write failed"/p' "$ROOT/skills/pentest/SKILL.md")" ) >"$WORK/pt.out" 2>&1
has "pentest 0.1: the exclusion is written in a linked worktree" ".ck-pentest/" "$(cat "$(git -C "$WORK/roots/wt-pt" rev-parse --git-path info/exclude)")"
lacks "pentest 0.1: no write failure reported" "exclude write failed" "$(cat "$WORK/pt.out")"

# ---- ck-disk: docker-orphans --------------------------------------------------------------
echo "=== ck-disk docker-orphans ==="
touch "$STUB/up"; : >"$STUB/calls"
printf '%s\n' "o-stopped${US}exited${US}$WORK/gone-a${US}a${US}a-1" "o-running${US}running${US}$WORK/gone-b${US}b${US}b-1" >"$STUB/orphans"
out="$(DISK clean docker-orphans 2>&1)"
has "docker-orphans: removes the stopped orphan" "removed 1 container(s)" "$out"
has "docker-orphans: names the running one it kept" "kept 1 running" "$out"
lacks "docker-orphans: never removes a running container" "o-running" "$(grep '^rm' "$STUB/calls")"
lacks "docker-orphans: never force-removes" "rm -f" "$(cat "$STUB/calls")"
# a remote or non-local Docker never proves a path gone
: >"$STUB/calls"
out="$(env DOCKER_HOST=ssh://far PATH="$STUB/bin:$PATH" "$ROOT/bin/ck-disk" clean docker-orphans 2>&1)"
has "docker-orphans: refused when DOCKER_HOST is remote" "refused: DOCKER_HOST is set to a remote daemon" "$out"
lacks "docker-orphans: DOCKER_HOST set, nothing removed" "rm -v" "$(cat "$STUB/calls")"
echo remote >"$STUB/context"; : >"$STUB/calls"
has "docker-orphans: refused for a non-local context" "refused: docker context remote is not local" "$(DISK clean docker-orphans 2>&1)"
rm -f "$STUB/context"
# a working dir under an unmounted /Volumes disk is not "gone"
printf '%s\n' "o-vol${US}exited${US}/Volumes/ck-no-such-disk-$$/proj${US}v${US}v-1" >"$STUB/orphans"; : >"$STUB/calls"
out="$(DISK clean docker-orphans 2>&1)"
has "docker-orphans: a missing /Volumes mount is skipped" "removed 0 container(s)" "$out"
lacks "docker-orphans: nothing under the missing mount is removed" "rm -v" "$(cat "$STUB/calls")"
# failures are counted, not silent
a64="$(printf 'a%.0s' $(seq 1 64))"; b64="$(printf 'b%.0s' $(seq 1 64))"
printf '%s\n' "$a64$US" "$b64$US" >"$STUB/volumes"; printf '%s\n' "$b64" >"$STUB/volfail"
echo img1 >"$STUB/images"; mkdir -p "$STUB/vols/$a64" "$STUB/vols/$b64"; echo x >"$STUB/vols/$a64/cache.txt"
out="$(DISK clean docker-anon 2>&1)"
has "docker-anon: counts only the removal that worked" "removed 1 anonymous volume(s) that hold no database, 1 failed" "$out"
rm -f "$STUB/volumes" "$STUB/volfail"

# a database in an anonymous volume (a local dev Postgres whose container is gone) is never
# removed by a category: only a volume proven to hold no database files goes
c64="$(printf 'c%.0s' $(seq 1 64))"; d64="$(printf 'd%.0s' $(seq 1 64))"; e64="$(printf 'e%.0s' $(seq 1 64))"
mkdir -p "$STUB/vols/$c64/18/docker" "$STUB/vols/$e64/data"; echo 18 >"$STUB/vols/$c64/18/docker/PG_VERSION"; : >"$STUB/vols/$e64/data/app.sqlite3"
printf '%s\n' "$a64$US" "$c64$US" "$d64$US" "$e64$US" >"$STUB/volumes"; : >"$STUB/calls"
out="$(DISK clean docker-anon 2>&1)"
has "docker-anon: a volume with no database goes" "removed 1 anonymous volume(s) that hold no database" "$out"
has "docker-anon: says what it kept and how to remove it" "kept 3 volume(s) that hold a database or could not be looked into" "$out"
eq "docker-anon: only that volume is removed" "volume rm $a64" "$(grep '^volume rm' "$STUB/calls")"
lacks "docker-anon: a probe is never removed with -v (that takes the volume)" "rm -v probe" "$(cat "$STUB/calls")"
has "docker-anon: a probe is removed" "rm probe:$c64" "$(cat "$STUB/calls")"
printf '%s\n' "VOLUME NAME   LINKS   SIZE" "$a64   0   2MB" "$c64   0   70.5MB" "" >"$STUB/sysdf"
out="$(DISK scan --root "$WORK/roots" 2>&1)"
has "scan: docker-anon counts only volumes that hold no database" "1 anonymous volume(s) no container uses that hold no database" "$out"
has "scan: a Postgres volume is kept and named" "$c64 — Postgres database, 70 MB" "$out"
has "scan: a SQLite file is a database too" "$e64 — SQLite database" "$out"
has "scan: an unreadable volume is kept" "$d64 — not looked into" "$out"
rm -f "$STUB/images"; : >"$STUB/calls"
out="$(DISK clean docker-anon 2>&1)"
has "docker-anon: with no image to look with, every volume is kept" "removed 0 anonymous volume(s)" "$out"
eq "docker-anon: and none is removed" "" "$(grep '^volume rm' "$STUB/calls")"
# docker-orphans: the container goes, its database volume stays
echo img1 >"$STUB/images"; echo "$c64 " >"$STUB/mounts"
printf '%s\n' "o-db${US}exited${US}$WORK/gone-db${US}gonedb${US}gonedb-pg-1" >"$STUB/orphans"; : >"$STUB/calls"
out="$(DISK clean docker-orphans 2>&1)"
has "docker-orphans: removes the orphan container" "removed 1 container(s)" "$out"
lacks "docker-orphans: never with -v" "rm -v" "$(cat "$STUB/calls")"
eq "docker-orphans: its database volume is kept" "" "$(grep '^volume rm' "$STUB/calls")"
has "docker-orphans: and says so" "kept 1 volume(s) that hold a database" "$out"
rm -rf "$STUB/volumes" "$STUB/volfail" "$STUB/images" "$STUB/vols" "$STUB/mounts" "$STUB/sysdf" "$STUB/orphans"
rm -f "$STUB/up"
has "docker-orphans: no daemon, skipped" "Docker is not running, skipped" "$(DISK clean docker-orphans 2>&1)"
has "ck-disk: an unknown key is skipped, not fatal" "unknown key, skipped" "$(DISK clean bogus 2>&1)"
DISK frobnicate >/dev/null 2>&1; eq "ck-disk: an unknown command exits 2" 2 "$?"
out="$(env -u HOME PATH="$STUB/bin:$PATH" "$ROOT/bin/ck-disk" clean bogus 2>&1)"
lacks "ck-disk: HOME unset does not crash under set -u" "unbound variable" "$out"
# a malformed plugin install list is unknown, never a traceback
H="$WORK/home"; mkdir -p "$H/.claude/plugins/cache/m/p/1.0.0"; echo '{not json' >"$H/.claude/plugins/installed_plugins.json"
touch -t 202001010000 "$H/.claude/plugins/cache/m/p/1.0.0"
out="$(env HOME="$H" PATH="$STUB/bin:$PATH" "$ROOT/bin/ck-disk" scan --root "$WORK/roots" 2>&1)"
lacks "plugin-cache: a malformed installed_plugins.json is no traceback" "Traceback" "$out"
lacks "plugin-cache: and nothing is offered for removal" "plugin-cache" "$out"
# paths with spaces are sized, not split
Q="$WORK/qtmp"; mkdir -p "$Q"; head -c 20000 /dev/zero >"$Q/ck-1.log with space"; touch -t 202001010000 "$Q/ck-1.log with space"
out="$(env TMPDIR="$Q" HOME="$WORK/home" PATH="$STUB/bin:$PATH" "$ROOT/bin/ck-disk" scan --root "$WORK/roots" 2>&1)"
has "qa-logs: a log with a space in its name is sized" "qa-logs" "$out"
lacks "qa-logs: its size is not 0" "qa-logs            0 KB" "$out"

# ---- ck-disk: Claude Code tasks and leftovers ---------------------------------------------
echo "=== ck-disk claude ==="
CH="$WORK/chome"; P="$CH/.claude/projects"; CT="$WORK/ctmp"
I1=11111111-1111-1111-1111-111111111111; I2=22222222-2222-2222-2222-222222222222
I3=33333333-3333-3333-3333-333333333333; I4=44444444-4444-4444-4444-444444444444
mkdir -p "$P/-gone/memory" "$P/-here/$I2/subagents" "$CH/.claude/sessions" "$CH/.claude/shell-snapshots" "$CT/-here/$I2" "$CT/-here/$I4"
echo note >"$P/-gone/memory/MEMORY.md"
printf '{"type":"user","cwd":"%s","message":{"content":"fix the gone thing"}}\n' "$WORK/gone-proj" >"$P/-gone/$I1.jsonl"
printf '{"type":"user","cwd":"%s","message":{"content":"<command-name>/ck-code:build</command-name><command-args>T-03</command-args>"}}\n' "$WORK/roots" >"$P/-here/$I2.jsonl"
echo x >"$P/-here/$I2/subagents/a.jsonl"
printf '{"type":"user","cwd":"%s"}\n' "$WORK/roots" >"$P/-here/$I3.jsonl"            # active now
printf '{"type":"user","cwd":"%s"}\n' "$WORK/roots" >"$P/-here/$I4.jsonl"            # its process runs
printf '{"pid":%s,"sessionId":"%s"}' "$$" "$I4" >"$CH/.claude/sessions/$$.json"
echo t >"$CT/-here/$I2/out"; echo t >"$CT/-here/$I4/out"; echo s >"$CH/.claude/shell-snapshots/snap.sh"
find "$P/-gone/$I1.jsonl" "$P/-here/$I2"* "$P/-here/$I4.jsonl" "$CT" "$CH/.claude/shell-snapshots" -exec touch -t 202001010000 {} +
CDISK() { env -u CLAUDE_CODE_SESSION_ID -u CLAUDE_SESSION_ID HOME="$CH" CK_DISK_CLAUDE_TMP="$CT" PATH="$STUB/bin:$PATH" "$ROOT/bin/ck-disk" "$@"; }
out="$(CDISK scan --root "$WORK/roots" 2>&1)"
has "claude: an orphaned task is offered" "claude-orphans" "$out"
has "claude: an idle task is offered" "1 Claude Code task(s) idle" "$out"
has "claude: a slash command is shown as the prompt" "/ck-code:build T-03" "$out"
has "claude: idle temp folders are offered" "claude-temp" "$out"
has "claude: idle side files are offered" "claude-side" "$out"
out="$(CDISK sessions 2>&1)"
has "sessions: the active task is live" "live   " "$(printf '%s\n' "$out" | grep "$I3")"
has "sessions: a task whose process runs is live" "live   " "$(printf '%s\n' "$out" | grep "$I4")"
has "sessions: --session refuses a live task" "is running or was active within the hour, kept" "$(CDISK clean --session "$I3" 2>&1)"
[ -f "$P/-here/$I3.jsonl" ] && ok "sessions: the live task survives --session" || bad "sessions: the live task survives --session"
out="$(CDISK clean claude-orphans claude-old claude-temp claude-side 2>&1)"
has "claude-orphans: removes the orphaned task" "claude-orphans — removed 1 task(s)" "$out"
[ -f "$P/-gone/memory/MEMORY.md" ] && ok "claude-orphans: the project's memory/ is kept" || bad "claude-orphans: the project's memory/ is kept"
[ ! -e "$P/-here/$I2.jsonl" ] && [ ! -e "$P/-here/$I2" ] && ok "claude-old: the task and its folder go" || bad "claude-old: the task and its folder go" "$out"
[ -f "$P/-here/$I4.jsonl" ] && ok "claude-old: an old task whose process runs is kept" || bad "claude-old: an old task whose process runs is kept"
[ ! -e "$CT/-here/$I2" ] && ok "claude-temp: an idle temp folder goes" || bad "claude-temp: an idle temp folder goes" "$out"
[ -f "$CT/-here/$I4/out" ] && ok "claude-temp: a live task's temp folder is kept" || bad "claude-temp: a live task's temp folder is kept"
[ ! -e "$CH/.claude/shell-snapshots/snap.sh" ] && ok "claude-side: an idle shell snapshot goes" || bad "claude-side: an idle shell snapshot goes" "$out"
rm -f "$CH/.claude/sessions/$$.json"; touch -t 202001010000 "$P/-here/$I4.jsonl"
has "--session: a unique 8-char prefix removes the task" "task 44444444 — removed" "$(CDISK clean --session 44444444 2>&1)"
has "--session: an unknown id is refused" "no task with id deadbeef" "$(CDISK clean --session deadbeef 2>&1)"


# ---- ck-disk: docker-containers -----------------------------------------------------------
echo "=== ck-disk docker-containers ==="
touch "$STUB/up"; rm -f "$STUB/orphans"
ct() { local IFS="$US"; printf '%s\n' "$*"; }   # id state name image created rm restart project workdir supabase testcontainers ck.test ports binds volumes
{ ct i-web running /app-web-1 web:1 2026-12-01T00:00:00Z false always app "$WORK/roots/repo" "" "" "" "8080 8080 " "" ""
  ct i-db running /app-db-1 postgres:16 2026-12-01T00:00:00Z false no app "$WORK/roots/repo" "" "" "" "5432 " "" "app_pg "
  ct i-sb running /supabase_db_shop postgres:15 2026-12-01T00:00:00Z false no shop "" shop "" "" "54322 " "" "supabase_db_shop "
  ct i-test running /my-test-redis redis:7 2026-12-02T00:00:00Z false no "" "" "" "" "" "6390 " "" "$a64 "
  ct i-plain exited /cachebox redis:7 2026-12-02T00:00:00Z false no "<no value>" "<no value>" "<no value>" "<no value>" "<no value>" "" "" "boxdata "
  ct i-bind running /latest-test nginx 2026-12-02T00:00:00Z false no "" "" "" "" "" "" "/host_mnt$WORK/home/site|" ""
  ct i-rm running /throwaway redis:7 2026-12-02T00:00:00Z true no "" "" "" "" "" "" "" "$b64 "
  ct i-ckt running /billing-db postgres:16 2026-12-03T00:00:00Z false no "" "" "" "" "$WORK/roots/repo" "" "$WORK/home/site|" ""
  ct i-tc exited /ryuk testcontainers/ryuk 2026-12-03T00:00:00Z false no "" "" "" true "" "" "" ""
} >"$STUB/inspect"
printf '%s\n' "app-web-1${US}100MiB / 2GiB" "app-db-1${US}1.5GiB / 2GiB" "my-test-redis${US}5MiB / 2GiB" >"$STUB/stats"
: >"$STUB/calls"
out="$(DISK scan --root "$WORK/roots" 2>&1)"
has "docker-containers: every container is counted" "9 container(s), kept unless named" "$out"
has "docker-containers: a stack is one line with its memory, ports and folder" "stack   app — 2 of 2 running, 1.6 GB memory, port(s) 8080 5432, $WORK/roots/repo" "$out"
has "docker-containers: a Supabase CLI stack is named" "stack   shop — 1 of 1 running, port(s) 54322, Supabase CLI" "$out"
has "docker-containers: a loose test container shows what a decision needs" "loose   my-test-redis — running, redis:7, created 2026-12-02, port(s) 6390, 5 MB memory, 1 anonymous volume(s), database image — may be your local database, kept unless you name it — test by its name" "$out"
has "docker-containers: a container mounting a home folder is the project's" "project latest-test" "$out"
has "docker-containers: an ordinary name is not called a test" "loose   cachebox — exited, redis:7, created 2026-12-02, named volume(s) boxdata" "$(grep cachebox <<<"$out")"
lacks "docker-containers: and carries no test hint" "a hint, not proof" "$(grep cachebox <<<"$out")"
has "docker-containers: a database image is flagged as maybe yours" "database image — may be your local database" "$(grep cachebox <<<"$out")"
lacks "docker-containers: a test's database is not flagged" "database image" "$(grep billing-db <<<"$out")"
calls() { grep -E '^(stop|rm|volume rm|compose)' "$STUB/calls"; }
eq "docker-containers: scan stops and removes nothing" "" "$(calls)"
has "docker-containers: one a check started is named as a test, with its checkout" "test    billing-db — running, postgres:16, created 2026-12-03, started by the tests of $WORK/roots/repo" "$out"
has "docker-tests: the stopped test containers are a category" "1 stopped container(s) the tests of a checkout started" "$(grep '^docker-tests' <<<"$out")"

# a category never reaches a running container
: >"$STUB/calls"; DISK clean docker-orphans docker-cache docker-anon >/dev/null 2>&1
eq "docker-containers: no category stops or removes one" "" "$(calls)"
: >"$STUB/calls"; out="$(DISK clean docker-containers 2>&1)"
has "docker-containers: the row is not a category to clean" "unknown key, skipped" "$out"
eq "docker-containers: and cleaning it touches nothing" "" "$(calls)"

: >"$STUB/calls"; out="$(DISK clean --stop app 2>&1)"
eq "--stop: stops that stack only, removes nothing" "stop i-web i-db" "$(calls)"
has "--stop: says what is kept" "stopped 2 container(s), containers and volumes kept" "$out"
has "--stop: warns about restart policy always" "1 of them start again when Docker restarts" "$out"
: >"$STUB/calls"; out="$(DISK clean --stop throwaway 2>&1)"
eq "--stop: a --rm container is never stopped (it would be deleted)" "" "$(calls)"
has "--stop: says why it was kept" "started with --rm" "$out"
: >"$STUB/calls"; out="$(DISK clean --stop ap 2>&1)"
eq "--stop: a partial name matches nothing" "" "$(calls)"
has "--stop: an unknown name is reported" "no such stack" "$out"
has "--stop: a stopped one is left alone" "already stopped" "$(DISK clean --stop cachebox 2>&1)"

: >"$STUB/calls"; out="$(DISK clean docker-tests 2>&1)"
eq "docker-tests: removes the stopped test container, no running one" "rm -v i-tc" "$(calls)"
has "docker-tests: reports it" "removed 1 stopped test container(s)" "$out"
: >"$STUB/calls"; DISK clean --container billing-db >/dev/null 2>&1
eq "--container: a running test container goes by name, though it mounts a folder" "stop i-ckt,rm -v i-ckt" "$(calls | paste -sd, -)"

# the Supabase CLI stops its own stack; without it, or when it fails, docker stop does
SB="$WORK/sbin"; mkdir -p "$SB"
printf '#!/bin/sh\necho "supabase $*" >>"$STUB/calls"\n[ ! -f "$STUB/sbfail" ]\n' >"$SB/supabase"; chmod +x "$SB/supabase"
SDISK() { env -u DOCKER_HOST HOME="$WORK/home" PATH="$SB:$STUB/bin:$PATH" "$ROOT/bin/ck-disk" "$@"; }
: >"$STUB/calls"; out="$(SDISK clean --stop shop 2>&1)"
has "--stop: a Supabase stack goes through supabase stop" "supabase stop --project-id shop" "$(cat "$STUB/calls")"
lacks "--stop: supabase stop never drops the data" "no-backup" "$(cat "$STUB/calls")"
eq "--stop: and docker stop is not needed" "" "$(calls)"
touch "$STUB/sbfail"; : >"$STUB/calls"; SDISK clean --stop shop >/dev/null 2>&1; rm -f "$STUB/sbfail"
eq "--stop: a failing supabase stop falls back to docker stop" "stop i-sb" "$(calls)"
: >"$STUB/calls"; SDISK clean --stop app >/dev/null 2>&1
lacks "--stop: a compose stack never goes through supabase" "supabase stop" "$(cat "$STUB/calls")"

: >"$STUB/calls"; out="$(DISK clean --container my-test-redis 2>&1)"
eq "--container: stops it, then removes it with its anonymous volumes" "stop i-test,rm -v i-test" "$(calls | paste -sd, -)"
lacks "--container: never force-removes" "rm -f" "$(cat "$STUB/calls")"
has "--container: reports it" "container my-test-redis — removed with 1 anonymous volume(s)" "$out"
: >"$STUB/calls"; DISK clean --container cachebox >/dev/null 2>&1
eq "--container: a stopped one is removed, its named volume is not" "rm -v i-plain" "$(calls)"
: >"$STUB/calls"
has "--container: one of a stack is refused" "belongs to the stack app, kept" "$(DISK clean --container app-db-1 2>&1)"
has "--container: one mounting a home folder is refused, test name or not" "mounts a folder of yours, kept" "$(DISK clean --container latest-test 2>&1)"
has "--container: an unknown name is reported" "no such container" "$(DISK clean --container test 2>&1)"
out="$(env DOCKER_HOST=ssh://far HOME="$WORK/home" PATH="$STUB/bin:$PATH" "$ROOT/bin/ck-disk" clean --stop app --container my-test-redis 2>&1)"
has "--stop: refused on a remote daemon" "stop app — refused: DOCKER_HOST is set to a remote daemon" "$out"
has "--container: refused on a remote daemon" "container my-test-redis — refused: DOCKER_HOST" "$out"
eq "--container: none of the refusals touched Docker" "" "$(calls)"
touch "$STUB/stopfail"; : >"$STUB/calls"; out="$(DISK clean --container my-test-redis 2>&1)"; rm -f "$STUB/stopfail"
lacks "--container: one that will not stop is not removed" "rm -v" "$(calls)"
has "--container: and that is reported" "could not be stopped, kept" "$out"
DISK clean --container '*' >/dev/null 2>&1; eq "--container: a pattern is refused" 2 "$?"
DISK clean --stop >/dev/null 2>&1; eq "--stop: needs a name" 2 "$?"
rm -f "$STUB/up" "$STUB/inspect" "$STUB/stats"

# ---- ck-disk: what killed test runs leave -------------------------------------------------
echo "=== ck-disk test leftovers ==="
TL="$WORK/left"; mkdir -p "$TL/tmp" "$TL/lanes"; old() { find "$@" -exec touch -h -t 202001010000 {} +; }
TD() { env HOME="$WORK/home" TMPDIR="$TL/tmp" CK_QA_LANE_DIR="$TL/lanes" PATH="$STUB/bin:$PATH" "$ROOT/bin/ck-disk" "$@" --root "$WORK/roots"; }
for l in idle busy fresh; do gitq -C "$R" worktree add -q --detach "$TL/lanes/$l" && gitq -C "$R" worktree lock --reason "ck-qa lane" "$TL/lanes/$l" && : >"$TL/lanes/$l.used"; done
mkdir "$TL/lanes/busy.lock" "$TL/lanes/stranger"; old "$TL/lanes/idle.used" "$TL/lanes/busy.used" "$TL/lanes/stranger"
mkdir -p "$TL/tmp/ck-qa-start.aBc123" "$TL/tmp/ck-code-smoke.aBc123/d" "$TL/tmp/ck-qa-start.new123" "$TL/tmp/ck-report-mine" "$TL/tmp/jest_dx" "$TL/tmp/pytest-of-me/x" "$TL/tmp/node-compile-cache" "$TL/tmp/myproject"
echo x >"$TL/tmp/ck-view.aBc123"; echo x >"$TL/tmp/jest_dx/f"; echo x >"$TL/tmp/pytest-of-me/x/live"; echo x >"$TL/tmp/node-compile-cache/live"
old "$TL/tmp/ck-qa-start.aBc123" "$TL/tmp/ck-code-smoke.aBc123" "$TL/tmp/ck-view.aBc123" "$TL/tmp/ck-report-mine" "$TL/tmp/jest_dx" "$TL/tmp/myproject"
out="$(TD scan 2>&1)"
has "qa-lanes: an idle test checkout is listed" "1 background-test checkout(s)" "$out"
has "ck-temp: what killed runs left is counted" "3 temp folder(s) and file(s)" "$out"
has "test-temp: an idle runner cache is listed" "jest_dx" "$out"
lacks "test-temp: one in use is not" "pytest-of-me" "$out"
TD clean qa-lanes ck-temp test-temp >/dev/null 2>&1
eq "qa-lanes: only the idle one goes" "busy busy.lock fresh stranger" "$(cd "$TL/lanes" && printf '%s\n' */ | tr -d / | LC_ALL=C sort | paste -sd' ' -)"
lacks "qa-lanes: and its repository forgets it" "lanes/idle" "$(git -C "$R" worktree list)"
eq "ck-temp, test-temp: only what was left behind goes" "ck-qa-start.new123 ck-report-mine myproject node-compile-cache pytest-of-me" "$(cd "$TL/tmp" && find . -mindepth 1 -maxdepth 1 ! -name 'v8-compile-cache*' | sed 's|^./||' | LC_ALL=C sort | paste -sd' ' -)"

# ---- ck-tools-report hook ---------------------------------------------------------------
echo "=== report hook ==="
export XDG_CACHE_HOME="$WORK/cache"
ev() {  # session, event, error text → a hook payload
  printf '{"session_id":"%s","hook_event_name":"%s","tool_name":"Bash","tool_input":{"command":"ck-disk scan"},"error":"%s"}' "$1" "$2" "$3"
}
eq  "report hook: ordinary output says nothing" "" "$(ev s1 PostToolUse 'all fine' | "$ROOT/bin/ck-tools-report" hook)"
CRASH="$ROOT/bin/ck-disk: line 12: foo: unbound variable"
out="$(ev s1 PostToolUseFailure "$CRASH" | "$ROOT/bin/ck-tools-report" hook)"
has "report hook: a crash in the plugin's own script is flagged" "ck-tools auto-report" "$out"
has "report hook: names the script relative to the plugin" "<plugin>/bin/ck-disk" "$out"
eq  "report hook: the same crash is flagged once per session" "" "$(ev s1 PostToolUseFailure "$CRASH" | "$ROOT/bin/ck-tools-report" hook)"
eq  "report hook: a crash outside the plugin is not ours" "" "$(ev s2 PostToolUseFailure '/usr/local/bin/x: line 3: y: unbound variable' | "$ROOT/bin/ck-tools-report" hook)"
"$ROOT/bin/ck-tools-report" hook </dev/null; eq "report hook: empty input exits 0" 0 "$?"
has "report env: names this plugin" "ck-tools " "$("$ROOT/bin/ck-tools-report" env)"

# ---- format.sh ------------------------------------------------------------------------------
echo "=== format hook ==="
F="$WORK/fmt"; mkdir -p "$F" && cd "$F" && printf 'a  =  1\n' >x.md
fev() { printf '{"tool_name":"Write","tool_input":{"file_path":"%s"}}' "$1"; }
fev "$F/x.md" | "$ROOT/scripts/format.sh"; eq "format: always exits 0" 0 "$?"
eq  "format: no prettier config, the file is left alone" "a  =  1" "$(cat x.md)"
fev "$WORK/missing.md" | "$ROOT/scripts/format.sh"; eq "format: a missing file is a no-op" 0 "$?"
printf 'not json' | "$ROOT/scripts/format.sh"; eq "format: a garbled event is a no-op" 0 "$?"
# rustfmt takes the crate's edition; the plugin layout folders are never formatted
FB="$WORK/fbin"; mkdir -p "$FB" "$F/crate/src" "$F/_ck-code/x"
printf '#!/bin/sh\necho "$*" >>"%s/rust.calls"\n' "$WORK" >"$FB/rustfmt"; printf '#!/bin/sh\necho "$*" >>"%s/go.calls"\n' "$WORK" >"$FB/gofmt"; chmod +x "$FB/rustfmt" "$FB/gofmt"
printf '[package]\nedition = "2021"\n' >"$F/crate/Cargo.toml"; echo 'fn main(){}' >"$F/crate/src/main.rs"
fev "$F/crate/src/main.rs" | PATH="$FB:$PATH" "$ROOT/scripts/format.sh"
has "format: rustfmt gets the edition of the nearest Cargo.toml" "--edition 2021" "$(cat "$WORK/rust.calls" 2>/dev/null)"
lacks "format: and never the forced 2024" "2024" "$(cat "$WORK/rust.calls" 2>/dev/null)"
echo 'package x' >"$F/_ck-code/x/a.go"; echo 'package x' >"$F/ok.go"
fev "$F/_ck-code/x/a.go" | PATH="$FB:$PATH" "$ROOT/scripts/format.sh"
eq  "format: a file under _ck-code/ is left alone" "" "$(cat "$WORK/go.calls" 2>/dev/null)"
fev "$F/ok.go" | PATH="$FB:$PATH" "$ROOT/scripts/format.sh"
has "format: an ordinary go file is still formatted" "ok.go" "$(cat "$WORK/go.calls" 2>/dev/null)"

# ---- ck-disk: Unity ----------------------------------------------------------------------
echo "=== ck-disk unity ==="
UB="$WORK/ubin"; mkdir -p "$UB" "$WORK/uhome"
printf '#!/bin/sh\ncat "%s/ups" 2>/dev/null\n' "$WORK" >"$UB/ps"; chmod +x "$UB/ps"; : >"$WORK/ups"
UD() { env -u DOCKER_HOST HOME="$WORK/uhome" CK_DISK_UNITY_EDITORS="$WORK/hub" PATH="$UB:$STUB/bin:$PATH" "$ROOT/bin/ck-disk" "$@" --root "$WORK/uroots"; }
mkunity() {  # name version — a closed Unity project whose Library was last touched long ago
  local p="$WORK/uroots/$1"
  mkdir -p "$p/ProjectSettings" "$p/Assets" "$p/Library/ShaderCache" "$p/Library/Artifacts" "$p/Logs"
  printf 'm_EditorVersion: %s\n' "$2" >"$p/ProjectSettings/ProjectVersion.txt"
  head -c 4096 /dev/zero >"$p/Library/Artifacts/blob"; echo s >"$p/Library/ShaderCache/s"; echo l >"$p/Logs/l"
  find "$p/Library" -exec touch -t 202001010000 {} +
}
mkunity old 2022.3.1f1; mkunity open 2022.3.1f1; mkunity fresh 2022.3.1f1
touch "$WORK/uroots/fresh/Library/Artifacts"
printf '/apps/unity/hub/editor/2022.3.1f1/unity.app/contents/macos/unity -projectpath %s/uroots/open -usehub\n' "$WORK" >"$WORK/ups"
mkdir -p "$WORK/hub/2022.3.1f1/PlaybackEngines/WebGLSupport" "$WORK/hub/6000.0.1f1/Editor"
echo w >"$WORK/hub/2022.3.1f1/PlaybackEngines/WebGLSupport/w"; echo e >"$WORK/hub/6000.0.1f1/Editor/e"
mkdir -p "$WORK/uhome/Library/Caches/Unity/upm"; echo c >"$WORK/uhome/Library/Caches/Unity/upm/c"
out="$(UD scan 2>&1)"
has   "unity: an old closed project's Library is offered" "KB $WORK/uroots/old" "$(printf '%s\n' "$out" | grep -A3 '^unity-library')"
lacks "unity: a project the Editor has open is never offered" "uroots/open" "$(printf '%s\n' "$out" | grep -A3 '^unity-library')"
lacks "unity: a project opened lately is not offered" "uroots/fresh" "$(printf '%s\n' "$out" | grep -A3 '^unity-library')"
has   "unity: build caches of closed projects" "unity-build-cache" "$out"
has   "unity: the global caches wait while an Editor runs" "close it to clean" "$out"
has   "unity: an Editor no project uses is reported" "6000.0.1f1 — $WORK/hub/6000.0.1f1" "$out"
has   "unity: a used Editor's modules are reported" "2022.3.1f1 WebGLSupport" "$out"
lacks "unity: a used Editor is not offered for removal" "· 4 KB 2022.3.1f1 —" "$out"
out="$(UD clean unity-cache 2>&1)"
has "unity: the global caches are refused while an Editor runs" "a Unity Editor is running" "$out"
[ -d "$WORK/uhome/Library/Caches/Unity/upm" ] && ok "unity: and left in place" || bad "unity: and left in place"
printf '/applications/unity hub.app/contents/macos/unity hub --background\n' >"$WORK/ups"
has "unity: Unity Hub alone is not a running Editor" "downloaded or rebuilt on demand" "$(UD scan 2>&1)"
out="$(UD clean unity-cache 2>&1)"
has "unity: clean unity-cache" "unity-cache — removed 1 folder(s)" "$out"
printf '/apps/unity/hub/editor/2022.3.1f1/unity.app/contents/macos/unity -projectpath %s/uroots/open -usehub\n' "$WORK" >"$WORK/ups"
out="$(UD clean unity-build-cache unity-library unity-editors 2>&1)"
[ ! -e "$WORK/uhome/Library/Caches/Unity" ] && ok "unity: the UPM cache is gone" || bad "unity: the UPM cache is gone"
[ ! -e "$WORK/uroots/fresh/Logs" ] && [ ! -e "$WORK/uroots/fresh/Library/ShaderCache" ] && ok "unity: build caches removed" || bad "unity: build caches removed"
[ -e "$WORK/uroots/fresh/Library/Artifacts/blob" ] && ok "unity: a recent Library keeps its imported assets" || bad "unity: a recent Library keeps its imported assets"
[ ! -e "$WORK/uroots/old/Library" ] && ok "unity: an old Library is removed" || bad "unity: an old Library is removed"
[ -e "$WORK/uroots/open/Library/ShaderCache/s" ] && [ -e "$WORK/uroots/open/Logs/l" ] && ok "unity: an open project is left whole" || bad "unity: an open project is left whole"
: >"$WORK/ups"
mkdir -p "$WORK/uroots/open/Temp" && touch "$WORK/uroots/open/Temp/UnityLockfile"   # a crash leaves it behind
lacks "unity: a project with a lock file is not offered" "uroots/open" "$(UD scan 2>&1 | grep -A3 '^unity-library')"
has "unity: Editors are never removed" "unity-editors — unknown key, skipped" "$out"
[ -d "$WORK/hub/6000.0.1f1" ] && ok "unity: the unused Editor is still installed" || bad "unity: the unused Editor is still installed"

# ---- ck-mg (Malagasy library) ----------------------------------------------------------
# A local bare repo stands in for GitHub.
gitq init -q --bare "$WORK/mg-remote.git"
gitq clone -q "$WORK/mg-remote.git" "$WORK/mg-seed" 2>/dev/null
mkdir -p "$WORK/mg-seed/rules" && echo "# rules" >"$WORK/mg-seed/rules/style.md"
gitq -C "$WORK/mg-seed" add -A && gitq -C "$WORK/mg-seed" commit -qm init && gitq -C "$WORK/mg-seed" push -q origin HEAD:main 2>/dev/null
git --git-dir="$WORK/mg-remote.git" symbolic-ref HEAD refs/heads/main
MG() { env CK_MALAGASY_LIB="$WORK/mglib" CK_MALAGASY_REPO="$WORK/mg-remote.git" \
  GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t "$ROOT/bin/ck-mg" "$@"; }
has "ck-mg: lookup before sync asks for sync" "run: ck-mg sync" "$(MG lookup teny 2>&1)"
has "ck-mg: sync clones" "cloned" "$(MG sync 2>&1)"
has "ck-mg: add-term" "added 'rindrambaiko'" "$(MG add-term tech rindrambaiko software logiciel tech "a	tab" user 2>&1)"
eq "ck-mg: one row is one line, tab in a field flattened" "2" "$(wc -l <"$WORK/mglib/dictionary/tech.tsv" | tr -d ' ')"
has "ck-mg: a duplicate term is refused" "already in dictionary/tech.tsv" "$(MG add-term tech Rindrambaiko x y tech z user 2>&1)"
has "ck-mg: a bad file name is refused" "lowercase" "$(MG add-term ../x a b c d e f 2>&1)"
has "ck-mg: lookup finds the term" "dictionary/tech.tsv" "$(MG lookup rindrambaiko 2>&1)"
has "ck-mg: log" "logged" "$(MG log 'teny taloha' 'teny vaovao' 'word order' 2>&1)"
TSV="$WORK/mglib/dictionary"
has "ck-mg fix: a new word goes to the dictionary" "added 'fampiharana' (not: fampiarana) → dictionary/tech.tsv" "$(MG fix fampiarana fampiharana spelling tech app application tech 2>&1)"
eq "ck-mg fix: the row says what not to write, learned from the user" "$(printf 'fampiharana\tapp\tapplication\ttech\tnot: fampiarana\tuser\tlearned')" "$(grep '^fampiharana' "$TSV/tech.tsv" | cut -f1-7)"
has "ck-mg fix: and the correction is logged" "$(printf 'fampiarana\tfampiharana\tspelling')" "$(cat "$WORK"/mglib/corrections/*.tsv)"
MG fix fampiarna Fampiharana typo >/dev/null 2>&1; MG fix fampiarna fampiharana typo >/dev/null 2>&1
eq "ck-mg fix: a known word gets the new misspelling once, meaning kept" "$(printf 'fampiharana\tapp\tapplication\ttech\tnot: fampiarana, fampiarna')" "$(grep -i '^fampiharana' "$TSV/tech.tsv" | cut -f1-5)"
MG add-term general salanitra health santé general "" user >/dev/null 2>&1
has "ck-mg fix: a misspelled entry is corrected where it is" "updated 'sarintany'" "$(MG fix salanitra sarintany wrong 2>&1)"
eq "ck-mg fix: the wrong entry is gone" "0" "$(cut -f1 "$TSV/general.tsv" | grep -cx salanitra)"
MG add-term general diso x x general "" user >/dev/null 2>&1; MG add-term tech marina y y tech "" user >/dev/null 2>&1; MG fix diso marina why >/dev/null 2>&1
eq "ck-mg fix: both spellings listed, only the right one stays" "0 1" "$(cut -f1 "$TSV/general.tsv" | grep -cx diso) $(cut -f1 "$TSV/tech.tsv" | grep -cx marina)"
has "ck-mg fix: a reference dictionary makes it verified" "$(printf 'https://tenymalagasy.org/x\tverified')" "$(MG fix voankaso voankazo z general fruit fruit general https://tenymalagasy.org/x >/dev/null 2>&1; grep '^voankazo' "$TSV/general.tsv")"
has "ck-mg fix: a verified entry is never renamed in silence" "nothing written; ask the user" "$(MG fix voankazo voankaso z 2>&1)"
has "ck-mg fix: a sentence is refused" "one call per misspelled word" "$(MG fix a 'teny iray roa telo efatra' z 2>&1)"
eq "ck-mg fix: every row keeps its 8 columns" "8" "$(awk -F'\t' '{ print NF }' "$TSV"/*.tsv | sort -u)"
if command -v jq >/dev/null 2>&1; then
  MGH() { jq -n --arg f "$1" --arg c "$2" '{tool_input:{file_path:$f,content:$c}}' | MG hook 2>&1; }
  has "ck-mg hook: a Malagasy locale file asks for the skill" "ck-tools:malagasy" "$(MGH /app/locales/mg.json '{"a":"Hiditra"}')"
  has "ck-mg hook: an Android values-mg file too" "ck-tools:malagasy" "$(MGH /app/res/values-mg/strings.xml '<s>Hiditra</s>')"
  has "ck-mg hook: Malagasy inside a page too" "ck-tools:malagasy" "$(MGH /app/Login.tsx "<p>Tsy misy kaonty ve ianao?</p>")"
  eq "ck-mg hook: an English file is left alone" "" "$(MGH /app/src/mg-utils/img.ts 'export const ary = 1; // the teny app')"
  eq "ck-mg hook: the library itself is left alone" "" "$(MGH "$WORK/mglib/rules/style.md" 'tsy misy ianao')"
  eq "ck-mg hook: garbage in, nothing out, exit 0" "0" "$(echo garbage | MG hook >/dev/null 2>&1; echo $?)"
fi
has "ck-mg: pending lists new files" "dictionary/" "$(MG pending 2>&1)"
has "ck-mg: push" "pushed: learn" "$(MG push 'learn: test' 2>&1)"
has "ck-mg: the remote has the row" "rindrambaiko" "$(git --git-dir="$WORK/mg-remote.git" show main:dictionary/tech.tsv 2>&1)"
has "ck-mg: nothing left to push" "nothing to push" "$(MG push 'again' 2>&1)"

# ---- social: rendered media is removed once a post is published -----------------------------
SR="$WORK/roots/soc"; mkdir -p "$SR/_ck-social/posts/2026-01-01-done" "$SR/_ck-social/posts/2026-01-02-wait" "$SR/_ck-social/posts/2026-01-03-two"
gitq init -q "$SR"
for P in "$SR"/_ck-social/posts/*/; do
  echo '<html></html>' >"${P}video.html"; head -c 30000 /dev/zero >"${P}video.mp4"; echo x >"${P}cover.png"; echo y >"${P}post.linkedin.fr.md"
  mkdir -p "${P}captures"; echo z >"${P}captures/plan.png"
done
cat >"$SR/_ck-social/CALENDAR.md" <<'EOF'
| Date | Campaign | Network | Lang | Topic | Status | Folder |
|---|---|---|---|---|---|---|
| 2026-01-01 | c | linkedin | fr | a | published | posts/2026-01-01-done |
| 2026-01-02 | c | linkedin | fr | b | ready | posts/2026-01-02-wait |
| 2026-01-03 | c | linkedin | fr | c | published | posts/2026-01-03-two |
| 2026-01-03 | c | facebook | fr | c | ready | posts/2026-01-03-two |
EOF
out="$(env HOME="$WORK/home" PATH="$STUB/bin:$PATH" "$ROOT/bin/ck-disk" scan --root "$WORK/roots" 2>&1)"
has "social-media: a published post's video is listed" "2026-01-01-done/video.mp4" "$out"
has "social-media: a published post's captures are listed" "2026-01-01-done/captures" "$out"
lacks "social-media: a post not yet published is left out" "2026-01-02-wait" "$out"
lacks "social-media: a post still waiting for one network is left out" "2026-01-03-two" "$out"
out="$(env HOME="$WORK/home" PATH="$STUB/bin:$PATH" "$ROOT/bin/ck-disk" clean social-media --root "$WORK/roots" 2>&1)"
has "social-media: clean reports what it freed" "social-media — freed" "$out"
[ ! -e "$SR/_ck-social/posts/2026-01-01-done/video.mp4" ] && [ -f "$SR/_ck-social/posts/2026-01-01-done/video.html" ] && [ -f "$SR/_ck-social/posts/2026-01-01-done/post.linkedin.fr.md" ] \
  && ok "social-media: the video is gone, the scene and the text stay" || bad "social-media: the video is gone, the scene and the text stay"
[ -f "$SR/_ck-social/posts/2026-01-02-wait/video.mp4" ] && ok "social-media: the waiting post keeps its video" || bad "social-media: the waiting post keeps its video"
out="$("$ROOT/bin/ck-social-render" clean "$SR/_ck-social/posts/2026-01-02-wait" 2>&1)"
has "ck-social-render clean: removes the rendered files" "removed" "$out"
[ ! -e "$SR/_ck-social/posts/2026-01-02-wait/cover.png" ] && [ ! -e "$SR/_ck-social/posts/2026-01-02-wait/captures" ] && [ -f "$SR/_ck-social/posts/2026-01-02-wait/video.html" ] \
  && ok "ck-social-render clean: the scene file stays" || bad "ck-social-render clean: the scene file stays"
has "ck-social-render shot: a path that is not a URL is refused" "shot needs a URL" "$("$ROOT/bin/ck-social-render" shot notaurl "$WORK/x.png" 2>&1)"
has "ck-social-render clean: a folder with no scene file is refused" "not a post folder" "$("$ROOT/bin/ck-social-render" clean "$WORK" 2>&1)"

# ---- demo: list, clean, and old recordings in the disk scan --------------------------------
DR="$WORK/roots/demoapp"; mkdir -p "$DR/_ck-demo/2026-01-01-0900/failures" "$DR/_ck-demo/2026-06-01-0900" "$DR/keep"
gitq init -q "$DR"
head -c 40000 /dev/zero >"$DR/_ck-demo/2026-01-01-0900/demo.mp4"
echo '{"summary":{"pass":3,"warn":1,"fail":2}}' >"$DR/_ck-demo/2026-01-01-0900/report.json"
head -c 20000 /dev/zero >"$DR/_ck-demo/2026-06-01-0900/demo.mp4"
touch -t 202001010000 "$DR/_ck-demo/2026-01-01-0900"
DEMO() { (cd "$DR" && "$ROOT/bin/ck-demo" "$@" 2>&1); }
if command -v node >/dev/null 2>&1; then
  out="$(DEMO list)"
  has "ck-demo list: every recording is listed" "2026-06-01-0900" "$out"
  has "ck-demo list: with its result" "3 pass, 1 warn, 2 fail" "$out"
  has "ck-demo list: and a total" "total: 2 demos" "$out"
  out="$(DEMO list --older 30)"
  lacks "ck-demo list --older: a fresh recording is left out" "2026-06-01-0900" "$out"
  has "ck-demo clean: a folder outside _ck-demo is refused" "is not a demo folder" "$(DEMO clean "$DR/keep")"
  [ -d "$DR/keep" ] && ok "ck-demo clean: and it is still there" || bad "ck-demo clean: and it is still there"
  echo '{"features":[]}' >"$DR/s.json"
  has "ck-demo run: a scenario with no features is refused" "no features" "$(DEMO run "$DR/s.json" --out "$DR/_ck-demo/x")"
  echo '{"features":[{"name":"a","steps":[{"goto":"/"}]}]}' >"$DR/s.json"
  has "ck-demo run: a missing base URL is named" "no base URL" "$(DEMO run "$DR/s.json" --out "$DR/_ck-demo/x")"
  out="$(env HOME="$WORK/home" PATH="$STUB/bin:$PATH" "$ROOT/bin/ck-disk" scan --root "$WORK/roots" 2>&1)"
  has "demo-videos: an old recording is listed" "2026-01-01-0900" "$out"
  lacks "demo-videos: a recent one is left out" "2026-06-01-0900" "$out"
  out="$(env HOME="$WORK/home" PATH="$STUB/bin:$PATH" "$ROOT/bin/ck-disk" clean demo-videos --root "$WORK/roots" 2>&1)"
  has "demo-videos: clean reports what it freed" "demo-videos — freed" "$out"
  [ ! -e "$DR/_ck-demo/2026-01-01-0900" ] && [ -d "$DR/_ck-demo/2026-06-01-0900" ] && ok "demo-videos: only the old recording is gone" || bad "demo-videos: only the old recording is gone"
  has "ck-demo clean: removes a named recording" "freed" "$(DEMO clean "$DR/_ck-demo/2026-06-01-0900")"
  [ ! -e "$DR/_ck-demo/2026-06-01-0900" ] && ok "ck-demo clean: the folder is gone" || bad "ck-demo clean: the folder is gone"
else
  echo "skip    ck-demo: node is not installed"
fi

# ---- guide-pdf: the page checks and the preview folder ----------------------------------------
GR="$ROOT/bin/ck-guide-render"
has "ck-guide-render: a missing file is named" "no such file" "$("$GR" "$WORK/none.html" "$WORK/g.pdf" 2>&1)"
echo x >"$WORK/g.html"
has "ck-guide-render: an output that is not a PDF is refused" "must end in .pdf" "$("$GR" "$WORK/g.html" "$WORK/g.txt" 2>&1)"
mkdir -p "$WORK/ck-guide.abcdef" "$WORK/ck-guide.ghijkl"; : >"$WORK/ck-guide.ghijkl/.ck-guide"
has "ck-guide-render clean: a folder it did not make is refused" "nothing removed" "$("$GR" clean "$WORK/ck-guide.abcdef" 2>&1)"
[ -d "$WORK/ck-guide.abcdef" ] && ok "ck-guide-render clean: and it is still there" || bad "ck-guide-render clean: and it is still there"
has "ck-guide-render clean: its own folder is removed" "removed" "$("$GR" clean "$WORK/ck-guide.ghijkl" 2>&1)"
[ ! -e "$WORK/ck-guide.ghijkl" ] && ok "ck-guide-render clean: the folder is gone" || bad "ck-guide-render clean: the folder is gone"
# The browser checks run where playwright-core is already installed; a test never downloads it.
if command -v node >/dev/null 2>&1 && [ -d "$HOME/.ck/social-render/node_modules/playwright-core" ]; then
  out="$("$GR" "$ROOT/skills/guide-pdf/references/guide-template.html" "$WORK/g.pdf" --previews "$WORK/prev" 2>&1)"; rc=$?
  eq "ck-guide-render: the template passes its own checks" 0 "$rc"
  has "ck-guide-render: and is exported, one sheet per page" "g.pdf (9 pages" "$out"
  [ "$(head -c 5 "$WORK/g.pdf" 2>/dev/null)" = "%PDF-" ] && ok "ck-guide-render: the file is a PDF" || bad "ck-guide-render: the file is a PDF"
  eq "ck-guide-render: one preview per page" 9 "$(find "$WORK/prev" -name 'page-*.png' | grep -c .)"
  cat >"$WORK/broken.html" <<'EOF'
<!doctype html><meta charset="utf-8"><style>@page{size:297mm 210mm;margin:0}*{margin:0}
.page{position:relative;width:297mm;height:210mm;overflow:hidden;break-after:page;font-size:16px}.page:last-of-type{break-after:auto}.page *{position:absolute}</style>
<section class="page"><p style="left:1080px;top:40px;white-space:nowrap">past the edge</p>
<div class="card" style="left:40px;top:100px;width:60px;height:24px;background:#eee"><p style="white-space:nowrap">wider than its card</p></div>
<p style="left:40px;top:200px">first label</p><p style="left:50px;top:204px">second label</p>
<p style="left:40px;top:300px;font-size:7px">tiny words</p><p style="left:400px;top:400px">« Je viens »</p><p style="left:40px;top:400px">{{title}}</p>
<i data-from="a" data-to="nowhere"></i><img src="https://example.invalid/x.png" style="left:40px;top:500px" width="20" height="20"></section>
<section class="page"></section>
EOF
  out="$("$GR" "$WORK/broken.html" "$WORK/broken.pdf" --previews "$WORK/prev" 2>&1)"; rc=$?
  eq "ck-guide-render: a broken guide fails" 1 "$rc"
  for want in 'text outside the page: "past the edge"' 'runs out of its box .card' 'text on text: "first label"' 'text under 10 px' 'unfilled placeholder' 'plain space that can break a line' 'no element with id a, nowhere' 'page 2: the page has no text' 'outside the guide: https://example.invalid/x.png'; do
    has "ck-guide-render: reports — $want" "$want" "$out"
  done
  [ ! -e "$WORK/broken.pdf" ] && ok "ck-guide-render: and no PDF is written" || bad "ck-guide-render: and no PDF is written"
  eq "ck-guide-render: previews of an older run are dropped" 2 "$(find "$WORK/prev" -name 'page-*.png' | grep -c .)"
  # An arrow drawn across a label between its two ends.
  sed -n '/<script>/,/<\/script>/p' "$ROOT/skills/guide-pdf/references/guide-template.html" >"$WORK/arrows.js"
  { echo '<!doctype html><meta charset="utf-8"><style>@page{size:297mm 210mm;margin:0}*{margin:0}.page{position:relative;width:297mm;height:210mm;overflow:hidden}.page p{position:absolute;top:200px}.arrows{position:absolute;inset:0;width:100%;height:100%}</style>'
    echo '<section class="page"><p id="a" style="left:40px">start</p><p style="left:300px">in the way</p><p id="b" style="left:700px">end</p><i data-from="a" data-to="b"></i></section>'
    cat "$WORK/arrows.js"; } >"$WORK/cross.html"
  has "ck-guide-render: an arrow over text is reported" 'arrow a → b crosses text: "in the way"' "$("$GR" "$WORK/cross.html" "$WORK/cross.pdf" --previews "$WORK/prev" 2>&1)"
else
  echo "skip    ck-guide-render page checks: node or playwright-core is not installed"
fi

# ---- lint ------------------------------------------------------------------------
echo "=== shellcheck ==="
if command -v shellcheck >/dev/null 2>&1; then
  out="$(cd "$ROOT" && grep -lE '^#!.*(bash|sh)$' bin/* scripts/* 2>/dev/null | tr '\n' '\0' | xargs -0 shellcheck -S warning 2>&1)"; rc=$?
  [ "$rc" -eq 0 ] && ok "shellcheck -S warning: every shell script clean" || bad "shellcheck -S warning: every shell script clean" "$out"
else
  echo "skip    shellcheck is not installed"
fi

echo
echo "smoke: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
