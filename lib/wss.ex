defmodule WSS do
  alias Phoenix.HTML
  alias WSS.{Markdown, Sitemap}

  require Logger

  @source Application.compile_env!(:wss, :source)
  @target Application.compile_env!(:wss, :target)

  def run(:all) do
    run(:assets)
    run(:markdown)
    run(:sitemap)
  end

  def run(:assets) do
    Logger.info("Building assets")
    Mix.Task.run("esbuild", ["default"])
  end

  def run(:markdown), do: tree(@source) |> Markdown.build()
  def run(:sitemap), do: tree(@target) |> Sitemap.build()

  def cache_path(path) do
    mtime =
      File.stat!("#{@source}/#{path}").mtime
      |> NaiveDateTime.from_erl!()
      |> DateTime.from_naive!("Etc/UTC")
      |> DateTime.to_unix(:second)

    "#{path}?#{mtime}"
  end

  def include(template, assigns \\ []) do
    "#{@source}/#{template}"
    |> Markdown.render(assigns)
    |> render()
  end

  def render(content), do: HTML.raw(content)

  defp tree(dir) do
    dir
    |> File.ls!()
    |> Enum.map(&Path.join(dir, &1))
    |> Enum.flat_map(fn path ->
      if File.dir?(path), do: tree(path), else: [path]
    end)
  end
end
