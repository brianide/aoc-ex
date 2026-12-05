defmodule AOC.Y2026.Day4 do
  use AOC.Solution,
    title: "Perilous Pier",
    url: "https://adventofcode.com/2026/day/4",
    scheme: {:shared, &parse/1, &silver/1, &gold/1},
    complete: true

  def parse(input), do: String.split(input, "\n", trim: true)

  def silver(input), do: Enum.sum_by(input, &min_length/1)

  def gold(input), do: min_length(Enum.join(input, ""))

  defp min_length(code) do
    code = String.to_charlist(code) |> List.to_tuple()
    code_len = tuple_size(code)
    Enum.find(1..(code_len - 1), code_len, &valid?(code, &1))
  end

  defp valid?(code, cycle_len) do
    Enum.reduce_while(cycle_len..(tuple_size(code) - 1), %{}, fn
      ind, filled ->
        cycle_ind = rem(ind, cycle_len)
        color = elem(code, ind)
        expect = filled[cycle_ind] || elem(code, cycle_ind)

        cond do
          color in [??, expect] ->
            {:cont, filled}
          expect == ?? ->
            {:cont, Map.put(filled, cycle_ind, color)}
          :else ->
            {:halt, nil}
        end
    end)
    |> then(&(!!&1))
  end

end
