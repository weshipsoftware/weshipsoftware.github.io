defmodule UI do
  @source Application.compile_env!(:wss, :source)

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

  def render(content), do: Phoenix.HTML.raw(content)
end
