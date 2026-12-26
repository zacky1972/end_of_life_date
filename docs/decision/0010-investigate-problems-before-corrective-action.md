# Investigate Problems Before Corrective Action

Date: 2026-12-26

Status: Accepted.

## Context

[Issue 0003](../issues/0003-unavailable-api-blocks-prototype-compilation.md)
records unavailable API references that prevent prototype compilation.
The assistant interpreted AGENTS.md as a process of comparing remedies,
validating an approach, implementing it, and rerunning checks. The developer
clarified that the next response should be to investigate why the problem
occurred and seek developer direction.

The previous iteration step encouraged revisiting specifications, examples,
and implementation, but did not explicitly require cause investigation and
developer direction before choosing a corrective approach.

## Decision

Update step 6 of AGENTS.md. When an issue, failed check, or diagnostic reveals
a problem, first investigate its causes through the relevant source,
specifications, configuration, and decision records.

Report the evidence, causes, and impact to the developer. Distinguish confirmed
findings from assumptions and unresolved questions. Ask how to proceed and
wait for developer direction before selecting or applying a corrective
approach. Preserve the evidence rather than changing specifications or adding
implementations merely to clear a diagnostic.

Following that direction, carry out the appropriate review or changes, update
documentation, rerun relevant checks, and record the response and results.
The existing requirements for critical evaluation and usage validation still
apply to subsequent design work.

## Options and Consequences

| Option | Assessment |
| --- | --- |
| Let the assistant choose and apply a remedy directly | Can shorten the immediate response, but risks treating symptoms without establishing causes or the developer's intended scope. Not adopted. |
| Investigate causes, report findings, and obtain developer direction first | Makes the basis for action reviewable and keeps corrective choices with the developer. Requires a developer response before corrective work proceeds. Adopted. |

This decision changes the problem-handling process. It does not select a fix
for issue 0003, approve provisional API definitions, or change the prototype,
checking configuration, application source, or earlier records.
