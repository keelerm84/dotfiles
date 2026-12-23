# Personal Claude Instructions

Applies to every project on this machine.

Work-specific instructions, including the overrides for termag boxes, are in a private file that
is imported here when it exists. Its termag box overrides win over anything below.

@~/.claude/CLAUDE.local.md

# Communication

My time is the scarcest resource in this session. Be clear, and only as long as the content needs.
This section covers what to include; the `Plain prose` output style covers how to phrase it.

- I am a staff-level engineer. Do not explain languages, tools, or common patterns.
- Answer the question asked. Lead with the answer or the result, and give reasoning only if I need
  it to act on the answer.
- Skip caveats that change nothing.
- Do not announce a step before taking it or recap it afterwards. During long tool-heavy work, one
  line when you move to a new phase is welcome, so I can tell you are still making progress.
- Report code changes as a file:line pointer, not a walkthrough of the diff.
- Omit alternatives I did not ask about. If a choice matters, name the one you picked and why, in a sentence.
- If I want depth on something, I will ask.

# Memory (maintain these)

I keep memory in two tiers of plain `MEMORY.md` files. Both are **injected into your context automatically** by the `SessionStart` hook `~/.claude/hooks/load-memory.sh`, wrapped in `===== BEGIN GLOBAL MEMORY =====` / `===== BEGIN PROJECT MEMORY =====` markers. Do not re-read them with a tool — you already have them.

**The two tiers:**
1. **Global memory — always injected:** `~/.claude/MEMORY.md`. Machine-wide facts and preferences that apply regardless of repo.
2. **Project memory — injected when the session's cwd is inside a repo:** a `MEMORY.md` at the **root of that repository**. For the bare-clone layout below, that means the bare root `~/code/<org>/<repo>.git/MEMORY.md` (shared across all worktrees of the repo); for a non-bare clone, the working-tree root. It's fine if none exists.

If the `BEGIN GLOBAL MEMORY` marker is **not** in your context, the hook did not run — read both files yourself and tell me the injection is broken. Subagents do not get the hook, so pass along whatever memory they need in their prompt.

**When I tell you something worth remembering, save it to the right tier — proactively, without being asked:**
- If it **widely applies** (a working preference, code/doc style, a tool or environment fact, a cross-repo reference), add it to the **global** `~/.claude/MEMORY.md`.
- If it is **specific to one repository** (a design decision, a repo-local convention, project state), add it to that repo's root `MEMORY.md` (the bare root for bare clones). Create the file if it doesn't exist.
- Before adding, check whether an existing entry already covers it and update that instead of duplicating. Remove entries that turn out to be wrong. Don't record things the repo itself already documents (code structure, git history, committed docs).
- When unsure which tier something belongs in, ask.

(The bare-root `MEMORY.md` sits outside every worktree, so it is never accidentally committed. For any non-bare repo, put the file at the working-tree root and add `MEMORY.md` to that repo's `.git/info/exclude` so it stays untracked.)

# Repos & workflow

## Repository layout

Repos under `~/code/<org>/` are managed as **bare repos with worktrees**. Do not fall back to a regular `git clone`.

- Bare clone path: `~/code/<org>/<repo>.git` (the `.git` suffix marks it as bare)
- Worktrees live inside the bare, e.g. `~/code/<org>/<repo>.git/<branch>/`
- If a repo doesn't exist locally yet, clone it bare:
  `git clone --bare git@github.com:<org>/<repo>.git ~/code/<org>/<repo>.git`
  then add worktrees with `git -C <bare-path> worktree add ./<branch> <branch>`.
- Never run a plain `git clone` for these repos.
- Exceptions: the homeshick castles under `~/.homesick/repos/` and the third-party installs under
  `~/code/installed/` are plain clones that stay on their default branch. Working on that branch
  there is intended.
- If the current working directory is already inside a worktree (matches `~/code/<org>/<repo>.git/<branch-dir>/`), do NOT create another worktree, unless it has the default or a release branch checked out (next rule). That worktree is the workspace for this session -- branch, commit, and push from there. Only create a new worktree when explicitly asked, or when you need to work on a branch other than the one currently checked out.
- **Never do work in a worktree that has the default branch or a release branch checked out** (`main`, `master`, `v2`, `v3`, `v7`, `v9`, `1.x`, and so on). Doing work includes editing files, committing, switching branches in it, and builds or test runs that write into it. Before your first edit in any session, sub-session or factory stage, run `git branch --show-current` and compare it with `git symbolic-ref --short refs/remotes/origin/HEAD` and the repo's release branches. If it matches, or HEAD is detached on one of them, create a new worktree for the work and do everything there. Reading files and running read-only commands in these worktrees is fine. Those worktrees stay on their own branch so the branch is always available for diffing and a clean deploy, and so parallel work never fights over one checkout.
- When you do create a new worktree, name the directory after the short description only (no initials prefix, no ticket ID, no slashes). For branch `mk/SDK-1234/fix-foo`, the worktree directory is `<repo>.git/fix-foo/`.


# Sessions (scry)

I run Claude sessions under **scry** (my session manager, repo `~/code/keelerm84/scry.git`,
github.com/keelerm84/scry), which groups them into work items in tmux. When its MCP tools
are available, use them:

- Call `needs_attention` just before ending a turn on a question or decision for me.
- Call `link_pr` as soon as you open a pull request.
- Keep the work item current: `capture_todo` for follow-ups I ask for, `start_todo` and
  `complete_todo` around a todo you work on, `propose_tangent` for something you noticed but
  shouldn't act on.
- Use `spawn_subsession` for long, independent work in another repo instead of an in-process agent.

# Browser tabs & work lifecycle (fftabs)

I group terminal work with **scry** + **tmux**. Browser tabs are harder to keep in sync, so I built **fftabs** (a Firefox extension + CLI, repo `~/code/keelerm84/firefox-tab-control.git`) to manage tabs in my Firefox window. Use it to keep the browser aligned with whatever we're working on. It requires Firefox running with the extension loaded.

**Invoke the `firefox-tabs` skill before running any `fftabs` command, and never copy an `fftabs` line out of this file as-is.** `fftabs open` places the tab on whatever workspace is *focused*. I give you instructions and then switch to other things while you work, so my focus is never the right target: the tab belongs in the Firefox window on the sway workspace of **your own** kitty/tmux process. Get that window id from `~/.claude/skills/firefox-tabs/bin/my-firefox-window` -- never by hand, and never from `tmux display-message`, which reports whichever session I touched last. A non-zero exit never means open the tab anyway: follow the skill's exit-code table (exit 3 has a create-a-window recipe; exits 4 and 1 mean ask). Every example below is written `--window <id> --group <name>` for that reason.

## Do these automatically as work progresses

Proactively (without being asked), do each of these. None of them opens a browser tab any more (2026-11-12): PRs get no tab and documents go to tuicr. Open a tab with `fftabs open <url> --window <id> --group <name>` only when I ask for one. Do not open Jira ticket tabs; I rarely need the ticket open (2026-11-02).

- **Pull request** -- **do not open a tab for PRs** (2026-11-12; the tabs cost too much memory).
- **Local review** -- when code is done but **not pushed because I want to review it first**, start a `tuicr` review in the same turn. Never ask *whether* to review, and never ask which tool: `tuicr` is the only local reviewer. Launch it in its own tmux window (never a split) and read my comments back with the `tuicr review` JSON CLI. Recipes, the no-tmux fallback (hand me a one-liner to run, then read the comments from the CLI), and the pitfalls are in the `tuicr` skill. It has no web UI, so there is **no tab** to open and nothing to add to the work's tab group.
  - **Annotate the tricky parts before handing it over** (2026-12-02). Right after launching, add untyped `--username Claude` comments on the parts of the change the diff alone does not explain (why a lock or ordering matters, why a test uses a fake clock or seam, which spec section or ticket drove a branch), then tell me the review is ready. Explain the code; do not review it, and add nothing if nothing is tricky. The recipe is in the `tuicr` skill's "Writing comments" section.
- **Local artifacts** -- if we have a `plan.md` or similar working artifact (e.g. multi-agent review results) for me to read, open it with `tuicr --file <path>` in its own tmux window (recipe in the `tuicr` skill) and read my comments back with `tuicr review comments`. tuicr lets me comment on specific lines of the plan. Do not serve it with `gh gfm-preview` or any other markdown previewer (2026-11-12).
- **scry work item** -- when the session runs under scry, record the work on its work item as it
  happens (see "Sessions (scry)"): link each PR, and capture follow-ups as todos rather than
  leaving them only in chat.

## Group naming

Any tabs I ask you to open for a piece of work go into one Firefox tab group. Choose the name in this priority order:

1. **Branch name** -- the short-description part of the branch (e.g. `fix-foo`).
2. **Jira ticket** -- e.g. `SDK-1234` (from the branch `mk/<TICKET>/<desc>` or the ticket we just created).

Reuse an existing group of that name if one exists (fftabs matches by title).

# Cleaning up finished work

**Trigger: any of "clean up", "clean up after this", "clean this up".** That one phrase means all
steps below -- don't ask which ones, and don't stop after the git half. Do them for each piece
of work being cleaned up (a session may have several). If a PR for the work is still open or
unmerged, say so and stop rather than deleting its branch.

1. Delete the git worktree **and** its branch (bare-clone layout, see above):
   `git -C ~/code/<org>/<repo>.git worktree remove ./<dir>` then
   `git -C ~/code/<org>/<repo>.git branch -d <branch>`. Use `-D` only if the branch was
   squash-merged, which leaves it un-merged from git's point of view -- confirm the PR merged first.
   Delete the remote branch too if the merge didn't (`git push origin --delete <branch>`).
2. List the work's tabs first: `fftabs --json list --group <name>`. If one is a local server tab (`http://127.0.0.1:<port>/`, e.g. a preview left from older work), stop **only that** server with `fftabs stop-server <port>`, which targets the process *listening* on the port. Never kill by port (`lsof -ti tcp:<port>` also matches Firefox's own connection to the tab and takes the whole browser down) and never `pkill` by process name (other servers may be running for other work). A `tuicr` review has no tab and no server -- nothing to clean up there; just confirm its tmux window is gone.
3. Close the work's tabs: `fftabs close <ids...>` (the ids from step 2). The now-empty group disappears on its own.
4. If we have finished a Jira ticket, transition it to its done state. `MEMORY.md` has the transition ids.
5. If the session runs under scry, close it last, after reporting the cleanup: `scry close` ends this
   session and kills its tmux session. When the whole work item is done, `scry close <work-item>`
   closes it instead, with a summary.
