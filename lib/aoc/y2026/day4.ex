defmodule AOC.Y2026.Day4 do
  use AOC.Solution,
    title: "Perilous Pier",
    url: "https://adventofcode.com/2026/day/4",
    scheme: {:shared, &parse/1, &silver/1, &gold/1},
    complete: true

  def parse(input), do: String.split(input, "\n", trim: true)

  def silver(input) do
    Enum.sum_by(input, fn s -> String.to_charlist(s) |> List.to_tuple() |> min_length() end)
  end

  def gold(input) do
    Enum.join(input, "")
    |> String.to_charlist()
    |> List.to_tuple()
    |> min_length()
  end

  defp min_length(code) do
    code_len = tuple_size(code)
    Enum.find(1..(code_len - 1), code_len, fn cycle_len -> valid?(code, cycle_len, %{}, cycle_len) end)
    # Enum.find(1..(code_len - 1), code_len, fn cycle_len -> valid?(code, cycle_len) end)
  end

  # defp valid?(code, cycle_len) do
  #   Enum.reduce_while(cycle_len..(tuple_size(code) - 1), %{}, fn ind, filled ->
  #     cycle_ind = rem(ind, cycle_len)
  #     color = elem(code, ind)
  #     expect = filled[cycle_ind] || elem(code, cycle_ind)

  #     cond do
  #       color in [??, expect] ->
  #         {:cont, filled}
  #       expect == ?? ->
  #         {:cont, Map.put(filled, cycle_ind, color)}
  #       :else ->
  #         {:halt, nil}
  #     end
  #   end)
  #   |> then(&(!!&1))
  # end

  defp valid?(code, _cycle_len, _filled, ind) when ind == tuple_size(code), do: true

  defp valid?(code, cycle_len, filled, ind) do
    cycle_ind = rem(ind, cycle_len)
    color = elem(code, ind)
    expect = filled[cycle_ind] || elem(code, cycle_ind)

    cond do
      color in [??, expect] ->
        valid?(code, cycle_len, filled, ind + 1)
      expect == ?? ->
        valid?(code, cycle_len, Map.put(filled, cycle_ind, color), ind + 1)
      :else ->
        false
    end
  end

end
