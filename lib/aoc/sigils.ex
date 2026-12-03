defmodule AOC.Sigils do
  def sigil_g(str, []) do
    str
    |> String.trim()
    |> AOC.Util.parse_map()
    |> then(&elem(&1, 0))
    |> Map.new(fn {k, [p]} -> {k, p} end)
  end
end
