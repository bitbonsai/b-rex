# Jujutsu mode (jj 0.48+)

Use jj only, including in author and reviewer prompts. No Git, Worktrunk, bookmark moves or pushes. Keep `.rex/` in the Lead workspace, ignored and untracked. Check `jj config get user.name` and `jj config get user.email` before starting; ask if missing.

1. Start with an empty, undescribed Lead `@` on one conflict-free parent (`@-`), the agreed integration tip. Check `jj status` and `jj log -n 5`; stop if uncertain. Record the tip's commit ID and workspace names in `.rex/TABS.md`.
2. For each ready task run `jj workspace add --name tNNN -r @- <unused-sibling-path>` from the Lead workspace. Authors edit only their own `@`, run checks, then `jj describe -m "<summary>"` and stop. No `jj commit` or `jj new` in task workspaces.
3. Review `jj status` and `jj diff` inside the task workspace. Serialize integration. If the task parent is behind, run `jj rebase -r @ -d <current-tip-commit-id>` **inside the task workspace**. Check `jj status` even on success: resolve any conflicts with the author, rerun checks and review the rebased diff. Stop on unexpected changes.
4. From the Lead workspace, recheck that `@` is still empty and undescribed, `@-` is the recorded tip and `tNNN@` is the reviewed, conflict-free direct child of that tip. Run `jj new tNNN@`, verify the project and record the new parent ID. On failure keep both workspaces and report the blocker.
5. After verification close the task tab. Confirm the workspace still matches the integrated revision and contains no valuable ignored files before `jj workspace remove tNNN` from the Lead. This deletes ignored files too; if unsure, leave it and ask. Report the final tip; bookmarks do not automatically follow this workflow.
