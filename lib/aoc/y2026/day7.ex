defmodule AOC.Y2026.Day7 do
  use AOC.Solution,
    title: "Lava Flows",
    url: "https://adventofcode.com/2026/day/7",
    scheme: {:shared, &parse/1, &silver/1, &gold/1},
    newline: :preserve,
    tags: [:z3],
    complete: true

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

  def silver(input) do
    {{x, y}, _} = resolve("SHOVEL", Map.new(input))
    "#{x},#{y}"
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

  def gold(input) do
    port = Port.open({:spawn_executable, "/usr/bin/z3"}, [:binary, args: ["-in"]])
    Port.command(port, make_rules(input) <> "(check-sat)(get-value (X_x X_y))\n")
    read_output(port)
  end

  def read_output(port, buffer \\ <<>>) do
    receive do
      {^port, {:data, res}} ->
        buffer = buffer <> res
        case Regex.run(~r/sat\n..X_x (\d+).0.\n .X_y (\d+).0..\n/, buffer) do
          [_, x, y] ->
            Port.close(port)
            "#{x},#{y}"
          _ ->
            read_output(port, buffer)
        end
      after 2000 ->
        nil
    end
  end

  defp make_rules(input) do
    Enum.reduce(input, {MapSet.new(), []}, fn
      {label, {:direct, {x, y}}}, {vars, rules} ->
        asserts = for {dim, val} <- [{"x", x}, {"y", y}], do: "(assert (= #{label}_#{dim} #{val}))"
        {record_vars(vars, [label]), asserts ++ rules}

      {label, {:offset, {dx, dy}, other}}, {vars, rules} ->
        asserts = for {dim, val} <- [{"x", dx}, {"y", dy}], do: "(assert (= #{label}_#{dim} (+ #{other}_#{dim} #{val})))"
        {record_vars(vars, [label, other]), asserts ++ rules}

      {label, {:between, a, b}}, {vars, rules} ->
        asserts = for dim <- ["x", "y"], do: "(assert (= #{label}_#{dim} (/ (+ #{a}_#{dim} #{b}_#{dim}) 2)))"
        {record_vars(vars, [label, a, b]), asserts ++ rules}
    end)
    |> case do
      {vars, rules} ->
        Enum.reduce(vars, rules, &["(declare-const #{&1} Real)" | &2])
        |> Enum.join("\n")
    end
  end

  defp record_vars(vars, labels) do
    Enum.reduce(labels, vars, fn
      label, acc ->
        acc
        |> MapSet.put("#{label}_x")
        |> MapSet.put("#{label}_y")
    end)
  end

end
