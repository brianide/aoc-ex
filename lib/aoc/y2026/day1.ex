defmodule AOC.Y2026.Day1 do
  import AOC.Read, only: [fscan: 2]

  use AOC.Solution,
    title: "Dusty Shed",
    url: "https://adventofcode.com/2026/day/1",
    scheme: {:shared, &parse/1, &solve(3, &1), &solve(-3, &1)},
    complete: true

  def parse(input) do
    for [x] <- fscan("~d", input), reduce: %{} do
      acc -> Map.update(acc, x, 1, &(&1 + 1))
    end
    |> Enum.sort_by(fn {_, v} -> v end, :asc)
  end

  def solve(count, input) do
    input
    |> Enum.take(count)
    |> Enum.product_by(fn {k, _} -> k end)
  end
end
