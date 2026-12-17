---
name: audit
description: Use when the user asks to audit, check, refresh or clean up the wiki pages of their memory vault against the code, in any words ("audit this page", "audit all the pages", "is the wiki still right?"). Never start it on your own.
---

# Audit wiki pages against the code

Make the pages true again: fix what the code disproves, remove what describes nothing any more, and
tell the user only what they must decide. Fix pages without asking about each one.

`~/.memory-vault/path` holds the vault's path, unless the user names another vault. If this session
has not read the vault's `AGENTS.md`, read it now: it has the rules for every note, and where it
differs from this page, it wins.

## 1. Choose the pages

- **What the user named:** a page, a topic, a project's folder, or all of `Wiki/`. With nothing
  named, take the current project's pages.
- **Where the code is:** the current repo, or the one the page names. If a project's code is not on
  this machine, skip its pages and say so. A page about no project's code has nothing to be checked
  against: skip it.
- **What is already done:** a page's `audited:` date is when it was last checked in full. Skip the
  page if no commit since then touched the code it describes.
- Never change `Daily/` or `Plans/`. They record what was true then.

Say in one line how many pages you will check, then start. If the work stops early, the `audited:`
dates let the next audit go on from there.

## 2. Check each page

If you can start other agents, give each one page, or one part of a page over ~30 KB, four at a time.
They only read and report, with the page's line and the code's line for each error; check their
findings in the code before you edit.

Go claim by claim: names, defaults, order of steps, conditions, who calls what. Read the code that
does it. A name that still exists proves nothing about what it does. Look also for the page
contradicting itself or another page.

Then decide by what you found:

| You found | Do |
| --- | --- |
| The code does something else, and nothing says it should not | Replace the text with what the code does. |
| The code breaks a rule or decision whose reason is written down: on the page, in a daily note or plan, in the code's own comments | **Leave the text as it is.** It may be the code that is wrong. Put it in the report. |
| What a whole page describes is gone, and the project's Git history shows it was removed | Keep any reason or lesson that still applies by moving it to the page it belongs to. Then delete the page with `git rm`, its row in `index.md`, and the links to it. |
| It is gone, and Git does not show why | Leave it. Put it in the report. |
| A value copied from the code, such as a default, went stale | Correct it, or name where the value lives if the reader does not need the number. |
| A reason, a rejected alternative, or a fact about something outside the project | Leave it. This code cannot disprove it. |

Set `audited:` to today on every page you checked in full, unless the report asks the user something
about it: that page must come up again in the next audit. Change `updated:` only if the content changed.

## 3. Commit

Run `git status --short` in the vault before the first edit. A page that already had changes is the
user's work in progress: fix it, keep their lines, and leave it out of the commit.

Commit your own changes after each project, or after every ten pages: `git add -- <new files>`, then
`git commit -m "Audit: <project or topic>" -- <files>`, naming each file, the deleted ones too. Don't
push; `wrap` does that.

## 4. Report

One short message for the whole audit, however many pages:

1. One line of counts: pages checked, fixed, removed, skipped.
2. **For you to decide:** each place where the code may be wrong, or where you could not tell, with
   the page, the code's file and line, and what each side says. Leave the heading out if there are
   none.
3. The removed pages by name, and the pages left uncommitted.

The fixes themselves are in the commit; don't list them.
