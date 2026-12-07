defmodule AOC.Y2026.Day7 do
  use AOC.Solution,
    title: "Lava Flows",
    url: "https://adventofcode.com/2026/day/7",
    scheme: {:shared, &parse/1, &silver/1, &gold/1},
    newline: :preserve,
    complete: false

  defmodule Parser do
    import NimbleParsec
    import AOC.Util.Combinators

    label = ascii_string([?A..?Z], min: 1)

    direct = label |> skip(" is at ") |> coordinate()
    offset = label |> skip(" is ") |> coordinate() |> skip(" from ") |> concat(label)
    between = label |> skip(" is between ") |> concat(label) |> skip(" and ") |> concat(label)

    spec =
      choice([
        direct |> reduce({:mark, [:direct]}),
        offset |> reduce({:mark, [:offset]}),
        between |> reduce({:mark, [:between]})
      ])

    defparsec :file, times(spec |> skip("\n"), min: 1) |> wrap() |> eos()

    def mark([label | rest], tag), do: {label, List.to_tuple([tag | rest])}
  end

  def parse(input) do
    case Parser.file(input) do
      {:ok, [res], "", _, _, _} -> res
    end
  end

  defp add({r1, c1}, {r2, c2}), do: {r1 + r2, c1 + c2}
  defp idiv({r, c}, d), do: {div(r, d), div(c, d)}
  defp midpoint(a, b), do: add(a, b) |> idiv(2)

  defp resolve(label, table, mem \\ %{})
  defp resolve(label, _table, mem) when is_map_key(mem, label), do: {mem[label], mem}

  defp resolve(label, table, mem) do
    case table[label] do
      {:direct, coord} ->
        {coord, put_in(mem[label], coord)}

      {:offset, coord, other} ->
        {other, mem} = resolve(other, table, mem)
        res = add(other, coord)
        {res, put_in(mem[label], res)}

      {:between, a, b} ->
        {a, mem} = resolve(a, table, mem)
        {b, mem} = resolve(b, table, mem)
        res = midpoint(a, b)
        {res, put_in(mem[label], res)}
    end
  end

  def silver(input) do
    {{x, y}, _} = resolve("SHOVEL", input)
    "#{x},#{y}"
  end

  def gold(input) do
    port = Port.open({:spawn_executable, "/usr/bin/z3"}, [:binary, args: ["-in"]])
    {vars, rules} = make_rules(input)
    Port.command(port, Enum.join(rules) <> "(check-sat)(get-value (X_x X_y))\n")
    rec(port)
    ""
  end

  def rec(port) do
    receive do
      {^port, res} ->
        IO.inspect(res)
        rec(port)
    end
  end

  defp make_rules(input) do
    Enum.reduce(input, {%{}, []}, fn
      {label, {:direct, {x, y}}}, {vars, rules} ->
        {{lx, ly}, vars, rules} = make_coord(label, vars, rules)
        rules = ["(assert (= #{lx} #{x}))" | rules]
        rules = ["(assert (= #{ly} #{y}))" | rules]
        {vars, rules}

      {label, {:offset, {dx, dy}, other}}, {vars, rules} ->
        {{lx, ly}, vars, rules} = make_coord(label, vars, rules)
        {{ox, oy}, vars, rules} = make_coord(other, vars, rules)
        rules = ["(assert (= #{lx} (+ #{ox} #{dx})))" | rules]
        rules = ["(assert (= #{ly} (+ #{oy} #{dy})))" | rules]
        {vars, rules}

      {label, {:between, a, b}}, {vars, rules} ->
        {{lx, ly}, vars, rules} = make_coord(label, vars, rules)
        {{ax, ay}, vars, rules} = make_coord(a, vars, rules)
        {{bx, by}, vars, rules} = make_coord(b, vars, rules)
        rules = ["(assert (= #{lx} (/ (+ #{ax} #{bx}) 2)))" | rules]
        rules = ["(assert (= #{ly} (/ (+ #{ay} #{by}) 2)))" | rules]
        {vars, rules}
    end)
    |> case do
      {vars, rules} -> {vars, Enum.reverse(rules)}
    end
  end

  defp make_coord(label, vars, rules) do
    if Map.has_key?(vars, label) do
      {vars[label], vars, rules}
    else
      vars = put_in(vars[label], {"#{label}_x", "#{label}_y"})
      rules = ["(declare-const #{label}_x Real)" | rules]
      rules = ["(declare-const #{label}_y Real)" | rules]
      {vars[label], vars, rules}
    end
  end

end
