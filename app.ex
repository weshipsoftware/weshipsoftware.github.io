defmodule App do
  use Application

  require Logger

  @paths Application.compile_env!(:app, :paths)

  def start(_type, _args) do
    Code.ensure_loaded!(Phoenix.LiveView.TagEngine)

    children = [
      {Watcher, [@paths.in, @paths.out]},
      {Bandit, plug: Server}
    ]

    Supervisor.start_link(children,
      strategy: :one_for_one,
      name: App.Supervisor
    )
  end

  def build(:all) do
    build_assets()
    build(:markdown)
    build(:sitemap)
  end

  def build(:assets) do
    changed? = build_assets()
    if changed?, do: build(:markdown)
    changed?
  end

  def build(:markdown) do
    @paths.in
    |> files_under()
    |> Markdown.build_pages()
  end

  def build(:sitemap) do
    @paths.out
    |> files_under()
    |> Sitemap.build()
  end

  defp build_assets do
    File.rm_rf!(@paths.tmp)
    Mix.Task.run("esbuild", ["default"])
    sync_assets()
  end

  defp sync_assets do
    @paths.tmp
    |> files_under()
    |> Enum.reduce(false, fn source, changed? ->
      target = Path.join([@paths.out, "@", Path.relative_to(source, @paths.tmp)])
      content = File.read!(source)

      if File.read(target) != {:ok, content} do
        Logger.info("Building #{target}")
        File.mkdir_p!(Path.dirname(target))
        File.write!(target, content)
        true
      else
        changed?
      end
    end)
  end

  defp files_under(dir) do
    dir
    |> File.ls!()
    |> Enum.map(&Path.join(dir, &1))
    |> Enum.flat_map(fn path ->
      if File.dir?(path), do: files_under(path), else: [path]
    end)
  end
end

defmodule HTML do
  alias Phoenix.HTML

  @paths Application.compile_env!(:app, :paths)

  def breadcrumbs(links) do
    links
    |> Enum.map_join(" / ", fn crumb ->
      [{label, url}] = Map.to_list(crumb)
      if url != nil, do: "<a href=\"#{url}\">#{label}</a>", else: label
    end)
    |> then(&render("<p class=\"breadcrumbs\">#{&1}</p>"))
  end

  def cache_path(path) do
    mtime = File.stat!(Path.join(@paths.out, path), time: :posix).mtime

    "#{path}?#{mtime}"
  end

  def include(template, assigns \\ []) do
    @paths.in
    |> Path.join(template)
    |> Markdown.render(assigns)
    |> render()
  end

  def render(content), do: HTML.raw(content)
end

defmodule Markdown do
  require Logger
  require MDEx

  @paths Application.compile_env!(:app, :paths)

  def build_pages(paths) do
    paths
    |> Stream.filter(&valid?/1)
    |> Stream.map(&target/1)
    |> Stream.map(&html/1)
    |> Stream.filter(&changed?/1)
    |> Stream.each(&save/1)
    |> Stream.run()
  end

  defp valid?(path) do
    Path.extname(path) == ".md" and
      not String.starts_with?(Path.basename(path), "_")
  end

  defp target(source) do
    relative = Path.relative_to(source, @paths.in)
    target = Path.join(@paths.out, Path.rootname(relative) <> ".html")
    {source, target}
  end

  defp html({source, target}) do
    {source, target, render(source)}
  rescue
    error ->
      Logger.error("#{source}: #{Exception.message(error)}")
      {source, target, nil}
  end

  def render(source, assigns \\ []) do
    document = parse_document(source)
    {front_matter, document} = split_front_matter(document)
    {layout, assigns} = build_assigns(front_matter, assigns)

    document
    |> render_document(assigns)
    |> apply_layout(layout, assigns)
  end

  defp parse_document(source) do
    source
    |> File.read!()
    |> MDEx.parse_document!(extension: [front_matter_delimiter: "---"])
  end

  defp split_front_matter(document) do
    front_matter =
      case document[MDEx.FrontMatter] do
        [%MDEx.FrontMatter{literal: raw}] ->
          raw
          |> String.trim()
          |> String.trim_leading("---")
          |> String.trim_trailing("---")
          |> YamlElixir.read_from_string!()

        _ ->
          %{}
      end

    document = %{
      document
      | nodes: Enum.reject(document.nodes, &match?(%MDEx.FrontMatter{}, &1))
    }

    {front_matter, document}
  end

  defp build_assigns(front_matter, assigns) do
    front_matter
    |> Enum.map(fn {key, value} -> {String.to_atom(key), value} end)
    |> Keyword.merge(assigns)
    |> Keyword.pop(:layout, false)
  end

  defp render_document(document, assigns) do
    document
    |> to_string()
    |> MDEx.to_heex!(
      assigns: assigns,
      extension: [
        highlight: true,
        ofm_block_ids: true,
        strikethrough: true,
        table: true,
        tasklist: true
      ]
    )
    |> Phoenix.HTML.Safe.to_iodata()
    |> IO.iodata_to_binary()
  end

  defp apply_layout(page_html, layout, assigns) do
    if layout do
      assigns = Keyword.put(assigns, :inner_content, page_html)
      render("#{@paths.in}/#{layout}", assigns)
    else
      page_html
    end
  end

  defp changed?({_, _, nil}), do: false
  defp changed?({_, target, html}), do: File.read(target) != {:ok, html}

  defp save({source, target, html}) do
    Logger.info("Building #{source} -> #{target}")
    File.mkdir_p!(Path.dirname(target))
    File.write!(target, html)
  end
end

defmodule Server do
  use Plug.Builder

  @paths Application.compile_env!(:app, :paths)
  @output_root Path.expand(@paths.out)
  @not_found_path Path.join(@output_root, "404.html")

  plug(Plug.Logger, log: :debug)
  plug(Plug.Static, at: "/", from: @output_root)
  plug(:not_found)

  defp not_found(conn, _) do
    html_request? = accepts_html?(conn)
    file = if html_request?, do: html_path(conn)

    cond do
      is_binary(file) ->
        send_file(conn, 200, file)

      html_request? and File.regular?(@not_found_path) ->
        send_file(conn, 404, @not_found_path)

      true ->
        send_resp(conn, 404, "Not Found")
    end
  end

  defp accepts_html?(conn) do
    conn
    |> get_req_header("accept")
    |> Enum.any?(fn header ->
      header
      |> String.downcase()
      |> String.contains?("text/html")
    end)
  end

  defp html_path(conn) do
    route = Enum.join(conn.path_info, "/")

    ["#{route}.html", Path.join(route, "index.html")]
    |> Enum.map(&Path.join(@output_root, &1))
    |> Enum.find(&File.regular?/1)
  end
end

defmodule Sitemap do
  require Logger

  @paths Application.compile_env!(:app, :paths)
  @domain Application.compile_env!(:app, :domain)

  @sitemap Path.join(@paths.out, "sitemap.xml")

  def build(paths) do
    sitemap =
      paths
      |> Enum.filter(&valid?/1)
      |> Enum.map(&loc/1)
      |> Enum.uniq()
      |> Enum.sort()
      |> render()

    if changed?(sitemap), do: save(sitemap)
  end

  defp valid?(path),
    do: Path.extname(path) == ".html" && Path.basename(path) != "404.html"

  defp loc(path) do
    loc =
      path
      |> Path.relative_to(@paths.out)
      |> Path.rootname()
      |> String.replace_suffix("/index", "")
      |> then(&if &1 == "index", do: "", else: &1)
      |> String.split("/", trim: false)
      |> Enum.map_join("/", fn p -> URI.encode(p, &URI.char_unreserved?/1) end)

    "<url><loc>https://#{@domain}/#{loc}</loc></url>"
  end

  defp render(urls) do
    """
    <?xml version="1.0" encoding="UTF-8"?>
    <urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
      #{Enum.join(urls, "\n  ")}
    </urlset>
    """
  end

  defp changed?(sitemap), do: File.read(@sitemap) != {:ok, sitemap}

  defp save(sitemap) do
    Logger.info("Building sitemap.xml")
    File.write!(@sitemap, sitemap)
  end
end

defmodule Watcher do
  require Logger
  use GenServer

  @paths Application.compile_env!(:app, :paths)
  @input_root Path.expand(@paths.in)
  @output_root Path.expand(@paths.out)

  def start_link(args), do: GenServer.start_link(__MODULE__, args)

  def init(dirs) do
    {:ok, pid} = FileSystem.start_link(dirs: dirs)
    FileSystem.subscribe(pid)
    Logger.info("Watching for changes")
    App.build(:all)

    {:ok, nil}
  end

  def handle_info({:file_event, _pid, {path, _event}}, state) do
    case build_for_path(path) do
      nil -> :ok
      action -> App.build(action)
    end

    {:noreply, state}
  end

  def handle_info(_message, state), do: {:noreply, state}

  defp build_for_path(path) do
    case {directory(path), Path.extname(path), Path.basename(path)} do
      {:output, ".html", "404.html"} -> nil
      {:output, ".html", _} -> :sitemap
      {:input, ext, _} when ext in [".css", ".js"] -> :assets
      {:input, ".md", _} -> :markdown
      _ -> nil
    end
  end

  defp directory(path) do
    path = Path.expand(path)

    cond do
      under_root?(path, @input_root) -> :input
      under_root?(path, @output_root) -> :output
      true -> nil
    end
  end

  defp under_root?(path, root) do
    relative = Path.relative_to(path, root)

    relative != path and relative != "." and
      List.first(Path.split(relative)) != ".."
  end
end
