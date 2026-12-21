defmodule WSS.Markdown do
  require Logger
  require MDEx

  @source Application.compile_env!(:wss, :source)
  @target Application.compile_env!(:wss, :target)

  def build(paths) do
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
    target =
      source
      |> String.replace_prefix(@source, @target)
      |> String.replace_suffix(".md", ".html")

    {source, target}
  end

  defp html({source, target}) do
    {source, target, render(source)}
  rescue
    error ->
      Logger.error("#{source}: #{Exception.message(error)}")
      {source, target, nil}
  end

  def render(source, context \\ []) do
    document =
      source
      |> File.read!()
      |> MDEx.parse_document!(extension: [front_matter_delimiter: "---"])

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

    {template, context} =
      front_matter
      |> Enum.map(fn {key, value} -> {String.to_atom(key), value} end)
      |> Keyword.merge(context)
      |> Keyword.pop(:layout, false)

    html =
      %{document | nodes: Enum.reject(document.nodes, &match?(%MDEx.FrontMatter{}, &1))}
      |> to_string()
      |> MDEx.to_heex!(
        assigns: context,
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

    if template do
      context = Keyword.put(context, :inner_content, html)
      render("#{@source}/#{template}", context)
    else
      html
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
