# Documentation Substituted for a Requested Prototype File

Reported: 2026-12-26

Status: Open; the prototype file has been placed, but usage validation remains pending.

## Context and Evidence

[Decision 0007](../decision/0007-select-independent-prototype-checks-and-validate-usage.md)
selects an independent checking project and requires usage validation before
implementing that infrastructure. Proposal modules belong under
`docs/research/prototypes/`.

The user asked to use the code from
[A Scenario Must Include Discovery and Selection](0001-requirements-gaps-in-product-discovery-and-composition.md#a-scenario-must-include-discovery-and-selection)
as the validation example. The assistant produced a Markdown-only draft named
`prototype-checking-usage-examples.md`, with the module in a fenced code block
and proposed future file locations.
It did not place the module in an actual `.ex` file.

The user then clarified that the requested deliverable was the actual file,
not a description in `docs/research/`. This exposed the mismatch between the
requested artifact and what the assistant delivered.

## Requirements and Assistant Assumptions

- **User requirement:** place the scenario module in the designated prototype
  source tree so that it can be reviewed as a concrete code artifact.
- **Assistant assumption:** a Markdown document containing the module was
  sufficient, and deferring checking infrastructure also required deferring
  placement of the example module.
- **Observed result:** the first delivery contained a Markdown file only.
  The assistant stated that no module had been created, but nevertheless
  presented that delivery as fulfillment of the request.

## Consequences

The developer could not inspect or edit the proposal at its intended source
path. The user had to correct the deliverable's form before reviewing the
scenario. Documentation generation did not establish that the requested
source artifact existed or that the workflow served its intended purpose.

## Corrective Action and Its Limits

Following the correction, the assistant placed the module at
`docs/research/prototypes/lib/discovery_and_selection.ex`. It retains the
original discovery, hard-coded selection, membership check, and combined
retrieval/parsing sequence, with an explicit successful return from `run/0`.

The file passed syntax parsing and a formatting comparison. The scenario was
not executed; its candidate API functions remain unavailable in the current
library. No checking Mix project was created, and no tests, static-analysis
results, or Lynx proofs were produced for this scenario. Placement of the file
does not complete developer validation.

Earlier decisions, issue 0001, and application source remain unchanged as
evidence. This issue identifies the Markdown-only delivery without requiring
that draft to be included in the repository, and records the error and the
separately requested correction without rewriting the earlier artifacts.

## Open Questions and Resolution Criteria

1. The developer reviews whether the placed module is the intended concrete
   example and whether its expected behavior serves the intended use.
2. Record validation findings and any required revisions separately, including
   unresolved API and checking-boundary questions.
3. Begin implementation of the checking infrastructure only after the required
   validation is complete. Keep file placement, syntax/format checks, usage
   validation, and implementation verification distinct in subsequent reports.
