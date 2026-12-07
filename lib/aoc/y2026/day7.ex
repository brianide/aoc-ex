defmodule AOC.Y2026.Day7 do
  require Zee3
  alias Zee3.StdLib.Sort
  alias Zee3.Smt2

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
    {:ok, pid} = Zee3.start_solver()
    vars = make_rules(input, pid)
    {:sat, model} = Zee3.check_sat_and_get_model!(pid)
    {xx, xy} = vars["X"]
    IO.inspect(model[xx], label: "x") # => x: 5
    IO.inspect(model[xy], label: "y") # => y: 5
    ""
  end

  defp make_rules(input, pid) do
    Enum.reduce(input, %{}, fn
      {label, {:direct, {x, y}}}, vars ->
        vars = Map.put_new_lazy(vars, label, fn -> make_coord(label, pid) end)
        {lx, ly} = vars[label]
        :ok = Zee3.assert(pid, Smt2.call("=", [lx, x]))
        :ok = Zee3.assert(pid, Smt2.call("=", [ly, y]))
        vars

      {label, {:offset, {dx, dy}, other}}, vars ->
        vars = Map.put_new_lazy(vars, label, fn -> make_coord(label, pid) end)
        vars = Map.put_new_lazy(vars, other, fn -> make_coord(other, pid) end)
        {lx, ly} = vars[label]
        {ox, oy} = vars[other]
        :ok = Zee3.assert(pid, Smt2.call("=", [lx, Smt2.call("+", [ox, dx])]))
        :ok = Zee3.assert(pid, Smt2.call("=", [ly, Smt2.call("+", [oy, dy])]))
        vars

      {label, {:between, a, b}}, vars ->
        vars = Map.put_new_lazy(vars, label, fn -> make_coord(label, pid) end)
        vars = Map.put_new_lazy(vars, a, fn -> make_coord(a, pid) end)
        vars = Map.put_new_lazy(vars, b, fn -> make_coord(b, pid) end)
        {lx, ly} = vars[label]
        {ax, ay} = vars[a]
        {bx, by} = vars[b]
        :ok = Zee3.assert(pid, Smt2.call("=", [lx, Smt2.call("div", [Smt2.call("+", [ax, bx]), 2])]))
        :ok = Zee3.assert(pid, Smt2.call("=", [ly, Smt2.call("div", [Smt2.call("+", [ay, by]), 2])]))
        vars
    end)
  end

  defp make_coord(label, pid) do
    :ok = Zee3.declare_const(pid, "#{label}_x", Sort.int())
    :ok = Zee3.declare_const(pid, "#{label}_y", Sort.int())
    {Smt2.symbol("#{label}_x"), Smt2.symbol("#{label}_y")}
  end

end
