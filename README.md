# memory-vault

[![test](https://github.com/jzhao1997/memory-vault/actions/workflows/test.yml/badge.svg)](https://github.com/jzhao1997/memory-vault/actions/workflows/test.yml)

A memory for your coding agents: a folder of Markdown notes, in your own private Git repo, that
Claude Code and Codex both read and write. Cursor support is experimental.

## The problem

An agent starts every session knowing nothing about the last one. You explain again why the cart
is in Postgres, it proposes again what you rejected on Tuesday, and what it learned in one project
never reaches the next.

Project files such as `CLAUDE.md` help with how to build and test. They are the wrong place for why
things are as they are, where you stopped yesterday, and what you learned somewhere else.

## The idea

Keep that in one folder of notes, with a short index and a few strict rules. A hook puts the rules
in front of the agent at the start of every session. The rules send it to the index, and the index
sends it to the one page it needs.

![Your vault is one folder of notes in your own private Git repo. A new session reads AGENTS.md, the rules, loaded by a hook; then index.md; then only the page it needs from Daily, Wiki or Plans. Three skills write to the vault: setup, wrap and audit.](assets/overview.svg)

You work with it through three skills. Ask in plain words; none of them starts on its own.

| Skill | Say | What it does |
| --- | --- | --- |
| **setup** | "set up my memory vault" | Creates the vault, or connects one you already have. |
| **wrap** | "wrap up" | Writes today's note, updates the index, and commits. |
| **audit** | "audit this page", "audit all the pages" | Checks wiki pages against the code and fixes them. It asks you only where the code may be what is wrong. |

There is no database, no embeddings and no server. You can read, edit and delete everything in it.

## What it looks like

Say you are building `web-shop`. On Tuesday you and the agent settle where the cart lives, and you
end the session with the wrap skill. It writes `Daily/2026-03-10.md`, commits it, and adds this to
the index:

> - [[2026-03-10]] — **The cart moved to Postgres.** Redis had no persistence, and a lost cart is a
>   lost sale. **Next:** write the migration; whether old carts expire is undecided.

On Wednesday, in a new session, perhaps in another tool:

> **You:** where were we?
>
> **Agent:** You moved the web-shop's cart from Redis to Postgres, because a lost cart is a lost
> sale. The migration is next, and you have not decided whether old carts expire.

## Install

You need [Git](https://git-scm.com). On Windows that is
[Git for Windows](https://git-scm.com/download/win), because the plugin's scripts run in the Bash it
brings. Two things are optional: [Obsidian](https://obsidian.md), a pleasant way to read the vault
(choose "Open folder as vault"; the links and the tables of pages and plans work there), and [`gh`](https://cli.github.com), with which setup can create your GitHub repo for you.

### Claude Code

In a terminal:

```
claude plugin marketplace add jzhao1997/memory-vault
claude plugin install memory-vault@memory-vault
```

Start a session and say "set up my memory vault", or type `/memory-vault:setup`.

### Codex

In a terminal:

```
codex plugin marketplace add jzhao1997/memory-vault
codex plugin add memory-vault@memory-vault
```

Start a session, type `/hooks`, and review and trust the memory-vault hook. Codex does not run a
plugin's hook before that, so without this step the rules are never loaded. Then type
`$memory-vault:setup`.

### Cursor (experimental)

Nobody has run this in Cursor yet. It is written from Cursor's documentation. If you try it, please
open an issue and say what happened.

```
git clone https://github.com/jzhao1997/memory-vault "$HOME/.cursor/plugins/local/memory-vault"
```

That is `~/.cursor/plugins/local/memory-vault`, where Cursor looks for local plugins. Restart Cursor,
type `/` in the chat and choose the memory-vault setup skill.

## Set up

Setup is a short conversation. It shows every change before it makes it:

1. **Where the vault goes.** `~/memory` (on Windows `C:\Users\<you>\memory`), unless you name
   another folder.
2. **What goes in.** It copies the starting files from [`template/`](template). It never overwrites
   a file of yours, and it refuses a folder that has an `AGENTS.md` or `CLAUDE.md` of its own.
3. **Git.** It makes the folder a repo, unless it is one, with a first commit under your own Git
   name. If you like, it then pushes to a *private* GitHub repo. With `gh` signed in it creates the
   repo; without, it tells you how to make one in the browser. It remembers your answer: nothing is
   ever pushed to a remote you did not agree to.
4. **Access.** It offers to add the vault to the folders the tool may write to, in
   `~/.claude/settings.json` or `~/.codex/config.toml`. The tool may still ask before it runs Git.

Then start a new session. It begins with the vault's rules.

- **A second tool:** install the plugin there and run setup again. It finds the same vault, because
  the vault's path is in `~/.memory-vault/path`, which belongs to no tool.
- **A second machine:** clone your vault repo, install the plugin, run setup and give it that folder.
  From then on, run `git pull` in the vault when you change machines. The plugin pushes but never
  pulls: if both machines have new commits, the push fails, the agent tells you, and you merge.

## Using it

- **Work as usual.** When a topic is in the index, the agent reads its page before it answers.
- **End a session that decided something by saying "wrap up"**, or type `/memory-vault:wrap` in
  Claude Code, `$memory-vault:wrap` in Codex. It writes the daily note, updates the
  index, commits every vault file the session changed, and pushes if you agreed to that in setup. If
  nothing was decided, it writes nothing. The agent does not start it unasked.
- **Ask for an audit** when the code has moved on: "audit this page", or "audit all the pages". The
  agent checks the pages against the code, fixes them and commits. It asks you only where the code may
  be what is wrong. A full audit reads a lot of code; if it stops, the next one goes on from there.
- **Ask for a wiki page** when you have explained something twice: "write down how our deploys work".
- **Ask for a plan** when work will span sessions. It goes in `Plans/`, and nothing in it is started
  until you approve it.

In the first week the index is nearly empty, and the recent sessions do most of the work. The wiki
pages become useful as they grow, one explanation at a time.

## What is in the vault

| Path | Holds |
| --- | --- |
| `AGENTS.md` | The rules: what goes where, what to read when. `CLAUDE.md` only imports it. |
| `index.md` | Which page covers which topic, the open plans, the last few sessions. |
| `Daily/` | One note per day: what was decided, why, and what was rejected. |
| `Wiki/` | How things work now, one topic per page. A project's pages are in a folder of its own. |
| `Plans/` | Work that spans sessions, each plan with a status. Finished ones move to `Plans/archive/`. |
| `Attachments/` | Files that are not Markdown. |

## Why it is built this way

- **One index, read first.** Agents do badly with "look through my notes" and well with "this page
  covers that topic". The index is short, so every session can afford it.
- **Wiki pages say only what is true now.** A page that also tells its own history makes the reader
  work out which half still holds. When something changes, the old text is replaced.
- **History has its own place.** Why you decided something is in the daily note of that day, and
  every earlier version of a page is in Git.
- **A plan has exactly one status:** `proposed`, `approved`, `in-progress`, `implemented` or
  `rejected`. Only you approve, so an agent never starts building from an idea.
- **A hook loads the rules.** A line that asks the agent to read them first can be skipped. With the
  hook they are already there, and the agent only has to follow them.
- **You decide when to write.** A log of everything is as hard to use as no log. Wrap keeps the
  decisions and the reasons.

## Your notes are yours

- The vault is a folder on your machine. This plugin sends it nowhere, except to the Git remote you
  chose, with your own Git or `gh` sign-in. It never asks for a password or token.
- Your agent reads the notes, so what it reads goes to the company that runs its model, like
  anything else in a session.
- Keep the repo private. Notes about your work say more than you would think.
- Don't put passwords or keys in notes.

## Changing the rules

`AGENTS.md` in your vault is your copy. Change it as you like, but keep it under 8000 bytes. A longer
one does not fit in what a hook may print, so the plugin can then only ask the agent to read it.

Updating the plugin never touches your vault:

```
claude plugin marketplace update memory-vault
claude plugin update memory-vault@memory-vault
codex plugin marketplace upgrade memory-vault
```

To see what a newer version of the template changed, compare the two, with your vault's path in
place of `~/memory`:

```
git clone https://github.com/jzhao1997/memory-vault
git diff --no-index "$HOME/memory/AGENTS.md" memory-vault/template/AGENTS.md
```

## Without the plugin

The approach needs no plugin:

1. Copy [`template/`](template) to a folder, rename `gitignore` to `.gitignore`, and run `git init`.
2. In your tool's global instructions (`~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`), write: "At the
   start of every session, read `<your vault>/AGENTS.md` and follow it."
3. At the end of a session, ask for what [the wrap skill](skills/wrap/SKILL.md) describes.

What you lose is the hook: the agent may now and then skip step 2.

## Moving and uninstalling

To move the vault, move the folder, then run setup and give it the new place.

To uninstall, run `claude plugin uninstall memory-vault@memory-vault` or
`codex plugin remove memory-vault@memory-vault`, and delete the folder `~/.memory-vault`, which holds
only the vault's path. If you let setup change a settings file, take the vault's folder out of it.
Your vault stays as it is.

## Contributing

`bash tests/run.sh` runs the tests. They need only Bash and Git.

[MIT](LICENSE)
