defmodule WSS do
  alias Phoenix.HTML
  alias Markdown
  alias Sitemap

  require Logger

  @src Application.compile_env!(:wss, :src)
  @dst Application.compile_env!(:wss, :dst)
  @tmp Application.compile_env!(:wss, :tmp)

  def run(:all) do
    run(:assets)
    run(:markdown)
    run(:sitemap)
  end

  def run(:assets) do
    File.rm_rf!(@tmp)
    Mix.Task.run("esbuild", ["default"])
    sync_assets()
  end

  def run(:markdown), do: tree(@src) |> Markdown.build()
  def run(:sitemap), do: tree(@dst) |> Sitemap.build()

  def breadcrumbs(links) do
    links
    |> Enum.map(fn crumb ->
      [{label, url}] = Map.to_list(crumb)
      if url != nil, do: "<a href=\"#{url}\">#{label}</a>", else: label
    end)
    |> Enum.join(" / ")
    |> then(&render("<p class=\"breadcrumbs\">#{&1}</p>"))
  end

  def cache_path(path) do
    mtime =
      File.stat!("#{@dst}/#{path}").mtime
      |> NaiveDateTime.from_erl!()
      |> DateTime.from_naive!("Etc/UTC")
      |> DateTime.to_unix(:second)

    "#{path}?#{mtime}"
  end

  def include(template, assigns \\ []) do
    "#{@src}/#{template}"
    |> Markdown.render(assigns)
    |> render()
  end

  def render(content), do: HTML.raw(content)

  defp sync_assets do
    @tmp
    |> tree()
    |> Enum.each(fn source ->
      target = Path.join([@dst, "@", Path.relative_to(source, @tmp)])
      {:ok, content} = File.read(source)

      if File.read(target) != {:ok, content} do
        Logger.info("Building #{target}")
        File.mkdir_p!(Path.dirname(target))
        File.write!(target, content)
        run(:markdown)
      end
    end)
  end

  defp tree(dir) do
    dir
    |> File.ls!()
    |> Enum.map(&Path.join(dir, &1))
    |> Enum.flat_map(fn path ->
      if File.dir?(path), do: tree(path), else: [path]
    end)
  end
end
