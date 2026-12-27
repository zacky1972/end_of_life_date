# Application Value of Lifecycle Semantic Distinctions

Date: 2026-12-27

Status: Research updated with a developer-stated CI coverage use case. The
meaning of supported coverage, detailed common model, and implementation remain
open for validation.

## Question and Scope

How much do fine distinctions in lifecycle information matter to applications
that use EOL data, including applications that supply it to an LLM for judgment?
Does the improvement in a useful decision justify the cost of interpreting,
normalizing, maintaining, and consuming those distinctions?

This is a question about the value of information for an intended use. It does
not ask an LLM to perform `fetch_and_parse/1`, compare serialization formats,
or assume that every source distinction deserves a common-model field.

The [source-variation research](cross-source-lifecycle-variation-and-compatibility-costs.md)
establishes examples of differences among official publications. Their existence
does not establish their usefulness to a particular application. The
[earlier use-case research](eol-information-and-use-cases.md#candidate-usage-scenarios)
provides candidate applications, not evidence from actual users. The
[Elixir library survey](elixir-local-llm-and-api-library-options.md) concerns
possible access to LLMs, not whether those LLMs need each distinction.

Issues 0004 and 0005 record the assistant's mistaken extraction and format
framings under `docs/issues/`. The former extraction report at
`docs/research/llm-assisted-lifecycle-extraction-and-normalization.md` is replaced
by this document, as directed by the developer. Its historical name is recorded
as plain text because that path is removed.

## Working Assessment

The value is conditional. A distinction is material when it changes the
application's appropriate action, deadline, prioritization, or decision to
withhold judgment. A difference that only changes the wording of an explanation
does not by itself demonstrate a better decision.

For some applications, a clearly defined source-reported endpoint and release
identity may suffice. Others need support capability, entitlement, distribution,
or time precision. Conversely, even useful detail need not always be normalized
into a universal field: a short source explanation might give an LLM adequate
decision material at lower maintenance cost. That possibility needs evaluation.

These are design hypotheses. No user interviews, application outcome study,
LLM experiment, or quantitative cost-benefit measurement was performed.
The developer has now supplied one concrete intended use: obtaining information
to cover currently supported versions in CI. That purpose is confirmed input
to this analysis, rather than another scenario invented by the assistant.

## Application Scenarios and Marginal Value

| Candidate application and decision | Detail likely to affect that decision | Detail that may add little under the stated scope | Cost of getting the distinction wrong |
| --- | --- | --- | --- |
| CI obtains information to cover currently supported versions (developer-stated use). | Which releases count as supported at the reference time, support scope, release granularity, and any compatibility constraints among matrix axes. | Contract-specific coverage details for environments explicitly outside the CI policy. | Required versions are omitted, obsolete versions are presented as required, or invalid combinations are mistaken for coverage. |
| A catalogue displays the endpoint reported by a selected source. | Product/release identity, which endpoint is displayed, and whether it is known. | Customer-specific extension entitlement if the catalogue makes no claim about an installation's actual coverage. | The display labels one kind of endpoint as another or presents missing information as a date. |
| A maintenance dashboard identifies releases approaching the end of ordinary security maintenance. | Security-maintenance endpoint, release mapping, and relevant time horizon. | Commercial assistance details that do not change that dashboard's criterion. | An extension date hides an approaching end of the ordinary coverage the dashboard is intended to track. |
| An operator decides whether a deployed system can continue to receive needed updates. | Actual support provider, distribution/component, required capability, and applicable coverage conditions. | Differences in labels that denote equivalent coverage for that installation. | A theoretically available extension is mistaken for coverage the installation actually receives. |
| A migration planner selects a quarter in which to begin an upgrade project. | Relevant milestone and enough precision/uncertainty for that planning horizon. | An exact day or source time-zone distinction if every plausible endpoint leads to the same planning decision. | Unjustified precision conceals uncertainty, or the wrong support phase changes the plan. |
| An automated deployment gate blocks releases after a policy deadline. | The policy's exact support definition, date boundary, applicability, and treatment of unknowns. | Other support capabilities outside the gate's explicit policy. | The system permits or blocks deployment on the wrong grounds. |
| A patch-delivery workflow decides whether maintained fixes can be deployed through its normal channel. | Whether fixes are available in the required binary/package form, for the relevant platform/distribution. | That delivery distinction may be unnecessary for an application only listing published EOL schedules. | The workflow assumes that ongoing source-only maintenance supplies its required deployable updates. |
| A reviewer explains or checks a previous lifecycle judgment. | Source references, observation context, interpreted scope, and unresolved conditions. | Fields that played no role in that judgment, provided they remain obtainable when needed. | The reasoning cannot be checked, or a newer source is mistaken for the evidence used previously. |

The CI purpose was supplied by the developer; its exact coverage policy is not
yet selected. The other entries are bounded candidate examples, not selected
requirements or claims about existing installations. EOL status alone does not establish the
presence of vulnerabilities, the safety of an installation, entitlement, or
application compatibility. An application must define what judgment it makes
from this evidence and what additional context it supplies.

## What the Surveyed Differences Actually Change

The official-source examples in the companion research illustrate situations
to test, rather than a list of fields to implement unconditionally:

- **Ordinary versus extended coverage:** Canonical's and Microsoft's published
  distinctions motivate a test of whether an application asks for a standard
  milestone or for coverage applicable to a particular installation. The
  latter needs conditions that the former may not. [S1, S2]
- **Upstream versus distribution scope:** the Python and RHEL examples motivate
  testing whether differing endpoints concern the artifact actually deployed.
  If the application is explicitly about upstream releases only, a complete
  distribution-support model can be outside its initial scope. [S3, S4]
- **Month versus day precision:** Python's month-level endpoints motivate a
  test of sensitivity to the decision horizon. Precision matters if plausible
  dates imply different actions; otherwise extra precision is not inherently
  useful, and inventing it is unjustified. [S3]
- **Different maintenance phases:** Node.js's phase schedule motivates testing
  whether an application cares about feature/bug-fix maintenance, security
  maintenance, or merely a published final endpoint. [S5]

The source publications establish the underlying distinctions. Their relative
value to these applications is project analysis, not an observed benefit.

## Developer-Stated Use: Cover Currently Supported Versions in CI

### Intended Decision and Remaining Scope

The application needs lifecycle information to determine whether its CI covers
the versions currently within its supported target set. The library can supply
decision material without itself selecting the matrix or generating a workflow.
An LLM may help a developer inspect it, but the purpose does not require an LLM.

Two meanings of support must remain distinct: maintenance supplied by the
language/runtime vendor or project, and the compatibility range promised by
the application/library being tested. The developer has not yet specified
their relationship. A consumer might intersect those ranges, or deliberately
retain legacy targets. The research must not silently choose that policy.

Likewise, covering every supported release line, every patch release, or every
compatible combination of runtime versions are different coverage claims.
Testing one selected patch per line may satisfy a reviewed line-coverage
policy, but does not establish exhaustive patch coverage. Choosing the latest
patch of each line is an option to assess, not an interpretation already
authorized by the word "cover."

### Which Semantic Differences Can Change CI Coverage?

| Distinction | Effect on this use | Provisional value and scope |
| --- | --- | --- |
| Bug-fix maintenance versus security-only maintenance | A security-maintained line may still belong in the required target set after ordinary bug fixes stop. | Material when the selected policy includes it; collapsing all support to "active bug fixes" can omit required lines. |
| Upstream maintenance versus vendor/distribution or extended coverage | The same version label can denote differently maintained environments. | Material if those environments are supported CI targets; otherwise their detailed contracts need not be normalized for this use. |
| Stable release, prerelease, and ended maintenance | A forward-compatibility preview is not automatically part of the currently maintained stable target set. | Requires an explicit inclusion policy and labeling, rather than silently treating all installable releases as supported. |
| Release-line versus patch identity | A representative patch and all patches imply different numbers of jobs and coverage guarantees. | Material to the meaning of "all versions"; decide the granularity before defining completeness. |
| Reference time, future schedules, and uncertain endpoints | A transition can change target membership; a future or stale record does not automatically describe current maintenance. | Retain enough evidence to resolve membership or report uncertainty. Day precision matters only when it can change inclusion at the evaluation time. |
| Cross-version compatibility | Individually eligible versions need not form runnable combinations. | Material to a multi-axis matrix, but it is additional compatibility information, not derivable from EOL status alone. |
| Artifact and runner availability | A maintained version may not be installable on the selected runner using the chosen setup mechanism. | Keep an unavailable required target visible; availability is not itself the lifecycle definition of support. |
| Labels and policy detail that never change eligibility or a supported combination | They can add explanation without adding a different required job. | Lower marginal value for matrix selection; preserve access to source explanations rather than assuming every detail needs a shared field. |

The inspected Elixir documentation distinguishes bug-fix and security-only
maintenance and separately lists compatible OTP ranges. It also records
patch-specific compatibility additions. [S6] These are direct reasons to avoid
equating a lifecycle endpoint with a complete CI compatibility model. OTP's
own support/compatibility policy supplies additional context; it should not
be replaced by Elixir's policy. [S7]

The setup-beam documentation separately describes runner/runtime combinations,
version matching, prerelease selection, and resolved versions. [S8] A successful
version lookup therefore does not alone establish the intended matrix or
complete lifecycle coverage.

### Synthetic Coverage Example for Validation

Consider a policy that explicitly includes stable upstream lines with either
bug-fix or security maintenance and excludes extension-only environments and
prereleases. This is an example policy, not the project's accepted policy.

| Supplied release-line fact | Expected eligibility under that example policy |
| --- | --- |
| Line A receives bug fixes and security fixes. | Include. |
| Line B receives security fixes only. | Include; omitting this distinction can create a coverage gap. |
| Line C has only conditional vendor-extension coverage. | Exclude from this stated policy, without claiming it lacks all possible support. |
| Line D has ended the maintenance relevant to this policy. | Exclude. |
| Line E is a prerelease. | Outside the required stable set; preview testing is a separate choice. |
| Line F has unresolved current-maintenance status. | Do not silently drop it or claim that coverage is complete. Apply a separately reviewed uncertainty policy. |

Suppose an existing CI includes A but not B. Under this policy, the material
finding is a missing target for B. Representing every commercial-assistance
term for C does not improve that finding if C is outside the intended scope.

For an Elixir/OTP matrix, completeness also needs a declared criterion. One
compatible job for each selected Elixir line and one for each selected OTP
line can cover both axes without testing every compatible pair. Pairwise
exhaustiveness is a stronger, more expensive requirement. Neither can be
claimed from the other, and lifecycle data cannot establish that tests passed.

### Critical Comparison of Selection Policies

| Candidate policy | Benefit | Cost or risk against the stated CI purpose |
| --- | --- | --- |
| Test only the latest stable version. | Small matrix and low execution cost. | Does not cover other supported lines if the intended scope includes them. |
| Test every release that is still installable. | May expose legacy compatibility. | Availability is not maintenance; this can add targets unrelated to the intended supported-version scope. |
| Test lines with currently available upstream maintenance, including security-only maintenance where intended. | Directly addresses a defined maintained-line scope. | Requires an explicit support criterion, reference time, and project compatibility constraints; it does not settle patch or combination coverage. |
| Include distribution/extension-maintained environments as well. | Fits applications that promise those environments. | Adds identity, coverage-condition, compatibility, and provisioning work. Unjustified if the application does not target them. |

The analysis favors a bounded, explicit policy over collecting every available
support distinction. It does not choose between these policies on the
developer's behalf. A line-level maintained set is a useful candidate for
validation, not a substitute for clarifying the requested exhaustiveness.

### Scope Implications: What Might Not Need to Be Built

This use gives a concrete reason to investigate release identity, current
maintenance scope, security-only eligibility, and evidence of the relevant
policy. It does not by itself justify a universal contract-entitlement engine,
a complete ontology of commercial support, or a CI-workflow generator inside
the library. Those become candidates only if reviewed scenarios require them.

Patch resolution, compatibility tables, and runner availability can be separate
inputs or responsibilities. Keeping them separate avoids promising that
`fetch_and_parse/1` alone determines every valid CI job. No separation is
implemented by this research.

For repeatable CI, assess a recorded source/policy snapshot against a live
lookup. A live lookup reflects changes sooner but can change the target set
between runs; a reviewed snapshot makes a run explainable but needs refresh.
Neither retrieval failure nor unknown lifecycle information should silently
turn into an empty required set. Failing generation, using a labeled previous
snapshot, or requesting review are alternatives whose policy remains open.

The next validation cases should include a security-only line, an ended line,
a new stable line, an optional preview, an unavailable required artifact, an
incompatible pair, and unresolved maintenance data. Check both missing-target
and unnecessary-target outcomes before deciding which detailed meanings to
normalize. No workflow, library API, or matrix has been implemented or run.

## An Example Where Detail Helps, and One Where It May Not

Consider a synthetic release with ordinary security maintenance ending in
2030 and conditional extension coverage available until 2032.

For a display explicitly labeled "end of ordinary security maintenance," the
2030 endpoint can answer the question. Normalizing every contract condition
of the extension may add no value to that display.

For "may this deployed system rely on updates until 2031?", the later date
alone is inadequate. Extension eligibility and the installation's coverage
matter. If they are unknown, an appropriate result can be a request to check
coverage, rather than an unconditional yes or no.

An LLM supplied with a short explanation of those conditions might reach that
second conclusion without every condition being a common-model field. A
deterministic application rule may instead need a normalized condition it can
evaluate. This difference in consumers affects the value of normalization.
Neither approach has been demonstrated on this synthetic example.

## Critical Comparison of Ways to Supply Judgment Material

| Option | Benefits | Drawbacks and maintenance cost | Where it may fit |
| --- | --- | --- | --- |
| Minimal common facts with an explicitly bounded endpoint meaning | Small interpretation and maintenance surface; easy to explain the supported question. | Cannot answer broader coverage questions reliably if it discards relevant distinctions. A generic unlabeled EOL date is not a sufficient definition. | Narrow catalogues and alerts with a reviewed, explicit criterion. |
| Common facts plus source-specific explanations and provenance | An LLM or human can consider conditions without the library maintaining an exhaustive shared ontology. | Interpretation burden moves to the consumer. Consistency and reproducibility of judgments need evaluation; extra text may be irrelevant to some tasks. | Advisory or exploratory applications where a reviewed explanation can be sufficient. |
| Normalize all identified distinctions before returning data | Supports deterministic queries and systematic comparison of the modeled concepts. | Highest initial and continuing mapping burden. It can over-model distinctions that never affect the intended use, while still missing new source concepts. More fields do not guarantee a better judgment. | Broad rule-driven applications only if their requirements justify this scope. |
| Normalize the distinctions required by selected applications, retaining access to explanations/evidence | Concentrates maintenance on decisions the product actually supports and leaves other material inspectable. | Requires an explicit supported-scenario boundary and a policy for questions outside it. Later scenarios may require model evolution. | A promising initial approach for validation, without committing to particular fields. |

The fourth option is a research recommendation to evaluate, not an adopted
contract. The second is an important comparator when LLMs are consumers.
Source explanations and common-model fields are alternative ways of conveying
some distinctions; removing a structured field need not mean removing its
underlying information entirely.

## Assessing the Value When the Consumer Is an LLM

Compare three information conditions for the same application question:

1. Reviewed minimal common facts with explicitly stated scope.
2. Those facts plus relevant original/source-specific explanations.
3. Those facts plus detailed common semantic distinctions.

The comparison is about information and interpretation work, not JSON versus
Markdown. Keep unrelated facts, task instructions, and model settings fixed.
Use reviewed expectations identifying which distinctions should change an
action or require uncertainty. Include cases where the extra detail should
make no difference, so the evaluation does not reward verbosity or blanket
caution.

Measure whether added information prevents a material error, changes the
appropriate recommendation, improves prioritization, or enables a justified
decision. Also assess whether it introduces confusion, unnecessary review,
or unsupported conclusions. A longer or more qualified answer is not
automatically more useful, and a change of answer is not automatically an
improvement.

For a deterministic consumer, compare the corresponding application outcomes
under its reviewed rules rather than requiring an LLM experiment. In both
cases, include development, interpretation, ongoing source-policy changes,
review, and consumption costs. The existence of semantic differences alone
does not provide a numerical estimate of their decision value.

## Next Validation Work and Open Questions

Start with the developer-stated CI scenario and specify what "supported" and
"cover" mean: whose maintenance, which release granularity, which combinations,
which project constraints, and which reference time. Review the uncertainty
and data-refresh policies. Other scenarios remain candidates for later review.
For each supported use, identify
which source distinctions can change that decision by comparing otherwise
similar cases.

Then compare minimal facts, facts with explanations, and normalized detail.
Record a reason to include each common distinction in terms of a supported
decision, or keep its value unresolved. Do not require exhaustive source
equivalence before establishing which equivalences the application needs.

The remaining question is not whether lifecycle information has subtle meanings;
the source survey already supplies examples. It is which subtleties are worth
handling for the applications this library intends to support. CI coverage is
now a developer-stated intended use, while its detailed selection policy remains
open. No gain in judgment accuracy or maintenance efficiency has been measured.

## Primary Sources

These official publications were inspected in the companion source-variation
study on 2026-12-27. They motivate the semantic examples, not empirical claims
about application or model performance.

- [S1: Ubuntu coverage and release cycle](https://ubuntu.com/about/release-cycle).
- [S2: Microsoft lifecycle definitions](https://learn.microsoft.com/en-us/lifecycle/definitions).
- [S3: Python version status and phase definitions](https://devguide.python.org/versions/).
- [S4: RHEL Application Streams lifecycle](https://access.redhat.com/support/policy/updates/rhel-app-streams-life-cycle).
- [S5: Node.js Release Working Group](https://github.com/nodejs/Release).
- [S6: Elixir compatibility and maintenance policy](https://elixir.hexdocs.pm/compatibility-and-deprecations.html), inspected for this CI addition on 2026-12-27; the served page displayed 1.20.5. Its examples are evidence of policy distinctions, not a selected current CI matrix.
- [S7: Erlang/OTP support and compatibility policy](https://www.erlang.org/doc/system/misc.html), inspected for this CI addition on 2026-12-27; displayed OTP 29.2.1.
- [S8: setup-beam maintainer documentation](https://github.com/erlef/setup-beam), inspected for this CI addition on 2026-12-27. No action installation or workflow execution was performed.
