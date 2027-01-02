defmodule MixProject do
  use Mix.Project

  def project do
    [
      app: :app,
      version: "0.0.0",
      elixir: "~> 1.20",
      build_per_environment: false,
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      config_path: "config.exs",
      elixirc_paths: ["app.ex"]
    ]
  end

  def application do
    [
      extra_applications: [:logger],
      mod: {App, []}
    ]
  end

  defp deps do
    [
      {:bandit, "~> 1.16"},
      {:esbuild, "~> 0.10"},
      {:file_system, "~> 1.1"},
      {:mdex, "~> 0.16"},
      {:mdex_native, "~> 0.5"},
      {:phoenix_live_view, "~> 1.2"},
      {:yaml_elixir, "~> 2.14"}
    ]
  end
end
