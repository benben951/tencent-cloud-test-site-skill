param(
  [string]$OutputPath = (Join-Path (Get-Location) "tencent-cloud-probe-site"),
  [string]$AppName = "tencent-cloud-probe-site",
  [int]$Port = 8787,
  [switch]$Force,
  [switch]$RunLocalTest,
  [switch]$CreateZip
)

$ErrorActionPreference = "Stop"

function Write-FileUtf8($Path, $Content) {
  $dir = Split-Path -Parent $Path
  if ($dir -and !(Test-Path $dir)) {
    New-Item -ItemType Directory -Force $dir | Out-Null
  }
  Set-Content -Path $Path -Value $Content -Encoding UTF8
}

$resolved = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputPath)
if ((Test-Path $resolved) -and -not $Force) {
  throw "OutputPath already exists: $resolved. Use -Force to overwrite generated files."
}

New-Item -ItemType Directory -Force $resolved | Out-Null
New-Item -ItemType Directory -Force (Join-Path $resolved "public") | Out-Null

$packageJson = @"
{
  "name": "$AppName",
  "version": "0.1.0",
  "private": true,
  "description": "Minimal Tencent Cloud probe site for CloudBase or CloudRun deployment checks.",
  "main": "server.js",
  "scripts": {
    "start": "node server.js",
    "dev": "node server.js"
  },
  "engines": {
    "node": ">=18"
  },
  "dependencies": {
    "express": "^4.21.2"
  }
}
"@

$serverJs = @'
const express = require("express");
const path = require("path");

const app = express();
const port = Number(process.env.PORT || 8080);
const serviceName = process.env.SERVICE_NAME || "tencent-cloud-probe-site";

app.disable("x-powered-by");

app.use((req, res, next) => {
  res.setHeader("X-Probe-Service", serviceName);
  next();
});

app.use(
  express.static(path.join(__dirname, "public"), {
    setHeaders(res) {
      res.setHeader("Cache-Control", "no-store");
    },
  })
);

app.get("/health", (_req, res) => {
  res.json({
    ok: true,
    service: serviceName,
    node: process.version,
    env: process.env.TCB_ENV || process.env.NODE_ENV || "local",
    hasProbeSecret: Boolean(process.env.PROBE_SECRET),
    time: new Date().toISOString(),
  });
});

app.get("/api/echo", (req, res) => {
  res.json({ ok: true, query: req.query, time: new Date().toISOString() });
});

app.get("*", (_req, res) => {
  res.sendFile(path.join(__dirname, "public", "index.html"));
});

app.listen(port, "0.0.0.0", () => {
  console.log(`${serviceName} listening on 0.0.0.0:${port}`);
});
'@

$indexHtml = @'
<!doctype html>
<html lang="zh-CN">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Tencent Cloud Probe Site</title>
    <link rel="stylesheet" href="/style.css" />
  </head>
  <body>
    <main class="shell">
      <section class="card">
        <p class="eyebrow">Tencent Cloud Probe</p>
        <h1>最小测试站已启动</h1>
        <p class="lead">先验证首页、静态资源、API、环境变量和手机访问，再迁移真实项目。</p>
        <div class="grid">
          <article><span>Homepage</span><strong id="homeStatus">OK</strong></article>
          <article><span>Health API</span><strong id="healthStatus">checking</strong></article>
          <article><span>Echo API</span><strong id="echoStatus">checking</strong></article>
        </div>
        <pre id="output">Loading...</pre>
      </section>
    </main>
    <script src="/client.js"></script>
  </body>
</html>
'@

$styleCss = @'
:root {
  color-scheme: light;
  --bg: #eef7ff;
  --card: rgba(255, 255, 255, 0.82);
  --ink: #17233c;
  --muted: #59708f;
  --brand: #2378ff;
  --ok: #16a36b;
}

* { box-sizing: border-box; }
body {
  margin: 0;
  min-height: 100vh;
  font-family: "Trebuchet MS", "Microsoft YaHei", sans-serif;
  color: var(--ink);
  background:
    radial-gradient(circle at 20% 20%, rgba(35,120,255,.22), transparent 28rem),
    radial-gradient(circle at 80% 10%, rgba(22,163,107,.18), transparent 24rem),
    linear-gradient(135deg, #f8fcff, var(--bg));
}
.shell { width: min(960px, calc(100% - 32px)); margin: 0 auto; padding: 8vh 0; }
.card {
  border: 1px solid rgba(35, 120, 255, .18);
  border-radius: 28px;
  padding: clamp(24px, 5vw, 56px);
  background: var(--card);
  box-shadow: 0 24px 80px rgba(23, 35, 60, .14);
  backdrop-filter: blur(18px);
}
.eyebrow { color: var(--brand); font-weight: 800; letter-spacing: .14em; text-transform: uppercase; }
h1 { margin: 0; font-size: clamp(34px, 7vw, 72px); letter-spacing: -0.06em; }
.lead { color: var(--muted); font-size: clamp(17px, 2.8vw, 24px); line-height: 1.65; max-width: 760px; }
.grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 14px; margin: 28px 0; }
article { padding: 18px; border-radius: 18px; background: rgba(255,255,255,.72); }
article span { display:block; color: var(--muted); font-size: 13px; }
article strong { display:block; margin-top: 8px; color: var(--ok); font-size: 22px; }
pre { overflow: auto; padding: 18px; border-radius: 18px; background: #0d1628; color: #d8e6ff; }
@media (max-width: 720px) { .grid { grid-template-columns: 1fr; } }
'@

$clientJs = @'
async function getJson(url) {
  const response = await fetch(url, { cache: "no-store" });
  if (!response.ok) throw new Error(`${url} -> HTTP ${response.status}`);
  return response.json();
}

(async () => {
  const output = document.getElementById("output");
  const healthStatus = document.getElementById("healthStatus");
  const echoStatus = document.getElementById("echoStatus");
  try {
    const health = await getJson("/health");
    const echo = await getJson("/api/echo?msg=ok");
    healthStatus.textContent = health.ok ? "OK" : "FAIL";
    echoStatus.textContent = echo.ok ? "OK" : "FAIL";
    output.textContent = JSON.stringify({ health, echo }, null, 2);
  } catch (error) {
    healthStatus.textContent = "FAIL";
    echoStatus.textContent = "FAIL";
    output.textContent = String(error && error.message ? error.message : error);
  }
})();
'@

$dockerfile = @'
FROM node:20-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev || npm install --omit=dev
COPY . .
ENV NODE_ENV=production
ENV PORT=8080
EXPOSE 8080
CMD ["npm", "start"]
'@

$dockerignore = @'
node_modules
npm-debug.log
.env
*.zip
.git
'@

$envExample = @'
PORT=8080
SERVICE_NAME=tencent-cloud-probe-site
PROBE_SECRET=replace-with-cloud-env-value
'@

$checklist = @'
# Tencent Cloud Probe Checklist

Deploy this minimal site before migrating a real project.

Required public checks:

- Open `/` on PC.
- Open `/` on phone with mobile data.
- Open `/health`; confirm JSON response.
- Open `/api/echo?msg=ok`; confirm JSON response.
- Open `/client.js`; it must display JavaScript text, not download unexpectedly.
- Check Tencent Cloud billing page and know how to stop/delete the service.

If this probe fails, do not migrate the real project yet.
'@

Write-FileUtf8 (Join-Path $resolved "package.json") $packageJson
Write-FileUtf8 (Join-Path $resolved "server.js") $serverJs
Write-FileUtf8 (Join-Path $resolved "public\index.html") $indexHtml
Write-FileUtf8 (Join-Path $resolved "public\style.css") $styleCss
Write-FileUtf8 (Join-Path $resolved "public\client.js") $clientJs
Write-FileUtf8 (Join-Path $resolved "Dockerfile") $dockerfile
Write-FileUtf8 (Join-Path $resolved ".dockerignore") $dockerignore
Write-FileUtf8 (Join-Path $resolved ".env.example") $envExample
Write-FileUtf8 (Join-Path $resolved "DEPLOY_CHECKLIST.md") $checklist

if ($RunLocalTest) {
  Push-Location $resolved
  try {
    npm install | Out-Host
    $cmd = "`$env:PORT='$Port'; `$env:SERVICE_NAME='$AppName'; node server.js"
    $proc = Start-Process -FilePath "powershell" -ArgumentList "-NoProfile", "-Command", $cmd -WorkingDirectory $resolved -WindowStyle Hidden -PassThru
    Start-Sleep -Seconds 2
    try {
      $health = Invoke-RestMethod -Uri "http://127.0.0.1:$Port/health"
      $echo = Invoke-RestMethod -Uri "http://127.0.0.1:$Port/api/echo?msg=ok"
      $client = Invoke-WebRequest -Uri "http://127.0.0.1:$Port/client.js" -UseBasicParsing
      [pscustomobject]@{
        healthOk = $health.ok
        echoOk = $echo.ok
        clientContentType = $client.Headers["Content-Type"]
        localUrl = "http://127.0.0.1:$Port"
      } | ConvertTo-Json -Depth 5 | Write-Host
    } finally {
      Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
    }
  } finally {
    Pop-Location
  }
}

if ($CreateZip) {
  $zipPath = "$resolved.zip"
  if (Test-Path $zipPath) { Remove-Item -LiteralPath $zipPath -Force }
  Compress-Archive -Path (Join-Path $resolved "*") -DestinationPath $zipPath -Force
  Write-Host "Created zip: $zipPath"
}

Write-Host "Probe site created: $resolved"
