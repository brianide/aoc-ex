defmodule AOC.Util.Combinators do
  import NimbleParsec

  def skip(comb \\ empty(), s), do: ignore(comb, string(s))

  def signed_integer(comb \\ empty()) do
    sub =
      optional(choice([replace(string("-"), -1), ignore(string("+"))]))
      |> integer(min: 1)
      |> reduce({__MODULE__, :apply_sign, []})

    concat(comb, sub)
  end

  def coordinate(comb \\ empty()) do
    sub =
      signed_integer()
      |> skip(",")
      |> signed_integer()
      |> reduce({List, :to_tuple, []})

    concat(comb, sub)
  end

  def apply_sign([-1, n]), do: -n
  def apply_sign([n]), do: n
end
