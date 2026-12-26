# Group Documentation Navigation

Date: 2026-12-26

Status: Accepted.

## Context

The generated documentation now includes the README, license, decision records,
and research notes. A flat navigation list makes these pages harder to scan as
the documentation grows.

## Decision

Use ExDoc's `groups_for_extras` configuration to organize the navigation:

| Group | Pages |
| --- | --- |
| Overview | README and license. |
| Design Decisions | Markdown files under `docs/decision/`. |
| Research | Markdown files under `docs/research/`. |

Match decision records and research notes by directory so that new pages in
those directories join their groups automatically. Continue including Markdown
files under `docs/` in ExDoc through the existing recursive file pattern.

## Rationale and Consequences

- Readers can distinguish introductory material, decisions, and research.
- Directory-based grouping keeps navigation consistent as pages are added.
- ExDoc's standard configuration provides the grouping without custom navigation code.
