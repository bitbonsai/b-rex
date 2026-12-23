<p align="center">
  Built for <a href="https://www.superlogical.com/rex"><img src="assets/rex.png" alt="Rex" width="24" height="24" align="absmiddle"></a>
</p>
<p align="center"><img src="docs/rexswarm-logo.svg" width="200" height="200" alt="B-Rex mascot"></p>
<h1 align="center">B-Rex</h1>
<p align="center">
  <a href="#quick-start"><img alt="Status: proof of concept" src="https://img.shields.io/badge/status-proof_of_concept-b45309"></a>
  <a href="https://www.superlogical.com/rex/docs"><img alt="Tested with Rex 1.0.2-preview.3" src="https://img.shields.io/badge/Rex-1.0.2--preview.3-7155c5"></a>
  <a href="https://worktrunk.dev"><img alt="Tested with Worktrunk 0.85.1" src="https://img.shields.io/badge/Worktrunk-0.85.1-2563eb"></a>
</p>

Run a swarm of coding agents in [Superlogical Rex](https://www.superlogical.com/rex). One **Lead** tab plans the work, spawns parallel interactive tabs, runs reviews, and merges tested changes.

## Quick start

Requires [Rex](https://www.superlogical.com/rex/docs/installation), [Worktrunk](https://worktrunk.dev) (`wt`), Git, and Pi, `agy`, Claude Code, or Codex.

```sh
git clone https://github.com/bitbonsai/b-rex.git ~/b-rex
ln -sf ~/b-rex/b-rex ~/.local/bin/b-rex
cd /path/to/your-repo
b-rex
```

## How it works

<p align="center"><img src="docs/sidebar-mock.svg" width="360" height="288" alt="Rex sidebar showing B-Rex Lead on top with nested child tabs"></p>

1. **Plan with the Lead.** Describe what you want built. The Lead inspects your repo, breaks the work into tasks, and waits for your go-ahead.
2. **Run in parallel.** It opens a Git worktree and an interactive child tab (`↳ t001`, `↳ t002`) for as many ready tasks as can run at once.
3. **Review and fix.** When a tab finishes, a Lua watcher wakes the Lead to open a review tab with another model and send real bugs back to the open author tab.
4. **Talk to any tab anytime.** Every tab is a normal `pi`, `agy`, `claude`, or `codex` pane. Steer through the Lead or jump straight into any worker tab.

## The four files

- **`b-rex`**: opens `🦖 B-Rex Lead` at the top of your Rex session and starts the background watcher.
- **`watch.lua`**: watches `↳ tNNN` tabs via Rex status events (OSC 7501). Wakes the Lead on finish, error, or 5s block, and exits when the Lead closes.
- **`pi-rex-status.ts`**: a 13-line Pi extension that reports `working` and `done` to Rex (`agy`, Claude Code, and Codex report status natively).
- **`lead.md`**: rules for inspecting your repo, filtering review nits, merging tested changes, tracking sessions in `.rex/TABS.md`, and handing over at 50% context.

---

[Read the blog post](https://mauriciowolff.com/blog/rex2/) · Credits: [Rex](https://www.superlogical.com/rex) and [Rex icon](https://www.superlogical.com/rex-apple-touch-icon.png) by Superlogical · model icons by [theSVG](https://thesvg.org).
