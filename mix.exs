defmodule AocEx.MixProject do
  use Mix.Project

  def project do
    [
      app: :aoc_ex,
      version: "0.1.0",
      elixir: "~> 1.14",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      escript: [main_module: AOC]
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger, :crypto]
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:arrays, "~> 2.1"},
      {:priority_queue, "~> 1.1.0"},
      {:req, "~> 0.5.0"},
      {:nimble_parsec, "~> 1.0"},
      {:zee3, "~> 0.6.0"}
      # {:dep_from_hexpm, "~> 0.3.0"},
      # {:dep_from_git, git: "https://github.com/elixir-lang/my_dep.git", tag: "0.1.0"}
    ]
  end
end
