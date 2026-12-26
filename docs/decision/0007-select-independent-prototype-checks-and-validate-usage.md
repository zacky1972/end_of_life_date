# Select Independent Prototype Checks and Validate Usage

Date: 2026-12-26

Status: Accepted direction; usage validation is pending and implementation is deferred.

## Context

The [checking-arrangement research](../research/temporary-elixir-module-placement.md#critical-comparison-of-checking-arrangements)
compares four options. Selecting an arrangement does not yet establish that
its developer workflow is usable or that its expected results meet the intended
purpose. AGENTS.md requires critical evaluation and documentation-based
validation before generating the implementation.

## Decision

Select the fourth option: an independent checking Mix project at
`checks/prototypes/`, outside `docs/`, with explicit paths to proposal modules
under `docs/research/prototypes/`.

Before implementing that project, generate an English usage-examples document
under `docs/research/` for validation. It should describe how a developer would:

1. Set up the prerequisites and enter the appropriate working directory.
2. Place a proposal module and its tests or Lynx laws in the intended locations.
3. Run formatting, compiler type diagnostics, Dialyzer, Credo, and Lynx,
   individually and through the proposed combined workflow.
4. Understand which files and properties each command checks, and interpret
   success, failure, unsupported cases, and empty checking targets.
5. Repeat the workflow after modifying a proposal.

Show concrete proposed commands, code examples where useful, and expected
outcomes. Distinguish expected behavior from results actually observed.
Critically assess workflow choices using consistent criteria, including
usability, assumptions, caller effort, failure behavior, and maintenance costs.

The developer reviews whether the examples represent the intended use and
whether their expected outcomes serve that purpose. Record the review findings
and revise the workflow or requirements when needed. Keep unresolved questions
explicit. Begin implementation only after this validation has been completed.

## Rationale and Consequences

The selected arrangement separates checking dependencies and build artifacts
from the main application and the documentation source tree. Its additional
project, lockfile, version coordination, and explicit commands introduce costs
that the usage examples must make visible for review.

The next deliverable is the usage-examples document and its validation findings,
not the checking infrastructure. Later compilation, linting, tests, and proofs
will verify the implemented arrangement; they do not replace validation of
the workflow's intended purpose.

This decision does not settle the EOL API's discovery, selection, or composition
contracts. Earlier research, decisions, issues, and source code are preserved.
