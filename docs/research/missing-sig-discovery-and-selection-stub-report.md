# Applying the MissingSig Stub to Discovery and Selection

Date: 2026-12-26

Status: Invocation and report transfer observed. Type inference remains
unimplemented; the returned report is fixed by the MissingSig stub.

## Purpose and Input

Following the [MissingSig development decision](../decision/0012-create-undefined-function-type-inference-oss.md),
invoke `MissingSig.infer/2` with the source of the existing Discovery and
Selection prototype. This records the tool interaction and its result as
material for reviewing the proposed interface.

The input file is
`docs/research/prototypes/lib/discovery_and_selection.ex`. Its calling sequence is:

```elixir
{:ok, product_ids} = EndOfLifeDate.list_product_ids()
product_id = "elixir"
true = product_id in product_ids
{:ok, data} = EndOfLifeDate.fetch_and_parse(product_id)
{:ok, data}
```

The invocation used MissingSig 0.1.0 from the GitHub `main` branch. The local
Git revision was
`b551edb7dd9ee1bfab6431f9e5bdb653e8b00b4b010f2b3fa9d49f6a8f233acc`.
The environment used Elixir 1.21.0-rc.0 and Erlang/OTP 28.5.0.11.
The revision identifies the observed checkout; future updates to `main` may
change the behavior.

## Reproduce the Invocation

With the dependency installed, run the following from the EndOfLifeDate
repository root:

```sh
mix run --no-start -e '
source = File.read!("docs/research/prototypes/lib/discovery_and_selection.ex")

{:ok, report} =
  MissingSig.infer(source,
    entrypoint: {EndOfLifeDate.Proposals.DiscoveryAndSelection, :run, 0}
  )

IO.inspect(report, limit: :infinity)
'
```

The source is supplied as a string. The prototype's `run/0` is not executed,
and no implementations or mocks of its undefined callees are supplied.

## Observed Result

The call returned `{:ok, report}` with the following report:

```elixir
%{
  scope: :normal_completion_requirements,
  specs: %{
    {EndOfLifeDate, :fetch_and_parse, 1} =>
      "@spec fetch_and_parse(binary()) :: {:ok, term()}",
    {EndOfLifeDate, :list_product_ids, 0} =>
      "@spec list_product_ids() :: {:ok, Enumerable.t()}"
  },
  conditions: %{
    {EndOfLifeDate, :list_product_ids, 0} => ["\"elixir\" in product_ids"]
  },
  assumptions: %{
    {EndOfLifeDate, :fetch_and_parse, 1} => %{
      observed_arguments: ["elixir"],
      generalized_parameter_types: ["binary()"]
    }
  }
}
```

The report expresses the proposed type candidates as:

```elixir
@spec list_product_ids() :: {:ok, Enumerable.t()}
@spec fetch_and_parse(binary()) :: {:ok, term()}
```

Its condition requires `"elixir"` to be included in `product_ids` for the
illustrated successful continuation. Its assumption explicitly records the
generalization from the observed literal `"elixir"` to `binary()`.

## Interpretation and Evidence Boundary

The inspected MissingSig implementation ignores both arguments and returns
this report directly. The entries therefore record the expected report shape
and candidate interpretation; they were not derived by analyzing this input.

| Item | What this invocation establishes | What remains unestablished |
| --- | --- | --- |
| Tool interaction | The dependency exports `infer/2`; the source string and entrypoint option can be passed, and the fixed success report can be received. | Parsing, entrypoint resolution, constraint extraction, or inference from the source. |
| Type candidates | The report contains the two expected typespec strings. | That these are sound or complete inferred contracts, or that any implementation conforms to them. |
| Membership condition | The report retains the proposed `"elixir" in product_ids` condition. | That discovery always includes that ID, or that all elements are strings. |
| Input generalization | The report identifies `binary()` as a generalization of the observed argument. | Acceptance of every binary, validation of product IDs, or unknown-product behavior. |
| Payload | The proposed successful payload remains `term()`. | Its EOL schema, response unit, or domain meaning. |

The successful call provides evidence about the stub's invocation and result
transfer. It does not establish completed specification validation, actual
type inference, successful EOL retrieval, implementation verification, or a
checked Lean or Lynx proof.

The [earlier feasibility research](prototype-interface-type-inference-with-lynx.md)
and [open requirements issue](../issues/0001-requirements-gaps-in-product-discovery-and-composition.md)
remain relevant. This observation does not select a collection representation,
finalize error behavior, implement the candidate EndOfLifeDate functions, or
close the issue. Review the contracts and usage examples before using them as
the basis for implementation.
