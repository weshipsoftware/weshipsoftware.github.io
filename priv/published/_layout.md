---
pageTitle: We Ship Software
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
    <link rel="stylesheet" href={HTML.cache_path("/@/styles.css")}>
    <script async src="https://plausible.io/js/pa-8nTgQuke-dyGyCMrKZWDY.js"></script>
    <script src={HTML.cache_path("/@/async.js")} async></script>
    <script src={HTML.cache_path("/@/defer.js")} defer></script>
    <title>{@pageTitle}</title>
  </head>
  <body class={@pageClass} id={@pageId}>
    <main>
      <div id="banner">
        We have <strong>1 opening</strong> remaining for Q1 2027.
        <a href="mailto:email@weshipsoftware.com">Contact us</a> about booking.
      </div>
      <header>
        <div id="logo">
          <span></span>
          <div>
            <span>We Ship</span>
            <span>Software</span>
          </div>
        </div>
      </header>
      <article>
        {HTML.render @inner_content}
      </article>
      <footer>
        <p id="mark">
          <span></span>
          WSS
        </p>
        <!--<p>
          <a href="/">ReadMe</a>
          <a href="/previous-gigs">Previous Gigs</a>
          <a href="https://calendly.com/email-weshipsoftware/30min">Calendly</a>
        </p>-->
        <p>
          <small>
            Copyright © {Date.utc_today().year} We Ship Software, LLC.
            <br>
            <a href="mailto:email@weshipsoftware.com">email@weshipsoftware.com</a>
          </small>
        </p>
        <p id="socials">
          <a href="https://github.com/weshipsoftware">
            <img src="/@/images/footer/github.svg" alt="GitHub">
          </a>
          <a href="https://www.linkedin.com/company/weshipsoftware">
            <img src="/@/images/footer/linkedin.svg" alt="LinkedIn">
          </a>
          <a href="https://www.youtube.com/@weshipsoftware">
            <img src="/@/images/footer/youtube.svg" alt="YouTube">
          </a>
        </p>
      </footer>
    </main>
  </body>
</html>
