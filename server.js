const express = require('express');
const path = require('path');
const fs = require('fs');

const app = express();
const PORT = process.env.PORT || 8080;

// Statische Dateien (HTML, CSS, JS)
app.use(express.static(path.join(__dirname, 'public')));

// Download-Route – generiert Skript dynamisch mit gewähltem Limit
app.get('/download', (req, res) => {
  const scriptPath = path.join(__dirname, 'scripts', 'ProtonVPN_AutoReconnect.ps1');

  if (!fs.existsSync(scriptPath)) {
    return res.status(404).send('Skript nicht gefunden.');
  }

  // Limit aus Query-Parameter lesen, validieren (0.5 – 10 GB)
  let limit = parseFloat(req.query.limit);
  if (isNaN(limit) || limit < 0.5 || limit > 10) limit = 3.0;
  limit = Math.round(limit * 10) / 10; // auf 1 Dezimale runden

  // Skript einlesen und $LimitGB ersetzen
  let script = fs.readFileSync(scriptPath, 'utf8');
  script = script.replace(
    /^\$LimitGB\s*=\s*[\d.]+/m,
    `$LimitGB        = ${limit.toFixed(1)}`
  );

  res.setHeader('Content-Disposition', 'attachment; filename="ProtonVPN_AutoReconnect.ps1"');
  res.setHeader('Content-Type', 'application/octet-stream');
  res.send(script);
});

// Fallback → index.html
app.get('*', (req, res) => {
  res.sendFile(path.join(__dirname, 'public', 'index.html'));
});

app.listen(PORT, () => {
  console.log(`\n🛡️  ProtonVPN Tool läuft auf http://localhost:${PORT}\n`);
});
