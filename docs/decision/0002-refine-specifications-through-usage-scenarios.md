# Refine Specifications Through Usage Scenarios

Date: 2026-12-26

Status: Accepted; specification and validation work is planned.

## Context

The library description and the [operation boundaries](0001-separate-retrieval-and-normalization.md)
establish the initial concept. The intended use cases, common representation,
and concrete operation contracts still need to be refined.

Following AGENTS.md, the next step is to make the specification concrete through
documentation and developer review before generating the implementation.

## Decision

1. Describe usage scenarios in natural language: who uses the information,
   what information they need, and what they want to check or decide.
2. Progressively specify the inputs, outputs, constraints, error behavior, and
   required properties of the provisionally named `fetch_raw`, `normalize`,
   and `fetch` operations. Make unresolved questions explicit and develop formal
   specifications as the contracts become concrete.
3. Begin with usage scenarios for `normalize` and the common representation.
   Refine how supplied source data should be represented and what callers should
   expect from the conversion.
4. Derive explanations, usage examples, and expected results from the
   specification and publish them through ExDoc. The developer reviews their
   fit to the intended purpose and revises the specification when necessary.

This review is validation. Once the specification is sufficiently concrete,
generate the implementation through dialogue with generative AI. Use the
specified behavior and properties as the basis for verification through ExUnit,
static analysis and type checking, and Lynx, with each method's assumptions and
scope made explicit. Continue to revisit the specification and examples as
development proceeds.

## Rationale and Consequences

- Usage scenarios connect operation contracts to the intended purpose.
- Starting with normalization allows examples and expected results to use
  supplied data independently of a live information source.
- Explicit expected results and properties provide a basis for later checks
  and formal verification, while keeping validation visible as a separate activity.

The function names, data representation, and concrete contracts remain provisional.
