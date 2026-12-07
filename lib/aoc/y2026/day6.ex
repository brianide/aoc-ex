defmodule AOC.Y2026.Day6 do
  use AOC.Solution,
    title: "Obscured Airfield",
    url: "https://adventofcode.com/2026/day/6",
    scheme: {:shared, &parse/1, &silver/1, &gold/1},
    newline: :preserve,
    complete: false

  defmodule Parser do
    import NimbleParsec

    number = integer(min: 1)
    terms = number |> repeat(ignore(string(",")) |> concat(number)) |> wrap()

    line =
      number
      |> ignore(string("-"))
      |> concat(terms)
      |> wrap()
      |> post_traverse({:to_edges, []})
      |> ignore(string("\n"))

    defparsec :file,
      times(line, min: 1)
      |> wrap()
      |> map({:to_map, []})

    defp to_edges(rest, [[a, bs]], ctx, _pos, _offset) do
      {rest, Enum.flat_map(bs, &[{a, &1}, {&1, a}]), ctx}
    end

    defp to_map(es), do: Enum.group_by(es, &elem(&1, 0), &elem(&1, 1))
  end

  defmodule Grid do
    def build_from(graph) do
      {anchor, _} = Enum.find(graph, fn {_, v} -> length(v) == 2 end)
      {coords, size} = trace_axis(%{anchor => {0, 0}}, anchor, 0, graph)
      node_to_coords = expand_rows(Map.keys(coords), size - 1, coords, graph)
      coords_to_node = Map.new(node_to_coords, fn {k, v} -> {v, k} end)

      {coords_to_node, node_to_coords, size}
    end

    defp neighbors(node, graph, coords) do
      for n <- graph[node], not Map.has_key?(coords, n), do: n
    end

    defp trace_axis(coords, node, col, graph) do
      for n <- neighbors(node, graph, coords) do
        {n, length(neighbors(n, graph, coords))}
      end
      |> Enum.min_by(&elem(&1, 1))
      |> case do
        {next, 2} ->
          Map.put(coords, next, {0, col + 1})
          |> trace_axis(next, col + 1, graph)
        {corner, 1} ->
          {Map.put(coords, corner, {0, col + 1}), col + 2}
      end
    end

    defp expand_rows(_prev_row, 0, coords, _graph), do: coords

    defp expand_rows(prev_row, limit, coords, graph) do
      entries =
        for n <- prev_row,
            {r, c} = coords[n],
            [next] = neighbors(n, graph, coords) do

          {next, {r + 1, c}}
        end

      prev_row = for {k, _} <- entries, do: k
      coords = Map.merge(coords, Map.new(entries))
      expand_rows(prev_row, limit - 1, coords, graph)
    end
  end

  defmodule Vec do
    def add({r1, c1}, {r2, c2}), do: {r1 + r2, c1 + c2}
    def sub({r1, c1}, {r2, c2}), do: {r1 - r2, c1 - c2}
    def mul({r1, c1}, {r2, c2}), do: {r1 * r2, c1 * c2}

    def rotate(vec, n \\ 1)
    def rotate(vec, 0), do: vec
    def rotate({r, c}, n), do: rotate({c, -r}, n - 1)

    def norm({r, c}) do
      gcd = Integer.gcd(r, c)
      {div(r, gcd), div(c, gcd)}
    end
  end

  def parse(input) do
    case Parser.file(input) do
      {:ok, [res], "", _, _, _} -> Grid.build_from(res)
    end
  end

  def silver({coords_to_node, _, size}) do
    center = div(size, 2)
    coords_to_node[{center, center}]
  end

  @pos1 {47, 30}
  @pos2 {29, 59}
  @ref Vec.sub(@pos2, @pos1)

  def gold({_, node_to_coords, _size}) do
    lpos1 = node_to_coords[1]
    diff = Vec.sub(node_to_coords[2], lpos1)
    xform = Enum.find(transforms(), fn t -> t.(diff) == @ref end)

    node_to_coords[2026]
    |> Vec.sub(lpos1)
    |> xform.()
    |> Vec.add(@pos1)
    |> then(fn {r, c} -> "#{r},#{c}" end)
  end

  defp transforms do
    [
      fn {r, c} -> {r, c} end,
      fn {r, c} -> {r, -c} end,
      fn {r, c} -> {-r, c} end,
      fn {r, c} -> {-r, -c} end,
      fn {r, c} -> {c, r} end,
      fn {r, c} -> {c, -r} end,
      fn {r, c} -> {-c, r} end,
      fn {r, c} -> {-c, -r} end
    ]
  end

end
