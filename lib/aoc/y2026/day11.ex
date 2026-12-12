defmodule AOC.Y2026.Day11 do
  use AOC.Solution,
    title: "Sprawling Warehouse",
    url: "https://adventofcode.com/2026/day/11",
    scheme: {:shared, &parse/1, &silver/1, &gold/1},
    newline: :preserve,
    tags: [:ranges],
    complete: true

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
    case Parser.file(input) do
      {:ok, res, "", _, _, _} -> res
    end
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

  @limit Integer.pow(10, 20)

  def gold(input) do
    Enum.reduce(input, [{-@limit, @limit, 1}], fn
      [op, cond: cnd], ranges ->
        {pass, fail} = split(cnd, ranges)
        applied = apply_range(op, pass)
        Enum.concat(applied, fail)
        |> Enum.sort()
        |> recombine()
    end)
    |> Enum.sum_by(fn {lo, hi, c} -> if lo <= 2026 and hi >= 2026, do: c, else: 0 end)
    |> inspect()
  end

  defp split(:always, ranges), do: {ranges, []}

  defp split(cnd, ranges) do
    for range <- ranges, reduce: {[], []} do
      {pass, fail} ->
        case {range, cnd} do
          {{lo, hi, _c}, [:lt, n]} when lo < n and hi < n -> {[range | pass], fail}
          {{lo, hi, c}, [:lt, n]} when lo < n and hi >= n -> {[{lo, n - 1, c} | pass], [{n, hi, c} | fail]}
          {{lo, hi, _c}, [:lt, n]} when lo >= n and hi >= n -> {pass, [range | fail]}

          {{lo, hi, _c}, [:gt, n]} when lo > n and hi > n -> {[range | pass], fail}
          {{lo, hi, c}, [:gt, n]} when lo <= n and hi > n -> {[{n + 1, hi, c} | pass], [{lo, n, c} | fail]}
          {{lo, hi, _c}, [:gt, n]} when lo <= n and hi <= n -> {pass, [range | fail]}
        end
    end
  end

  defp apply_range({:add, n}, ranges), do: Enum.map(ranges, fn {lo, hi, c} -> {lo + n, hi + n, c} end)
  defp apply_range({:sub, n}, ranges), do: Enum.map(ranges, fn {lo, hi, c} -> {n - hi, n - lo, c} end)

  defp recombine(ranges, done \\ [])
  defp recombine([h], done), do: Enum.reverse([h | done])
  defp recombine([{a, b, c1}, {x, y, c2} | rest], done) when a == x and b == y, do: recombine([{a, b, c1 + c2} | rest], done)
  defp recombine([a, b | rest], done), do: recombine([b | rest], [a | done])

end
