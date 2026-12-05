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
    Enum.find(1..(code_len - 1)//1, code_len, &valid?(code, &1))
  end

  defp valid?(code, cycle_len) do
    Enum.all?(0..(cycle_len - 1), fn ind ->
      color = elem(code, ind)
      valid_index?(code, cycle_len, ind + cycle_len, color)
    end)
  end

  defp valid_index?(code, _cycle_len, ind, _color) when ind >= tuple_size(code),
    do: true

  defp valid_index?(code, cycle_len, ind, color) when elem(code, ind) == ??,
    do: valid_index?(code, cycle_len, ind + cycle_len, color)

  defp valid_index?(code, cycle_len, ind, ??),
    do: valid_index?(code, cycle_len, ind + cycle_len, elem(code, ind))

  defp valid_index?(code, cycle_len, ind, color) when elem(code, ind) == color,
    do: valid_index?(code, cycle_len, ind + cycle_len, elem(code, ind))

  defp valid_index?(_code, _cycle_len, _ind, _color),
    do: false
end
