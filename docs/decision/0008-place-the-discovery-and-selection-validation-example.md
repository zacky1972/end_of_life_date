# Place the Discovery and Selection Validation Example

Date: 2026-12-26

Status: Accepted; developer validation remains pending.

## Context

[Decision 0007](0007-select-independent-prototype-checks-and-validate-usage.md)
requires validation of the prototype-checking workflow before implementing the
independent checking project. The developer selected
[A Scenario Must Include Discovery and Selection](../issues/0001-requirements-gaps-in-product-discovery-and-composition.md#a-scenario-must-include-discovery-and-selection)
as the concrete example for that validation.

The assistant supplied a Markdown document with embedded code instead of
placing the requested module file. The developer corrected that interpretation
and directed that the mistake be recorded in `docs/issues/`.

## Decision

Use the discovery and selection scenario as the validation example and place
it in an actual Elixir module file at
`docs/research/prototypes/lib/discovery_and_selection.ex`, under the module name
`EndOfLifeDate.Proposals.DiscoveryAndSelection`.

Preserve the scenario's discovery, selection, membership check, and combined
retrieval/parsing sequence as review material. Keep provisional API calls and
expected behavior distinguishable from implemented functionality and observed
results. Accompanying prose may explain the example, but a fenced code block
alone does not satisfy the requirement to place the module file.

Record the assistant's mistaken substitution and its consequences in
[issue 0002](../issues/0002-documentation-substituted-for-a-prototype-file.md),
preserving the earlier artifacts as evidence.

## Options and Consequences

| Option | Assessment |
| --- | --- |
| Keep the module only in a Markdown code block | Convenient for reading alongside explanations, but does not provide the requested source file for direct review and editing. Insufficient for this task. |
| Place the module in the prototype source tree | Provides a concrete artifact at the selected location and allows later checking of that same file. Requires keeping accompanying examples consistent. Selected. |

Placing a proposal file is distinct from implementing the checking project.
The developer must still review the example and its expected outcomes before
implementation of that infrastructure proceeds. This decision does not approve
new API contracts, establish successful execution, or mark validation complete.
