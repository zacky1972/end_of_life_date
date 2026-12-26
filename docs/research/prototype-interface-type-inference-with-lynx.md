# Feasibility of Inferring Prototype Interface Constraints with Lynx

Date: 2026-12-26

Status: Preliminary feasibility assessment. No inference engine, analysis model,
Lynx setup, or checked proof has been implemented.

## Question and Preliminary Conclusion

The developer selected O1 from the
[formalization cost options](issue-0003-prototype-compilation-causes.md#countermeasure-options-and-critical-comparison)
for initial exploration and asked whether analyzing the caller could reveal the
output type of discovery and the input/output types of combined retrieval and
parsing. An indirect method combining Lynx APIs is in scope; a dedicated built-in
type-inference command is not required.

There is a plausible route: extract symbolic constraints from the caller,
generate contract candidates, and use Lynx translation and verification as a
backend for checking those candidates. The additional extraction, candidate
generation, and source-to-model correspondence are project work, not existing
Lynx features demonstrated here. The immediate result would describe what the
caller requires for successful continuation, not uniquely determine the actual
contracts of unimplemented functions.

## Caller and Information Available

The existing proposal contains:

```elixir
{:ok, product_ids} = EndOfLifeDate.list_product_ids()
product_id = "elixir"
true = product_id in product_ids
{:ok, data} = EndOfLifeDate.fetch_and_parse(product_id)
{:ok, data}
```

Local AST inspection with `Code.string_to_quoted!` confirmed this sequence in
`docs/research/prototypes/lib/discovery_and_selection.ex`. That inspection did
not infer types or execute the caller.

| Target | Constraint required for this success path | Information not determined by the caller |
| --- | --- | --- |
| Discovery output | A reply matching `{:ok, xs}`, where membership of `"elixir"` in `xs` terminates normally with `true`. | That `xs` is specifically a list of strings, or the complete range of discovery results and errors. |
| Combined-operation input | The actual argument at this call site is the string literal `"elixir"`. | Whether the operation accepts every string, other identifier forms, or any additional arguments or variants. |
| Combined-operation output | A reply matching `{:ok, value}`; `value` is returned unchanged. | The structure or meaning of EOL data. No field or payload operation constrains it here. |

For example, a list containing both `"elixir"` and a number can satisfy the
membership check, and a successful payload could be a number or a map without
changing this caller's final wrapping operation. These are logical compatibility
examples, not proposed API requirements. Outside guards, `in` uses enumeration;
the caller does not itself require a string-only list.

The success matches also do not establish that the actual functions never
return errors, raise, or fail to terminate. Those outcomes would interrupt this
path and remain part of the unresolved interface discussion.

## Lynx Facilities That Could Be Combined

The inspected upstream API provides the following building blocks:

| Facility | Role in a possible analysis driver | Limitation |
| --- | --- | --- |
| `Lynx.translate/3` | Translate selected available functions and dependencies, write their Lean definitions, and inspect the resulting program model. | Requires compiled definitions with debug information. It does not synthesize missing API implementations or domain-specific types. |
| `Lynx.var/1` | Make discovery and retrieval replies symbolic parameters of generated laws. | The variable declaration alone supplies neither an interface contract nor a proof. |
| `Lynx.verify/3` | Check generated laws and supplied Lean proofs directly, without choosing ExUnit as the entry point. | A proof or proof strategy must be provided. A failed attempt is not automatically a counterexample. |
| `:postlude`, `:debug_dir`, and `:debug` options | Add reviewed lemmas after translation and expose generated sources or compiled Lean modules for inspection. | Extra lemmas must be justified; these options do not authorize replacing unknown callees with unproved success assumptions. |
| `Lynx.Recorder` | Make a later analysis module compiled in memory available to translation. | Requires the Lynx application to be running when bytecode is recorded. It does not eliminate compilation or toolchain requirements. |

Lean's `#check` could inspect the types of translated definitions, but those
types use Lynx's representation of Erlang terms and computation results. Such
inspection is not, by itself, recovery of a contract such as a string-list
result. The missing production functions also have no translated definitions
whose types could currently be queried.

## Proposed Indirect Procedure

1. **Extract constraints from the caller AST.** Track the two return positions,
   tuple matches, the constant identifier, membership, and the forwarded payload.
   Keep inferred use-site requirements separate from chosen API assumptions.
2. **Construct a symbolic reply model.** Replace the two unavailable call results
   with symbolic reply parameters in a separate analysis model. Preserve the
   matching and membership operations. If claiming properties about call order
   or the argument supplied to retrieval, retain those events explicitly too.
   This models the caller's processing, not implementations of the two APIs.
3. **Generate contract candidates in an explicit vocabulary.** Candidate shapes
   can come from the matches, while membership needs a behavioral condition.
   Choosing proper lists or a narrower identifier type would be an additional
   domain restriction, not an automatic fact extracted from this example.
4. **Translate and check the candidates.** Translate the analysis model, then
   generate laws over symbolic replies and verify their proofs. Inspect the
   generated Lean definitions when determining how to express normal return,
   exceptions, and membership. Check report statuses rather than assuming that
   an API call completed verification successfully.
5. **Assess necessity as well as sufficiency.** Where feasible, prove that the
   candidate condition exactly characterizes successful continuation within the
   modeled domain. Otherwise report it only as a sufficient condition, with
   unresolved generality or excluded cases visible.

For example, let $d$ and $f$ denote the replies, $p_0$ the literal `"elixir"`,
and $\operatorname{MemberOK}(xs,p_0)$ mean that membership returns `true`
normally. A candidate condition extracted from this path is:

$$
P(d,f) \iff \exists xs,v,\quad
d=\mathsf{Ok}(xs) \land \operatorname{MemberOK}(xs,p_0)
\land f=\mathsf{Ok}(v).
$$

If $A$ is the reviewed reply-processing model and $U$ its explicit domain,
the stronger proposed obligation is:

$$
\forall (d,f)\in U,\quad
P(d,f) \iff \operatorname{Success}(A(d,f)).
$$

The forward implication checks adequacy; the reverse checks that a candidate
has not arbitrarily excluded successful modeled cases. Neither implication
has been checked here. Normal return and exceptions must be represented without
silently discarding failures, and an excluded or nonterminating membership case
must not be reported as covered.

The prospective API combination could have this shape:

```elixir
Lynx.translate([{ReplyModel, :run, 2}], "tmp/interface-inference")

Lynx.verify(CandidateLaws, laws,
  debug_dir: "tmp/interface-inference-laws",
  debug: :olean,
  postlude: "proof_support"
)
```

This is a schematic driver, not runnable project code: `ReplyModel`,
`CandidateLaws`, the law data and proofs, and the support directory do not exist.
Law parameters would be constructed using `Lynx.var/1`. Translation reports
distinguish success, errors, and skipped dependencies; a driver must also handle
translation or tool-execution exceptions. Proof failure remains undecided unless
a counterexample or negation is separately established.

## Critical Feasibility Assessment

The route has a concrete basis in available APIs, and this caller has few
operations from which to extract constraints. It could support an O1 experiment
on inferred caller requirements without creating canned API responses.
However, the inference frontend and proof-generation strategy remain to be
designed, and supported translation of membership must be checked in practice.

There are important limits:

- Multiple API contracts satisfy the same use site. The method cannot infer
  unobserved input cases, error variants, or EOL payload semantics without
  additional information.
- A parameterized reply model is an abstraction. Proving it does not verify
  the original program's missing callees or their external HTTP behavior.
  Source-to-model correspondence and assumptions about supplied replies remain
  explicit obligations.
- Restricting the domain can make proofs easier while losing generality. Record
  the restriction and do not present a proper-list result as covering every
  collection accepted by the original membership operation.
- Lynx cutoffs raise an exhaustion outcome. They are not arbitrary symbolic
  return values and cannot stand in for successful API replies reached by this
  path. Nor does an unproved postulate establish the intended interface.
- A checked candidate, a refuted candidate, and an unresolved proof or translation
  attempt require distinct statuses. A finite search over candidate types does
  not establish a principal contract over every possible specification.

The preliminary conclusion is therefore that an indirect, proof-backed
constraint-analysis approach is worth considering, rather than ruling it out
because there is no dedicated type-query command. Its first deliverable could
be the extracted success-path conditions and a checked characterization of the
reply model, with provenance for every added assumption. This remains a
feasibility proposal, not an implemented inference method or verified API type.

## Sources and Current Status

The API inspection used upstream revision
`e7146dad51c61b0c54799ac1e0db5cda5c3e28f8`:

- [Lynx translation, variables, verification, and options](https://github.com/josevalim/lynx/blob/e7146dad51c61b0c54799ac1e0db5cda5c3e28f8/lib/lynx.ex).
- [In-memory bytecode recording](https://github.com/josevalim/lynx/blob/e7146dad51c61b0c54799ac1e0db5cda5c3e28f8/lib/lynx/recorder.ex).
- [Elixir membership semantics](https://elixir.hexdocs.pm/Kernel.html#in/2) and [Lean interactive type inspection](https://lean-lang.org/doc/reference/latest/Interacting-with-Lean/).

Only source/API inspection and caller AST parsing were performed. No Lynx or
Lean installation, translation experiment, contract synthesis, proof execution,
mock, or prototype modification was performed. The new research page is
registered after the earlier investigation in the documentation navigation.
