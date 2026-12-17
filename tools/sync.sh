#!/bin/sh
# Exchanges paper/ with an Overleaf project (remote "overleaf") without merge commits.
#   sh tools/sync.sh init     first time, Overleaf project is empty: the next push replaces its content
#   sh tools/sync.sh import   first time, the text is already in Overleaf: its files replace paper/
#   sh tools/sync.sh status   is there anything new in Overleaf?
#   sh tools/sync.sh pull     changes in Overleaf arrive in paper/ as normal, uncommitted changes
#   sh tools/sync.sh push     committed state of paper/ goes to Overleaf (only after a pull)
# The last exchanged state is kept in the Git reference refs/sync/overleaf.
set -e
cd "$(git rev-parse --show-toplevel)"
dir=paper
ref=refs/sync/overleaf

git remote get-url overleaf > /dev/null 2>&1 || { echo "No Overleaf project connected."; exit 0; }
branch=$(git ls-remote --symref overleaf HEAD | sed -n 's#^ref: refs/heads/\([^[:space:]]*\).*#\1#p')
[ -n "$branch" ] || { echo "Overleaf cannot be reached, or the project is empty." >&2; exit 1; }
git fetch -q overleaf "$branch"
theirs=$(git rev-parse FETCH_HEAD)

need_clean() {
  [ -z "$(git status --porcelain -- $dir)" ] || { echo "Commit the changes in $dir/ first." >&2; exit 1; }
}
need_init() {
  git rev-parse -q --verify $ref > /dev/null || { echo "First time: run init or import." >&2; exit 1; }
}

case "$1" in
  init)
    git update-ref $ref "$theirs"
    echo "Connected. The next push replaces the content of the Overleaf project." ;;
  import)
    need_clean
    git rm -r -q --cached $dir
    git read-tree --prefix=$dir/ "$theirs"
    rm -rf "$dir"
    git checkout-index -a -f
    git update-ref $ref "$theirs"
    echo "paper/ now has the content of Overleaf. Check and commit." ;;
  status)
    need_init
    if [ "$(git rev-parse $ref)" = "$theirs" ]; then echo "Nothing new in Overleaf."
    else git diff --stat $ref "$theirs"; fi ;;
  pull)
    need_init
    [ "$(git rev-parse $ref)" = "$theirs" ] && { echo "Nothing new in Overleaf."; exit 0; }
    need_clean
    if git diff --quiet $ref "$theirs"; then :
    elif ! git diff --binary $ref "$theirs" | git apply --3way --directory=$dir; then
      # conflict: the changes are in the files, with markers where both sides changed the same lines
      [ -n "$(git ls-files -u)" ] || { echo "The changes could not be applied; nothing was changed." >&2; exit 1; }
      git update-ref $ref "$theirs"
      echo "CONFLICT: both sides changed the same lines in:" >&2
      git diff --name-only --diff-filter=U >&2
      exit 1
    fi
    git update-ref $ref "$theirs"
    git diff HEAD --stat -- $dir ;;
  push)
    need_init
    need_clean
    [ "$(git rev-parse $ref)" = "$theirs" ] || { echo "Overleaf has new changes: pull first." >&2; exit 1; }
    if git grep -q -E '^(<<<<<<<|>>>>>>>) ' HEAD -- $dir; then echo "Unsolved conflicts in $dir/." >&2; exit 1; fi
    tree=$(git rev-parse "HEAD:$dir")
    [ "$tree" = "$(git rev-parse "$theirs^{tree}")" ] && { echo "Overleaf is up to date."; exit 0; }
    commit=$(git commit-tree "$tree" -p "$theirs" -m "Sync from the project folder")
    git push -q overleaf "$commit:refs/heads/$branch"
    git update-ref $ref "$commit"
    echo "Sent to Overleaf." ;;
  *)
    sed -n '2,8p' "$0"; exit 1 ;;
esac
