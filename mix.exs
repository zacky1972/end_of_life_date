defmodule EndOfLifeDate.MixProject do
  use Mix.Project

  def project do
    [
      app: :end_of_life_date,
      version: "0.1.0",
      elixir: "~> 1.21-rc",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      source_url: "https://github.com/zacky1972/end_of_life_date",
      package: [licenses: ["Apache-2.0"]],
      docs: docs()
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger]
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:ex_doc, "~> 0.40", only: :dev, runtime: false},
      {:dialyxir, "~> 1.4", only: [:dev, :test], runtime: false},
      {:missing_sig, github: "zacky1972/missing_sig", branch: "main"}
    ]
  end

  defp docs do
    [
      main: "readme",
      extras: documentation_extras(),
      groups_for_extras: [
        Overview: ["README.md", "LICENSE"],
        "Design Decisions": ~r"^docs/decision/",
        Research: ~r"^docs/research/",
        Issues: ~r"^docs/issues/"
      ],
      formatters: ["html"],
      before_closing_head_tag: %{html: katex_html()}
    ]
  end

  defp documentation_extras do
    # Keep research in creation order; optional historical drafts may be absent.
    research_order = [
      "docs/research/eol-information-and-use-cases.md",
      "docs/research/temporary-elixir-module-placement.md",
      "docs/research/prototype-checking-usage-examples.md",
      "docs/research/issue-0003-prototype-compilation-causes.md",
      "docs/research/prototype-interface-type-inference-with-lynx.md",
      "docs/research/missing-sig-discovery-and-selection-stub-report.md",
      "docs/research/product-discovery-and-retrieval-contract-options.md",
      "docs/research/cross-source-lifecycle-variation-and-compatibility-costs.md",
      "docs/research/application-value-of-lifecycle-semantic-distinctions.md",
      "docs/research/elixir-local-llm-and-api-library-options.md",
      "docs/research/exlemma-rubylemma-propwise-and-hex-survey.md",
      "docs/research/alloy-first-specification-validation-workflow.md"
    ]

    paths =
      [
        Path.wildcard("docs/decision/[0-9]*.md"),
        research_order,
        "docs/issues/issue-recording-policy.md",
        Path.wildcard("docs/issues/[0-9]*.md"),
        Path.wildcard("docs/**/*.md")
      ]
      |> List.flatten()
      |> Enum.filter(&File.regular?/1)
      |> Enum.uniq()

    ["README.md", {"LICENSE", title: "License"} | Enum.map(paths, &documentation_extra/1)]
  end

  defp documentation_extra(path) do
    with [_, number] <- Regex.run(~r/^(\d+)-.+\.md$/, Path.basename(path)),
         [_, title] <- Regex.run(~r/^#\s+(.+)$/m, File.read!(path)) do
      {path, title: "#{number}. #{String.trim(title)}"}
    else
      _ -> path
    end
  end

  # Use ExDoc's documented math-rendering integration.
  defp katex_html do
    ~S"""
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.19.2/dist/katex.min.css" integrity="sha384-pHXqrv3W6LFGpC4ffQEL90CJmTBI3rdcCWFOTfFiHrD3lMEY5zC3v4hYBhS2YGIi" crossorigin="anonymous">
    <script defer src="https://cdn.jsdelivr.net/npm/katex@0.19.2/dist/katex.min.js" integrity="sha384-e3vlPAvhDRdkx+oYeJja1PD+npQ2/+zdMck4nH0/fqHOCK2iDt9S3/RYjeuZwKFJ" crossorigin="anonymous"></script>
    <script defer src="https://cdn.jsdelivr.net/npm/katex@0.19.2/dist/contrib/auto-render.min.js" integrity="sha384-bjyGPfbij8/NDKJhSGZNP/khQVgtHUE5exjm4Ydllo42FwIgYsdLO2lXGmRBf5Mz" crossorigin="anonymous"></script>
    <script>
      window.addEventListener("exdoc:loaded", () => {
        renderMathInElement(document.body, {
          delimiters: [
            {left: "$$", right: "$$", display: true},
            {left: "$", right: "$", display: false},
            {left: "\\(", right: "\\)", display: false},
            {left: "\\[", right: "\\]", display: true}
          ],
          ignoredClasses: ["katex"]
        });
      });
    </script>
    """
  end
end
