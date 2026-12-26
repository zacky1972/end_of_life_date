# Research EOL Information Before Selecting Usage Scenarios

Date: 2026-12-26

Status: Accepted; initial research is recorded for developer review.

## Context

The [next development step](0002-refine-specifications-through-usage-scenarios.md)
is to describe who needs lifecycle information, what they need, and what they
want to check or decide. EOL terminology and support conditions vary across
publishers. Those differences need to inform scenario selection.

## Decision

Research EOL information and its potential uses before selecting initial usage
scenarios or fixing operation contracts. Consult maintainer and vendor
policies and the external service endoflife.date's documentation and schema.

Record the findings in [docs/research](../research/eol-information-and-use-cases.md),
with source links and the research date. Distinguish documented facts from
candidate use cases and project interpretations. Include the research notes
in the generated ExDoc documentation.

Use the findings to support developer review and subsequent normalization
scenarios. Product scope, source selection, representation, and operation
contracts remain provisional.

## Rationale and Consequences

- Distinguishing maintenance phases, eligibility, and missing information helps
  avoid basing the specification on a single ambiguous EOL date.
- Source references make the findings reviewable as policies and data change.
- Candidate scenarios provide material for validation; their inclusion in the
  research note does not make them accepted requirements or implemented features.
