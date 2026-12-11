defmodule AOC.Y2026.Day9 do
  use AOC.Solution,
    title: "Peaceful Parlor",
    url: "https://adventofcode.com/2026/day/9",
    scheme: {:chain, &parse/1, &silver/1, &gold/2},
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
    solved = settle_traces(grid, size)
    {score(solved, size), solved}
  end

  @unimap %{
    ?| => "┃",
    ?- => "━",
    ?F => "┏",
    ?7 => "┓",
    ?L => "┗",
    ?J => "┛",
    ?. => ".",
    ?# => "▓"
  }

  defp print(locked, {sr, sc}) do
    for r <- 0..(sr - 1), c <- 0..(sc - 1), reduce: [] do
      acc ->
        acc = [@unimap[Map.get(locked, {r, c}, ?.)] | acc]
        # acc = [Map.get(locked, {r, c}, ?.) | acc]
        if c == sc - 1, do: ["\n" | acc], else: acc
    end
    |> Enum.reverse()
    |> Enum.join()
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

  def gold({_, size}, grid) do
    print(grid, size)
    trace_to_exit({0, 0}, {1, 0}, grid)
    |> inspect()
    # ""
  end

  # {0, 0} from {1, 0}

  defp add({r1, c1}, {r2, c2}), do: {r1 + r2, c1 + c2}
  defp sub({r1, c1}, {r2, c2}), do: {r1 - r2, c1 - c2}

  defp trace_to_exit(p, from, grid) do
    case {grid[p], sub(from, p)}  do
      {nil, _} -> {p, from}
      {?F, {1, 0}} -> trace_to_exit(add(p, {0, 1}), p, grid)
      {?F, {0, 1}} -> trace_to_exit(add(p, {1, 0}), p, grid)
      {?7, {1, 0}} -> trace_to_exit(add(p, {0, -1}), p, grid)
      {?7, {0, -1}} -> trace_to_exit(add(p, {1, 0}), p, grid)

      {?L, {-1, 0}} -> trace_to_exit(add(p, {0, 1}), p, grid)
      {?L, {0, 1}} -> trace_to_exit(add(p, {-1, 0}), p, grid)
      {?J, {-1, 0}} -> trace_to_exit(add(p, {0, -1}), p, grid)
      {?J, {0, -1}} -> trace_to_exit(add(p, {-1, 0}), p, grid)

      {?-, {0, -1}} -> trace_to_exit(add(p, {0, 1}), p, grid)
      {?-, {0, 1}} -> trace_to_exit(add(p, {0, -1}), p, grid)
      {?|, {-1, 0}} -> trace_to_exit(add(p, {1, 0}), p, grid)
      {?|, {1, 0}} -> trace_to_exit(add(p, {-1, 0}), p, grid)
      {ch, _} -> raise("Invalid: #{inspect([ch], charlists: :as_lists)} at #{inspect(p)}")
    end
  end

  # defp place_pipe({_r, _c} = p, from, bias \\ :left, grid, placed) do
  #   {heading, left, straight, right} =
  #     case sub(p, from) do
  #       {1, 0} -> {:up, {{0, -1}, :right}, {{1, 0}, :down}, {{0, 1}, :left}}
  #       {-1, 0} -> {:down, {{0, 1}, :left}, {{-1, 0}, :down}, {{0, -1}, :right}}
  #       {0, -1} -> {:left, {{1, 0}, :up}, {{0, -1}, :right}, {{-1, 0}, :down}}
  #       {0, 1} -> {:right, {{-1, 0}, :down}, {{0, 1}, :right}, {{1, 0}, :up}}
  #     end

  #   {first, last} = if bias == :left, do: {left, right}, else: {right, left}

  #   Enum.find([first, straight, last], fn {dr, dc, come_from} ->
  #     dest = add({dr, dc}, p)
  #     valid = [
  #       {?F, :right},
  #       {?F, :down},
  #       {?L, :up},
  #       {?L, :right},
  #       {?7, :left},
  #       {?7, :down},
  #       {?J, :left},
  #       {?J, :up},
  #       {?|, :up},
  #       {?|, :down},
  #       {?-, :left},
  #       {?-, :right}
  #     ]
  #     if {grid[dest], come_from} in valid do
  #       place =
  #         case {heading, come_from} do
  #           {:up, :right} -> ?7
  #           {:up, :left} -> ?F
  #           {:down, :right} -> ?L
  #           {:down, :left} -> ?J
  #           {:left, :up} -> ?L
  #           {:left, :down} -> ?F
  #           {:right, :up} -> ?J
  #           {:right, :down} -> ?7
  #           {:left, :right} -> ?-
  #           {:right, :left} -> ?-
  #           {:down, :up} -> ?|
  #           {:up, :down} -> ?|
  #         end
  #       placed = put_in(placed[dest], place)
  #       place_pipe(dest, p, bias, grid, placed)
  #     end
  #   end)
  # end

end
