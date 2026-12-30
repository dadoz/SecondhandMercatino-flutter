import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';

const PORT = Number(process.env.PORT) || 3000;
const ROOT = process.cwd();
const ICON_PATH = path.join(ROOT, 'web', 'icons', 'Icon-192.png');

const HTML = `<!doctype html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>SecondHand Mercatino — Flutter Project</title>
  <link rel="icon" type="image/png" href="/icon.png" />
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body {
      min-height: 100vh;
      display: grid;
      place-items: center;
      padding: 24px;
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
      background: linear-gradient(135deg, #f8f6fb 0%, #ede7f6 100%);
      color: #141224;
    }
    .card {
      max-width: 480px;
      width: 100%;
      background: #ffffff;
      border: 1px solid #e2dcf0;
      border-radius: 24px;
      padding: 32px 28px;
      text-align: center;
      box-shadow: 0 18px 42px rgba(74, 13, 156, 0.08);
    }
    .icon {
      width: 96px;
      height: 96px;
      border-radius: 22px;
      margin: 0 auto 18px;
      display: block;
      box-shadow: 0 10px 24px rgba(17, 69, 55, 0.18);
    }
    h1 {
      font-size: 24px;
      font-weight: 800;
      letter-spacing: -0.02em;
      background: linear-gradient(90deg, #114537, #4a0d9c, #c81d60);
      -webkit-background-clip: text;
      -webkit-text-fill-color: transparent;
      margin-bottom: 8px;
    }
    p {
      font-size: 14px;
      line-height: 1.55;
      color: #5b556d;
      margin-bottom: 20px;
    }
    .box {
      text-align: left;
      background: #f6f3fb;
      border: 1px solid #e5ddf4;
      border-radius: 14px;
      padding: 14px 16px;
      font-size: 12.5px;
      line-height: 1.65;
      color: #2f2844;
    }
    code {
      font-family: ui-monospace, SFMono-Regular, Menlo, monospace;
      background: #e9e2f8;
      padding: 1px 6px;
      border-radius: 6px;
      font-size: 11.5px;
      color: #4a0d9c;
    }
    .meta {
      margin-top: 16px;
      font-size: 12px;
      color: #7c7491;
    }
  </style>
</head>
<body>
  <main class="card">
    <img src="/icon.png" alt="SecondHand Mercatino" class="icon" />
    <h1>SecondHand Mercatino</h1>
    <p>This repository is a pure flat Flutter application (<code>pubspec.yaml</code>). The Flutter SDK is not installed in this Node.js container, so build and run the app using your local Flutter CLI or GitHub Actions.</p>
    <div class="box">
      <div><strong>Web PWA:</strong> <code>flutter build web --release</code></div>
      <div><strong>Android APK:</strong> <code>flutter build apk --debug</code></div>
      <div><strong>CI Workflows:</strong> GitHub Pages &amp; Firebase App Distribution</div>
      <div><strong>Firebase Project:</strong> <code>gen-lang-client-0165148269</code></div>
    </div>
    <div class="meta">Flat Dart source in <code>lib/</code> &middot; Native containers in <code>android/</code>, <code>ios/</code>, <code>web/</code></div>
  </main>
</body>
</html>`;

const server = http.createServer((req, res) => {
  const urlPath = (req.url || '/').split('?')[0];
  if (urlPath === '/icon.png' && fs.existsSync(ICON_PATH)) {
    res.writeHead(200, { 'Content-Type': 'image/png', 'Cache-Control': 'no-cache' });
    fs.createReadStream(ICON_PATH).pipe(res);
    return;
  }
  res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
  res.end(HTML);
});

server.listen(PORT, '0.0.0.0', () => {
  console.log(`SecondHand Mercatino Flutter workspace server listening on http://localhost:${PORT}`);
});
