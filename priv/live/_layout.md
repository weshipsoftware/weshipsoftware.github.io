<%
  build_ts = round(System.os_time(:second) / 60)
%>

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
    <link rel="preload" as="font" type="font/woff2" href="/@/fonts/400.woff2">
    <link rel="preload" as="font" type="font/woff2" href="/@/fonts/400i.woff2">
    <link rel="preload" as="font" type="font/woff2" href="/@/fonts/500.woff2">
    <link rel="preload" as="font" type="font/woff2" href="/@/fonts/700.woff2">
    <link rel="preload" as="font" type="font/woff2" href="/@/fonts/700i.woff2">
    <link rel="preload" as="font" type="font/woff2" href="/@/fonts/900.woff2">
    <link rel="preload" as="font" type="font/woff2" href="/@/fonts/note.woff2">
    <link rel="stylesheet" href="/@/styles.css?<%= build_ts %>">
    <script src="/@/async.js?<%= build_ts %>" async></script>
    <script src="/@/defer.js?<%= build_ts %>" defer></script>
    <title><%= assigns[:pageTitle] || "We Ship Software" %></title>
  </head>
  <body class="<%= assigns[:pageClass] %>" id="<%= assigns[:pageId] %>">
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
        <%= @inner_content %>
      </article>
    </main>
  </body>
</html>
