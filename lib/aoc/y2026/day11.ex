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

  @limit Integer.pow(10, 14)

  def gold(input) do
    Enum.reduce(input, [{-@limit, @limit}], fn
      [op, cond: cnd], ranges ->
        {pass, fail} = split(cnd, ranges)
        applied = apply_range(op, pass)
        Enum.concat(applied, fail)
        # |> Enum.sort()
        # |> tap(&IO.inspect/1)
        # |> recombine()
        # |> tap(&IO.inspect/1)
    end)
    |> Enum.count(fn {lo, hi} -> lo <= 2026 and hi >= 2026 end)
    |> inspect()
  end

  defp split(:always, ranges), do: {ranges, []}

  defp split(cnd, ranges) do
    for range <- ranges, reduce: {[], []} do
      {pass, fail} ->
        case {range, cnd} do
          {{lo, hi}, [:lt, n]} when lo < n and hi < n -> {[range | pass], fail}
          {{lo, hi}, [:lt, n]} when lo < n and hi >= n -> {[{lo, n - 1} | pass], [{n, hi} | fail]}
          {{lo, hi}, [:lt, n]} when lo >= n and hi >= n -> {pass, [range | fail]}

          {{lo, hi}, [:gt, n]} when lo > n and hi > n -> {[range | pass], fail}
          {{lo, hi}, [:gt, n]} when lo <= n and hi > n -> {[{n + 1, hi} | pass], [{lo, n} | fail]}
          {{lo, hi}, [:gt, n]} when lo <= n and hi <= n -> {pass, [range | fail]}
        end
    end
  end

  defp apply_range({:add, n}, ranges), do: Enum.map(ranges, fn {lo, hi} -> {lo + n, hi + n} end)
  defp apply_range({:sub, n}, ranges), do: Enum.map(ranges, fn {lo, hi} -> {n - hi, n - lo} end)

  defp recombine(ranges, done \\ [])
  defp recombine([h], done), do: Enum.reverse([h | done])
  defp recombine([{a, b}, {x, y} | rest], done) when a <= x and b >= x, do: recombine([{a, y} | rest], done)
  defp recombine([{a, b}, {x, y} | rest], done) when x > b, do: recombine([{x, y} | rest], [{a, b} | done])

end
