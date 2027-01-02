import Config

config :app,
  domain: "weshipsoftware.com",
  paths: %{
    in: "priv/published",
    out: "docs",
    tmp: Path.expand("_build/tmp", __DIR__)
  }

config :esbuild,
  version: "0.28.2",
  default: [
    args: ~w(async.js defer.js styles.css
        --bundle
        --target=es2017
        --outdir=#{read_config(:app)[:paths][:tmp]}
        --external:/@/*
        --log-level=warning),
    cd: Path.join(read_config(:app)[:paths][:in], "@"),
    env: %{"NODE_PATH" => Path.expand("deps", __DIR__)}
  ]

config :mdex, parser: MDExNative
