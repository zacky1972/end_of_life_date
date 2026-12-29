# Extend Tests and Typespecs into Formal Specifications with ExLemma

Date: 2026-12-29.

Status: Accepted workflow direction. Candidate specifications, usage validation,
tool implementation, and formal checks remain to be carried out as applicable.

## Context

The [ExLemma research](../research/exlemma-rubylemma-propwise-and-hex-survey.md)
examines a RubyLemma-like approach to developing formal specifications from
examples and reviewing their consequences. ExLemma is the hypothetical tool
name used in that investigation.

Before formalizing the additional MissingSig code needed for SpecBound
integration, the developer proposes starting with the tests and typespecs
already defined in both projects. The developer requests that this approach
be reflected in EndOfLifeDate's, MissingSig's, and SpecBound's guidelines and
recorded as a decision.

## Decision

Add the ExLemma approach to AGENTS.md as a specification-refinement workflow:

1. Start from existing test inputs, assertions, fixtures, and declared typespecs.
   Preserve their identity, intended use, and provisional or accepted status.
2. Extend that evidence into candidate formal specifications, including Lean
   descriptions, with explicit domains, required properties, assumptions, and
   unresolved behavior. Do not infer a unique general rule from finite cases.
3. Compare alternative generalizations using boundary and distinguishing cases
   for developer validation. Review conflicts under the existing problem-handling
   process instead of silently changing the expectations.
4. Where supported, check how a candidate accounts for the original cases.
   Record checked and unchecked obligations, assumptions, and the source/model
   connection. Accounting for the cases does not approve the intended semantics
   or prove implementation conformance.

The immediate application concerns the existing MissingSig and SpecBound cases
and the additional MissingSig code required for their integration. The approach
also belongs to EndOfLifeDate's wider development process where suitable cases
exist. It does not require implementing missing operations just to obtain tests.

## Options and Consequences

| Option | Assessment |
| --- | --- |
| Write a formal specification independently and compare with tests later | Remains possible, but can postpone discovering ambiguity in the existing expectations. Not the selected starting point for this exercise. |
| Treat tests and typespecs as the complete specification | Simple, but finite cases leave alternative behaviors and untested domains open. Insufficient. |
| Extend existing cases into explicit candidates and validate their generalization | Selected. Reuses concrete review material while exposing assumptions and alternatives. Adds review and correspondence work. |

ExLemma denotes the selected approach; this decision does not establish an
available tool or install one. Record whether work is manual, AI-assisted, or
performed by an actual tool. Do not promote passing stub cases into inference,
verification, or checked-proof claims.

The existing application scope, including CI-focused lifecycle semantics,
remains unchanged. This addition updates guidelines and records the direction;
it adds no implementation, test, formal specification, dependency, or proof.
