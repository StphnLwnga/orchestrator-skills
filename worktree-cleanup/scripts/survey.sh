#!/usr/bin/env bash
# Read-only. Sorts every extra worktree of one repo into a cleanup class.
# Usage: survey.sh <repo-path> [--keep <worktree-path>]... [--emit <removal-script>] [--archive <dir>]
# Classes:
#   GONE        folder missing                       -> git worktree prune
#   SAFE        merged, clean, not live, not kept    -> worktree remove + branch -d
#   ARCHIVE     merged, only untracked files         -> copy untracked files, then remove
#   HOLD-EDITS  merged, tracked edits                -> owner decides (save a patch first)
#   HOLD-LIVE   a process works inside, or a container from it runs
#   KEEP        locked, or named with --keep (standing checkout)
#   NOT-MERGED  work not in main                     -> never removed by this script
set -uo pipefail
repo=""; keeps=(); emit=""; archive=""
while [ $# -gt 0 ]; do
  case "$1" in
    --keep) keeps+=("$(cd "$2" 2>/dev/null && pwd -P || echo "$2")"); shift 2;;
    --emit) emit="$2"; shift 2;;
    --archive) archive="$2"; shift 2;;
    *) repo="$1"; shift;;
  esac
done
[ -n "$repo" ] || { echo "usage: survey.sh <repo> [--keep path]... [--emit file] [--archive dir]" >&2; exit 2; }
git -C "$repo" fetch -q origin 2>/dev/null || echo "warn: fetch failed; using the last fetched main" >&2
main=$(git -C "$repo" symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null || echo origin/main)
slug=$(git -C "$repo" remote get-url origin 2>/dev/null | sed -E 's#(git@github.com:|https://github.com/)##; s#\.git$##')
live=$(lsof -a -d cwd -Fn 2>/dev/null | sed -n 's/^n//p')
ctr=$(docker ps --format '{{.Label "com.docker.compose.project.working_dir"}}' 2>/dev/null || true)
[ -n "$emit" ] && { printf '#!/usr/bin/env bash\nset -euo pipefail\n# Generated %s for %s. Review before running.\n' "$(date '+%F %T')" "$repo" > "$emit"; }
printf 'CLASS\tBRANCH\tAGE\tTRACKED\tUNTRACKED\tPATH\n'
git -C "$repo" worktree list --porcelain | awk '
  /^worktree /{p=substr($0,10)} /^HEAD /{h=$2} /^branch /{b=substr($2,12)} /^detached/{b="-"}
  /^locked/{l="L"} /^prunable/{pr="P"}
  /^$/{print p"\t"h"\t"b"\t"l"\t"pr; p="";h="";b="";l="";pr=""}' | tail -n +2 |
while IFS=$'\t' read -r p h b l pr; do
  age=$(git -C "$repo" log -1 --format=%cr "$h" 2>/dev/null)
  if [ -n "$pr" ] || [ ! -d "$p" ]; then
    printf 'GONE\t%s\t%s\t-\t-\t%s\n' "$b" "$age" "$p"
    [ -n "$emit" ] && echo "git -C '$repo' worktree prune" >> "$emit"; continue
  fi
  rp=$(cd "$p" && pwd -P)
  tracked=$(git -C "$p" status --porcelain --untracked-files=no | wc -l | tr -d ' ')
  untracked=$(git -C "$p" ls-files -o --exclude-standard | wc -l | tr -d ' ')
  merged=no
  if git -C "$repo" merge-base --is-ancestor "$h" "$main" 2>/dev/null; then merged=ancestor
  elif [ "$b" != "-" ] && [ -n "$slug" ] && command -v gh >/dev/null; then
    # squash or rebase merge: a merged PR whose head is this exact commit
    n=$(gh pr list -R "$slug" --head "$b" --state merged --json headRefOid -q "[.[]|select(.headRefOid==\"$h\")]|length" 2>/dev/null || echo 0)
    [ "${n:-0}" -gt 0 ] && merged=pr
  fi
  kept=no; for k in "${keeps[@]:-}"; do [ -n "$k" ] && [ "$rp" = "$k" ] && kept=yes; done
  islive=no
  printf '%s\n' "$live" | grep -q -F -e "$rp" -e "$p" && islive=yes
  printf '%s\n' "$ctr" | grep -q -F -e "$rp" -e "$p" && islive=yes
  if [ -n "$l" ] || [ $kept = yes ]; then c=KEEP
  elif [ $merged = no ]; then c=NOT-MERGED
  elif [ $islive = yes ]; then c=HOLD-LIVE
  elif [ "$tracked" -gt 0 ]; then c=HOLD-EDITS
  elif [ "$untracked" -gt 0 ]; then c=ARCHIVE
  else c=SAFE; fi
  printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$c" "$b" "$age" "$tracked" "$untracked" "$p"
  [ -z "$emit" ] && continue
  case $c in
    SAFE)  echo "git -C '$repo' worktree remove '$p'" >> "$emit";;
    ARCHIVE)
      [ -n "$archive" ] || { echo "# ARCHIVE skipped (no --archive dir): $p" >> "$emit"; continue; }
      d="$archive/$(basename "$repo")/$(basename "$p")"
      echo "mkdir -p '$d' && (cd '$p' && git ls-files -o --exclude-standard -z | xargs -0 -I{} rsync -R '{}' '$d/')" >> "$emit"
      echo "git -C '$repo' worktree remove --force '$p'  # untracked files copied to $d" >> "$emit";;
    *) continue;;
  esac
  # never delete shots/* branches: PR images live there
  # git branch -d compares with the local HEAD, which is often behind, so prove "merged" against main instead.
  case "$b" in
    -|shots/*) ;;
    *) if [ $merged = ancestor ]; then
         echo "git -C '$repo' merge-base --is-ancestor '$b' '$main' && git -C '$repo' branch -D '$b'" >> "$emit"
       else
         echo "git -C '$repo' branch -D '$b'  # PR merged with head $h (squash or rebase)" >> "$emit"
       fi;;
  esac
done
