import Config

source = "priv/published"
target = "docs"

config :esbuild,
  version: "0.28.2",
  default: [
    args: ~w(async.js defer.js styles.css
        --bundle
        --target=es2017
        --outdir=../../../#{target}/@
        --external:/@/*
        --log-level=warning),
    cd: Path.expand("../#{source}/@", __DIR__),
    env: %{"NODE_PATH" => Path.expand("../deps", __DIR__)}
  ]

config :wss, source: source, target: target
