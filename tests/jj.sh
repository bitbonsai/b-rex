#!/bin/sh
# Smoke-test the jj instructions without a Rex session or model calls.
set -eu
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
export JJ_USER=Test JJ_EMAIL=test@example.org
for mode in --colocate --no-colocate; do
  jj git init "$mode" "$root/main$mode"
  cd "$root/main$mode"
  echo base > shared
  jj commit -m base
  for task in t001 t002; do
    jj workspace add --name "$task" -r @- "../$task"
    (cd "../$task"; echo "$task" > shared; jj describe -m "$task")
  done
  jj new t001@
  test "$(grep -x t001 shared)" = t001
  jj workspace remove t001
  tip=$(jj log -r @- --no-graph -T commit_id)
  (cd ../t002
   jj rebase -r @ -d "$tip"
   jj resolve --list | grep shared
   printf 't001\nt002\n' > shared
   jj status
   test -z "$(jj log -r '@ & conflicts()' --no-graph -T commit_id)")
  jj new t002@
  grep -x t001 shared && grep -x t002 shared || exit 1
  jj workspace remove t002
  test ! -e ../t001 && test ! -e ../t002 || exit 1
done
