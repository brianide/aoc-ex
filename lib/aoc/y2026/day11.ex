defmodule AOC.Y2026.Day11 do
  use AOC.Solution,
    title: "Sprawling Warehouse",
    url: "https://adventofcode.com/2026/day/11",
    scheme: {:shared, &parse/1, &silver/1, &gold/1},
    newline: :preserve,
    complete: false

  defmodule Parser do
    import NimbleParsec
    import AOC.Util.Combinators

    add = skip("acc + ") |> signed_integer() |> unwrap_and_tag(:add)
    sub = signed_integer() |> skip(" - acc") |> unwrap_and_tag(:sub)
    con = skip(" if acc ") |> choice([string("< ") |> replace(:lt), string("> ") |> replace(:gt)]) |> signed_integer() |> tag(:cond)

    line = skip("acc = ") |> choice([add, sub]) |> choice([con, empty() |> replace({:cond, :always})]) |> wrap() |> skip("\n")

    defparsec :file, times(line, min: 1)
  end

  def parse(input) do
    {:ok, res, "", _, _, _} = Parser.file(input)
    res
  end

  def silver(input) do
    Enum.reduce(input, 2026, fn
      [op, cond: cnd], acc -> handle(op, cnd, acc)
    end)
  end

  defp handle(op, cnd, acc) do
    if not check(cnd, acc) do
      acc
    else
      case op do
        {:add, n} -> acc + n
        {:sub, n} -> n - acc
      end
    end
  end

  defp check([:lt, n], acc), do: acc < n
  defp check([:gt, n], acc), do: acc > n
  defp check(:always, _acc), do: true

  def gold(_input) do
    "Not implemented"
  end

end
