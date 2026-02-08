# Tindeq Progressor Garmin Connect IQ App

Diese App verbindet deinen **Tindeq Progressor** mit deiner **Garmin-Uhr** via Bluetooth Low Energy (BLE) und zeigt Live-Kraftdaten während einer Activity an.

## Features

✅ **Live-Kraftanzeige** - Sehe deine aktuelle Zugkraft in Echtzeit  
✅ **Peak-Tracking** - Zeigt die maximale Kraft des aktuellen Sets  
✅ **Batterieanzeige** - Überwache die Batterie deines Progressors  
✅ **FIT-Integration** - Kraftdaten werden in deiner Garmin Activity aufgezeichnet  
✅ **Automatische Verbindung** - Sucht automatisch nach dem Progressor  

## Unterstützte Geräte

Die App funktioniert auf folgenden Garmin-Geräten:
- Fenix 6 / 6S / 6X Pro
- Fenix 7 / 7S / 7X
- Forerunner 245 / 255 / 955 / 965
- Venu 2 / 3
- Epix 2

**Wichtig:** Deine Uhr muss BLE unterstützen (ab API Level 3.1.0)

## Installation

### Voraussetzungen

1. **Garmin Connect IQ SDK** installieren:
   - Download von https://developer.garmin.com/connect-iq/sdk/
   - Installiere das SDK Manager Tool
   - Downloade das aktuelle SDK

2. **Visual Studio Code** mit Monkey C Extension:
   - Installiere VS Code
   - Installiere die "Monkey C" Extension von Garmin
   - Konfiguriere den SDK-Pfad

3. **Developer Key** erstellen:
   - Registriere dich auf https://developer.garmin.com/
   - Erstelle einen Developer Key (.der Datei)

### Kompilieren

```bash
# Für einen spezifischen Device (z.B. Fenix 7)
monkeyc -d fenix7 \
  -f monkey.jungle \
  -o TindeqProgressor.prg \
  -y /path/to/developer_key.der

# Zum Testen im Simulator
monkeydo TindeqProgressor.prg fenix7

# Für Veröffentlichung (.iq Datei)
monkeyc -e \
  -o TindeqProgressor.iq \
  -w -f monkey.jungle \
  -y /path/to/developer_key.der
```

### Installation auf der Uhr

**Option 1: Sideload (zum Testen)**
1. Verbinde deine Garmin-Uhr mit dem PC
2. Kopiere die `.prg` Datei in den Ordner `GARMIN/Apps/`
3. Trenne die Uhr

**Option 2: Über Connect IQ Store (für Distribution)**
1. Erstelle ein `.iq` Package (siehe oben)
2. Lade es im [Garmin Developer Portal](https://apps.garmin.com/developer) hoch
3. Durchlaufe den Review-Prozess
4. Nach Freigabe können User es über den Store installieren

## Nutzung

### 1. App als Data Field hinzufügen

1. Auf deiner Garmin-Uhr:
   - Gehe zu **Einstellungen** → **Aktivitäten & Apps**
   - Wähle eine Activity (z.B. "Krafttraining" oder "Klettern")
   - **Datenfelder** → **Layout** wählen
   - Füge **Tindeq Progressor** als Data Field hinzu

### 2. Progressor verbinden

1. **Schalte deinen Progressor ein** (grüne LED sollte blinken)
2. **Starte eine Activity** auf der Garmin
3. Die App sucht automatisch nach dem Progressor
4. Bei "Verbunden" → grünes Status-Icon

Alternativ: Drücke **SELECT** um manuell zu scannen

### 3. Messung starten

- **SELECT-Taste drücken** → Messung startet
- **SELECT erneut** → Messung stoppt
- Die App zeigt:
  - **Aktuelle Kraft** (große Zahl)
  - **Peak Force** (gelb)
  - **Batteriespannung** (unten)
  - **Status** (MESSUNG / BEREIT)

### 4. Daten aufzeichnen

- Alle Kraftwerte werden automatisch in der Activity aufgezeichnet
- Nach dem Training findest du die Daten in Garmin Connect
- Das Custom FIT Field heißt "tindeq_force" (in kg)

## Technische Details

### BLE-Implementierung

Die App verwendet folgende UUIDs vom Progressor:
- **Service:** `7e4e1701-1ea6-40c9-9dcc-13d34ffead57`
- **Data Point:** `7e4e1703-1ea6-40c9-9dcc-13d34ffead57` (Notifications)
- **Control Point:** `7e4e1702-1ea6-40c9-9dcc-13d34ffead57` (Write)

### Unterstützte Commands

- `CMD_TARE_SCALE` (0x64) - Nullpunkt setzen
- `CMD_START_WEIGHT_MEAS` (0x65) - Gewichtsmessung starten
- `CMD_STOP_WEIGHT_MEAS` (0x66) - Messung stoppen
- `CMD_GET_BATTERY_VOLTAGE` (0x6F) - Batteriespannung abfragen

### Datenformat

Der Progressor sendet Daten im TLV-Format:
- **Tag:** RSP_WEIGHT (0xC8)
- **Length:** 8 Bytes
- **Value:** Float32 (Little Endian) + Int32 Timestamp

## Bekannte Einschränkungen

⚠️ **Garmin BLE-Limits:**
- Max. 3 Services pro App
- Keine automatische Service Discovery
- Manchmal langsame Verbindung (BLE Stack)

⚠️ **Progressor:**
- Auto-Shutdown nach 10 Min. Inaktivität
- Verbindung muss neu aufgebaut werden

⚠️ **Simulator-Testing:**
- BLE funktioniert nur mit Nordic nRF52840 Dongle
- Ohne Hardware nur Dummy-Daten

## Troubleshooting

### "Keine Verbindung"
1. Progressor eingeschaltet? (grüne LED blinkt?)
2. Ist der Progressor mit einem anderen Gerät verbunden? (Tindeq App schließen!)
3. Garmin-Uhr neustarten
4. SELECT drücken für manuellen Scan

### "Messung startet nicht"
1. Ist die Verbindung aktiv? (grüner Status?)
2. Warte 2-3 Sekunden nach Verbindung
3. Drücke SELECT erneut

### "App stürzt ab"
- Das liegt oft an BLE-Timeouts
- Reduziere die Anzahl der BLE-Commands
- Prüfe die Logs im Simulator

## Development

### Projekt-Struktur

```
TindeqProgressor/
├── manifest.xml              # App-Konfiguration
├── monkey.jungle             # Build-Config
├── source/
│   ├── TindeqProgressorApp.mc       # Entry Point
│   ├── TindeqProgressorView.mc      # UI + BLE Logik
│   └── TindeqProgressorDelegate.mc  # Input Handler
└── resources/
    ├── drawables/
    │   ├── drawables.xml
    │   └── launcher_icon.png
    └── strings/
        └── strings.xml
```

### Debugging

```bash
# Starte Simulator mit Console
connectiq

# Kompiliere mit Debug-Symbolen
monkeyc -d fenix7 -f monkey.jungle -o TindeqProgressor.prg -y key.der

# Logs im Simulator beobachten
# Sys.println() Ausgaben erscheinen in der Console
```

### Erweiterungen

Mögliche Features für die Zukunft:
- [ ] Peak RFD Messung
- [ ] Repeater-Modus mit Intervallen
- [ ] Grafische Peak-Historie
- [ ] Export zu Garmin Connect als Custom Metric
- [ ] Kalibrierungs-Interface

## Lizenz

Dieses Projekt ist Open Source und kann frei verwendet werden.

**Disclaimer:** Diese App ist NICHT offiziell von Tindeq oder Garmin.

## Credits

- **Tindeq** für die offene API-Dokumentation
- **Garmin** für das Connect IQ SDK
- Community-Projekte: blims/Tindeq-Progressor-API, Stevie-Ray/hangtime-grip-connect

## Support

Bei Problemen oder Fragen:
1. Check die Logs im Simulator
2. Prüfe die [Garmin BLE Docs](https://developer.garmin.com/connect-iq/core-topics/bluetooth-low-energy/)
3. Schau in die [Tindeq API Docs](https://tindeq.com/progressor_api/)

---

**Viel Erfolg beim Training! 💪🧗**
# Garmin-TindeqProgressor
