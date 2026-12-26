# SPDX-FileCopyrightText: 2027 University of Kitakyushu
# SPDX-License-Identifier: Apache-2.0

defmodule EndOfLifeDate.PrototypeChecks.MixProject do
  use Mix.Project

  def project do
    [
      app: :end_of_life_date_prototype_checks,
      version: "0.1.0",
      elixir: "~> 1.21-rc",
      elixirc_paths: [Path.expand("../../docs/research/prototypes/lib", __DIR__)],
      elixirc_options: [warnings_as_errors: true],
      deps: []
    ]
  end
end
