defmodule AOC.Y2026.Day4 do
  use AOC.Solution,
    title: "Perilous Pier",
    url: "https://adventofcode.com/2026/day/4",
    scheme: {:shared, &parse/1, &silver/1, &gold/1},
    newline: :preserve,
    complete: false

  def parse(input) do
    for line <- String.split(input, "\n", trim: true) do
      String.to_charlist(line)
    end
  end

  def min_length(code) do
    Enum.find(1..length(code), fn k ->
      Enum.with_index(code)
      |> Enum.group_by(fn {_c, i} -> rem(i, k) end, &elem(&1, 0))
      |> Enum.map(&[?? | elem(&1, 1)])
      |> Enum.all?(fn cs -> Enum.uniq(cs) |> length() <= 2 end)
    end)
  end

  def silver(input) do
    input
    |> Enum.map(&min_length/1)
    |> Enum.sum()
  end

  def gold(input) do
    Enum.concat(input)
    |> min_length()
  end

end
