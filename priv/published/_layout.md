---
pageTitle: "We Ship Software"
pageClass: ""
pageId: ""
fonts:
  [
    "text/400",
    "text/400i",
    "text/500",
    "text/700",
    "text/700i",
    "text/900",
    "handwriting/400",
  ]
---

<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="utf-8">
    <meta name="description" content="We Ship Software">
    <meta name="keywords" content="We Ship Software">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="apple-touch-icon" href="/@/images/touch-icon.png">
    <link rel="icon" sizes="192x192" href="/@/images/touch-icon.png">
    <link rel="icon" type="image/x-icon" href="/@/images/favicon.ico">
    <link :for={path <- @fonts} rel="preload" as="font" type="font/woff2"
      href={"/@/fonts/#{path}.woff2"}>
    <link rel="stylesheet" href={WSS.cache_path("/@/styles.css")}>
    <script src={WSS.cache_path("/@/async.js")} async></script>
    <script src={WSS.cache_path("/@/defer.js")} defer></script>
    <title>{@pageTitle}</title>
  </head>
  <body class={@pageClass} id={@pageId}>
    <main>
      <div id="banner">
        We have <strong>1 opening</strong> remaining for Q1 2027.
        <a href="mailto:email@weshipsoftware.com">Email</a> about booking.
      </div>
      <header>
        <a href="mailto:email@weshipsoftware.com">email@weshipsoftware.com</a>
        <a href="/">ReadMe</a>
      </header>
      <article>
        {WSS.render @inner_content}
      </article>
    </main>
  </body>
</html>
