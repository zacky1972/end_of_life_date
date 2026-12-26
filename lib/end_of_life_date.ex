# SPDX-FileCopyrightText: 2027 University of Kitakyushu
# SPDX-License-Identifier: Apache-2.0

defmodule EndOfLifeDate do
  @moduledoc """
  This Elixir library is being developed to work with end-of-life (EOL) and
  support lifecycle information. The planned interface of the `EndOfLifeDate`
  module provides independent functions for retrieving source data and converting
  supplied data into a common representation, together with a convenience
  function that combines both operations.
  """

  @typedoc "An Elixir representation of a JSON value, retaining string object keys."
  @type json_value ::
          nil
          | boolean()
          | number()
          | String.t()
          | [json_value()]
          | %{String.t() => json_value()}

  @typedoc "The full decoded lifecycle response; its domain schema remains provisional."
  @type eol_data :: %{String.t() => json_value()}

  @doc """
  Fetches lifecycle information from endoflife.date as Elixir data.

  The intended default source is `https://endoflife.date/api/v1/products/full`.
  A successful result contains the full decoded JSON object with string keys.
  Dates remain strings.

  This function is currently a placeholder returning `{:error, :not_implemented}`.
  Retrieval and parsing are not implemented yet. The code example below describes
  intended successful usage once they are implemented.

  ## Examples

  ```elixir
  {:ok, %{"result" => [product | _]}} = EndOfLifeDate.fetch()
  %{"name" => name, "releases" => releases} = product
  {name, releases}
  ```

  """
  @spec fetch() :: {:ok, eol_data()} | {:error, :not_implemented}
  def fetch do
    {:error, :not_implemented}
  end
end
