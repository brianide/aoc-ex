defmodule AOC.Y2026.Day8 do
  import AOC.Read, only: [fscan: 3]

  use AOC.Solution,
    title: "Word Pass",
    url: "https://adventofcode.com/2026/day/8",
    scheme: {:shared, &parse/1, &solve(&1), &solve(&1, Integer.pow(10, 14))},
    complete: true

  def parse(input) do
    case fscan("Seed: ~s\nPassword start: ~d\nPassword length: ~d", input, strings: :as_charlists) do
      [[seed, start, len]] -> {List.to_tuple(seed), start, len}
    end
  end

  def solve({seed, start, len}, offset \\ 0) do
    start = start + offset

    (for i <- start..(start + len - 1), do: char_at(seed, i))
    |> List.to_string()
  end

  defp length_after(seed, k), do: div(k * (k + 1), 2) + tuple_size(seed)

  defp char_at(seed, i) when i <= tuple_size(seed), do: elem(seed, i - 1)

  defp char_at(seed, i) do
    k = AOC.Util.bin_search(1, i, &length_after(seed, &1) >= i)
    char_at(seed, 2 * k - (i - length_after(seed, k - 1)))
  end

end
