# Adopt MapSet for Product ID Discovery

Date: 2026-12-27

Status: Accepted collection representation; implementation and remaining
contract details are pending.

## Context

The [contract-options research](../research/product-discovery-and-retrieval-contract-options.md)
compares lists, sets, and a generic enumerable for product discovery. In the
current discovery and selection scenario, the caller checks whether a product
ID is present. The position of that ID does not affect the result. No current
use case requires a meaningful ordering of the normalized product-ID catalogue.

The developer has selected MapSet after reviewing this distinction. The broad
`Enumerable.t()` candidate returned by the MissingSig stub does not itself
select or verify this representation.

## Decision

Use `MapSet.t(String.t())` for the product-ID collection in a successful
`{:ok, product_ids}` result from `list_product_ids/0`.

The collection contains unique product IDs and has no ordering contract.
Callers can check membership and compare catalogues as sets. Callers needing
a stable display order explicitly sort the IDs at the presentation boundary.
Source response order is not part of this normalized collection's contract.

For example, the following synthetic collection illustrates these operations;
it is not an observed result of an upstream request:

```elixir
product_ids = MapSet.new(["elixir", "erlang"])
MapSet.member?(product_ids, "elixir") # true
Enum.sort(product_ids) # ["elixir", "erlang"]
```

This choice does not promise that discovery always includes `"elixir"`.
Retain the current function name for now; a rename is not selected here.

## Options and Critical Assessment

| Option | Benefits | Costs and disposition |
| --- | --- | --- |
| `[String.t()]` | Familiar iteration, display, and serialization; can retain source order. | Order has no established meaning for the current use. Callers needing set operations must convert. Not selected. |
| `MapSet.t(String.t())` | Expresses uniqueness and unordered membership directly; supports catalogue comparisons. | Construction has time and memory costs. Display and serialization require an explicit conversion policy. Selected for its semantics. |
| `Enumerable.t()` alone | Allows multiple collection implementations. | Leaves the concrete representation and its behavior unclear to callers. Not selected as the public collection contract. |

The choice is not a claim that MapSet is always faster or cheaper. Construction
cost and query frequency still matter. The research records implementation-based
cost estimates and their limits; [ReductionBounds issue 44](https://github.com/zacky1972/reduction_bounds/issues/44)
records where the attempted bound analysis stops. No checked complexity bound
or measured performance advantage is established by this decision.

## Consequences and Open Contracts

The returned collection is unique, but handling duplicate or malformed source
records remains a separate decision. Adopting MapSet does not authorize silently
discarding invalid records or settle whether source duplicates should be
accepted or diagnosed. Empty-catalogue behavior, errors, provider selection,
and product-ID compatibility across providers also remain to be specified.

Refine the remaining contracts and usage examples before implementing the
operations. This decision selects the discovery collection only; it does not
change `fetch_and_parse/1`, the existing prototype, the MissingSig report,
earlier research or decisions, or application source. No successful retrieval,
type inference, or formal verification is claimed.
