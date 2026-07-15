---
name: setup
description: One-time interactive setup for memsync — creates or connects the user's private memory repo, symlinks the auto-memory directory into it, and writes the sync config the hooks read. Use when the user asks to set up, configure, or repair memory sync.
---

# memsync setup

Walk the user through connecting this machine's Claude Code auto-memory to
their own private git repo. Ask before every irreversible step.

## Steps

1. **Find the memory directory for the current project.**
   The auto-memory lives at `~/.claude/projects/<project-slug>/memory/`, where
   `<project-slug>` is derived from the project's absolute path. Confirm it
   exists; if the directory is already a symlink, setup was done before — offer
   repair/status instead.

2. **Ask which repo to use.**
   - Existing repo: ask for the clone URL and local path, then clone it.
   - New repo: create a **private** repo with `gh repo create <name> --private`
     (confirm the name with the user first) and clone it. Never create a public
     repo for memory content.

3. **Choose a workspace subdirectory** inside the repo (e.g. `KB/` for a
   workspace at `~/KB`). One repo can hold several workspaces, one directory
   each.

4. **Move the memory files into the repo, then symlink back:**
   - `mv <memory-dir> <memory-dir>.local-backup` (keep the backup until the
     user confirms everything works)
   - macOS/Linux: `ln -s <repo>/<workspace> <memory-dir>`
   - Windows: `New-Item -ItemType Junction -Path <memory-dir> -Target <repo>\<workspace>`
   - Copy the backup's contents into the repo directory if the repo side is
     empty (first machine); on a second machine the repo already has content —
     do NOT copy, just symlink.

5. **Seed the local-only convention** (first machine only):
   - `.gitignore` at repo root with a single rule: `*.local.md`
   - Explain to the user: any memory that must stay on this machine (e.g.
     work-confidential notes) should be named `<topic>.local.md` and indexed in
     `MEMORY.local.md` instead of `MEMORY.md`.

6. **Write the hook config** so the sync hooks activate:
   - Config dir: `$CLAUDE_PLUGIN_DATA` if set, else `~/.claude/memsync/`
   - File `config` containing one line: `REPO_DIR=<absolute-repo-path>`

7. **Commit and push** the initial state, then verify:
   - `git -C <repo> log --oneline` shows the snapshot
   - the symlink resolves (`readlink` / `Get-Item`)
   - remind the user the pull/push hooks take effect from the next session.

## Safety rules

- Never push without showing the user which files are going to the remote.
- If the memory content looks like it contains employer/confidential material,
  point out the `*.local.md` convention BEFORE the first push and let the user
  decide what stays local.
- Never delete the `.local-backup` directory yourself; tell the user it exists
  and let them remove it after a few days of verified syncing.
