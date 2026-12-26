# Create an OSS for Inferring Types of Undefined Functions

Date: 2026-12-26

Status: Accepted direction to develop a separate OSS. Naming and the initial
interface remain open; no new project has been created.

## Context

The [Lynx feasibility research](../research/prototype-interface-type-inference-with-lynx.md)
examines extracting constraints from a caller and combining Lynx translation
and verification APIs to investigate candidate interfaces. The developer wants
to develop a new OSS around the type-inference task.

The developer clarified that a **placeholder means an undefined function**.
It is not a function with a temporary implementation. The intended input is code
containing calls to such functions; their bodies are unavailable.

## Decision

Develop a separate OSS that infers candidate input and output types of undefined
functions from their use in code. The inference task is the product's central
purpose; Lynx is a candidate verification backend supporting that task.

The initial direction is to:

1. Analyze caller code without requiring the undefined functions to have
   implementations or mocks. Identify the functions and the constraints arising
   from arguments, pattern matches, and subsequent uses of returned values.
2. Derive input/output type candidates and any necessary value-dependent
   constraints. Retain unknowns, assumptions, and alternatives where the caller
   does not determine a unique result.
3. Explore the research's symbolic-reply model and combined Lynx APIs to check
   candidate adequacy and, where feasible, necessity within an explicit domain.
   Keep extracted constraints, added assumptions, and checked properties distinct.
4. Use the EndOfLifeDate discovery and selection example as the first case for
   specification and usage validation, while keeping the inference OSS reusable
   outside this EOL-information library.

A use site cannot establish every input a future implementation will accept or
every value it may return. The tool must report what the available code
constrains, rather than fabricate an implementation's complete types or infer
an EOL data schema from an unconstrained payload.

Record naming options now. Define and validate the supported syntax, proposed
inputs and outputs, and interpretation of inference results before implementation.
The existing EndOfLifeDate source and checking project are not changed by this
decision.

## Project Boundary Options

| Option | Assessment |
| --- | --- |
| Implement the inference facility inside EndOfLifeDate | Keeps the first example and tooling together, but couples a general code-analysis task to a domain-specific library. Not selected. |
| Develop a separate OSS and use EndOfLifeDate as its first case | Gives the inference facility its own purpose and lifecycle and supports other callers. Adds a project and integration boundary to maintain. Selected. |

## Naming Options and Critical Assessment

Compare whether each name communicates inference from calls to undefined
functions, how easily it is read and typed, and how it might misrepresent the
scope. The module names and corresponding Hex package names below are proposals;
none is selected.

| Elixir module | Proposed Hex package | Meaning and benefits | Drawbacks |
| --- | --- | --- | --- |
| `CallTyper` | `call_typer` | Emphasizes deriving types through function calls. Short and directly associated with the intended operation. | Does not explicitly say the called functions are undefined; documentation must distinguish inference from a general type checker. |
| `CallSig` | `call_sig` | Suggests recovering function signatures from call sites. Compact for module and command names. | The abbreviation can obscure the meaning, and the name may suggest signature declaration rather than inference. |
| `HoleType` | `hole_type` | Treats undefined functions as holes whose types are constrained by surrounding code. Memorable and aligned with incomplete-program analysis. | Requires explaining that the hole is an undefined function, not a missing value or annotation. It does not establish a particular hole syntax. |
| `MissingSig` | `missing_sig` | Highlights the absence of a known function signature and the goal of recovering it. | May be read as a tool for locating missing `@spec` declarations rather than analyzing undefined functions. |
| `UndefinedFunctionTypes` | `undefined_function_types` | States the target explicitly and avoids tying the project name to a backend. | Long in code, package declarations, and conversation; does not itself convey the direction of inference from use sites. |

Names referring only to Lynx or proof checking would not communicate the
inference task as directly. These options keep the product identity independent
of a backend choice without deciding that backend's role or implementation.

## Hex.pm Search Record

Checked on 2026-12-26 using Hex.pm's public API. Each package-name search below
returned HTTP 200 with an empty result list. Exact package lookups for both the
snake-case name and the compact spelling returned HTTP 404.

| Proposed name | Name search | Additional exact spelling checked | Result |
| --- | --- | --- | --- |
| `call_typer` | [Hex search](https://hex.pm/api/packages?search=call_typer&sort=name) | `calltyper` | No exact package found under either spelling. |
| `call_sig` | [Hex search](https://hex.pm/api/packages?search=call_sig&sort=name) | `callsig` | No exact package found under either spelling. |
| `hole_type` | [Hex search](https://hex.pm/api/packages?search=hole_type&sort=name) | `holetype` | No exact package found under either spelling. |
| `missing_sig` | [Hex search](https://hex.pm/api/packages?search=missing_sig&sort=name) | `missingsig` | No exact package found under either spelling. |
| `undefined_function_types` | [Hex search](https://hex.pm/api/packages?search=undefined_function_types&sort=name) | `undefinedfunctiontypes` | No exact package found under either spelling. |

The exact lookup form was `https://hex.pm/api/packages/<package-name>`.
These observations concern package registrations at the time of checking.
They neither reserve a name nor establish that a top-level Elixir module name
is unused in every published package or repository. Recheck the chosen name
before creating or publishing the new package.

## Consequences and Open Choices

The new OSS will need its own specification, usage examples, inference model,
and public development record. The immediate open choices are the name, the
initial supported subset of caller code, the type/constraint representation,
and the role of Lynx in checking inferred candidates.

This decision authorizes the separate-project direction and records options.
It does not select a name, create a repository or Mix project, install tools,
implement an inference engine, claim a checked proof, or close issue 0003.
