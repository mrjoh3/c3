

context('main package')



d <- data.frame(a = abs(rnorm(20) * 10),
               b = abs(rnorm(20) * 10),
               date = seq(as.Date("2014-01-01"), by = "month", length.out = 20),
               stringsAsFactors = TRUE)

d$c <- abs(rnorm(20) *10)
d$d <- abs(rnorm(20) *10)

cp <- c3(d)


test_that("a simple plot works", {
  expect_is(cp, "c3")
  expect_is(cp, "htmlwidget")
})



test_that('data structure is in the expected format', {

  expect_is(cp$x$data$json, 'json')

})

test_that('the data structure can be converted', {

  df <- fromJSON(cp$x$data$json)

  expect_is(df, 'data.frame')
  expect_equal(colnames(df), c('a','b','c','d'))
  expect_equal(nrow(df), 20)

})


context('color palettes')

test_that('colors can be set by RColorBrewer', {

  brw <- RColorBrewer(cp, 'Dark2')

  expect_equal(brw$x$color$pattern[1], "#1B9E77")

  expect_is(brw, "c3")
  expect_is(brw, "htmlwidget")

})


test_that('colors can be set by viridis', {

  vir <- c3_viridis(cp)

  expect_equal(vir$x$color$pattern[1], "#440154")

  expect_is(vir, "c3")
  expect_is(vir, "htmlwidget")

})


test_that('colors can be set manually', {

  clr <- c3_colour(cp, c('red','black','orange','green'))

  expect_equal(clr$x$color$pattern[1], "red")

  expect_is(clr, "c3")
  expect_is(clr, "htmlwidget")

})


context('grid.R')

test_that('grids can be added', {

  grd <- grid(cp,'y')

  expect_true(grd$x$grid$y$show)

  expect_is(grd, "c3")
  expect_is(grd, "htmlwidget")

})



context('legend.R')

test_that('legends can be removed', {

  lgd <- legend(cp, hide = TRUE)

  expect_true(lgd$x$legend$hide)

  expect_is(lgd, "c3")
  expect_is(lgd, "htmlwidget")

})


test_that('legends attribute can be modified', {

  lgd <- legend(cp, position = 'right')

  expect_equal(lgd$x$legend$position, 'right')
  expect_false(lgd$x$legend$hide)

  expect_is(lgd, "c3")
  expect_is(lgd, "htmlwidget")

})


context('region.R')

test_that('regions can be added', {

  reg <- region(cp, data.frame(axis = 'x',
                               start = 5,
                               end = 12,
                               stringsAsFactors = TRUE))

  expect_error(region(cp, data.frame(axis = 'x',
                               start = 5,
                               error = 4,
                               stringsAsFactors = TRUE))
               )

  expect_equal(reg$x$regions$start, 5)
  expect_equal(reg$x$regions$axis, factor('x'))

  expect_is(reg, "c3")
  expect_is(reg, "htmlwidget")

})



context('subchart.R')

test_that('subcharts can be added', {

  sbc <- subchart(cp)

  expect_true(sbc$x$subchart$show)
  expect_equal(sbc$x$subchart$size$height, 20)

  expect_is(sbc, "c3")
  expect_is(sbc, "htmlwidget")

})

test_that('subcharts attributes can be set', {

  sbc <- subchart(cp, height = 50)

  expect_true(sbc$x$subchart$show)
  expect_equal(sbc$x$subchart$size$height, 50)

  expect_is(sbc, "c3")
  expect_is(sbc, "htmlwidget")

})

test_that('subcharts onbrush attributes can be set', {

  b1 <- subchart(cp, onbrush = 'function (domain) { console.log(domain) }')
  b2 <- subchart(cp, onbrush = JS('function (domain) { console.log(domain) }'))

  expect_is(b1$x$subchart$onbrush, "JS_EVAL")
  expect_is(b2$x$subchart$onbrush, "JS_EVAL")

  expect_is(b1, "c3")
  expect_is(b1, "htmlwidget")
  expect_is(b2, "c3")
  expect_is(b2, "htmlwidget")

})

context('tooltip.R')

test_that('tooltips can be switched off', {

  tt <- tooltip(cp, show = FALSE)

  expect_false(tt$x$tooltip$show)

  expect_is(tt, "c3")
  expect_is(tt, "htmlwidget")

})


test_that('tooltips attributes can be set', {

  tt <- tooltip(cp, grouped = FALSE)

  expect_false(tt$x$tooltip$grouped)

  expect_is(tt, "c3")
  expect_is(tt, "htmlwidget")

})


context('zoom.R')

test_that('zoom settings work', {

  zm <- zoom(cp, rescale = TRUE)

  expect_true(zm$x$zoom$enabled)
  expect_true(zm$x$zoom$rescale)

  expect_is(zm, "c3")
  expect_is(zm, "htmlwidget")

})


context('Tibble Compatibility')

test_that('Tibble x axis can be defined', {

  d <- dplyr::as_tibble(d)

  cp <- c3(d, x = 'date')

  expect_is(cp, "c3")
  expect_is(cp, "htmlwidget")

})


context('Resize Behavior')

test_that('charts fill visible, hidden-tab, and resized panels consistently', {

  node_bin <- Sys.which('node')
  browser_candidates <- c(
    Sys.which('google-chrome'),
    Sys.which('chromium'),
    Sys.which('chromium-browser'),
    Sys.which('chrome'),
    Sys.which('msedge'),
    'C:/Program Files/Google/Chrome/Application/chrome.exe',
    'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe'
  )
  browser_bin <- ''
  for (cand in browser_candidates) {
    if (nzchar(cand) && file.exists(cand)) {
      browser_bin <- cand
      break
    }
  }

  skip_if(!nzchar(node_bin) || !nzchar(browser_bin), 'node and Chromium/Edge required')
  ws_check <- suppressWarnings(system2(
    node_bin,
    c('-e', shQuote('process.exit(typeof WebSocket === "function" ? 0 : 1)')),
    stdout = FALSE,
    stderr = FALSE
  ))
  skip_if(ws_check != 0, 'Node.js with global WebSocket required')

  tmp_dir <- tempfile('c3-resize-')
  dir.create(tmp_dir, recursive = TRUE)
  on.exit(unlink(tmp_dir, recursive = TRUE, force = TRUE), add = TRUE)

  w_vis <- c3(d)
  w_hid <- c3(d)
  w_fix <- c3_chart_size(c3(d), width = 400, height = 200)

  w1_path <- file.path(tmp_dir, 'w1.html')
  w2_path <- file.path(tmp_dir, 'w2.html')
  htmlwidgets::saveWidget(w_vis, w1_path, selfcontained = FALSE)
  htmlwidgets::saveWidget(w_fix, w2_path, selfcontained = FALSE)

  w1_lines <- readLines(w1_path, warn = FALSE)
  w2_lines <- readLines(w2_path, warn = FALSE)

  dep_lines <- w1_lines[grepl('<(script|link)[^>]*(src|href)="w1_files/', w1_lines)]
  extract_json <- function(lines) {
    line <- lines[grepl('type="application/json"', lines)][1]
    sub('.*<script[^>]*>(.*)</script>.*', '\\1', line)
  }
  json_default <- extract_json(w1_lines)
  json_fixed <- extract_json(w2_lines)

  dashboard_html <- c(
    '<!DOCTYPE html>',
    '<html lang="en"><head><meta charset="utf-8"/>',
    dep_lines,
    '<style>',
    'html, body { margin: 0; padding: 0; }',
    '.panel { width: 800px; height: 600px; position: relative; }',
    '.panel.hidden { display: none; }',
    '.panel .html-widget, .panel .html-widget-static-bound { width: 100% !important; height: 100% !important; }',
    '</style></head><body>',
    '<div id="panel-vis" class="panel">',
    '  <div class="c3 html-widget" id="c3-vis" style="width:800px;height:400px;"></div>',
    sprintf('  <script type="application/json" data-for="c3-vis">%s</script>', json_default),
    '</div>',
    '<div id="panel-hid" class="panel hidden">',
    '  <div class="c3 html-widget" id="c3-hid" style="width:800px;height:400px;"></div>',
    sprintf('  <script type="application/json" data-for="c3-hid">%s</script>', json_default),
    '</div>',
    '<div id="panel-fix" class="panel">',
    '  <div class="c3 html-widget" id="c3-fix" style="width:800px;height:400px;"></div>',
    sprintf('  <script type="application/json" data-for="c3-fix">%s</script>', json_fixed),
    '</div>',
    '<div class="c3 html-widget" id="c3-auto-pad" style="width:600px;height:auto;padding:10px;box-sizing:border-box;"></div>',
    sprintf('<script type="application/json" data-for="c3-auto-pad">%s</script>', json_default),
    '<div class="c3 html-widget" id="c3-auto-border" style="width:600px;height:auto;border:1px solid #ccc;box-sizing:border-box;"></div>',
    sprintf('<script type="application/json" data-for="c3-auto-border">%s</script>', json_default),
    '<div class="c3 html-widget" id="c3-fixed-pad" style="width:700px;height:500px;padding:20px;box-sizing:border-box;"></div>',
    sprintf('<script type="application/json" data-for="c3-fixed-pad">%s</script>', json_default),
    '</body></html>'
  )
  dash_path <- file.path(tmp_dir, 'dashboard.html')
  writeLines(dashboard_html, dash_path)

  runner_js <- c(
    "import { spawn } from 'node:child_process';",
    "import fs from 'node:fs';",
    "import { pathToFileURL } from 'node:url';",
    "const [,, configPath] = process.argv;",
    "const { browserBin, dashPath, standalonePath, profileDir } = JSON.parse(fs.readFileSync(configPath, 'utf8'));",
    "fs.mkdirSync(profileDir, { recursive: true });",
    "const chrome = spawn(browserBin, [",
    "  '--headless=new', '--disable-gpu', '--no-first-run', '--no-default-browser-check',",
    "  '--user-data-dir=' + profileDir, '--remote-debugging-port=0', '--window-size=1024,768', 'about:blank'",
    "], { stdio: ['ignore', 'pipe', 'pipe'] });",
    "let ws = null;",
    "try {",
    "  let wsUrl = null;",
    "  await new Promise((resolve, reject) => {",
    "    const t = setTimeout(() => reject(new Error('DevTools timeout')), 15000);",
    "    const onData = (c) => {",
    "      const m = c.toString().match(/DevTools listening on (ws:\\/\\/[^\\s]+)/);",
    "      if (m) { wsUrl = m[1]; clearTimeout(t); resolve(); }",
    "    };",
    "    chrome.stderr.on('data', onData); chrome.stdout.on('data', onData);",
    "  });",
    "  const port = new URL(wsUrl).port;",
    "  const targets = await (await fetch('http://127.0.0.1:' + port + '/json/list')).json();",
    "  const target = targets.find(t => t.type === 'page') || targets[0];",
    "  ws = new WebSocket(target.webSocketDebuggerUrl);",
    "  await new Promise((resolve, reject) => {",
    "    ws.addEventListener('open', resolve);",
    "    ws.addEventListener('error', (e) => reject(new Error('WebSocket error: ' + (e.message || 'unknown'))));",
    "  });",
    "  let nextId = 1; const pending = new Map();",
    "  ws.addEventListener('message', (ev) => {",
    "    const m = JSON.parse(ev.data);",
    "    if (m.id && pending.has(m.id)) {",
    "      const { resolve, reject } = pending.get(m.id); pending.delete(m.id);",
    "      if (m.error) reject(new Error(JSON.stringify(m.error))); else resolve(m.result);",
    "    }",
    "  });",
    "  const send = (method, params = {}) => new Promise((resolve, reject) => {",
    "    const id = nextId++; pending.set(id, { resolve, reject });",
    "    ws.send(JSON.stringify({ id, method, params }));",
    "  });",
    "  const evalJS = async (expression) => {",
    "    const res = await send('Runtime.evaluate', { expression, returnByValue: true, awaitPromise: true });",
    "    if (res.exceptionDetails) throw new Error(JSON.stringify(res.exceptionDetails));",
    "    return res.result.value;",
    "  };",
    "  await send('Page.enable'); await send('Runtime.enable');",
    "  await send('Page.navigate', { url: pathToFileURL(standalonePath).href });",
    "  await new Promise(r => setTimeout(r, 600));",
    "  const standalone = await evalJS(`(() => {",
    "    const el = document.querySelector('.c3'); const svg = el.querySelector('svg');",
    "    const r = el.getBoundingClientRect();",
    "    return { elW: Math.round(r.width), elH: Math.round(r.height), svgW: Number(svg.getAttribute('width')), svgH: Number(svg.getAttribute('height')) };",
    "  })()`);",
    "  await send('Page.navigate', { url: pathToFileURL(dashPath).href });",
    "  await new Promise(r => setTimeout(r, 300));",
    "  const readBox = (ids) => evalJS(`(() => {",
    "    const out = {};",
    "    for (const id of ${JSON.stringify(ids)}) {",
    "      const el = document.getElementById(id); const svg = el.querySelector('svg');",
    "      const r = el.getBoundingClientRect();",
    "      out[id] = {",
    "        elW: Math.round(r.width), elH: Math.round(r.height),",
    "        scrollW: el.scrollWidth, scrollH: el.scrollHeight,",
    "        clientW: el.clientWidth, clientH: el.clientHeight,",
    "        svgW: Number(svg.getAttribute('width')), svgH: Number(svg.getAttribute('height'))",
    "      };",
    "    }",
    "    return out;",
    "  })()`);",
    "  const autoT1 = await readBox(['c3-auto-pad', 'c3-auto-border']);",
    "  await new Promise(r => setTimeout(r, 500));",
    "  const autoT2 = await readBox(['c3-auto-pad', 'c3-auto-border']);",
    "  await new Promise(r => setTimeout(r, 500));",
    "  const autoT3 = await readBox(['c3-auto-pad', 'c3-auto-border']);",
    "  const initial = await readBox(['c3-vis', 'c3-hid', 'c3-fix', 'c3-fixed-pad']);",
    "  await evalJS(`document.getElementById('panel-hid').classList.remove('hidden')`);",
    "  await new Promise(r => setTimeout(r, 400));",
    "  const afterShow = await readBox(['c3-vis', 'c3-hid', 'c3-fix']);",
    "  await evalJS(`(() => {",
    "    for (const id of ['panel-vis', 'panel-hid']) {",
    "      const p = document.getElementById(id); p.style.width = '800px'; p.style.height = '720px';",
    "    }",
    "    window.dispatchEvent(new Event('resize'));",
    "  })()`);",
    "  await new Promise(r => setTimeout(r, 400));",
    "  const afterGrow = await readBox(['c3-vis', 'c3-hid', 'c3-fix']);",
    "  await evalJS(`(() => {",
    "    for (const id of ['panel-vis', 'panel-hid']) {",
    "      const p = document.getElementById(id); p.style.width = '500px'; p.style.height = '350px';",
    "    }",
    "    window.dispatchEvent(new Event('resize'));",
    "  })()`);",
    "  await new Promise(r => setTimeout(r, 400));",
    "  const afterShrink = await readBox(['c3-vis', 'c3-hid', 'c3-fix']);",
    "  console.log(JSON.stringify({ standalone, autoT1, autoT2, autoT3, initial, afterShow, afterGrow, afterShrink }));",
    "} finally {",
    "  if (ws) { try { ws.close(); } catch {} }",
    "  if (chrome.exitCode === null && chrome.signalCode === null) {",
    "    const exitP = new Promise(r => chrome.once('exit', r));",
    "    chrome.kill();",
    "    await exitP;",
    "  }",
    "}"
  )
  runner_path <- file.path(tmp_dir, 'runner.mjs')
  writeLines(runner_js, runner_path)

  profile_dir <- file.path(tmp_dir, 'profile')
  config_path <- file.path(tmp_dir, 'config.json')
  writeLines(jsonlite::toJSON(list(
    browserBin = browser_bin,
    dashPath = dash_path,
    standalonePath = w1_path,
    profileDir = profile_dir
  ), auto_unbox = TRUE), config_path)
  out <- system2(node_bin, shQuote(c(runner_path, config_path)), stdout = TRUE, stderr = TRUE)
  status <- attr(out, 'status')
  expect_true(is.null(status) || status == 0, info = paste(out, collapse = '\n'))

  res <- jsonlite::fromJSON(out[length(out)])

  # Standalone widget fills browser viewport rather than collapsing to 320px
  expect_equal(res$standalone$svgW, res$standalone$elW)
  expect_equal(res$standalone$svgH, res$standalone$elH)
  expect_gt(res$standalone$svgH, 400)

  # Visible panel fills 800x600 container on initial render
  expect_equal(res$initial$`c3-vis`$svgW, 800)
  expect_equal(res$initial$`c3-vis`$svgH, 600)

  # Hidden panel expands to fill 800x600 once shown
  expect_equal(res$afterShow$`c3-hid`$svgW, 800)
  expect_equal(res$afterShow$`c3-hid`$svgH, 600)

  # Both charts grow to 800x720 and shrink to 500x350 consistently
  expect_equal(res$afterGrow$`c3-vis`$svgW, 800)
  expect_equal(res$afterGrow$`c3-vis`$svgH, 720)
  expect_equal(res$afterGrow$`c3-hid`$svgW, 800)
  expect_equal(res$afterGrow$`c3-hid`$svgH, 720)

  expect_equal(res$afterShrink$`c3-vis`$svgW, 500)
  expect_equal(res$afterShrink$`c3-vis`$svgH, 350)
  expect_equal(res$afterShrink$`c3-hid`$svgW, 500)
  expect_equal(res$afterShrink$`c3-hid`$svgH, 350)

  # Explicit c3_chart_size remains preserved across page resizes
  expect_equal(res$afterGrow$`c3-fix`$svgW, 400)
  expect_equal(res$afterGrow$`c3-fix`$svgH, 200)

  # height: auto widgets with padding or border do not collapse or enter a growth loop
  for (id in c('c3-auto-pad', 'c3-auto-border')) {
    expect_gte(res$autoT1[[id]]$svgH, 300)
    expect_equal(res$autoT2[[id]]$svgH, res$autoT1[[id]]$svgH)
    expect_equal(res$autoT3[[id]]$svgH, res$autoT1[[id]]$svgH)
    expect_equal(res$autoT2[[id]]$elH, res$autoT1[[id]]$elH)
    expect_equal(res$autoT3[[id]]$elH, res$autoT1[[id]]$elH)
  }

  # Fixed padded container sizes SVG to content box without overflowing scrollWidth/scrollHeight
  expect_equal(res$initial$`c3-fixed-pad`$svgW, 660)
  expect_equal(res$initial$`c3-fixed-pad`$svgH, 460)
  expect_lte(res$initial$`c3-fixed-pad`$scrollW, res$initial$`c3-fixed-pad`$clientW)
  expect_lte(res$initial$`c3-fixed-pad`$scrollH, res$initial$`c3-fixed-pad`$clientH)

})
