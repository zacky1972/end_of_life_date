# Justify Scope and Decide What Not to Build

Date: 2026-12-27

Status: Accepted development-process policy. Concrete application scope remains
subject to usage validation and later decisions.

## Context

The [application-value research](../research/application-value-of-lifecycle-semantic-distinctions.md)
asks whether handling fine lifecycle distinctions improves decisions made by
applications using EOL information. Identifying a difference among sources
does not by itself justify implementing a common model for it.

Issues 0004 and 0005 under `docs/issues/` record the assistant's mistaken
extraction and serialization framings and its premature emphasis on preserving
detail. The developer clarified that the benefit of such detail depends on
the intended application and requested a development guideline for deciding
what not to build.

AGENTS.md already requires critical comparison and usage validation. Make
scope exclusion, reuse, and deferral explicit within that comparison.

## Decision

Extend step 2 of AGENTS.md with an explicit scope criterion:

1. Identify the intended application decision and the material improvement
   expected from each proposed capability or semantic distinction.
2. Compare that value with implementation, maintenance, integration,
   interpretation, and review costs. State uncertainty when benefits or costs
   are not established.
3. Include not adding the capability, using existing facilities, and deferring
   it among the alternatives. Availability or technical feasibility alone is
   not a sufficient reason to implement it.
4. Record what is deliberately excluded, what is deferred, and what remains
   an unresolved requirement. Give the rationale and conditions for revisiting
   the choice as applications or evidence change.
5. Validate the proposed scope through usage scenarios before implementation.
   Preserve capabilities needed for the intended purpose rather than treating
   minimal feature count as the objective.

This criterion applies to functions, detailed data models, integrations,
checking infrastructure, and other design work. It does not replace cause
investigation or developer direction under step 6, nor authorize unilateral
removal of existing functionality.

## Options and Critical Assessment

| Option | Assessment |
| --- | --- |
| Implement each discovered distinction or technically feasible capability | Maximizes modeled detail, but assumes its value and creates ongoing work before establishing an application need. Not adopted as the default. |
| Always choose the smallest implementation or fewest fields | Can reduce initial work, but can omit distinctions that materially affect supported decisions. Not adopted as a universal rule. |
| Justify scope against intended outcomes and compare non-implementation, reuse, and deferral | Makes both benefit and omitted capability reviewable. Requires concrete scenarios and explicit uncertainty. Adopted. |

## Consequences and Boundaries

A design proposal now needs a reason to exist in terms of the supported use,
and a deliberate omission needs a reason too. For example, extension-contract
details may be outside a catalogue that explicitly displays ordinary support
endpoints, but material to a system deciding whether an actual installation
has continuing coverage. These remain research examples, not selected scope.

The policy does not choose an initial application, finalize the lifecycle
model, remove support distinctions, select an LLM library, or change the
MapSet decision. The next domain decision should follow developer review of
the application's intended judgments and the benefit of additional detail.
