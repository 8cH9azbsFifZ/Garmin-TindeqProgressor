# Alternative Installation: Direkt aus VS Code (Mac)

Falls Android File Transfer Probleme macht, kannst du die App auch **direkt aus VS Code** auf die Uhr laden.

## Voraussetzungen

1. **VS Code** mit Monkey C Extension
2. **Connect IQ SDK** installiert
3. **Developer Key** (.der Datei)

## Schritt-für-Schritt

### 1. Projekt in VS Code öffnen

```bash
cd TindeqProgressor
code .
```

### 2. Build-Command ausführen

Drücke `Cmd + Shift + P` und wähle:
- **"Monkey C: Build for Device"**

Oder nutze das Terminal:

```bash
# Kompiliere für Fenix 6
monkeyc -d fenix6 \
  -f monkey.jungle \
  -o build/TindeqProgressor.prg \
  -y ~/Downloads/developer_key.der
```

### 3. PRG-Datei finden

Die `.prg` Datei liegt jetzt in:
- `bin/TindeqProgressor.prg` (via VS Code)
- `build/TindeqProgressor.prg` (via Terminal)

### 4. Mit Android File Transfer übertragen

1. **Garmin Express BEENDEN** (sehr wichtig!)
2. **Android File Transfer** öffnen
3. Fenix 6 per USB verbinden
4. Zu `GARMIN/APPS/` navigieren
5. `TindeqProgressor.prg` dorthin kopieren
6. Uhr trennen

### 5. App auf der Uhr finden

Die App erscheint NICHT im normalen App-Menü!

**So verwendest du sie:**

1. **Activity starten** (z.B. "Krafttraining" oder "Andere")
2. Während der Activity: **UP-Taste** halten → **Einstellungen**
3. **Datenfelder** → **Layout** wählen
4. **Tindeq Progressor** als Data Field hinzufügen
5. Fertig!

## Troubleshooting

### "Android File Transfer startet nicht"

```bash
# Beende alle Prozesse
killall "Android File Transfer Agent"
killall "Garmin Express"

# Starte Android File Transfer neu
open -a "Android File Transfer"
```

### "Uhr wird nicht erkannt"

1. USB-Kabel ab- und wieder anstecken
2. Auf der Uhr: **Einstellungen** → **System** → **USB-Modus** → **MTP**
3. Garmin Express wirklich beendet? (Check in Activity Monitor!)

### "Ich sehe keinen GARMIN Ordner"

Wenn Android File Transfer die Uhr zeigt, aber keinen GARMIN Ordner:

1. Die Ordnerstruktur ist manchmal versteckt
2. Versuche in Android File Transfer nach oben zu navigieren
3. Der Pfad sollte sein: `/GARMIN/APPS/`

### "App erscheint nicht auf der Uhr"

Die App ist ein **Data Field**, keine standalone App!

**Richtig:**
- Activity starten → Data Field hinzufügen → Tindeq Progressor

**Falsch:**
- Im App-Menü suchen ❌

## Alternative: Commander One verwenden

Falls Android File Transfer gar nicht funktioniert:

```bash
# Download Commander One (kostenlos)
https://mac.eltima.com/file-manager.html

# Oder via Homebrew
brew install --cask commander-one
```

Commander One:
1. Starten und Fenix 6 verbinden
2. Zeigt MTP-Geräte direkt an
3. Drag & Drop möglich
4. Funktioniert oft besser als Android File Transfer

## Noch einfacher: Kompilieren und direkt kopieren

Du kannst auch ein Shell-Script erstellen:

```bash
#!/bin/bash
# install_to_watch.sh

# Garmin Express beenden
killall "Garmin Express" 2>/dev/null

# Kompilieren
monkeyc -d fenix6 \
  -f monkey.jungle \
  -o /tmp/TindeqProgressor.prg \
  -y ~/Downloads/developer_key.der

# Warte auf Android File Transfer
echo "Starte Android File Transfer..."
open -a "Android File Transfer"

echo ""
echo "Bitte:"
echo "1. Fenix 6 per USB verbinden"
echo "2. Zu GARMIN/APPS navigieren"
echo "3. /tmp/TindeqProgressor.prg dorthin kopieren"
echo ""
echo "Datei liegt bereit in: /tmp/TindeqProgressor.prg"
```

Ausführen:
```bash
chmod +x install_to_watch.sh
./install_to_watch.sh
```

---

**Tipp:** Wenn du die App öfter aktualisieren willst, lösche die alte `.prg` Datei NICHT - einfach überschreiben!
