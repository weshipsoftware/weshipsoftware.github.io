defmodule Watcher do
  require Logger
  use GenServer

  @target Application.compile_env!(:wss, :target)

  def start_link(args), do: GenServer.start_link(__MODULE__, args)

  def init(dirs) do
    {:ok, pid} = FileSystem.start_link(dirs: dirs)
    FileSystem.subscribe(pid)
    Logger.info("Watching for changes")
    Mix.Task.rerun("build")

    {:ok, {nil, nil, nil, nil}}
  end

  def handle_info({:file_event, _pid, {path, _event}}, {_, _, previous_inode, previous_time}) do
    dir = directory(path)
    inode = if File.exists?(path), do: File.stat!(path).inode, else: -1
    time = System.os_time(:second)
    event = {path, dir, inode, time}

    if dir == @target, do: Mix.Task.rerun("build", ["sitemap"])

    if dir == "priv" and (inode != previous_inode or time != previous_time) do
      case Path.extname(path) do
        ext when ext in [".css", ".js"] -> Mix.Task.rerun("build", ["assets"])
        ".md" -> Mix.Task.rerun("build", ["markdown"])
        _ -> :ok
      end
    end

    {:noreply, event}
  end

  defp directory(path) do
    path
    |> String.replace_prefix(File.cwd!(), "")
    |> String.split("/")
    |> Enum.at(1)
  end
end
