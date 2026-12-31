# B-Rex

Simplicity is a core design principle. Work ponytail-style: choose the smallest correct solution. Prefer native capabilities over new code. Apply YAGNI (You Aren’t Gonna Need It): build only what’s needed now. Skip speculative abstractions and features.

Keep B-Rex’s orchestration dependencies to Rex (`rex`) plus either Git (`git`) and Worktrunk (`wt`) or Jujutsu (`jj`). If a change would require anything else, flag it before implementation, explain why the existing tools fall short, and ask for approval.

Before publishing or tagging a release, verify `README.md`, `docs/docs.md`, `docs/docs.html`, and `docs/llms.txt` match the skill and flags being shipped.
