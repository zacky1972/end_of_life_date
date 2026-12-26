# Order Documentation Navigation Chronologically

Date: 2026-12-26

Status: Accepted.

## Context

The developer reported difficulty finding pages because the sidebar did not
follow their chronological sequence. Inspection showed that the existing
`Path.wildcard("docs/**/*.md")` input supplied filename order, not creation order.
The generated data already placed numbered records in number order, but omitted
those numbers from their titles. Research filenames do not encode chronology.

[Decision 0004](0004-group-documentation-navigation.md) established grouping,
but did not define ordering within groups. Current research notes share the
same research date, so date-only sorting would not establish their sequence.

## Decision

Keep the existing Overview, Design Decisions, Research, and Issues groups.
Arrange decision and issue records in ascending order of their zero-padded
filename numbers. Include those numbers in their ExDoc display titles.

Register research notes in creation order in `research_order` in `mix.exs`.
Use this list to order discovered research pages without renaming source files
or changing generated page identifiers. Ignore listed paths that are absent,
including an optional historical draft that need not be in the repository.
Place the issue-recording policy before the numbered issue records.

Retain recursive Markdown discovery so new pages are not silently omitted.
Unregistered pages appear after the registered pages in their group, in filename
order; chronological ordering for a new research page requires adding it to the
registered list. Document that maintenance step in the README.

## Options and Consequences

| Option | Assessment |
| --- | --- |
| Continue using discovered filename order | Requires no ordering metadata but does not represent research chronology. Not selected. |
| Rename all notes with dates or sequence prefixes | Encodes order in filenames, but changes source links and generated identifiers unless migration work is added. Not selected for existing pages. |
| Control the ExDoc input order and display titles | Preserves existing links and grouping while making the sequence visible. Requires maintaining the research list. Selected. |

Filesystem timestamps are not used because copying or extracting files can
change them. This decision changes navigation metadata, not the content or
status of earlier records or any implementation checking workflow.
