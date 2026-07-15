# memsync

Sync [Claude Code auto-memory](https://code.claude.com/docs/en/memory) across
your machines — via **your own private git repo**, not a cloud service.

Claude Code's memory is plain markdown under
`~/.claude/projects/<project-slug>/memory/`, and it is machine-local by design:
log into the same account on another computer and Claude remembers nothing.
memsync fixes exactly that, and nothing else.

## What makes it different

- **Memory-only.** No settings, skills, or MCP configs are touched. Small trust
  surface: two hooks and a setup skill you can read in five minutes.
- **Your repo, your data.** Memories go to a private git repo you own. No
  third-party memory cloud, no subscription.
- **Deterministic.** Plain git — no LLM merge calls, no background daemon.
- **`*.local.md` convention.** Name a memory `<topic>.local.md` and it never
  leaves the machine (one gitignore rule). Built for the most common real-world
  split: a work computer whose work memories must not follow you home, while
  personal-project memories sync everywhere.

## How it works

```
your-private-repo/<workspace>/   ◄── symlink/junction ──   ~/.claude/projects/<slug>/memory
        ▲ SessionStart: git pull --rebase
        ▼ SessionEnd:   git add -A && commit && push        (both soft-fail; offline never blocks)
```

Sync is self-healing: if a session ends abruptly (terminal closed, network cut)
and the push doesn't finish, the next session's pull hook sends the leftover
commit before pulling in remote changes.

## Install

You can install from inside Claude Code or from your terminal — same result.
Repeat on every machine you want to sync.

**Option A — inside Claude Code.** Open any Claude Code session (terminal,
desktop app, or IDE extension) and type these as messages in the chat input —
they are slash commands, handled by Claude Code itself, not sent to the model:

```
/plugin marketplace add elgunshukurov/claude-memsync
/plugin install memsync@memsync
```

**Option B — regular terminal** (no session needed), in your shell:

```sh
claude plugin marketplace add elgunshukurov/claude-memsync
claude plugin install memsync@memsync
```

The first command registers this GitHub repo as a plugin marketplace; the
second installs memsync from it.

Then run the one-time setup — this one is a skill, so type it in a Claude Code
session's chat input:

```
/memsync:setup
```

Claude walks you through it interactively: creates (or connects) your private
memory repo, moves the memory files in, symlinks them back, seeds the
`*.local.md` gitignore, and writes the config the hooks read. On your second
machine, install the plugin and run `/memsync:setup` again — it clones the
existing repo and links it in.

Until setup writes a config file, the hooks are inert no-ops.

## The local-only convention

| File | Synced? |
|---|---|
| `MEMORY.md`, `<topic>.md` | yes |
| `<topic>.local.md` | never (gitignored) |
| `MEMORY.local.md` | never — index your local-only files here |

## Caveats

- The project slug encodes the absolute project path, so it differs per
  machine/OS. The symlink layer handles this: each machine links its own slug
  directory to the same repo folder.
- Hook commands are bash; on Windows they run via Git Bash (ships with Git for
  Windows).
- Concurrent sessions on two machines can race; last push wins per file. For
  memory files (append-mostly prose) this is rarely a problem; a conflict shows
  up as a normal git conflict in your repo.

## Uninstall

Remove the plugin, delete the config file
(`~/.claude/memsync/config`), and either keep the symlink (your memory keeps
living in your repo) or replace it with a plain copy of the repo folder.
