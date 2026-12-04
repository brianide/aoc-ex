defmodule AOC.Y2026.Day3 do
  use AOC.Solution,
    title: "Foggy Forest",
    url: "https://adventofcode.com/2026/day/3",
    scheme: {:once, &parse/1, &solve/1},
    complete: true

  # Vector functions
  def add({r1, c1}, {r2, c2}), do: {r1 + r2, c1 + c2}

  def sub({r1, c1}, {r2, c2}), do: {r1 - r2, c1 - c2}

  def idiv({r, _c}, n) when rem(r, n) > 0, do: nil
  def idiv({_r, c}, n) when rem(c, n) > 0, do: nil
  def idiv({r, c}, n), do: {div(r, n), div(c, n)}

  def turn({r, c}), do: {-c, r}

  def diagonal?({r, c}), do: abs(r) == abs(c)

  # Solution
  def parse(input) do
    AOC.Util.parse_map(input)
    |> case do
      {%{?# => coords}, _} -> MapSet.new(coords)
    end
  end

  def solve(input) do
    for {p1, p3} <- AOC.Util.all_pairs(input),
        c = add(p1, p3),
        d = sub(p3, p1),
        orth = turn(d),
        p2 = idiv(add(c, orth), 2),
        p4 = idiv(sub(c, orth), 2),
        p2 in input,
        p4 in input,
        reduce: {0, 0} do
      {s, g} ->
        s = if diagonal?(d), do: s + 1, else: s
        g = g + 1
        {s, g}
    end
    |> case do
      {s, g} -> {div(s, 2), div(g, 2)}
    end
  end

end
