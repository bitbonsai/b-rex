# B-Rex Documentation

B-Rex is a free, MIT-licensed Agent Skill for coordinating parallel coding agents inside [Superlogical Rex](https://www.superlogical.com/rex).

## How to install and start

### Prerequisites

- [Rex](https://www.superlogical.com/rex/docs/installation) (local server + `rex` CLI)
- Git + [Worktrunk](https://worktrunk.dev) (`wt`) or [Jujutsu](https://jj-vcs.dev/) (`jj` 0.48+)
- One or more agent CLIs: Pi, `agy`, Claude Code (`claude`), or Codex (`codex`)

### Install the skill

```sh
npx @bitbonsai/b-rex
```

Or via the Agent Skills CLI:

```sh
npx skills add bitbonsai/b-rex
```

Both copy `skills/b-rex/` into `~/.agents/skills/b-rex`.

### Choose a workflow

The initial plan proposes jj for `.jj` and Git + Worktrunk for Git-only repos. If both exist, you can request Git before `go`. The Coordinator and subsequent handovers keep that choice. B-Rex never initializes or converts a repository.

For jj, configure `user.name` and `user.email`, ignore `.rex/` and start with an empty, undescribed change on one conflict-free parent. Each author edits one change in a separate workspace. B-Rex rebases tasks that fall behind onto the latest integrated change, checks for conflicts and reviews again before advancing the Lead workspace. It leaves bookmarks untouched and reports the final tip. Workspace removal deletes ignored files too, so keep valuables outside task directories.

### Start a Lead tab

Open any Rex tab at the root of your repository and tell your agent:

```text
start b-rex
```

The agent renames the current tab to `🦖 <session> Lead`, pins it to index 1, starts `scripts/watch.lua` silently in the background, inspects your repo and available models, and proposes a plan with harness, model, and effort per task. Reply `go` to launch workers.

## How it works

### Why one Lead + one Lua watcher

Polling worker tabs from an LLM wastes tokens and still leaves finished tabs sitting idle between checks. Replacing the Lead with a rigid state machine adds ceremony whenever a review or environment quirk needs judgment.

B-Rex splits the two jobs:

- **The Lead (LLM)** owns judgment: breaking down tasks, picking models, filtering non-blocking review nits, verifying merges, and handling unexpected failures.
- **`watch.lua` (Lua)** owns waiting: it runs with zero LLM tokens and zero polling, waking the Lead through Rex's event bus the moment a worker finishes, errors, blocks, or resumes.

### Optional hidden Coordinator

To keep worker updates from ever interrupting you mid-sentence, ask the Lead to run with a **hidden Coordinator**. The Lead stays zoomed in the visible `🦖 <session> Lead` tab for planning and conversation, while a hidden split pane runs `watch.lua` and dispatches, reviews, and merges workers in the background. Unzoom anytime to inspect blockers.

### One tab per task, split panes for reviews

Each ready task gets a jj workspace (`jj workspace add --name tNNN -r @- <path>`) or Worktrunk worktree (`wt switch --create --no-cd --yes <branch>`) and one Rex tab named `↪ tNNN`. Approved tasks queued behind an earlier wave (`after tMMM`) get a lightweight `⏳ tNNN` placeholder tab showing their goal, brief, and blocker (`watch.lua` ignores `⏳` tabs); the placeholder closes when its `↪ tNNN` worker launches. When the author finishes, the Lead opens a read-only reviewer in a right split pane inside the same window:

```sh
rex split -s "$REX_BLOCK" -b <author_block> --split=right --label "tNNN reviewer" \
  -c <worktree> --interactive --keep-open --focus=false --json -- <reviewer_cmd>
```

Because both panes live in one window:

- Rex piles the author and reviewer icons in the sidebar (keeping the sidebar half as tall).
- The author pane stays open with its full conversation, so review fixes usually take under a minute.
- On iPhone, you swipe left and right between author and reviewer.
- Once tests pass and the branch merges, a single `rex window close` closes both panes together (to close a single pane without closing the window, run `rex block close -s "$REX_BLOCK" <block_id>` — positional arg, no `-b`).

### Review nit-filtering

Reviewers are instructed to separate real bugs (correctness, data loss, security, missed brief requirements) from minor style notes. Before sending feedback back to the author, the Lead drops non-blocking nits and forwards only real bugs. On re-review, the Lead tells the reviewer which items were intentionally skipped so they are not re-flagged. Loops cap at 3 rounds before escalating to you.

## Reference

### Skill layout and source files

- [`skills/b-rex/SKILL.md`](https://github.com/bitbonsai/b-rex/blob/main/skills/b-rex/SKILL.md): Lead workflow rules, bootstrap, nit-filtering, and 50% handover.
- [`skills/b-rex/jj.md`](https://github.com/bitbonsai/b-rex/blob/main/skills/b-rex/jj.md): Jujutsu workflow and safety checks.
- [`skills/b-rex/scripts/watch.lua`](https://github.com/bitbonsai/b-rex/blob/main/skills/b-rex/scripts/watch.lua): Session-wide Rex Lua watcher (no subprocesses).

### `watch.lua` internals

`watch.lua` uses only native Rex Lua APIs (zero `rex.exec` subprocess calls):

- **Events subscribed:** `terminal.program_status_changed`, `terminal.child_exited`, `block_closed`.
- **Tab filtering:** calls `rex.session.view{}` to resolve each `block_id` to its window label and pane label (e.g. `↪ t001 (t001 reviewer)`). Ignores unrelated tabs whose window label does not start with `↪`, `↳`, or `t` followed by digits.
- **5-second `blocked` debounce:** uses `rex.after(5, fn)` when a worker emits `blocked`. If you approve a quick prompt within 5 seconds, the timer cancels and the Lead is never interrupted. If it stays blocked, the Lead is notified, and a `resumed` event fires once the tab returns to `working`.
- **Deduplication & queuing:** The watcher ignores consecutive repeats of the same status from a pane. It queues notifications while the Lead (or hidden Coordinator) is `working` or `blocked`, then pastes them into that pane and presses Enter.
- **Auto-exit:** closing the Lead tab triggers `rex.stop(0)`, so no background watcher process is left behind.

### Status reporting (OSC 7501)

Rex's [Program Status Protocol (OSC 7501)](https://www.superlogical.com/rex/docs/build/program-status) drives both `watch.lua` and Rex's native UI (top-right blue dot when `done`, top-right red dot when `blocked`, three dots while `working`, plus macOS and iOS notifications). Pi (1.1.0+), `agy`, Claude Code, and Codex all report OSC 7501 natively.

### Harness launch flags

Before each launch, use Pi `--approve` or agy `trustedWorkspaces` only for a task directory based on a revision you explicitly trust. Omit these flags if executable configuration or resources differ or you are unsure. Never trust a parent directory or change global settings.

| Harness | Interactive launch command | Notes |
| --- | --- | --- |
| `agy` | `agy --model "<name>" [--mode plan] --dangerously-skip-permissions -i "<prompt>"` | Use `--model` + `-i` (not `-m` or a positional prompt); add `--mode plan` for read-only reviewers. Optional `--settings '{"trustedWorkspaces":["<abs-worktree-path>"]}'` in trusted worktrees. |
| `codex` | `codex --yolo -m <model> "<prompt>"` | Always pass `--yolo`. |
| `claude` | `claude --model <name> --effort <level> --permission-mode auto "<prompt>"` | Use `--dangerously-skip-permissions --permission-mode bypassPermissions` for a Claude Coordinator or zero-prompt yolo. |
| `pi` | `pi [--approve] --model "<provider/id>:<thinking>" "<prompt>"` | Optional `:<thinking>` suffix sets reasoning level; `--approve` in trusted worktrees. |

### Local state files (`.rex/`)

Add `.rex/` to your project's `.gitignore`.

| File | Purpose |
| --- | --- |
| `.rex/watch.log` | Timestamp-free event log written by `watch.lua`. |
| `.rex/TABS.md` | Markdown table (`task \| role \| harness \| model \| worktree \| block_id \| session_id \| state`) updated on every launch and close so any session can be resumed after a Rex restart or later PR feedback. |
| `.rex/HANDOVER.md` | Records the workflow and state before handover (default 50% context). Hidden mode replaces only the Coordinator pane. |

### Environment variables

| Variable | Effect |
| --- | --- |
| `BREX_HARNESSES` | Optional comma-separated allowlist (for example `pi,agy`) to restrict which CLIs the Lead proposes. Repo or parent `AGENTS.md` preferences are also respected. |
| `BREX_SKILL_DIR` | Overrides the target directory when running `npx @bitbonsai/b-rex` (defaults to `~/.agents/skills/b-rex`). |
