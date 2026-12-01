defmodule AOC.Y2026.Day1 do
  import AOC.Read, only: [fscan: 2]

  use AOC.Solution,
    title: "Dusty Shed",
    url: "https://adventofcode.com/2026/day/1",
    scheme: {:once, &parse/1, &solve/1},
    complete: true

  def parse(input) do
    for [x] <- fscan("~d", input), reduce: %{} do
      acc -> Map.update(acc, x, 1, &(&1 + 1))
    end
  end

  def solve(input) do
    for {_, xv} = x <- input, reduce: [[], []] do
      [lo, hi] ->
        lo =
          case lo do
            [{_, av} = a, b, _] when xv <= av -> [x, a, b]
            [_, _, _] -> lo
            _ -> [x | lo]
          end
        hi =
          case hi do
            [{_, av} = a, b, _] when xv >= av -> [x, a, b]
            [_, _, _] -> hi
            _ -> [x | hi]
          end
        [lo, hi]
    end
    |> Enum.map(fn ns -> Enum.product_by(ns, &elem(&1, 0)) end)
    |> List.to_tuple()
  end
end
