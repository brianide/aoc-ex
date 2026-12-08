defmodule AOC.Y2026.Day8 do
  use AOC.Solution,
    title: "Word Pass",
    url: "https://adventofcode.com/2026/day/8",
    scheme: {:shared, &parse/1, &silver/1, &gold/1},
    newline: :preserve,
    complete: false

  defmodule Parser do
    import NimbleParsec
    import AOC.Util.Combinators

    seed = skip("Seed: ") |> ascii_string([?a..?z], min: 1) |> skip("\n")
    start = skip("Password start: ") |> integer(min: 1) |> skip("\n")
    len = skip("Password length: ") |> integer(min: 1) |> skip("\n")

    defparsec :file, seed |> concat(start) |> concat(len) |> reduce({List, :to_tuple, []})
  end

  def parse(input) do
    case Parser.file(input) do
      {:ok, [res], "", _, _, _} -> res
    end
  end

  def silver({seed, start, len}) do
    ensure_length(seed, start + len)
    |> String.slice(start - 1, len)
  end

  defp ensure_length(s, ind \\ 0, rem)
  defp ensure_length(s, _ind, rem) when rem <= 0, do: s

  defp ensure_length(s, ind, rem) do
    String.slice(s, ind, ind + 1)
    |> String.reverse()
    |> then(&(s <> &1))
    |> ensure_length(ind + 1, rem - ind - 1)
  end

  def gold(_input) do
    "Not implemented"
  end

end
