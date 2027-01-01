defmodule WSS.Server do
  use Plug.Builder

  @dst Application.compile_env!(:wss, :dst)

  plug(Plug.Logger, log: :debug)
  plug(Plug.Static, at: "/", from: @dst)
  plug(:not_found)

  defp not_found(conn, _) do
    if html?(conn) do
      case path(conn) do
        nil -> send_file(conn, 404, "#{@dst}/404.html")
        file -> send_file(conn, 200, file)
      end
    else
      send_resp(conn, 404, "Not Found")
    end
  end

  defp html?(conn) do
    conn
    |> get_req_header("accept")
    |> Enum.any?(&String.contains?(&1, "text/html"))
  end

  defp path(conn) do
    path = Enum.join(conn.path_info, "/")

    [".html", "/index.html"]
    |> Enum.map(&"#{@dst}/#{path}#{&1}")
    |> Enum.find(&File.exists?/1)
  end
end
