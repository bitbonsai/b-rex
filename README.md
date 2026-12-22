<p align="center">
  Built for <a href="https://www.superlogical.com/rex"><img src="assets/rex.png" alt="Rex" width="24" height="24" align="absmiddle"></a>
</p>
<p align="center"><img src="docs/rexswarm-logo.svg" width="200" height="200" alt="B-Rex mascot"></p>
<h1 align="center">B-Rex</h1>
<p align="center">
  <a href="#how-to-use"><img alt="Status: proof of concept" src="https://img.shields.io/badge/status-proof_of_concept-b45309"></a>
  <a href="https://www.superlogical.com/rex/docs"><img alt="Tested with Rex 1.0.2-preview.3" src="https://img.shields.io/badge/Rex-1.0.2--preview.3-7155c5"></a>
  <a href="https://worktrunk.dev"><img alt="Tested with Worktrunk 0.85.1" src="https://img.shields.io/badge/Worktrunk-0.85.1-2563eb"></a>
</p>

B-Rex lets one Coordinator agent run parallel coding and review tabs inside [Rex](https://www.superlogical.com/rex/docs) without polling.

One command opens an interactive **Coordinator** tab at the top of your Rex session and starts a tiny background Lua watcher. Whenever any worker tab finishes a turn or stays blocked for 5 seconds, Lua wakes the Coordinator automatically.

## Why use it

- **Dead simple.** One command (`b-rex`), no config schemas, no magic JSON files, no extra subcommands.
- **Real interactive tabs.** Every author and reviewer is a normal `pi`, `agy`, or `claude` tab you can watch and steer anytime.
- **Zero polling.** One 50-line Lua script (`watch.lua`) listens to Rex OSC 7501 events across the whole session and stops automatically when you close the Coordinator tab.
- **Warm context fixes.** Author tabs stay open during review, so fixes take seconds instead of cold-starting a new session.

## How it works

```mermaid
flowchart TD
  U[You run b-rex] --> C[🦖 Coordinator tab]
  C -->|opens worktree + tab| A[Author tab]
  A -->|OSC 7501 done / blocked 5s| W[watch.lua in background]
  W -->|wakes Coordinator| C
  C -->|opens cross-family review| R[Reviewer tab]
  R -->|fixes back to same author| A
  R -->|approved + tests pass| M[Merge to main & close tabs]
```

## Prerequisites

- [Rex](https://www.superlogical.com/rex/docs/installation) (local server + `rex` CLI)
- [Worktrunk](https://worktrunk.dev) (`wt`)
- Git
- Pi, `agy`, and/or Claude Code (`claude`) with at least two model families

## How to use

1. **Clone B-Rex and add it to your `PATH`:**
   ```sh
   git clone https://github.com/bitbonsai/b-rex.git ~/b-rex
   export PATH="$HOME/b-rex:$PATH"
   ```
2. **Start a Coordinator inside any Rex tab at your project root:**
   ```sh
   b-rex
   ```
   (Optionally pass a model, e.g. `b-rex openai/gpt-6.3-astra`.)
3. **Approve the plan.** The Coordinator inspects your repo and installed harnesses, proposes tasks and models, and waits for you to reply `go`.

---

Credits: [Rex](https://www.superlogical.com/rex) and [Rex icon](https://www.superlogical.com/rex-apple-touch-icon.png) by Superlogical.
