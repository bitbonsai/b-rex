<p align="center"><img src="docs/rexswarm-logo.svg" width="200" height="200" alt="B-Rex mascot"></p>
<h1 align="center">B-Rex</h1>
<p align="center">
  <a href="https://www.superlogical.com/rex"><img alt="Built for Rex" src="assets/rex-badge.png" width="72" height="20"></a>
  <a href="https://www.npmjs.com/package/@bitbonsai/b-rex"><img alt="Latest npm version" src="https://img.shields.io/npm/v/@bitbonsai/b-rex?logo=npm&amp;logoColor=white&amp;color=cb3837"></a>
  <a href="https://b-rex.fyi/docs.html"><img alt="B-Rex documentation" src="https://img.shields.io/badge/docs-b--rex.fyi-fcc904"></a>
  <a href="https://jj-vcs.dev/"><img alt="Jujutsu (JJ)" src="assets/jujutsu-badge.png" width="44" height="20"></a>
  <a href="https://git-scm.com/"><img alt="Git" src="https://img.shields.io/badge/-Git-2563eb?logo=git&amp;logoColor=f05032&amp;labelColor=555"></a>
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-16a34a"></a>
</p>

A free, MIT-licensed Agent Skill for running a swarm of coding agents in [Superlogical Rex](https://www.superlogical.com/rex). Plan with one **Lead** tab while it runs tasks, reviews, and merges in interactive panes.

## Quick start

Requires [Rex](https://www.superlogical.com/rex/docs/installation), one agent CLI (Pi, `agy`, Claude Code, or Codex), and either Git + [Worktrunk](https://worktrunk.dev) or [Jujutsu](https://jj-vcs.dev/) (`jj` 0.48+).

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

The initial plan proposes jj if `.jj` exists, otherwise Git + Worktrunk for `.git`. If both exist, you can choose Git before replying `go`. B-Rex never converts your repo. For jj, ignore `.rex/` and start with an empty, undescribed change above the intended base. B-Rex leaves bookmarks alone.

## How it works

<p align="center"><img src="docs/sidebar-mock.svg" width="360" height="288" alt="Rex sidebar showing B-Rex Lead on top with nested child tabs"></p>

1. **Plan with the Lead.** Describe what you want built. The Lead pins itself to the top of your Rex session, inspects your repo, breaks the work into tasks, and waits for your go-ahead.
2. **Run in parallel.** It opens a Git worktree or jj workspace and an interactive child tab (`↪ t001`, `↪ t002`) for every ready task, plus lightweight `⏳ tNNN` placeholder tabs for queued tasks so you can see what's waiting.
3. **Review side by side.** When an author finishes, a Lua watcher wakes the Lead to split a review pane right next to it with another model and send real bugs back to the open author pane.
4. **Verify and merge.** Once approved, the Lead merges the change, runs your tests, closes the task tab (both panes at once), and starts the next ready tasks.
5. **Talk to any pane anytime.** Every pane is a normal `pi`, `agy`, `claude`, or `codex` session. Steer through the Lead, jump into any pane, or swipe between author and reviewer on iPhone.

## What's in the skill

```text
skills/b-rex/
  SKILL.md                  # Lead workflow, nit-filtering, .rex/TABS.md, 50% handover
  jj.md                     # Optional Jujutsu workflow
  scripts/
    watch.lua               # Session-wide Rex OSC 7501 watcher (exits with Lead tab)
```

---

[Read the blog post](https://mauriciowolff.com/blog/rex2/) · Credits: [Rex](https://www.superlogical.com/rex) and [Rex icon](https://www.superlogical.com/rex-apple-touch-icon.png) by Superlogical · model icons by [theSVG](https://thesvg.org).
