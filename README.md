# memory-vault

[![test](https://github.com/jzhao1997/memory-vault/actions/workflows/test.yml/badge.svg)](https://github.com/jzhao1997/memory-vault/actions/workflows/test.yml)

A memory for your coding agents: a folder of Markdown notes, in your own private Git repo, that
Claude Code and Codex both read and write. Cursor support is experimental.

## The problem

An agent starts every session knowing nothing about the last one. You explain again why things are
built the way they are, it proposes again what you rejected on Tuesday, and what it learned in one
project never reaches the next.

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

Say you are building a recipe app. On Tuesday you and the agent decide how a recipe is shown, and you
end the session with "wrap up". The agent writes the day's note, `Daily/2026-03-10.md`, and adds this
to the index:

> - [[2026-03-10]] — **A recipe is shown one step at a time, not as one long page.** People lost their
>   place while cooking. **Next:** build the step screen. Undecided: whether to add a timer.

On Wednesday, in a new session, perhaps in another tool:

> **You:** where were we?
>
> **Agent:** You chose to show a recipe one step at a time, because people lost their place on a long
> page. Next is the step screen. You still have to decide whether to add a timer.

## Get started

Copy this to your agent, and it will guide you through the rest:

```
Install memory-vault for me and set up my vault. Follow the instructions at
https://raw.githubusercontent.com/jzhao1997/memory-vault/main/docs/install.md
```

It asks where your notes should go and whether you want a private GitHub repo for them.

You can also [install it by hand](docs/install.md).

## Updating

In a terminal, for Claude Code:

```
claude plugin marketplace update memory-vault
claude plugin update memory-vault@memory-vault
```

For Codex:

```
codex plugin marketplace upgrade memory-vault
```

An update changes the plugin, never your notes or your rules.

## Using it

Work as usual. When a topic is in the index, the agent reads its page before it answers. The rest you
ask for:

- **"Wrap up"**, at the end of a session that decided something.
- **"Audit this page"**, when the code has moved on.
- **"Write down how our deploys work"**, when you have explained something twice. It becomes a wiki
  page.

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

## Your notes are yours

- The vault is a folder on your machine. This plugin sends it nowhere, except to the Git remote you
  chose, with your own Git or `gh` sign-in. It never asks for a password or token.
- Your agent reads the notes, so what it reads goes to the company that runs its model, like
  anything else in a session.
- Keep the repo private. Notes about your work say more than you would think.
- Don't put passwords or keys in notes.

## Changing the rules

`AGENTS.md` in your vault is your copy, and updating the plugin never touches it. Change it as you
like, but keep it under 8000 bytes. A longer one does not fit in what a hook may print, so the plugin
can then only ask the agent to read it.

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

## Contributing

`bash tests/run.sh` runs the tests. They need only Bash and Git.

[MIT](LICENSE)
