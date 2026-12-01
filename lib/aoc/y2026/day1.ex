defmodule AOC.Y2026.Day1 do
  import AOC.Read, only: [fscan: 2]

  use AOC.Solution,
    title: "",
    url: "https://adventofcode.com/2026/day/1",
    scheme: {:shared, &parse/1, &silver/1, &gold/1},
    complete: false

  def parse(input) do
    for([x] <- fscan("~d\n", input), do: x)
    |> Enum.group_by(&Function.identity/1)
    |> Enum.map(fn {k, v} -> {k, length(v)} end)
  end

  def silver(input) do
    input
    |> Enum.sort_by(fn {_, v} -> v end, :desc)
    |> Enum.take(3)
    |> Enum.product_by(fn {k, _} -> k end)
  end

  def gold(input) do
    input
    |> Enum.sort_by(fn {_, v} -> v end, :asc)
    |> Enum.take(3)
    |> Enum.product_by(fn {k, _} -> k end)
  end
end
