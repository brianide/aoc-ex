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
    settle_traces(grid, size)
    |> tap(&print(&1, size))
    |> score(size)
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

  defp score(locked, {sr, sc}) do
    for r <- 0..(sr - 1),
        c <- 0..(sc - 1),
        mult = 1 + c * 1000 + r,
        reduce: 0 do
      acc ->
        case locked[{r, c}] do
          ?| -> 2
          ?- -> 3
          ?F -> 5
          ?7 -> 7
          ?L -> 11
          ?J -> 13
          _ -> 0
        end
        |> then(&(&1 * mult + acc))
    end
  end

  defp prep(grid, {sr, sc}) do
    peri =
      for r <- 0..(sr - 1),
          {c, side} <- [{0, :left}, {sc - 1, :right}],
          not is_map_key(grid, {r, c}) do
        {{r, c}, side}
      end

    for c <- 0..(sc - 1),
        {r, side} <- [{0, :up}, {sr - 1, :down}],
        not is_map_key(grid, {r, c}),
        reduce: peri do
      acc ->
        [{{r, c}, side} | acc]
    end
    |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))
  end

  defp settle_traces(locked, size) do
    new_locks =
      find_new_elims(locked, size)
      |> Map.merge(prep(locked, size), fn _k, v1, v2 -> v1 ++ v2 end)
      |> Map.new(fn {k, v} -> {k, Enum.dedup(Enum.sort(v))} end)
      |> determine_locks()
      |> Map.merge(locked)
      |> propogate_needs()

    if new_locks == locked do
      locked
    else
      settle_traces(new_locks, size)
    end
  end

  @blocks %{
    up: {{-1, 0}, :down},
    down: {{1, 0}, :up},
    left: {{0, -1}, :right},
    right: {{0, 1}, :left}
  }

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
          not is_map_key(locked, {r, c}) do
        {{r, c}, side}
      end
    end)
    |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))
    |> Map.new(fn {k, v} -> {k, Enum.sort(v)} end)
  end

  defp propogate_needs(locked) do
    Stream.flat_map(locked, fn {{r, c}, ch} ->
      needs =
        case ch do
          ?| -> [:up, :down]
          ?- -> [:left, :right]
          ?F -> [:down, :right]
          ?7 -> [:down, :left]
          ?L -> [:up, :right]
          ?J -> [:up, :left]
          _ -> []
        end

      for dir <- needs,
          {{dr, dc}, side} = @blocks[dir],
          r = r + dr,
          c = c + dc,
          not is_map_key(locked, {r, c}) do
        {{r, c}, side}
      end
    end)
    |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))
    |> Map.new(fn {k, v} -> {k, Enum.sort(v)} end)
    |> Enum.flat_map(fn {k, v} ->
      case v do
          [:left, :right] -> [{k, ?-}]
          [:down, :up] -> [{k, ?|}]
          [:left, :up] -> [{k, ?J}]
          [:right, :up] -> [{k, ?L}]
          [:down, :left] -> [{k, ?7}]
          [:down, :right] -> [{k, ?F}]
          _ -> []
      end
    end)
    |> Map.new()
    |> Map.merge(locked)
  end

  defp determine_locks(elims) do
    for {coord, sides} <- elims, reduce: [] do
      locked ->
        case sides do
          [:left, :right] -> [{coord, ?|} | locked]
          [:down, :up] -> [{coord, ?-} | locked]
          [:left, :up] -> [{coord, ?F} | locked]
          [:right, :up] -> [{coord, ?7} | locked]
          [:down, :left] -> [{coord, ?L} | locked]
          [:down, :right] -> [{coord, ?J} | locked]
          _ -> locked
        end
    end
    |> Map.new()
  end

  def gold(_input) do
    "Not implemented"
  end

end
