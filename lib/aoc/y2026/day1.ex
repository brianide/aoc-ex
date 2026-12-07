defmodule AOC.Y2026.Day1 do
  use AOC.Solution,
    title: "Dusty Shed",
    url: "https://adventofcode.com/2026/day/1",
    scheme: {:once, &parse/1, &solve/1},
    newline: :preserve,
    complete: true

  def parse(input), do: do_parse(:gb_trees.empty(), 0, input)

  defp do_parse(tree, _curr, <<>>), do: tree
  defp do_parse(tree, curr, <<?\n, rest::binary>>), do: do_parse(update_freq(tree, curr), 0, rest)
  defp do_parse(tree, curr, <<ch::8, rest::binary>>), do: do_parse(tree, curr * 10 + ch - ?0, rest)

  defp update_freq(tree, val) do
    case :gb_trees.lookup(val, tree) do
      {:value, count} ->
        :gb_trees.update(val, count + 1, tree)
      :none ->
        :gb_trees.insert(val, 1, tree)
    end
  end

  def solve(input) do
    {
      tally(input, &:gb_trees.take_smallest/1),
      tally(input, &:gb_trees.take_largest/1)
    }
  end

  defp tally(tree, op) do
    Stream.unfold(tree, fn acc ->
      {k, v, acc} = op.(acc)
      {{k, v}, acc}
    end)
    |> Enum.take(3)
    |> inspect(charlists: :as_lists)
    # |> Stream.take(3)
    # |> Enum.product()
  end
end
