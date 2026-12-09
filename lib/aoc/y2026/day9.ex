defmodule AOC.Y2026.Day9 do
  use AOC.Solution,
    title: "Peaceful Parlor",
    url: "https://adventofcode.com/2026/day/9",
    scheme: {:shared, &parse/1, &silver/1, &gold/1},
    complete: false

  def parse(input) do
    {groups, size} = AOC.Util.parse_map(input, ignore: [?.])

    for {ch, coords} <- groups,
        coord <- coords,
        reduce: %{} do
      acc -> put_in(acc[coord], ch)
    end
    |> then(&{&1, size})
  end

  def silver({grid, size}) do
    elims = prep(grid, size)
    settle_traces(grid, elims, size)
    |> inspect(charlists: :as_lists)
  end

  # Determine eliminations from locked-in elements
  # Assess new lock-ins
  # Repeat, with new lock-ins only

  defp print(locked, {sr, sc}) do
    for r <- 0..(sr - 1), c <- 0..(sc - 1), reduce: [] do
      acc ->
        acc = [Map.get(locked, {r, c}, ?.) | acc]
        acc = if c == sc - 1, do: [?\n | acc], else: acc
        acc
    end
    |> Enum.reverse()
    |> IO.puts()
  end

  defp prep(grid, {sr, sc}) do
    peri =
      for r <- 0..(sr - 1),
          {c, side} <- [{0, :left}, {sc - 1, :right}],
          {r, c} not in grid do
        {{r, c}, side}
      end

    for c <- 0..(sc - 1),
        {r, side} <- [{0, :up}, {sr - 1, :down}],
        {r, c} not in grid,
        reduce: peri do
      acc -> [{{r, c}, side} | acc]
    end
    |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))
    |> Map.new(fn {k, v} -> {k, Enum.sort(v)} end)
  end

  @blocks %{
    up: {{-1, 0}, :down},
    down: {{1, 0}, :up},
    left: {{0, -1}, :right},
    right: {{0, 1}, :left}
  }

  defp settle_traces(locked, elims, size) do
    print(locked, size)
    elims =
      find_new_elims(locked, size)
      |> Map.merge(elims, fn _k, v1, v2 -> Enum.sort(v1 ++ v2) end)

    {new_locks, elims} = determine_locks(elims)

    if map_size(new_locks) == 0 do
      locked
    else
      locked = Map.merge(locked, new_locks)
      elims = Map.filter(elims, fn {coord, _} -> coord not in locked end)
      print(locked, size)
      # settle_traces(locked, elims, size)
    end
  end

  defp find_new_elims(locked, {sr, sc}) do
    Stream.flat_map(locked, fn {{r, c}, ch} ->
      dirs =
        case ch do
          ?# -> [:up, :down, :left, :right]
          ?| -> [:left, :right]
          ?- -> [:up, :down]
          ?F -> [:up, :left]
          ?7 -> [:up, :right]
          ?L -> [:down, :left]
          ?J -> [:down, :right]
        end

      for dir <- dirs,
          {{dr, dc}, side} = @blocks[dir],
          r = r + dr,
          c = c + dc,
          r >= 0 and r < sr,
          c >= 0 and c < sc,
          {r, c} not in locked do
        {{r, c}, side}
      end
    end)
    |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))
    |> Map.new(fn {k, v} -> {k, Enum.sort(v)} end)
  end

  defp determine_locks(elims) do
    for {coord, sides} = entry <- elims, reduce: {[], []} do
      {locked, open} ->
        case sides do
          [:left, :right] -> {[{coord, ?|} | locked], open}
          [:down, :up] -> {[{coord, ?-} | locked], open}
          [:left, :up] -> {[{coord, ?F} | locked], open}
          [:right, :up] -> {[{coord, ?7} | locked], open}
          [:down, :left] -> {[{coord, ?L} | locked], open}
          [:down, :right] -> {[{coord, ?J} | locked], open}
          _ -> {locked, [entry | open]}
        end
    end
    |> case do
      {locked, open} -> {Map.new(locked), Map.new(open)}
    end
  end

  def gold(_input) do
    "Not implemented"
  end

end
