defmodule App do
  use Application

  alias Server
  alias Watcher

  @src Application.compile_env!(:wss, :src)
  @dst Application.compile_env!(:wss, :dst)

  def start(_type, _args) do
    Code.ensure_loaded!(Phoenix.LiveView.TagEngine)

    children = [
      {Bandit, plug: Server},
      {Watcher, [@src, @dst]}
    ]

    Supervisor.start_link(children, strategy: :one_for_one, name: Supervisor)
  end
end
