defmodule WSS.Application do
  use Application

  alias WSS.{Server, Watcher}

  @source Application.compile_env!(:wss, :source)
  @target Application.compile_env!(:wss, :target)

  def start(_type, _args) do
    # TODO: Remove this when MDEx supports Phoenix LiveView tags natively.
    Code.ensure_loaded!(Phoenix.LiveView.TagEngine)

    children = [
      {Bandit, plug: Server},
      {Watcher, [@source, @target]}
    ]

    Supervisor.start_link(children, strategy: :one_for_one, name: Supervisor)
  end
end
