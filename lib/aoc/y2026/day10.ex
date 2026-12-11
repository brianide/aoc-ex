defmodule AOC.Y2026.Day10 do
  use AOC.Solution,
    title: "Icy Expanse",
    url: "https://adventofcode.com/2026/day/10",
    scheme: {:shared, &parse/1, &silver/1, &gold/1},
    complete: false

  def parse(input) do
    for region <- String.split(input, "\n\n", strip: true) do
      {%{?@ => starts, ?S => goals, ?# => walls}, _} = AOC.Util.parse_map(region, ignore: [?.])
      {Enum.zip(starts, goals), MapSet.new(walls)}
    end
  end

  def silver(regions) do
    Enum.product_by(regions, fn {pairs, walls} ->
      Enum.sum_by(pairs, fn {start, goal} ->
        bfs(MapSet.new([start]), goal, walls)
      end)
    end)
  end

  defp bfs(queue, goal, walls), do: bfs(queue, goal, walls, 0, queue)

  defp bfs(queue, goal, walls, steps, seen) do
    if goal in queue do
      steps
    else
      queue = Stream.flat_map(queue, &neighbors(&1, walls, seen)) |> MapSet.new()
      seen = MapSet.union(seen, queue)
      bfs(queue, goal, walls, steps + 1, seen)
    end
  end

  defp neighbors({r, c}, walls, seen) do
    for {dr, dc} <- [{0, -1}, {0, 1}, {-1, 0}, {1, 0}],
        coord = {r + dr, c + dc},
        coord not in walls,
        coord not in seen do
      coord
    end
  end

  def gold(_input) do
    "Not implemented"
  end

end
