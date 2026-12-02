defmodule AOC.Y2026.Day2 do
  use AOC.Solution,
    title: "Fulminating Farmland",
    url: "https://adventofcode.com/2026/day/2",
    scheme: {:shared, &parse/1, &silver/1, &gold/1},
    complete: false

  def parse(input) do
    String.to_charlist(input)
  end

  def index(ch) do
    case ch do
      ?r -> 0
      ?o -> 1
      ?y -> 2
      ?g -> 3
      ?b -> 4
      ?v -> 5
    end
  end

  def silver(input) do
    input
    |> Enum.reduce({0, 0}, fn ch, {curr, dist} ->
      next = index(ch)
      if next > curr do
        {next, dist + next - curr}
      else
        {next, dist + 6 + next - curr}
      end
    end)
    |> case do
      {_, dist} -> dist
    end
  end

  def gold(input) do
    input
    |> Enum.sort_by(&index/1)
    |> silver()
  end

end
