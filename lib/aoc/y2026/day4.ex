defmodule AOC.Y2026.Day4 do
  use AOC.Solution,
    title: "Perilous Pier",
    url: "https://adventofcode.com/2026/day/4",
    scheme: {:shared, &parse/1, &silver/1, &gold/1},
    complete: true

  def parse(input) do
    for line <- String.split(input, "\n", trim: true) do
      String.to_charlist(line)
    end
  end

  def min_length(code), do: min_length(%{0 => {}}, 0, code) |> max(1)

  def min_length(bins, _ind, []), do: Map.keys(bins) |> Enum.min()

  def min_length(bins, ind, [h | rest]) do
    full = Tuple.insert_at(bins[ind], ind, h)

    if h == ?? do
      Map.put(bins, ind + 1, full)
    else
      Stream.flat_map(bins, fn
        {0, {}} -> []
        {divisor, chars} = bin ->
          sub_ind = rem(ind, divisor)
          case elem(chars, sub_ind) do
            ^h -> [bin]
            ?? -> [{divisor, put_elem(chars, sub_ind, h)}]
            _ -> []
          end
      end)
      |> Stream.concat([{ind + 1, full}])
      |> Map.new()
    end
    |> min_length(ind + 1, rest)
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
