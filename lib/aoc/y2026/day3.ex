defmodule AOC.Y2026.Day3 do
  use AOC.Solution,
    title: "Foggy Forest",
    url: "https://adventofcode.com/2026/day/3",
    scheme: {:shared, &parse/1, &silver/1, &gold/1},
    complete: false

  def parse(input) do
    AOC.Util.parse_map(input)
    |> case do
      {%{?# => coords}, _} -> MapSet.new(coords)
    end
  end

  def silver(input) do
    input
    |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))
    |> Enum.sum_by(fn {r1, cols} ->
      for {c1, c2} <- AOC.Util.all_pairs(Enum.sort(cols)),
          diff = c2 - c1,
          r2 = r1 + diff,
          {r2, c1} in input,
          {r2, c2} in input,
          reduce: 0 do
        count ->
          count + 1
      end
    end)
  end

  def gold(_input) do
    "Not implemented"
  end

end
