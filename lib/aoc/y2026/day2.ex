defmodule AOC.Y2026.Day2 do
  import Bitwise

  use AOC.Solution,
    title: "Fulminating Farmland",
    url: "https://adventofcode.com/2026/day/2",
    scheme: {:custom, &solve/1},
    complete: true

  @lookup_table (fn ->
    for {ch, ind} <- Enum.with_index(~c"oygbvr", 1), reduce: Tuple.duplicate(0, 26) do
      tup -> put_elem(tup, ch - ?a, ind)
    end
  end).()

  def calc_hops(seen) do
    for(i <- (6..1//-1), (seen &&& (1 <<< i)) > 0, do: i)
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.sum_by(fn [a, b] -> 6 - a + b end)
  end

  def solve(input), do: solve({0, 0, 0, 1 <<< 6}, input)

  def solve({_pos, dist, consec, seen}, <<>>), do: {dist, consec + calc_hops(seen)}

  def solve({pos, dist, consec, seen}, <<ch::size(8), rest::binary>>) do
    next = elem(@lookup_table, ch - ?a)
    dist = dist + next - pos + (if next <= pos, do: 6, else: 0)

    mask = 1 <<< next
    consec = consec + (if (mask &&& seen) > 0, do: 6, else: 0)
    seen = seen ||| mask

    solve({next, dist, consec, seen}, rest)
  end

end
