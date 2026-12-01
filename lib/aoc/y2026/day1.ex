defmodule AOC.Y2026.Day1 do
  import AOC.Read, only: [fscan: 2]

  use AOC.Solution,
    title: "Dusty Shed",
    url: "https://adventofcode.com/2026/day/1",
    scheme: {:shared, &parse/1, &solve(:asc, &1), &solve(:desc, &1)},
    complete: true

  def parse(input) do
    for([x] <- fscan("~d\n", input), do: x)
    |> Enum.group_by(&Function.identity/1)
    |> Enum.map(fn {k, v} -> {k, length(v)} end)
  end

  def solve(order, input) do
    input
    |> Enum.sort_by(fn {_, v} -> v end, order)
    |> Enum.take(3)
    |> Enum.product_by(fn {k, _} -> k end)
  end
end
