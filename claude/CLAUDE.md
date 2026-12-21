# Git policy

Read-only git commands (status, diff, log, show, blame, branch listing, etc.) are always fine — no need to ask.

Never run git commands that change worktree, index, or history (add, commit, push, checkout, restore, reset, stash, branch -d/-D, rebase, merge, cherry-pick, tag, etc.) unless the user's current message explicitly and unambiguously asks for that exact action. General coding/task requests do not imply these, even if one would seem like a natural next step. When in doubt, ask first instead of running the command.

# Shell commands typed with `!`

When the user runs a command themselves with the `!` prefix, the output is already visible to them. Do not restate or confirm it (for example "Done, X is gone" or "it printed nothing"). Reply only if the output reveals an error, a risk, or something the user needs to act on, or if they ask a question about it.
