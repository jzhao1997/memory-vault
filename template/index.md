---
title: Memory Index
tags:
  - moc
---

# Memory Index

The one file read at the start of every session: which page covers a topic, and what happened
last. The rules for using it are in `AGENTS.md` (Reading Memory).

## Wiki: any project

Paths are relative to `Wiki/`.

| If the topic involves... | Read |
| --- | --- |

## Open Plans

## Recent Sessions

### Older

## Maintenance

- **Rows** point only to `Wiki/` pages. Each names the concepts a person would ask about, in under
  ~300 characters; class and method names go in the page's `aliases:`.
- **A project row** describes that codebase, an any-project row the general pattern; don't repeat
  a topic in both. A new project gets its own `## Wiki: <project>` table.
- **Recent Sessions** keeps the 5 newest entries, each under ~400 characters, then 5 headlines
  under `### Older`. Anything older is only in `Daily/`.
