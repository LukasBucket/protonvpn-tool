# 🛡️ ProtonVPN AutoReconnect – Website

Eine Website zum Download des PowerShell-Skripts. Freunde können die Seite besuchen und das Skript herunterladen – aber nichts bearbeiten.

---

## 🚀 Lokale Entwicklung (VS Code)

```bash
# 1. Abhängigkeiten installieren
npm install

# 2. Server starten
npm start
# → Öffne http://localhost:3000
```

---

## 🌍 Online hosten (kostenlos) – Schritt für Schritt

### Option A: Railway (empfohlen, einfachster Weg)

1. Gehe zu https://railway.app und registriere dich (kostenlos)
2. Klick auf **"New Project" → "Deploy from GitHub repo"**
3. Lade diesen Ordner auf GitHub hoch (oder zippe ihn und nutze Railway's direkten Upload)
4. Railway erkennt `package.json` automatisch und startet den Server
5. Du bekommst eine URL wie `https://protonvpn-tool.up.railway.app` → die kannst du teilen!

### Option B: Render.com

1. Gehe zu https://render.com → "New Web Service"
2. GitHub-Repo verbinden (oder manuell hochladen)
3. Start Command: `node server.js`
4. Kostenlos deployen → URL teilen

### Option C: Glitch.com (kein GitHub nötig)

1. Gehe zu https://glitch.com → "New Project" → "Import from GitHub"
2. Oder: Alle Dateien direkt in den Editor einfügen
3. Sofort live unter `https://dein-name.glitch.me`

---

## 📁 Projektstruktur

```
protonvpn-tool/
├── server.js            ← Node.js Express Server
├── package.json         ← Abhängigkeiten
├── scripts/
│   └── ProtonVPN_AutoReconnect.ps1   ← Das Skript (wird heruntergeladen)
└── public/
    ├── index.html       ← Die Website
    ├── css/style.css    ← Design
    └── js/main.js       ← Interaktivität
```

---

## ✏️ Skript aktualisieren

Ersetze einfach die Datei `scripts/ProtonVPN_AutoReconnect.ps1` mit einer neuen Version.
Die Website bleibt gleich – nur der Download-Link liefert die neue Datei.
