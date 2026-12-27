# Limit Semantic Normalization to CI Coverage

Date: 2026-12-27

Status: Accepted initial scope. Detailed CI contracts and usage validation
remain pending.

## Context

The [application-value research](../research/application-value-of-lifecycle-semantic-distinctions.md#developer-stated-use-cover-currently-supported-versions-in-ci)
examines whether fine lifecycle distinctions improve application decisions.
The developer's concrete intended use is obtaining information to cover
currently supported versions in CI.

[Decision 0014](0014-justify-scope-and-decide-what-not-to-build.md) requires
justifying scope and comparing non-implementation and deferral. The developer
has selected CI as the initial boundary for common lifecycle semantics.

## Decision

Initially, normalize lifecycle meanings only as needed to support the CI
coverage use case. Assess a proposed distinction by whether it affects which
versions belong in the intended target set, the meaning of its coverage, or
whether the available information permits that judgment.

Defer semantic normalization for other applications and alternative broader
common models until a concrete request arises. Do not add fields, mappings,
or generalization machinery solely to anticipate hypothetical applications.
Keep the existing research as material for later consideration.

A request to revisit this boundary should identify an application, its intended
decision, and what information the CI-focused semantics cannot adequately
express. Compare the additional benefit and implementation/maintenance cost
under AGENTS.md before deciding whether to extend the scope.

LLM consumption does not by itself expand this boundary. The value of additional
meaning must still be connected to the supported application decision.

## Options and Critical Assessment

| Option | Assessment |
| --- | --- |
| Focus on CI coverage and defer other normalization until requested | Connects the initial common semantics to a concrete use and limits speculative maintenance. Later requests may require model evolution. Adopted. |
| Design common semantics for CI and all other researched applications now | Could serve more applications initially, but adds interpretation and maintenance work before their requirements are established. Deferred. |
| Normalize every difference found among sources | Preserves broad modeled detail, but does not establish that those distinctions improve supported decisions and creates an open-ended scope. Not adopted. |

## Consequences and Open Details

The next specification and usage examples should focus on CI coverage. They
must still clarify whose support defines eligibility, which maintenance phases
count, the reference time, release-line versus patch coverage, and the intended
coverage of compatible combinations. Relevant compatibility and availability
information may be separate inputs; lifecycle data alone does not determine
every valid CI job.

This decision does not select those policies, a complete field set, a map or
struct, an LLM library, or a workflow generator. A distinction such as extension
coverage is not categorically excluded if a concrete CI requirement needs it;
its inclusion must be justified within that use.

Broader normalization is deferred rather than permanently prohibited. The
MapSet discovery decision, earlier records, source code, and existing API
placeholders remain unchanged. Implementation follows refinement and usage
validation of the CI-focused contracts.
