# We Ship Software

This repository contains the source and build tooling for the [We Ship
Software](https://weshipsoftware.com) website. It is a small Elixir application
that turns Markdown content and bundled assets into a static site in `docs/`,
and serves that output locally during development.

## Requirements

- Elixir `~> 1.20` and a compatible Erlang/OTP installation
- The dependencies and esbuild binary installed through Mix

## Get started

Install dependencies, then start the application:

```sh
mix deps.get
mix run --no-halt
```

On startup, the application builds the site and starts a local preview server.
It watches the configured source and output directories and rebuilds the
relevant parts when files change. Open
[http://localhost:4000](http://localhost:4000) to preview the site.

To generate the site once without starting the preview server or file watcher:

```sh
mix run --no-start -e 'WSS.run(:all)'
```

Generated HTML and bundled assets are written to `docs/`.

## Content and assets

The current source and output directories are configured in `config/config.exs`:

- `priv/published/` — published Markdown pages, layouts, and source assets
- `docs/` — generated static site

Add or edit `.md` files under `priv/published/`. Each Markdown page becomes an
`.html` file at the corresponding path in `docs/`. For example,
`priv/published/previous-gigs/example.md` generates
`docs/previous-gigs/example.html`.

Pages can start with YAML front matter delimited by `---`. Common fields include
`layout`, `pageTitle`, `pageClass`, and `pageId`:

```markdown
---
layout: _layout.md
pageTitle: "Example page"
pageClass: example
pageId: example
---

Page content goes here.
```

Markdown is rendered with MDEx, including table support. A `layout` value names
another Markdown/HEEx template in the source tree; the page's rendered content
is passed to it as `@inner_content`. Templates whose basename starts with `_`
are not built as standalone pages, but can be used as layouts or included
fragments. Use `WSS.include "_fragment.md"` from a template to render an
included fragment.

The esbuild configuration in `config/config.exs` bundles these entry points from
`priv/published/@/` into `docs/@/`:

- `styles.css`
- `async.js`
- `defer.js`

When those files or supported Markdown files change, the watcher runs the
corresponding build. Changes under `docs/` refresh the sitemap.

## Build pipeline

`WSS.run/1` exposes the build steps:

- `WSS.run(:assets)` bundles frontend assets with esbuild.
- `WSS.run(:markdown)` renders source Markdown to HTML.
- `WSS.run(:sitemap)` writes `docs/sitemap.xml` for generated HTML pages,
  excluding `404.html`.
- `WSS.run(:all)` runs all three steps in order.

The sitemap uses the site domain configured in `WSS.Sitemap`
(`https://weshipsoftware.com`).

## Project structure

```text
config/config.exs       Build source/output paths and esbuild settings
lib/application.ex      Starts the preview server and file watcher
lib/markdown.ex         Markdown, front matter, layout, and fragment rendering
lib/server.ex           Serves generated files and HTML routes
lib/sitemap.ex          Generates the XML sitemap
lib/watcher.ex          Watches for content and output changes
lib/wss.ex              Build entry points and template helpers
priv/published/         Published page and asset source
priv/drafts/            Unpublished content; not included in the configured build
docs/                   Generated static site
```

`priv/drafts/` is not part of the configured source tree, so its contents are
not built unless the source setting is changed.
