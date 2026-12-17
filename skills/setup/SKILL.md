---
name: setup
description: Creates or connects the user's memory vault, the folder of notes their agents share. Use only when the user asks to set up, connect or move it.
disable-model-invocation: true
---

# Set up the memory vault

The vault is a folder of Markdown notes in the user's own Git repo. One file, `~/.memory-vault/path`,
says where it is, for every tool on this machine.

Work through the five steps in order. Show each change before you make it, and ask only what the
step says to ask. The user may say no to any of it: go on with the rest. Running setup again is
safe: find what is already done and do only what is missing.

**The scripts** are in `../../scripts` from this skill's folder:

- In Bash, Git Bash included: `bash <scripts>/vault <command> <folder>`
- In PowerShell: `& "<scripts>/run.cmd" vault <command> <folder>`

Quote the folder; it may hold spaces. If a script prints nothing at all on Windows, Git for Windows
is missing: say so and stop. If `git --version` fails, ask the user to install Git, and stop.

## 1. Where

Read `~/.memory-vault/path`.

- It names a folder for which `vault inspect` says `vault`: tell the user this vault is already set
  up, and go to step 3. If the user asked to move or change it, carry on here instead.
- It names anything else: say the vault was not found there, and ask where it is now.
- There is no such file: offer `~/memory`, or take another folder. If the user already named one,
  use it without asking.

## 2. What is there

Run `vault inspect <folder>` and act on what it prints. A second line, `inside-repo <root>`, comes
before everything else.

| It prints | Do |
| --- | --- |
| `inside-repo <root>` | Explain that the notes would end up in that project's history. Ask for another folder, and inspect that one. |
| `empty` | Run `vault copy <folder>`. |
| `vault` | Copy nothing. This is a vault, perhaps cloned from the user's other machine. Use it. |
| `other` | List the folder's files and what would be added: `AGENTS.md`, `CLAUDE.md`, `index.md`, `.gitignore`, `Daily/`, `Wiki/`, `Plans/`, `Attachments/`. Nothing of theirs is changed. Run `vault copy <folder>` only after a yes. |
| `has-rules` | Explain that the folder has rules of its own, which the vault's would clash with. Ask for another folder, or let the user merge by hand. Copy nothing. |

## 3. Git

The vault is the user's own repo. If it already has a commit and a remote, go to step 4.

1. If the folder is not a repo, run `git init` in it.
2. If `git config user.name` or `git config user.email` is empty there, ask for both and set them
   with `git config --local`. Otherwise use what is configured.
3. Commit the files `vault copy` created, and only those:
   `git add -- <files>`, then `git commit -m "Start the memory vault" -- <files>`. If the folder held
   other files, say they are not committed and leave them to the user.
4. If there is no remote, offer a **private** GitHub repo, so that the notes have a copy and can
   reach another machine. If the user says no, the vault stays on this machine; they can run setup
   again later. After a yes:
   - If `gh auth status` succeeds, offer the name `memory`, then run
     `gh repo create <name> --private --source <vault> --remote origin --push`.
   - Otherwise ask the user to create an empty repo at https://github.com/new, with **Private**
     chosen and no README, and to give you its URL. Then run `git remote add origin <url>` and
     `git push -u origin HEAD`.
5. If there is already a remote, keep it. Ask whether it is private and whether to push to it. Push
   only after a yes to both.

If a push fails, show Git's message and carry on: the vault works without it. Signing in is between
the user and Git or `gh`. Never ask for, read or store a password or token, and never force a push.

## 4. Access

Let the tool you are running in write to the vault without asking each time. Show the exact change
and ask. Keep everything else in the settings file as it is. If it cannot be parsed, change nothing
and give the user the line to add. If the folder is already listed, there is nothing to do.

- **Claude Code:** add the vault's absolute path to `permissions.additionalDirectories` in
  `~/.claude/settings.json` (in `$CLAUDE_CONFIG_DIR` if that is set).
- **Codex:** add it to `writable_roots` under `[sandbox_workspace_write]` in `~/.codex/config.toml`
  (in `$CODEX_HOME` if that is set). This only counts in the `workspace-write` sandbox mode. In
  another mode, leave the mode alone and say that Codex will ask before it writes.
- **Cursor, or any other tool:** change nothing. Say that it may ask before it writes.

## 5. Finish

Run `vault save-path <folder>`. Then tell the user, in a few lines:

- where the vault is, whether it is committed, and whether it has a remote;
- anything they declined or that failed, and how to do it later;
- what to do next: start a new session, which will begin with the vault's rules. In Codex, start a
  session, run `/hooks` and trust the memory-vault hook first; without that the rules are not loaded;
- that the wrap skill writes down what a session decided (`/memory-vault:wrap` in Claude Code,
  `$memory-vault:wrap` in Codex), and that the rules in `AGENTS.md` are theirs to change.
