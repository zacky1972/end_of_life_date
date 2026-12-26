# Requirements Gaps in Product Discovery and Composition

Reported: 2026-12-26

Status: Open.

## Context and Evidence

The requested interface has independent retrieval and conversion operations,
plus a function that composes them. The user requested consideration of the
combined function first, including its no-argument behavior, provisional types,
and a minimal placeholder implementation.

The assistant drafted [decision 0005](../decision/0005-introduce-fetch-contract-and-dialyzer.md)
and the current `lib/end_of_life_date.ex` before clarifying the complete usage
workflow. Subsequent user questions exposed missing requirements and incorrect
assumptions. The earlier decision and source code are retained unchanged as
evidence of those judgments. This issue records the problems without applying
the proposed corrections.

Related material:

- [Separation of retrieval and conversion](../decision/0001-separate-retrieval-and-normalization.md).
- [Scenario-based specification refinement](../decision/0002-refine-specifications-through-usage-scenarios.md).
- [EOL research and candidate use cases](../research/eol-information-and-use-cases.md).

## Observed Problems

| Problem | What happened | Consequence |
| --- | --- | --- |
| Product discovery was omitted | The assistant assumed that callers already knew a valid product ID. The user identified the need for an operation that obtains the available IDs. | A caller cannot complete the workflow from discovering a product to obtaining its lifecycle information. |
| Product selection was unspecified | The assistant did not establish how a caller selects a product, or how selection relates to no-argument behavior. | Argument types, operation variants, and unknown-product behavior were left undefined. |
| The combined operation was misidentified | The assistant named the combined operation `fetch/0` and supplied a single placeholder, without defining the retrieval operation and the other operation it composes. | Naming and contracts did not make the requested composition explicit. |
| Bulk retrieval was assumed | The assistant selected `/products/full` and treated a no-argument call as a full-product-list request without first validating that interpretation. | The request scope and returned information were decided before the intended usage was established. |
| The unit of returned data was unclear | The assistant used a general map type without first distinguishing the response envelope, a product collection, an individual product, and its release collection. | A type could be accepted by the tools while leaving the caller's expected result unclear. |
| Specification validation lagged behind implementation work | The placeholder, documentation, and static-analysis setup were produced before these workflow questions were resolved. | Successful tool checks did not expose the omitted requirements or establish that the interface served its intended purpose. |

## Requirements and Assumptions to Keep Separate

The user's request establishes that retrieval and conversion must be usable
independently and together, and that a no-argument combined call accesses
endoflife.date and produces Elixir data. The subsequent clarification establishes
the need to discover the available product IDs.

Those requirements do not by themselves settle the no-argument response scope,
the product-selection argument, the final function names, or the returned data
unit. Names such as `list_product_ids`, `parse`, and `fetch_and_parse` were
discussed as correction candidates; they are not implemented by this issue.

The upstream API also needs to be distinguished from the library interface.
The [API v1 schema](https://github.com/endoflife-date/endoflife.date/blob/master/api_v1/openapi.yml)
provides a product-summary list at `/products`, full product data at
`/products/full`, and individual product data at `/products/{product}`.
The list responses contain a list in `result`, whereas an individual product
response contains a product object there. Whether the library retains those
envelopes or exposes their contents is a separate design question.

## Concrete Code Examples

The first examples below quote the existing source. Subsequent examples are
review material with provisional names and abbreviated synthetic data. They
do not implement or approve a corrected interface and are not executable doctests.

### The Existing Placeholder Does Not Express Composition

The current implementation is:

```elixir
@spec fetch() :: {:ok, eol_data()} | {:error, :not_implemented}
def fetch do
  {:error, :not_implemented}
end
```

There is no separately callable retrieval operation and conversion operation
connected in this body. The error result is an intentional placeholder, but
the name and contract alone do not describe the requested operation boundaries.

The current successful usage example also begins with:

```elixir
{:ok, %{"result" => [product | _]}} = EndOfLifeDate.fetch()
%{"name" => name, "releases" => releases} = product
```

With today's placeholder, the first match raises `MatchError`. As an intended
future example, it additionally assumes a nonempty bulk response and takes its
first product. It neither discovers available IDs nor expresses which product
the caller wanted. This is a requirements gap beyond the expected lack of a
working implementation.

### A Scenario Must Include Discovery and Selection

One candidate success scenario is:

```elixir
{:ok, product_ids} = EndOfLifeDate.list_product_ids()
product_id = "elixir"
true = product_id in product_ids
{:ok, data} = EndOfLifeDate.fetch_and_parse(product_id)
```

This example makes the missing entry point visible: the caller obtains valid
IDs before selecting the one of interest. The discovery and combined functions
shown here do not exist in the current source. Their names, return contracts,
and behavior when an ID is absent still require review. The membership match
shows only the candidate success path, not a chosen error-handling policy.

### Composition Must Respect the Intermediate Result

If retrieval returns a tagged result containing a raw body, and conversion
accepts that body, an explicit candidate composition is:

```elixir
with {:ok, body} <- EndOfLifeDate.fetch(product_id),
     {:ok, data} <- EndOfLifeDate.parse(body) do
  {:ok, data}
end
```

Under those proposed contracts, `body` is the raw response and `data` is the
converted value. An error from either operation is returned by the `with`
expression; conversion runs only after successful retrieval. A combined
function would expose the same sequence through one call:

```elixir
EndOfLifeDate.fetch_and_parse(product_id)
```

By contrast, this pipeline would pass the entire tagged retrieval result to
the converter, rather than extracting its body:

```elixir
EndOfLifeDate.fetch(product_id) |> EndOfLifeDate.parse()
```

Whether that pipeline is meaningful depends on the converter's input contract.
It cannot be assumed equivalent to the `with` example. The existing `fetch/0`
contract describes decoded data, so it also cannot simply be reused as the raw
retrieval contract without a separately reviewed change.

### A General Map Type Does Not Identify the Returned Unit

The current source defines:

```elixir
@type eol_data :: %{String.t() => json_value()}
```

Both abbreviated synthetic shapes below fit that broad type, although callers
would consume their `result` fields differently:

```elixir
all_products_response = %{
  "result" => [%{"name" => "example-product", "releases" => []}]
}

single_product_response = %{
  "result" => %{"name" => "example-product", "releases" => []}
}
```

These illustrations omit response metadata and contain no real lifecycle data.
Even a map such as `%{"note" => "no lifecycle records"}` fits the current type.
The type therefore does not establish a response schema, product identity, or
whether the public result is an envelope, a product list, or one product.
The no-argument call's scope must also be defined before choosing between these
units. Passing static analysis cannot make that requirements decision.

## Open Questions

- What should product discovery return: IDs alone, or summaries with IDs and display names?
- How should callers supply a selected product ID, and what happens for an unknown ID?
- What information should the no-argument combined call return?
- What are the responsibilities and final names of retrieval, parsing or normalization, and their composition?
- Which response unit should each operation expose, and how should its type represent that unit?
- What error behavior and successful usage examples are needed for the complete workflow?

Successful usage is currently shown as an ordinary code example, not a doctest.
The existing function returns `{:error, :not_implemented}`. No successful retrieval
or parsing has been verified. Deterministic success-path tests, for example
through a replaceable retrieval boundary, remain future work. Passing Dialyzer
and compilation checks applies to the placeholder, not to the missing behavior.

## Resolution Criteria

1. Describe and review the workflow from discovering available product IDs to
   selecting one, retrieving its data, and using the converted result.
2. Define no-argument behavior, product selection, operation boundaries, returned
   data units, and error behavior, with explicit unresolved questions where needed.
3. Derive types and successful usage examples from those reviewed requirements.
4. Record the resolution separately and link it here. Track any subsequently
   authorized implementation and checks without erasing the earlier mistake.
