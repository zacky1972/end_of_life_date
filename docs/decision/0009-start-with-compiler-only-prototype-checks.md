# Start with Compiler-Only Prototype Checks

Date: 2026-12-26

Status: Accepted for the initial checking stage.

## Context

[Decision 0007](0007-select-independent-prototype-checks-and-validate-usage.md)
selects an independent checking project outside `docs/`.
[Decision 0008](0008-place-the-discovery-and-selection-validation-example.md)
places the discovery and selection example in the prototype source tree.
The developer now requests setting up only Elixir compiler type diagnostics
and compilation, with the checking procedure in the repository README.

## Decision

Create `checks/prototypes/` as a dependency-free Mix project that explicitly
compiles `.ex` modules under `docs/research/prototypes/lib/`. Match the parent
project's Elixir version requirement and treat compiler warnings as errors.
Keep its build output under its own `_build/` directory.

Document the working directory, command, checking scope, and expected current
failure in `README.md`. Do not execute the scenario as part of compilation.
Adding Dialyzer, Credo, Lynx, tests, formatting workflows, or an aggregate check
command remains outside this initial stage.

## Options and Consequences

| Option | Assessment |
| --- | --- |
| Compile only proposal sources without application dependencies | Keeps this first stage small and isolates it from the parent's dependency graph. Reports unavailable API references, but cannot infer behavior across their missing implementations. Selected for this stage. |
| Add the parent application as a path dependency now | Makes existing application modules available, but also couples checking to its build and dependency configuration. It would not supply the candidate functions that are still absent. Deferred. |

The prototype still calls `EndOfLifeDate.list_product_ids()` and
`EndOfLifeDate.fetch_and_parse(product_id)`. They are not implemented, and the checking
project does not supply `EndOfLifeDate`. A nonzero compilation result for those
references is expected feedback, not a reason to suppress warnings or add
invented API stubs.

This is authorization for the compiler-only setup, not a claim that the earlier
workflow validation is complete or that the candidate API is accepted. Earlier
decisions, issues, and source files remain unchanged.
