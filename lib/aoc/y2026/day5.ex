defmodule AOC.Y2026.Day5 do
  use AOC.Solution,
    title: "Rhythmic Factory",
    url: "https://adventofcode.com/2026/day/5",
    scheme: {:shared, &parse/1, &silver/1, &gold/1},
    complete: true,
    favorite: true

  def parse(input), do: do_parse([], input)

  def silver(input), do: bfs(MapSet.new([0]), input, 3, MapSet.new(), false) |> Enum.sum()

  def gold(input), do: bfs(MapSet.new([0]), input, -1, MapSet.new(), true) |> Enum.sum()

  defp do_parse(buttons, <<>>), do: buttons
  defp do_parse(buttons, <<" ", rest::binary>>), do: do_parse(buttons, rest)
  defp do_parse(buttons, <<"[", d::8, "]", rest::binary>>), do: do_parse([{:app, d - ?0} | buttons], rest)
  defp do_parse(buttons, <<"[*", d::8, "]", rest::binary>>), do: do_parse([{:mul, d - ?0} | buttons], rest)
  defp do_parse(buttons, <<"[/", d::8, "]", rest::binary>>), do: do_parse([{:div, d - ?0} | buttons], rest)
  defp do_parse(buttons, <<"[", a::8, "->", b::8, "]", rest::binary>>), do: do_parse([{:cnv, a - ?0, b - ?0} | buttons], rest)
  defp do_parse(buttons, <<"[oct]", rest::binary>>), do: do_parse([:oct | buttons], rest)
  defp do_parse(buttons, <<"[bksp]", rest::binary>>), do: do_parse([:bks | buttons], rest)

  defp press({:app, d}, n), do: n * 10 + d
  defp press({:mul, d}, n), do: n * d
  defp press({:div, d}, n), do: div(n, d)
  defp press({:cnv, a, b}, n), do: Integer.digits(n, 10) |> Enum.map(&(if &1 == a, do: b, else: &1)) |> Enum.reduce(0, &(&1 + 10 * &2))
  defp press(:oct, n), do: Integer.digits(n, 8) |> Enum.reduce(0, &(&1 + 10 * &2))
  defp press(:bks, n), do: div(n, 10)

  @empty_set MapSet.new()

  defp bfs(_states, _buttons, 0, reached, _cap), do: reached
  defp bfs(states, _buttons, _remaining, reached, _cap) when states == @empty_set, do: reached

  defp bfs(states, buttons, remaining, reached, cap) do
    next =
      Enum.flat_map(states, fn state ->
        for button <- buttons,
            val = press(button, state),
            not cap or val <= 9999,
            val not in reached,
            do: val
      end)
      |> MapSet.new()

    reached = MapSet.union(reached, next)
    bfs(next, buttons, remaining - 1, reached, cap)
  end

end
