defmodule Mix.Tasks.Aoc.Solve do
  use Mix.Task

  @shortdoc "Run an Advent of Code solution"
  def run(args) do
    {opts, [year, day]} =
      OptionParser.parse!(
        args,
        strict: [root: :string, part: :string, bench: :integer],
        aliases: [y: :year, d: :day, r: :root, p: :part, b: :bench]
      )

    defaults = [root: "input/real", part: "b"]
    opts = Keyword.merge(defaults, opts)
    index = Enum.map([year, day], &String.to_integer/1) |> List.to_tuple()

    AOC.Solution.solutions()
    |> Map.get(index)
    |> case do mod ->
      run_opts = [%{
        input_root: opts[:root],
        part: AOC.Util.parse_parts(opts[:part])
      }]

      case opts[:bench] do
        nil ->
          {_, res} = apply(mod, :__aoc_run__, run_opts)
          IO.puts(res)

        count ->
          for _ <- 1..count, reduce: {0, nil} do {time, _res} ->
            {t, r} = Task.async(fn -> apply(mod, :__aoc_run__, run_opts) end) |> Task.await(:infinity)
            {time + t, r}
          end
          |> case do {time, res} ->
            label = if count > 1, do: "Average runtime:", else: "Ran in"
            IO.puts("#{res}\n\n#{IO.ANSI.light_green()}#{label} #{time / count / 1000}ms#{IO.ANSI.default_color()}")
          end
      end
    end
  end
end

defmodule Mix.Tasks.Aoc.List do
  use Mix.Task

  def rotate([h | rest]), do: rest ++ [h]

  def year_colors([%{date: {year, _}} | _] = list, colors), do: year_colors(list, colors, year, [])

  def year_colors([], _colors, _prev, done), do: Enum.reverse(done)

  def year_colors([h | rest], [a, b | _] = colors, prev, done) do
    {year, _} = h.date
    cond do
      year == prev ->
        year_colors(rest, colors, prev, [put_in(h[:color], a) | done])

      :else ->
        year_colors(rest, rotate(colors), year, [put_in(h[:color], b) | done])
    end
  end

  @colors [IO.ANSI.blue(), IO.ANSI.light_blue()]

  @shortdoc "List available Advent of Code solution statuses"
  def run(opts) do
    {opts, _} = OptionParser.parse!(opts, switches: [year: :integer], aliases: [y: :year])

    for {{year, _day}, mod} <- AOC.Solution.solutions(),
        [meta] = mod.__info__(:attributes)[:aoc_meta],
        !opts[:year] || opts[:year] == year do
      meta
    end
    |> Enum.sort_by(&(&1[:date]))
    |> year_colors(@colors)
    |> Enum.each(fn meta ->
      {year, day} = meta.date
      check = meta.complete && "[x] " || "[ ] "
      date = "#{year} |" <> String.pad_leading("#{day} | ", 6)
      comp_color = meta.complete && IO.ANSI.green() || IO.ANSI.red()
      line_color = meta.favorite && IO.ANSI.yellow() || meta.color
      IO.puts(comp_color <> check <> line_color <> date <> meta.title <> IO.ANSI.default_color())
    end)
  end
end

defmodule Mix.Tasks.Aoc.Edit do
  use Mix.Task

  @shortdoc "Edit the file for the selected day"
  def run([year, day]) do
    filename = "#{year}-day#{String.pad_leading(day, 2, "0")}.txt"
    System.cmd("code", ["lib/aoc/y#{year}/day#{day}.ex", "input/sample/#{filename}", "input/real/#{filename}"])
  end
end
