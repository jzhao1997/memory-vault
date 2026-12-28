# Memory Vault

This folder is memory shared by every project, session and agent of its owner: plain Markdown in a
Git repo, readable in Obsidian. This file is the only copy of the rules. They are the owner's to
change; keep them free of anything that only one tool understands.

## Structure

| Path | Holds | Write when |
|------|-------|------------|
| `index.md` | Topic to page routing, open plans, recent sessions | A page or plan is added; every wrap |
| `Daily/YYYY-MM-DD.md` | *Why we decided X today*; one note per day | The user asks to wrap up |
| `Wiki/<project>/` | *How this project works now*; flat, one topic per page | Knowledge applies to one project |
| `Wiki/` (top level) | Patterns, gotchas and principles | It would help on a *different* codebase |
| `Plans/YYYY-MM-DD-<slug>.md` | Open initiatives; closed ones in `Plans/archive/` | Work spans sessions |
| `Attachments/` | Files that are not Markdown (HTML walkthroughs, images), flat, each linked from a note | A note needs one |

User preferences do not go here; they go in the agent's own memory.

## Reading Memory (MANDATORY)

1. **At session start, read `index.md`** and nothing else.
2. **Before answering a substantive question on a topic `index.md` lists, read the mapped page**,
   even if the question looks like a one-liner. Do not answer from memory or code alone.
   - Several rows match: the project's page first; a general page only if the question is about
     the general pattern.
   - No row matches: search the vault for the identifier (`aliases:` carry class and method names).
3. **Read `Daily/` and `Plans/` only** to resume work, reconstruct history, or work on that
   initiative. To resume, open the daily note that Recent Sessions points to.
4. **Never read a file over ~30 KB whole**, whatever folder it is in. List its outline (search for
   `^#`, and for the bold leads `^\*\*` and `^- \*\*`), then read only the line ranges you need.

## Writing Memory

**Every note**
- Update an existing note rather than create a duplicate.
- Don't write trivial interactions, temporary debugging state, or anything derivable from code,
  tests or git.
- Use kebab-case file names, unique across the vault. Link by name (`[[note]]`), not path, so a
  move breaks nothing.
- Frontmatter: `title` and `tags`, plus `project` when the note belongs to one. Tags: `project`,
  `plan`, `gotcha`, `architecture`; add your own here.
- The `wrap` skill commits. If you change the vault and the session ends without it, say which files
  are uncommitted.

**Wiki pages**
- State only current behaviour. When the code changes, replace the old text; never strike it
  through, mark it superseded or narrate the change. History lives in git, `Plans/` and `Daily/`.
- Verified code wins over a page: when they conflict on a durable fact, fix the page.
- When a multi-session piece of work settles, consolidate its decisions into the topic page.
- Name by topic, with no date. Set `created:` and `updated:` (`YYYY-MM-DD`); change `updated:`
  when the content changes, not for link or formatting fixes.
- Give each new page a row in `index.md`, and a section over ~8 KB `###` subheadings.

**Plans**
- The date in the name is when it was written; never rename it.
- `status:` describes the work, not the document, and is exactly one of `proposed` (awaiting the
  user), `approved` (agreed, not started), `in-progress`, `implemented`, `rejected`. Only the user
  approves; never start a `proposed` plan.
- A design stays open until everything it describes is built. Code starts only from an approved
  implementation plan, if the design has one.
- `kind:` is `design`, `implementation` or `roadmap`. Related plans go in `design:`,
  `implementation:` or `superseded-by:`; history goes in the *Status log* callout.
- A plan with child plans (a roadmap, a design) is read at every resume and does not repeat them:
  one Status log line per event (date, what, the child's link, commit), and an item whose plan is
  archived is cut down to one line with that link.
- `index.md` has one line per open piece of work: the design, with its current implementation plan
  on the same line. When a plan is implemented or rejected, `git mv` it to `Plans/archive/` and
  remove it from the index.

**Size limits:** this file stays under 5 KB; `index.md` follows its own Maintenance section.
