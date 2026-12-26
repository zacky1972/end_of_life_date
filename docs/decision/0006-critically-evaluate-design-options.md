# Critically Evaluate Design Options

Date: 2026-12-26

Status: Accepted.

## Context

The [discovery and selection scenario](../issues/0001-requirements-gaps-in-product-discovery-and-composition.md#a-scenario-must-include-discovery-and-selection)
raises questions about the usability of a proposed calling sequence.
AGENTS.md already requires developer review of specifications and examples,
but does not explicitly require critical assessment of each design option.

## Decision

Add an explicit design-option evaluation step to AGENTS.md. Whenever choices
arise, assess each option against intended usage using consistent criteria and
concrete examples. Consider usability, assumptions, caller effort, failure
behavior, runtime and maintenance costs, benefits, drawbacks, and trade-offs.

Record the reasons for adopting or rejecting options and the questions left
open. Keep a choice open when requirements or evidence are insufficient, and
revisit the assessment when requirements change. Apply this process throughout
development, including when reviewing API usage examples.

## Options Considered

| Option | Assessment |
| --- | --- |
| Rely on the existing documentation-validation step alone | Keeps the process shorter, but leaves comparison of alternatives implicit and easy to omit. |
| Require explicit critical assessment before selection | Makes assumptions and caller effort visible, at the cost of additional comparison work. Adopted. |

## Consequences

An available design option becomes material for evaluation rather than an
automatic implementation choice. Comparisons and selection reasons become
part of the public development record.

This decision establishes the review process. It does not select an API design
or revise the existing issue, earlier decisions, or implementation.
