# Installing, updating and moving

The easy way is the prompt in the [README](../README.md#get-started), which has your agent do this for
you. To do it by hand, start at [What you need](#what-you-need).

## If you are the agent

The user asked you to install memory-vault and set up their vault. Guide them through it:

1. Run `git --version`. If it fails, ask the user to install Git (on Windows, Git for Windows), and
   stop until they have.
2. Tell the user which commands you will run, then run the terminal commands under the heading
   below for the tool you are running in: Claude Code, Codex or Cursor. If the plugin is already
   installed, go on. In another tool, follow [Without the plugin](#without-the-plugin) and skip the rest.
3. Find the folder the plugin was installed in. Claude Code: `installPath` in
   `claude plugin list --json`. Codex: `codex plugin add` prints it as the installed plugin root.
   Cursor: the folder you cloned into.
4. Read `skills/setup/SKILL.md` in that folder and follow it now. The skill may not be loaded in this
   session, so read the file instead of calling the skill. It asks the user what it needs to know.
5. Tell the user to start a new session, which will begin with the vault's rules. In Codex, they must
   first type `/hooks` in that session and trust the memory-vault hook. Only they can do that, and
   without it the rules are never loaded.

## What you need

- [Git](https://git-scm.com). On Windows, [Git for Windows](https://git-scm.com/download/win): the
  plugin's scripts run in the Bash it brings.
- Optional: [`gh`](https://cli.github.com), signed in. With it, setup can create your private GitHub
  repo for you.
- Optional: [Obsidian](https://obsidian.md), a pleasant way to read the vault. Choose "Open folder as
  vault".

## Claude Code

In a terminal:

```
claude plugin marketplace add jzhao1997/memory-vault
claude plugin install memory-vault@memory-vault
```

Start a session and say "help me set up my memory vault", or type `/memory-vault:setup`.

## Codex

In a terminal:

```
codex plugin marketplace add jzhao1997/memory-vault
codex plugin add memory-vault@memory-vault
```

Start a session, type `/hooks`, and review and trust the memory-vault hook. Codex does not run a
plugin's hook before that, so without this step the rules are never loaded. Then say "help me set up
my memory vault", or type `$memory-vault:setup`.

## Cursor (experimental)

Nobody has run this in Cursor yet. It is written from Cursor's documentation. If you try it, please
open an issue and say what happened.

```
git clone https://github.com/jzhao1997/memory-vault "$HOME/.cursor/plugins/local/memory-vault"
```

That is `~/.cursor/plugins/local/memory-vault`, where Cursor looks for local plugins. Restart Cursor,
type `/` in the chat and choose the memory-vault setup skill.

## A second tool

Install the plugin there and run setup again. It finds the same vault, because the vault's path is in
`~/.memory-vault/path`, which belongs to no tool.

## A second machine

Clone your vault repo, install the plugin, run setup and give it that folder. From then on, run
`git pull` in the vault when you change machines. The plugin pushes but never pulls: if both machines
have new commits, the push fails, the agent tells you, and you merge.

## Updating

```
claude plugin marketplace update memory-vault
claude plugin update memory-vault@memory-vault
codex plugin marketplace upgrade memory-vault
```

Updating the plugin never touches your vault, so your `AGENTS.md` stays as it is. To see what a newer
version of the template changed, compare the two, with your vault's path in place of `~/memory`:

```
git clone https://github.com/jzhao1997/memory-vault
git diff --no-index "$HOME/memory/AGENTS.md" memory-vault/template/AGENTS.md
```

## Moving the vault

Move the folder, then run setup and give it the new place.

## Uninstalling

Run `claude plugin uninstall memory-vault@memory-vault` or
`codex plugin remove memory-vault@memory-vault`, and delete the folder `~/.memory-vault`, which holds
only the vault's path. If you let setup change a settings file, take the vault's folder out of it.
Your vault stays as it is.

## Without the plugin

The approach needs no plugin:

1. Copy [`template/`](../template) to a folder, rename `gitignore` to `.gitignore`, and run `git init`.
2. In your tool's global instructions (`~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`), write: "At the
   start of every session, read `<your vault>/AGENTS.md` and follow it."
3. At the end of a session, ask for what [the wrap skill](../skills/wrap/SKILL.md) describes.

What you lose is the hook: the agent may now and then skip step 2.
