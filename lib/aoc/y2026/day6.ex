defmodule AOC.Y2026.Day6 do
  use AOC.Solution,
    title: "Obscured Airfield",
    url: "https://adventofcode.com/2026/day/6",
    scheme: {:shared, &parse/1, &silver/1, &gold/1},
    complete: false

  def parse(input) do
    String.split(input, "\n")
    |> Enum.flat_map(fn line ->
      [[a] | bs] = Regex.scan(~r/\d+/, line)
      Enum.flat_map(bs, fn [b] ->
        [{a, b}, {b, a}]
      end)
    end)
    |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))
  end

  def silver(input) do
    [start | corners] = for {k, v} <- input, length(v) == 2, do: k
    path = step([start], input, corners, MapSet.new([start]))
    Enum.at(path, div(length(path), 2))
  end

  defp step([curr | _] = path, graph, corners, seen) do
    if curr in corners do
      path
    else
      n1 = for n <- graph[curr], n not in seen, do: n
      {n2, next} =
        for m <- n1, n <- graph[m], n not in seen, reduce: {MapSet.new(), nil} do
          {n2, next} ->
            if n not in n2 do
              {MapSet.put(n2, n), next}
            else
              {n2, n}
            end
        end

      seen = MapSet.union(seen, n2)
      step([next | path], graph, corners, seen)
    end
  end

  def gold(_input) do
    "Not implemented"
  end

end
