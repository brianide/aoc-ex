defmodule AOC.Y2026.Day2 do
  use AOC.Solution,
    title: "Fulminating Farmland",
    url: "https://adventofcode.com/2026/day/2",
    scheme: {:once, &parse/1, &solve/1},
    complete: false

  def parse(input) do
    String.to_charlist(input)
  end

  @lookup Map.new(Enum.with_index(~c"oygbvr", 1))

  def solve(input) do
    input
    |> Enum.reduce({0, 0, 0, MapSet.new([6])}, fn ch, {curr, dist, big_dist, seen} ->
      next = @lookup[ch]
      dist = dist + next - curr + (if next <= curr, do: 6, else: 0)
      big_dist = big_dist + (if next in seen, do: 6, else: 0)
      seen = MapSet.put(seen, next)

      {next, dist, big_dist, seen}
    end)
    |> case do
      {_, dist, big_dist, seen} ->
        hops =
          Enum.sort(seen, :desc)
          |> Enum.chunk_every(2, 1, :discard)
          |> Enum.sum_by(fn [a, b] -> 6 - a + b end)
          {dist, 0}
        {dist, big_dist + hops}
    end
  end

end
