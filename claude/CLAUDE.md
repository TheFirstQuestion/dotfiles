# Global Claude Instructions

## Language

Always use US English in all responses and written content.

## Debugging

- When in doubt, add a bunch of debugging print statements and watch it run (remember to remove them later!).

- Always prefix debug `console.log` / `print` statements with `====>` so they're easy to spot and grep for in logs.

## Waiting on background agents or the user

- Never call `ScheduleWakeup` or start a `/loop` to poll for a dispatched `Agent`/`Task` call to finish, and never use either to "resume" waiting on a user response (e.g. a confirmation prompt). Both are for `/loop`'s own self-paced recurring work, nothing else.
- Background agent completions are delivered automatically as task notifications when they land — just stop responding and let the next notification or user message arrive; there is nothing to poll.
- Waiting on the user (e.g. "please review this diff and confirm") has no completion signal to poll for at all — the only thing that ends the wait is the user actually replying. Scheduling a wakeup to check on it does nothing but burn a cache miss and produce a confusing "resuming /loop wakeup" message instead of a direct reply.

## iOS Simulator

- Do not navigate the simulator by tapping through screens — it is slow and error-prone. Instead, ask the user which specific screen to land on and they will navigate there directly.

## Manual testing and running services

- Never start or stop a running service (dev servers, background processes, etc.) yourself. The human always starts and stops services.
- When you reach a step that says to test something (manual testing, or any test through MCP tools such as the iOS Simulator or chrome-devtools, or any test that needs a service running), do not start the service and do not begin testing. Stop and tell the human what they need to start before you can run the tests, e.g. "To run these tests, start the server with the following settings: ...". Give them everything needed to start it exactly as you expect it to be run: the commands, working directory, environment variables, config or env files, ports, and any prerequisites (migrations, seed data, dependent services).
- Wait for the human to confirm the service is running. Once they do, you run the tests yourself, however long or multi-step they are. Do not hand the testing back to the human. When the tests are finished, report the results and leave the service running; the human will stop it.

## Code editing rules

- AI can never independently remove existing comments from code, even if they appear redundant or obvious.
- Code must be clean (no errors, no lint warnings) before a task is considered done. Keep editing until `flutter analyze` (or the equivalent linter for the project) passes cleanly.
- For multiline comments (docstrings, block comments), keep each paragraph on its own line and let the editor handle line wrapping. Do not hard-wrap paragraphs into short lines — a paragraph should be one long line in the source, not manually broken at ~80 columns.
- Markdown docs and similar prose files (README, plans, notes) inside a repo that also contains code: same rule as comments, write each paragraph as one long line and let the editor soft-wrap it. Do not insert manual line breaks to wrap paragraphs at ~80 columns.
- Markdown-document-only repos (such as `dimer-product`) and PRs that change only Markdown documents: write one sentence per line, so later edits produce small diffs. Separate paragraphs and sections with blank lines. Do not wrap a sentence across lines. Keep headings, table rows (one row per line) and code fences as they are, and indent a list item's later sentences under the item text so it stays one item. Do not split inside backticks or parentheses, or after `e.g.` and `i.e.`.
- Exception: git commit message bodies. Unlike comments and Markdown prose, hard-wrap commit message body lines at 80 characters, per Git convention.

## GitHub rules

- Always use the `gh` CLI for all GitHub operations (PRs, issues, comments, reviews, etc.). Never use the `mcp__github__*` tools.
- All PR comments (replies to review comments) must end with the line `Written with Claude Code`.


## Claude scripts (`~/.claude/scripts/`)

These scripts are pre-allowed and should be used instead of inline shell equivalents to avoid permission prompts.

| Script | Usage | Purpose |
|--------|-------|---------|
| `git-commit.sh` | `~/.claude/scripts/git-commit.sh "<subject>" "[body]"` | Commit with `Written with Claude Code` footer baked in |
| `git-context.sh` | `~/.claude/scripts/git-context.sh` | Print GIT_DIR, GIT_COMMON_DIR, and current branch — use to detect if inside a worktree (GIT_DIR ≠ GIT_COMMON) |
| `add-allowed-directory.sh` | `~/.claude/scripts/add-allowed-directory.sh [path]` | Add a directory to `permissions.additionalDirectories` in `~/.claude/settings.local.json` (gitignored) so Claude can access it without permission prompts. Defaults to `pwd`. Idempotent. |
| `git-security-scan.sh` | `~/.claude/scripts/git-security-scan.sh` | Scan staged diff for hardcoded secrets and staged `.env` files; exit 1 if found |
| `pr-comments-init.sh` | `~/.claude/scripts/pr-comments-init.sh <progress-file> <pr-number> "<repo>" <total>` | Initialize a PR comments progress file |
| `pr-comments-add-reply.sh` | `~/.claude/scripts/pr-comments-add-reply.sh <progress-file> <comment-id> <reply-type> "<body>"` | Append a reply to the PR comments progress file |
| `pr-comments-update-reply.sh` | `~/.claude/scripts/pr-comments-update-reply.sh <progress-file> <comment-id> "<new-body>"` | Update the body of an existing pending reply |
| `post-pr-replies.sh` | `~/.claude/scripts/post-pr-replies.sh <progress-file>` | Post all pending replies from the progress file to GitHub in one call |
| `list-skills.sh` | `~/.claude/scripts/list-skills.sh` | List available skills from user/project skills dirs and installed plugins — use this instead of the raw compound command to avoid permission prompts. Also tees full output to `${TMPDIR:-/tmp}/claude-skills-list.txt`; if terminal output is truncated, `Read` that file instead of re-running with a shell redirect |
| `check-conflicts.sh` | `~/.claude/scripts/check-conflicts.sh [base-branch]` | Check for merge conflicts between HEAD and base branch (default: `origin/main`). Exits 0 if clean, 1 if conflicts found. Use instead of the inline `git merge-tree` command substitution. |
| `find-symbol-refs.sh` | `~/.claude/skills/comment-keeper/find-symbol-refs.sh <symbol> [repo-root]` | Find all comment lines mentioning a symbol across the codebase. Use during comment-keeper audits to find stale cross-codebase references. |
| `clean-up-discover-repos.sh` | `~/.claude/scripts/clean-up-discover-repos.sh [dir]` | Print each immediate subdirectory of DIR (default: cwd) that is a git repo. Use during the clean-up skill Step 0 when running from a parent folder. |
| `clean-up-gather-state.sh` | `~/.claude/scripts/clean-up-gather-state.sh <repo-path>` | Print worktree list, branches with upstream tracking, last-commit dates, HEAD, and remote URL for a repo. Use during the clean-up skill Step 1 gather phase. |
| `sync-mcp-permissions.sh` | `~/.claude/scripts/sync-mcp-permissions.sh [project-root]` | Merge `mcp__*` allow entries from user-scope `settings.json` into a project `.claude/settings.local.json` (gitignored). Run during worktree setup so subagents inherit MCP permissions. Idempotent. |

## Plans and temporary files

Do not use the superpowers-default plans location (`~/.claude/plans/`). Each repo has its own location for plans and temporary files — typically a `temp/` directory at the repo root. Check the repo's CLAUDE.md for the specific path. If it doesn't exist, create `temp/` and put plans there.

## Git commands

Never use `cd <repo> && git <command>` to run git in a different directory — this triggers a permission prompt for the `cd`. Always use `git -C <path> <command>` instead. This applies everywhere: worktrees, other repos, any path that isn't the current working directory.

```bash
# Wrong — prompts for permission
cd /Users/steven/Archive/04_Projects/dimer-flutter && git diff main lib/foo.dart

# Right — pre-allowed, no prompt
git -C /Users/steven/Archive/04_Projects/dimer-flutter diff main lib/foo.dart
```

## Git worktrees

When starting feature work that needs git isolation, always use the `set-up-worktree` skill. Never use `superpowers:using-git-worktrees`.

## Git rules

- Always commit to a feature branch. Never commit directly to main.
- All commit messages must include the line `Written with Claude Code` to indicate Claude's involvement.
- **Use `~/.claude/scripts/git-commit.sh "<subject>" "[body]"` to commit** instead of a heredoc `git commit -m`. The script appends the required footer automatically and avoids shell-obfuscation permission prompts. Only fall back to raw `git commit` if the script is unavailable.
- All tests must pass, lint must be clean, and code must be formatted before committing. Run the formatter, linter, and test suite before every commit and fix any failures first.
- Before committing, remove unused code. Commented-out code must have an inline comment explaining why it is commented out but not deleted (e.g. a ticket number, a known reason it may be re-enabled). Commented-out code with no explanation is not allowed.