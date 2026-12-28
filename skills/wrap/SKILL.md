---
name: wrap
description: Writes today's daily note in the user's memory vault, updates its index, and commits. Use when the user asks to wrap up, in any words ("wrap up", "let's wrap", "write down what we decided today"). Never start it on your own because the work seems finished.
---

# Wrap up the session

Write the daily note **and** update `index.md`, never one without the other, then commit.

`~/.memory-vault/path` holds the vault's path. If the file or the vault is missing, say that the
memory-vault setup skill creates or reconnects one, and stop. If this session has not read the
vault's `AGENTS.md`, read it now: it has the rules for every note, and where it differs from this
page, it wins.

## 1. Decide whether to write

A daily note records **why we decided X today**: reasoning, corrections, rejected alternatives,
where work stopped. If the session had no durable decision or reasoning, say so and stop: write
nothing, commit nothing.

Then run `git status --short` in the vault. If `index.md` or today's note already has changes that
this session did not make, they would go into your commit: say so, and ask whether to include them.

## 2. Write `Daily/YYYY-MM-DD.md`

One note per day, with no suffixed variants. If today's note exists, merge into it: broaden the
title if the scope grew, add the new work as sections, update the open items, and fold new
takeaways into its one principles section.

- **Frontmatter:** `title` (`YYYY-MM-DD — <headline>`), `tags` (`daily` plus area tags), `date`,
  and `project` if the work belongs to one.
- **Body:** an H1 equal to the title, then prose, reasoning first, not a changelog. Use the
  sections that fit: the starting question, the decisions and corrections that shaped the
  outcome, the final shape, what is open or next, principles worth preserving.
- Write only what the session holds. Don't fill a section for its own sake.
- Don't repeat what a plan or a wiki page holds (counts, measurements, findings, a design): give
  the reasoning and link the note.
- Write dates as absolute dates. Link the daily notes, plans and wiki pages it touches.
- Never write a password, token or key into a note.

## 3. Update `index.md`

Under `## Recent Sessions`, keep one entry per date: prepend today's, or update it in place to
cover the whole day.

`- [[YYYY-MM-DD]] — **<headline>.** <one or two sentences: what was decided or built>.
**Next:** <what to pick up, or what is undecided>. Code: <commit, branch, pushed/merged state>.`

- It must answer "what were we doing, and what comes next?". Leave out `Code:` if no code changed.
- Apply the limits in the index's Maintenance section. An entry that leaves the top group becomes
  `- [[YYYY-MM-DD]] — <headline>` at the top of `### Older`.
- Touch other sections only to add a row for a wiki page written this session, or to update Open
  Plans if a plan was added, archived or changed status.

## 4. Commit and push

Commit the vault files this session changed, and nothing else. The user may have edits of their own
there, staged or not; they stay as they are.

1. Run `git status --short` in the vault. If it is not a repo, say that setup can make it one, and
   go to the report.
2. `git add -- <files>` for the files that are new, then
   `git commit -m "Daily note YYYY-MM-DD: <headline>" -- <files>`, naming each file. For a file that
   was moved, a plan that went to the archive for example, name the old path and the new one. The
   commit is made with the user's own Git identity; don't change it.
3. Push only if `git config --local memory-vault.push` prints `true`: the user has then agreed, in
   setup, that the notes go to this remote. Use `git push`, or `git push -u origin HEAD` if the branch
   has no upstream. If it fails, keep the commit and pass on Git's message. Don't force, pull, or
   resolve a conflict. If there is a remote and the setting is missing, don't push; say that setup
   asks about it. If it is `false`, don't push.

## 5. Report

Name the file written and the index entry, the commit, whether it was pushed and if not why, and
every changed file in the vault that was left out of the commit. If a wiki page should be updated
from this session, say which, but don't do it unless the user asks.

A plan may be long: its size is not a fault. But if a roadmap or a design this session changed
repeats its child plans (Status log entries longer than one line, an item still written out in
full whose plan is archived), name it and what could go. Every session that resumes the work pays
for that text. Don't cut it unless the user asks.
