<p align="center">
  Built for <a href="https://www.superlogical.com/rex"><img src="assets/rex.png" alt="Rex" width="24" height="24" align="absmiddle"></a>
</p>
<p align="center"><img src="docs/rexswarm-logo.svg" width="200" height="200" alt="B-Rex mascot"></p>
<h1 align="center">B-Rex</h1>
<p align="center">
  <a href="#quick-start"><img alt="Status: proof of concept" src="https://img.shields.io/badge/status-proof_of_concept-b45309"></a>
  <a href="https://www.superlogical.com/rex/docs"><img alt="Tested with Rex 1.0.2-preview.3" src="https://img.shields.io/badge/Rex-1.0.2--preview.3-7155c5"></a>
  <a href="https://worktrunk.dev"><img alt="Tested with Worktrunk 0.85.1" src="https://img.shields.io/badge/Worktrunk-0.85.1-2563eb"></a>
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-16a34a"></a>
</p>

A free, MIT-licensed Agent Skill for running a swarm of coding agents in [Superlogical Rex](https://www.superlogical.com/rex). Plan with one **Lead** tab while it runs tasks, reviews, and merges in interactive panes.

## Quick start

Requires [Rex](https://www.superlogical.com/rex/docs/installation), [Worktrunk](https://worktrunk.dev) (`wt`), Git, and Pi, `agy`, Claude Code, or Codex.

```sh
npx @bitbonsai/b-rex
# or
npx skills add bitbonsai/b-rex
```

Full developer docs: [b-rex.fyi/docs.html](https://b-rex.fyi/docs.html) ([Markdown](https://b-rex.fyi/docs.md) · [llms.txt](https://b-rex.fyi/llms.txt)).

Then open any Rex tab at your project root and tell your agent:

```text
start b-rex
```

## How it works

<p align="center"><img src="docs/sidebar-mock.svg" width="360" height="288" alt="Rex sidebar showing B-Rex Lead on top with nested child tabs"></p>

1. **Plan with the Lead.** Describe what you want built. The Lead pins itself to the top of your Rex session, inspects your repo, breaks the work into tasks, and waits for your go-ahead.
2. **Run in parallel.** It opens a Git worktree and an interactive child tab (`↪ t001`, `↪ t002`) for as many ready tasks as can run at once.
3. **Review side by side.** When an author finishes, a Lua watcher wakes the Lead to split a review pane right next to it with another model and send real bugs back to the open author pane.
4. **Verify and merge.** Once approved, the Lead merges the change, runs your tests, closes the task tab (both panes at once), and starts the next ready tasks.
5. **Talk to any pane anytime.** Every pane is a normal `pi`, `agy`, `claude`, or `codex` session. Steer through the Lead, jump into any pane, or swipe between author and reviewer on iPhone.

## What's in the skill

```text
skills/b-rex/
  SKILL.md                  # Lead workflow, nit-filtering, .rex/TABS.md, 50% handover
  scripts/
    watch.lua               # Session-wide Rex OSC 7501 watcher (exits with Lead tab)
    pi-rex-status.ts        # 13-line Pi status extension (agy/Claude/Codex are native)
```

---

[Read the blog post](https://mauriciowolff.com/blog/rex2/) · Credits: [Rex](https://www.superlogical.com/rex) and [Rex icon](https://www.superlogical.com/rex-apple-touch-icon.png) by Superlogical · model icons by [theSVG](https://thesvg.org).
