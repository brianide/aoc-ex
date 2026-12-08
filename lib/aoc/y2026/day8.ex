defmodule AOC.Y2026.Day8 do
  import AOC.Read, only: [fscan: 2]

  use AOC.Solution,
    title: "Word Pass",
    url: "https://adventofcode.com/2026/day/8",
    scheme: {:shared, &parse/1, &silver/1, &gold/1},
    complete: false

  def parse(input) do
    case fscan("Seed: ~s\nPassword start: ~d\nPassword length: ~d", input) do
      [[seed, start, len]] -> {String.to_charlist(seed), start, len}
    end
  end

  def silver({seed, start, len}) do
    {s, ind} = grow(seed, start + len)
    Enum.slice(s, start - ind - 1, len)
    |> List.to_string()
  end

  defp grow(s, ind \\ 0, rem)
  defp grow(s, ind, rem) when rem <= 0, do: {s, ind}

  defp grow(s, ind, rem) do
    IO.inspect(length(s))
    Enum.slice(s, 0, ind + 1)
    |> Enum.reverse()
    |> then(&(tl(s) ++ &1))
    |> grow(ind + 1, rem - ind - 1)
  end

  def gold({seed, start, len}) do
    {s, ind} = grow(seed, start + 100000000000000 + len)
    Enum.slice(s, start - ind - 1, len)
    |> List.to_string()
  end

end
