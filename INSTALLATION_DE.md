# Schnellstart-Anleitung (Deutsch)

## Was du brauchst

1. **Garmin Connect IQ SDK** - Download von https://developer.garmin.com/connect-iq/sdk/
2. **Visual Studio Code** mit Monkey C Extension
3. **Developer Key** - Registrierung auf https://developer.garmin.com/

## In 5 Schritten zur fertigen App

### Schritt 1: SDK installieren
```bash
# Download SDK Manager
# Installiere das aktuelle Connect IQ SDK
# Wähle deine Geräte aus (z.B. Fenix 7)
```

### Schritt 2: VS Code einrichten
```bash
# Installiere VS Code
# Installiere "Monkey C" Extension
# Öffne Command Palette (Strg+Shift+P)
# "Monkey C: Verify Installation"
```

### Schritt 3: Kompilieren
```bash
cd TindeqProgressor

# Für deine Uhr kompilieren (ersetze fenix7 mit deinem Modell)
monkeyc -d fenix7 -f monkey.jungle -o TindeqProgressor.prg -y ~/developer_key.der

# Testen im Simulator
monkeydo TindeqProgressor.prg fenix7
```

### Schritt 4: Auf Uhr laden
```bash
# Verbinde deine Garmin per USB
# Kopiere TindeqProgressor.prg nach GARMIN/Apps/
# Uhr trennen und neu starten
```

### Schritt 5: Benutzen
1. Activity starten (z.B. Krafttraining)
2. Data Field "Tindeq Progressor" auswählen
3. Progressor einschalten
4. App verbindet automatisch
5. SELECT drücken → Messung startet!

## Wichtige Hinweise

⚠️ **Progressor muss eingeschaltet sein** (grüne LED blinkt)  
⚠️ **Tindeq App schließen** (nur eine BLE-Verbindung möglich)  
⚠️ **Neustart** wenn keine Verbindung: Progressor aus/ein, dann SELECT drücken  

## Was wird angezeigt?

- **Große Zahl** = Aktuelle Kraft in kg
- **"Peak: XX kg"** = Maximale Kraft im aktuellen Set
- **"Batt: X.X V"** = Batteriespannung des Progressors
- **Status** = Grün bei Verbindung, Rot wenn getrennt
- **MESSUNG** = Läuft gerade, BEREIT = Bereit zum Start

## Bedienung

| Taste | Funktion |
|-------|----------|
| SELECT | Messung starten/stoppen |
| BACK | Messung beenden (wenn aktiv) |

## Daten auswerten

Nach dem Training:
1. Activity beenden und speichern
2. In **Garmin Connect** öffnen
3. Kraftdaten sind als Custom Metric aufgezeichnet
4. Field-Name: "tindeq_force" (in kg)

## Probleme?

**Keine Verbindung:**
- Progressor eingeschaltet?
- Tindeq App geschlossen?
- SELECT für manuellen Scan drücken

**Messung startet nicht:**
- 2-3 Sekunden warten nach Verbindung
- SELECT erneut drücken

**App zeigt nichts:**
- Ist das Data Field richtig eingebunden?
- Activity-Modus gewählt?

## Für Fortgeschrittene

### .iq Package erstellen (für Connect IQ Store)
```bash
monkeyc -e -o TindeqProgressor.iq -w -f monkey.jungle -y ~/developer_key.der
```

### Mit verschiedenen Devices testen
```bash
# Alle unterstützten Devices in manifest.xml
# Kompiliere für jedes einzeln:
monkeyc -d fenix6 -f monkey.jungle -o build/fenix6.prg -y ~/key.der
monkeyc -d fr955 -f monkey.jungle -o build/fr955.prg -y ~/key.der
# etc.
```

### Logs anschauen
```bash
# Im Simulator (connectiq) läuft eine Console
# Alle Sys.println() Ausgaben werden dort angezeigt
# Sehr hilfreich zum Debuggen!
```

---

**Viel Spaß beim Trainieren! 🎯**
