# Introduce the Fetch Contract and Dialyzer

Date: 2026-12-26

Status: Accepted; this step introduces a typed placeholder, with retrieval and parsing still planned.

## Context

The [operation boundaries](0001-separate-retrieval-and-normalization.md)
separate retrieval from conversion and provide a combined operation.
For this step, refine the combined operation first. This updates the immediate
normalization-first work order in [the earlier process decision](0002-refine-specifications-through-usage-scenarios.md)
while retaining its validation and verification approach.

## Decision

Name the combined operation `EndOfLifeDate.fetch/0`. With no arguments, its
intended behavior is to retrieve lifecycle information from endoflife.date
and parse it into Elixir data.

Use `https://endoflife.date/api/v1/products/full` as the planned default endpoint.
The [API v1 schema](https://github.com/endoflife-date/endoflife.date/blob/master/api_v1/openapi.yml)
describes it as the full product list, including release-cycle information;
the product-summary endpoint does not provide the same detail. This is a bulk
operation. Filtering, caching, retries, and rate-limit handling remain to be specified.

Use the provisional contract:

```elixir
@spec fetch() :: {:ok, eol_data()} | {:error, :not_implemented}
```

Define `eol_data()` as a map with string keys and recursively defined JSON
values: null becomes `nil`, objects become maps, and arrays become lists.
Keep the full decoded response object, including its envelope. Dates remain
strings and no lifecycle status is derived at this stage. This type describes
the initial data shape; it does not yet enforce the API schema or define a
source-independent lifecycle model.

Implement only a placeholder returning `{:error, :not_implemented}`. It performs
no network access and produces no fabricated success data. The success branch
records the intended output; transport, HTTP, and parsing errors will need a
later error contract. Defer implementation of the two component functions.

Document intended successful usage in `@doc` as a regular Elixir code example:
receive a successful response, take a product from the result, and inspect its
identity and releases. Keep the example distinct from an executable doctest
and make the current placeholder status explicit. A successful no-argument call
will depend on an external service, and the current placeholder cannot satisfy
that example. Do not introduce skipped doctests for it. Deterministic success-path
tests using a replaceable retrieval boundary or a mock remain future work.

Install Dialyxir as a development and test dependency with `runtime: false`,
and use its standard `mix dialyzer` task and PLT management. Keep the
documentation dependency separate from runtime dependencies.

## Rationale and Consequences

- `fetch` names the combined operation without tying the public name to a transport.
- A tagged result makes the current placeholder explicit while documenting the intended success shape.
- String-keyed data can preserve source fields and unknown values while the domain model is refined.
- Dialyzer can analyze the placeholder and its types, but a passing check does not validate the unimplemented success path, retrieval, or parsing.

Check formatting, compilation, existing tests, generated documentation, and
Dialyzer. The code example does not verify the success path. No Lynx verification
is claimed in this step.

## Verification Record

Checked with Elixir 1.21.0-rc.0, Erlang/OTP 28.5.0.11, and Dialyxir 1.4.9:

- `mix format --check-formatted`: passed.
- `mix compile --warnings-as-errors`: passed.
- `mix test --warnings-as-errors`: completed with zero tests and no skipped tests.
- `mix docs --warnings-as-errors`: passed.
- `mix dialyzer`: passed with zero errors and no ignored warnings.
