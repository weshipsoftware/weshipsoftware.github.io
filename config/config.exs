import Config

config :mdex, parser: MDExNative

src = Path.expand("../priv/published", __DIR__)
dst = Path.expand("../docs", __DIR__)
tmp = Path.expand("../_build/tmp", __DIR__)

config :esbuild,
  version: "0.28.2",
  default: [
    args: ~w(async.js defer.js styles.css
        --bundle
        --target=es2017
        --outdir=#{tmp}
        --external:/@/*
        --log-level=warning),
    cd: Path.join(src, "@"),
    env: %{"NODE_PATH" => Path.expand("../deps", __DIR__)}
  ]

config :wss,
  src: src,
  dst: dst,
  tmp: tmp
