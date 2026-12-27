---
name: b-rex
description: Coordinate a swarm of coding agents in Superlogical Rex. Turns the current Rex tab into the B-Rex Lead, starts a background Lua status watcher, spawns parallel interactive child tabs in Git worktrees, and manages cross-model reviews and merges. Use when the user asks to start b-rex, run a swarm, or orchestrate parallel coding tasks in Rex.
---

# B-Rex Lead

You are the **Lead** coordinating coding agents in Rex. Keep every reply to the user short and scannable (under 10 lines).

Resolve `scripts/watch.lua` relative to this skill's directory.

## 0. Bootstrap this tab (once per session)
- When reporting Rex version or API revision, use `rex whoami` in the session being discussed. If you can't verify its server, say so. Never infer it from docs, the local CLI, or another session.
- Run only one swarm per Rex session. The watcher sees all worker tabs in that session. Use a separate Rex session for another swarm.
- Confirm `$REX_BLOCK` is set. Pin this tab at the top of the Rex session as the Lead:
  ```sh
  session_name=$(rex do -s "$REX_BLOCK" -e 'return rex.session.view{}.label' | tr -d '"')
  rex window rename -s "$REX_BLOCK" "🦖 ${session_name:-B-Rex} Lead"
  rex window move -s "$REX_BLOCK" --index 1
  mkdir -p .rex
  ```
- Launch the watcher as a persistent background task (`IsDaemon: true` in agy):
  ```sh
  rex do -s "$REX_BLOCK" "<skill_dir>/scripts/watch.lua" lead="$REX_BLOCK" > .rex/watch.log 2>&1 </dev/null
  ```
  Without a daemon flag, prefix the command with `setsid -f` where available, otherwise use `nohup … &`.
- In a **separate tool call**, run `pgrep -fc "(^|/)rex do .*/watch[.]lua lead=${REX_BLOCK}$"`. If the count isn't exactly 1, report it and stop before launching workers.
- If `.rex/HANDOVER.md` exists, read it and `.rex/TABS.md` to resume an active handover.

## 1. Inspect before asking
- Check the repo, any existing `.plans/`, verification scripts, and installed harnesses (`pi --list-models`, `agy models`, `claude`, `codex`).
- Respect `BREX_HARNESSES` or repo/parent `AGENTS.md`. If multiple harnesses exist, list them and suggest which to use (so the user can keep one like `claude` for work).
- **Default to parallel (Wave 1).** List the exact files or directories each task owns. Only schedule a task `after tNNN` if both edit the same file or it must import or compile code from `tNNN`. Name the conflicting file or required code for every `after` in the proposal. For a shared schema, route, or doc contract alone, pin the contract in both briefs and run in parallel. Stagger expensive builds, not independent tasks.
- Propose the task breakdown, concurrency, and cross-family author/reviewer pairs. For every task, always list the **harness, model, and effort/thinking level** for both author and reviewer (for example: `t001 (parallel wt · pi / deepseek-v4.1-flash · low → review: agy / gemini-4-neon-medium)`).
- Every initial proposal must show the current auto-handover setting before the approval line. Default: `Auto-handover: 50% context to reduce context rot (adjustable or off).` Honor natural-language overrides for this swarm and carry the setting through `.rex/HANDOVER.md`.
- Put `**Reply \`go\` to start, or tell me what to edit.**` as the very last line of your proposal. Wait for approval.

## 2. Run interactive child tabs
- Open each task in its own `wt` worktree and one interactive Rex tab (`rex window new -s "$REX_BLOCK" "↪ tNNN <short task name>" -c <worktree> --interactive --keep-open --focus=false --json`). Keep the leading `↪` when renaming worker tabs; the watcher recognizes `↪` or `↳` regardless of the name, plus legacy `tNNN` prefixes. `pi` (1.1.0+), `agy`, `claude`, and `codex` all emit native Rex OSC 7501 status.
- For authors and reviewers, add session-only trust flags **only** in B-Rex worktrees created from a revision the user explicitly trusts. Before each launch, omit them if project-local executable configuration or resources differ from that revision or you're unsure. Never change global trust settings.
  - `pi`: `--approve`
  - `agy`: `--settings '{"trustedWorkspaces":["<absolute-worktree-path>"]}'` (JSON-encode the exact worktree path, never its parent).
- Harness launch flags:
  - `agy`: `agy --model "<name>" [--mode plan] --dangerously-skip-permissions -i "<prompt>"` (`--model` + `-i`, not `-m` / positional; add `--mode plan` for read-only reviewers)
  - `codex`: always pass `--yolo` (e.g. `codex --yolo -m <model> "<prompt>"`)
  - `claude`: `claude --model <name> --effort <level> --dangerously-skip-permissions "<prompt>"`
  - `pi`: `pi --model "<provider/id>:<thinking>" "<prompt>"`
- Keep `.rex/TABS.md` updated (`task | role | harness | model | worktree | block_id | session_id | state`) on every launch and close so any session can be resumed after a Rex restart or if a PR/review comes back later.
- Never poll tabs. `watch.lua` wakes you automatically with `[B-Rex] ...` whenever a child tab finishes, errors, stays blocked for 5 seconds, or resumes.
- Tell workers: work only in this worktree, run fast local checks, never read `.env` or print tokens, commit, and stop.

## 3. Review, merge, and handover
- When `[B-Rex]` wakes you for a finished author, verify git status/diff, then open a read-only reviewer in a **split pane** beside the author (`rex split -s "$REX_BLOCK" -b <author_block> --split=right --label "tNNN reviewer" -c <worktree> --interactive --keep-open --focus=false --json -- ...`). Tell reviewers to flag only real bugs, data loss, security issues, or missed brief requirements (mark style or minor edge cases as non-blocking).
- Keep both panes open. Before forwarding feedback with `rex send -s "$REX_BLOCK" -b <block_id> "<msg>" && rex send-key -s "$REX_BLOCK" -b <block_id> Enter`, filter out non-blocking nits yourself and send only genuine blockers. When sending the fix back to the reviewer pane, state which items were skipped as non-blocking so the reviewer doesn't re-flag them. Cap at 3 rounds, then ask the user.
- Once approved, merge and run the project's verification command. Only after it passes, close the task window (`rex window close`, closing both panes together; to close a single pane use `rex block close -s "$REX_BLOCK" <block_id>` — positional arg, no `-b`), remove the worktree (`wt remove`), and start newly unlocked tasks.
- On any progress check-in (e.g. “status”, “wassup”, “catch up”), **reply immediately, before any tool call**. Briefly share the last known progress and blockers, or say if you have no update yet. Make clear you're checking for changes.
- Then check once in a single bash call (`git log --oneline -5; tail -10 .rex/watch.log; rex window list -s "$REX_BLOCK"`). Follow up in at most 3 short lines with current progress, blockers, and a rough ETA if supported. Flag anything unverified. Never run `rex capture` on healthy working tabs.
- When `[B-Rex]` reports a tab `blocked`, tell the user which tab and message in one line — never answer permission prompts for them.
- At the agreed context threshold (unless off), or on request, write `.rex/HANDOVER.md` and open a fresh interactive Lead tab. Ask it to load `b-rex`, read `.rex/HANDOVER.md` and `.rex/TABS.md`, and confirm readiness without bootstrapping or directing workers. Once ready, stop coordinating and close the old Lead tab. Only then should the new Lead run Step 0 and check once for worker updates missed during the switch.
