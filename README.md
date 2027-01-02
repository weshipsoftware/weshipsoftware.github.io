# We Ship Software

This repository contains the Elixir application and content used to build the
[We Ship Software](https://weshipsoftware.com) website. It renders Markdown and
HEEx-style templates, bundles frontend assets, writes a sitemap, and serves the
generated site for local preview.

## Requirements

- Elixir `~> 1.20` and a compatible Erlang/OTP installation
- Mix dependencies and the esbuild binary configured by the project

## Get started

Fetch dependencies and start the application:

```sh
mix deps.get
mix run --no-halt
```

The watcher builds the site on startup and watches the configured input and
output directories. The Bandit preview server serves the generated site at
[http://localhost:4000](http://localhost:4000).

To build the site once without starting the application, watcher, or preview
server:

```sh
mix run --no-start -e 'App.build(:all)'
```

Generated HTML, assets, and `sitemap.xml` are written to `docs/`.

## Configuration and project layout

The project configuration is in the root-level `config.exs`. It sets:

- `priv/published/` as the source tree (`:paths.in`)
- `docs/` as the generated site and preview root (`:paths.out`)
- `_build/tmp/` as intermediate asset output (`:paths.tmp`)
- `weshipsoftware.com` as the sitemap domain

`mix.exs` points Mix at `config.exs` and compiles the root-level `app.ex`. The
application modules are defined together in `app.ex`; there is no `lib/`
directory in the current layout.

```text
mix.exs                  Mix project, dependencies, and application setup
config.exs               Site paths, domain, MDEx, and esbuild configuration
app.ex                   Application, build, Markdown, server, sitemap, watcher,
                         and HTML helper modules
priv/published/          Published Markdown, layouts, fragments, and assets
priv/drafts/             Draft content; not included in the configured source
                         tree
docs/                    Generated static site
```

## Content and templates

Add or edit `.md` files under `priv/published/`. Each eligible Markdown file is
rendered to an `.html` file at the corresponding location under `docs/`. For
example:

```text
priv/published/previous-gigs/example.md
    -> docs/previous-gigs/example.html
```

A file whose basename starts with `_` is treated as a reusable layout or
fragment, not as a standalone page. Pages can use YAML front matter for values
such as `layout`, `pageTitle`, `pageClass`, `pageId`, and template assigns:

```markdown
---
layout: _layout.md
pageTitle: Example page
pageClass: example
pageId: example
---

Page content goes here.
```

Markdown is parsed with MDEx. The renderer enables tables, strikethrough, task
lists, syntax highlighting, and block IDs. A `layout` names another
Markdown/HEEx template in `priv/published/`; the rendered page is passed to it
as `@inner_content`.

Templates can use the `HTML` helpers defined in `app.ex`:

- `HTML.include("_fragment.md")` renders a fragment with the current assigns.
- `HTML.breadcrumbs(@breadcrumbs)` renders breadcrumb markup.
- `HTML.cache_path("/@/styles.css")` appends the file modification time to an
  asset URL.
- `HTML.render(content)` marks rendered HTML as safe for template output.

## Frontend assets

The esbuild configuration in `config.exs` uses these entry points from
`priv/published/@/`:

- `async.js`
- `defer.js`
- `styles.css`

The bundle is generated under `_build/tmp/` and synchronized to `docs/@/`.
Imported CSS and other assets are included through the configured esbuild entry
points.

## Build and watch behavior

`App.build/1` provides the build steps:

- `App.build(:assets)` bundles assets and rebuilds Markdown if synchronized assets
  changed.
- `App.build(:markdown)` renders eligible source Markdown files.
- `App.build(:sitemap)` writes `docs/sitemap.xml` for generated HTML pages,
  excluding `404.html`.
- `App.build(:all)` runs assets, Markdown, and sitemap generation in order.

`Watcher` runs the full build on startup. Afterwards, source `.md` changes
trigger Markdown rendering, source `.css` and `.js` changes trigger the asset
build, and output HTML changes trigger sitemap generation. Builds run
immediately for each relevant filesystem event, so a burst of events can cause
repeated builds.

`Server` serves files from `docs/` and resolves extensionless HTML routes to
either a matching `.html` file or an `index.html` file. HTML requests use
`docs/404.html` when no page matches and that file exists.

`priv/drafts/` is not watched or built because the configured source tree is
`priv/published/`.
