# Elixir Libraries for Local LLMs and LLM APIs

Date: 2026-12-27

Status: Research and options for developer review. No library or model has
been selected, added as a dependency, installed, or exercised by this study.

## Purpose and Evidence

Identify Elixir libraries for delivering an already-produced result from
`fetch_and_parse/1` to a hosted or local LLM. The
[application-value research](application-value-of-lifecycle-semantic-distinctions.md)
asks which semantic distinctions improve an intended application's decisions. The
[source-variation study](cross-source-lifecycle-variation-and-compatibility-costs.md)
explains the support scope, uncertainty, and provenance those results must retain.

This document has been rewritten following the developer's scope correction.
The earlier framing emphasized extracting lifecycle records with an LLM.
The current question is how an Elixir application supplies lifecycle data to
the LLM as context or a tool result. Transport features do not determine the
decision value of fine-grained EOL semantics. Model-generated answer validation
is a separate concern. The associated mistake is recorded in
[issue 0004](../issues/0004-confused-llm-consumption-with-extraction.md).

Inspect Hex package/release metadata, maintainer documentation, and official
repositories. This is a representative survey of six packages, not an exhaustive
catalogue or an execution benchmark. Feature descriptions report documented
interfaces; assessments of fit and cost are project judgments.

## Three Different Integration Levels

| Level | What runs where | Examples in this survey |
| --- | --- | --- |
| Hosted API client/abstraction | Elixir sends requests to an external inference service. | ReqLLM, Instructor, LangChain. |
| Client for a self-hosted inference server | Elixir calls a separately managed server; model loading and inference belong to that server. | Ollama, Ollixir, and local-server adapters in the libraries above. |
| In-application inference integration | Elixir/Nx manages a supported model and serving, with computation performed by its backend. | Bumblebee with Nx.Serving and an appropriate backend such as EXLA. |

These are not mutually exclusive product categories. A chain can call a client
or a Bumblebee serving. An HTTP client does not install a server or supply model
weights. Also, a localhost endpoint alone does not prove local computation:
Ollixir's documentation describes cloud-model access through a local Ollama
server. Inspect the chosen model and deployment path. [P7]

## Package Metadata Snapshot

The following versions are the `latest_stable_version` values returned by
Hex's package API on 2026-12-27. Dates are the corresponding release insertion
dates, not an assessment of maintenance quality. Elixir constraints and license
labels are package metadata; transitive dependencies can impose additional
requirements. [H1-H6]

| Hex package | Version | Release date | Elixir constraint | License label |
| --- | --- | --- | --- | --- |
| `req_llm` | 1.33.0 | 2026-12-17 | `~> 1.15` | Apache-2.0 |
| `langchain` | 0.18.0 | 2026-12-22 | `~> 1.17` | Apache-2.0 |
| `instructor` | 0.1.0 | 2025-02-09 | `~> 1.15` | MIT |
| `ollama` | 0.9.0 | 2025-09-10 | `~> 1.13` | Apache-2.0 |
| `ollixir` | 0.2.1 | 2026-12-06 | `~> 1.15` | MIT |
| `bumblebee` | 0.8.0 | 2026-09-22 | `~> 1.15` | Apache-2.0 |

Repository default-branch documents can describe work beyond a published
release. Version-specific behavior must be checked in the selected artifact
before installation. In particular, some versioned HexDocs URLs were not
readable through the web tool. The readable Bumblebee text API page displayed
0.7.1, whereas Hex reported 0.8.0; the repository README supplied additional
architecture context. These are separate observations, not proof that every
described feature exists in every version above.

## Critical Comparison for Supplying Results to an LLM

| Candidate and documented role | Benefits for this task | Costs, limits, and questions before adoption |
| --- | --- | --- |
| ReqLLM: common generation/response interfaces and an Ollama provider using its OpenAI-compatible route. [P1, P2] | Candidate for sending the same lifecycle projection to hosted and local API models and retaining usage/provider metadata. | Check how each selected adapter carries message content and tool results. A unified request surface does not establish identical model interpretation or backend feature support. |
| Instructor: Ecto-based models and changeset validation for generated responses; adapters include hosted APIs, Ollama, llama.cpp, and vLLM. [P3, P4] | Useful if a separate requirement is to receive a typed answer from the LLM after it reads lifecycle data. | Its principal benefit addresses the opposite data direction. It is not justified merely to send a map/struct to an LLM; response validators do not validate the supplied tool result automatically. |
| LangChain: chat-model components, tools, and chains, including Bumblebee/Nx.Serving integration. [P5, P6] | Candidate when the LLM itself selects products or calls library operations and needs a managed tool/conversation flow. | Adds orchestration state and conventions. More machinery than passing known data in one request requires; inspect exact adapter/tool-message behavior before adoption. |
| Ollama (`ollama-ex`): native Ollama chat/completion client with streaming and model operations. [P8] | Direct local-server option for supplying serialized lifecycle data in messages. | Provisioning the server/model and any hosted-provider abstraction remain separate. Tool flow and context handling must match the selected server/model. |
| Ollixir: native and compatibility-route Ollama client with server/model operations and transport response structs. [P7] | Candidate when those server controls or route-specific operations are needed alongside supplying context. | A transport response struct is not the common lifecycle model or its input serialization. An Ollama compatibility route does not make the client a general client for every hosted service. |
| Bumblebee: supported model architectures on Axon/Nx with text-generation servings and optional EXLA execution. [P9, P10] | Candidate when the application must own model execution and can supply the lifecycle document in a suitable prompt. | Requires supported models/tokenizers, backend resources, serving, and model-specific chat formatting. Merely consuming a library result does not establish a need to own that inference stack. |

The `ollama` package is an Elixir community client; it is distinct from the
Ollama inference server and the server's official documentation. A small Hex
version number or an older publication date alone does not establish that a
project is unsuitable or unmaintained. No issue-response or release-quality
audit was performed.

### Input Representation and Generated Output Are Separate

For this task the application encodes the lifecycle record and the LLM reads
it. JSON-schema constrained generation, Instructor response models, and ReqLLM
output descriptors concern what comes back from the model. They are not a
prerequisite for supplying a JSON document as input and do not choose the
native map-versus-struct contract.

OpenAI documents application-selected tool-result formats, including JSON or
plain text; Anthropic documents string/content-block tool results. [P12, P13]
The corresponding outer envelope is adapter-specific. A library candidate
must retain tool-call identity and success/error state when using that flow.
An ordinary context-message flow instead needs clearly delimited lifecycle
data and instructions defining its interpretation.

Structured generated answers may become a useful later requirement, but
should be compared separately. In particular, a typed answer or completed
transport response does not prove that the model respected a month-only date,
an unknown applicability condition, or the supplied source references.

## Dependency and Operational Costs

Published release metadata shows that Instructor and LangChain have Ecto
dependencies, ReqLLM includes schema/model-catalog and transport dependencies,
and the two native Ollama clients use Req and JSON-related dependencies.
Bumblebee brings Axon/Nx, model-file, and tokenizer dependencies; a chosen
execution backend adds its own requirements. These are different forms of
coupling, not a measured ranking of package size or speed. [H1-H6]

Compare the same operational responsibilities for any candidate:

- Preserve requested/resolved model identity, the exact lifecycle projection
  supplied, prompt/schema versions, returned answer, errors, and usage metadata.
- Bound total attempts and elapsed time across HTTP retries, generation retries,
  validation repair, tool loops, and fallback. Multiple layers can multiply
  attempts; inspect their actual configuration before estimating cost.
- Decide whether fallback to another model or from local to hosted inference
  is allowed. Record it rather than silently changing execution assumptions.
- For local inference, budget model loading, memory, queueing, concurrency,
  quantization/backend support, and deployment updates.
- Keep vendor message/response wrappers outside the common lifecycle model.
  Changing a client should not require changing the meaning of the function's
  native result. The application-value study, rather than client selection,
  should determine which lifecycle distinctions are worth conveying.

No dependency-resolution run, compilation against the project's Elixir/OTP,
live API request, local inference, or cost measurement was performed for these
packages. Existing documentation generation does not verify those integrations.

## Options for a First Evaluation

| Intended experiment | Candidate approach | Critical question |
| --- | --- | --- |
| Give hosted and local models the same lifecycle JSON and question. | ReqLLM as a common client, or provider-specific clients behind a small application boundary. | Does the client preserve the intended content and expose usage, failures, and backend differences? |
| Read known lifecycle data without a tool loop. | A single context/message request through the selected client. | Is a larger orchestration framework needed for this use case at all? |
| Let the model request discovery and then a selected product. | LangChain or an explicitly managed client tool loop. | Are tool identifiers, result serialization, error state, and context history handled correctly? |
| Inspect Ollama behavior and server controls directly. | Compare `ollama` and Ollixir on the same native route. | Which wrapper supplies the reviewed input with less additional integration work? |
| Require a typed model-generated answer after reading the result. | Consider Instructor or structured-output features as a separate layer. | Does that requirement justify additional schemas/dependencies beyond the input serializer? |
| Own inference execution within an Nx application. | Bumblebee with a supported model and backend. | Is ownership of the execution stack an actual requirement and feasible within the hardware budget? |

For delivering results to both hosted and local APIs, ReqLLM and a direct
Ollama-client approach are reasonable alternatives to investigate. LangChain
becomes more relevant if the validated scenario includes tool orchestration.
Instructor addresses a separate typed-answer requirement; it should not be
preferred merely because the function returns structured data. Bumblebee is
an execution-architecture choice. No library is selected by this shortlist.

## Proposed Usage Validation Before Installation

Describe the same developer workflow and expected outcomes for each shortlisted
approach. Use supplied common-model results and reviewed questions/expected
answers before creating a runnable integration. Include an ordinary release,
a month-only endpoint, conditional extension coverage, ambiguous identity,
missing information, and an acquisition error. This evaluates consuming the
result, not having an LLM extract it from a source page.

Show how the application encodes and supplies the result, receives an answer,
and handles an incomplete answer, timeout, or model/server unavailability.
For tool use, show how success and acquisition errors are returned to the
specific call. Inspect what content and usage metadata remain available.
Function names and error types must come from the selected artifact's API
when generating those examples; this survey does not invent a shared contract.

Only after developer validation and direction should a bounded execution study
install a candidate and evaluate reviewed cases. Separate ordinary compilation
checks from evidence that model answers preserve the supplied facts and
uncertainty. Keep reviewed expectations, observed answers, and any future
formal properties identifiable as different evidence.

## Primary References and Snapshot Details

Consulted on 2026-12-27. Hex package metadata and the matching release endpoint
were read directly. The release endpoint form is
`https://hex.pm/api/packages/<package>/releases/<version>` using the versions
in the table above.

- [H1: ReqLLM package metadata](https://hex.pm/api/packages/req_llm).
- [H2: LangChain package metadata](https://hex.pm/api/packages/langchain).
- [H3: Instructor package metadata](https://hex.pm/api/packages/instructor).
- [H4: Ollama package metadata](https://hex.pm/api/packages/ollama).
- [H5: Ollixir package metadata](https://hex.pm/api/packages/ollixir).
- [H6: Bumblebee package metadata](https://hex.pm/api/packages/bumblebee).
- [P1: ReqLLM Ollama provider](https://req-llm.hexdocs.pm/ReqLLM.Providers.Ollama.html), displayed 1.33.0.
- [P2: ReqLLM output descriptors and validation](https://req-llm.hexdocs.pm/1.33.0/ReqLLM.Output.html), displayed 1.33.0.
- [P3: Instructor response models and options](https://instructor.hexdocs.pm/Instructor.html), displayed 0.1.0.
- [P4: Instructor adapters](https://instructor.hexdocs.pm/api-reference.html) and [Ollama example](https://instructor.hexdocs.pm/ollama.html), displayed 0.1.0.
- [P5: LangChain repository README](https://github.com/brainlid/langchain/blob/main/README.md), default-branch file, blob `d8e23b93c8de7224eacc9cc1bfa5092c7f1a3685`.
- [P6: LangChain Bumblebee adapter](https://langchain.hexdocs.pm/LangChain.ChatModels.ChatBumblebee.html), displayed 0.18.0.
- [P7: Ollixir repository README](https://github.com/nshkrdotcom/ollixir/blob/main/README.md), default-branch file describing 0.2.1, blob `9fba671d83b345db639c48961b43af73c1804d65`.
- [P8: Ollama Elixir client](https://ollama.hexdocs.pm/Ollama.html), displayed 0.9.0; repository [lebrunel/ollama-ex](https://github.com/lebrunel/ollama-ex).
- [P9: Bumblebee repository README](https://github.com/elixir-nx/bumblebee/blob/main/README.md), default-branch file, blob `61253ab21223bc3421066ce4d2e448138b0c733f`.
- [P10: Bumblebee text API](https://bumblebee.hexdocs.pm/Bumblebee.Text.html), displayed 0.7.1; used for conceptual generation/serving behavior, not proof of the 0.8.0 artifact's complete API.
- [P11: Ollama server structured-output guide](https://docs.ollama.com/capabilities/structured-outputs).
- [P12: OpenAI function-call result formatting](https://developers.openai.com/api/docs/guides/function-calling).
- [P13: Anthropic tool-result handling](https://platform.claude.com/docs/en/agents-and-tools/tool-use/handle-tool-calls).

Blob IDs identify file contents, not commit revisions. These records support
traceability of the investigation; they do not substitute for a selected package
lockfile, server version, model digest, and execution record.
