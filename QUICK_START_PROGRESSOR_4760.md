# Installation & Test für Progressor_4760

## ✅ Version 3 - Speziell angepasst für deinen Progressor!

Diese Version wurde speziell für **Progressor_4760** optimiert und zeigt jetzt detaillierte Debug-Informationen an.

## Was ist neu in v3:

✅ **Robustere Namens-Erkennung** - Findet "Progressor_4760" zuverlässig  
✅ **Live-Gerätezähler** - Zeigt wie viele BLE-Geräte gefunden werden  
✅ **Bessere Fehler-Meldungen** - Du siehst genau was passiert  
✅ **Mehr Scan-Versuche** - 20 statt 10 Versuche  

## Installation (Quick-Guide):

1. **Android File Transfer** öffnen (Garmin Express beenden!)
2. **Fenix 6** per USB verbinden
3. Zu **GARMIN/APPS/** navigieren
4. **TindeqProgressor.prg** dorthin kopieren (alte Version überschreiben)
5. Uhr trennen

## Test-Ablauf:

### Schritt 1: Vorbereitung
- ✅ **Progressor_4760 einschalten** (grüne LED blinkt)
- ✅ **Tindeq App schließen** (komplett beenden, nicht nur minimieren)
- ✅ **Bluetooth am Handy AUS** (für sauberen Test)

### Schritt 2: Activity starten
- **Krafttraining** starten auf der Fenix 6
- Zum **Tindeq Progressor Data Field** wechseln (DOWN-Taste)

### Schritt 3: Was du sehen solltest

**Wenn es funktioniert:**
```
Scanne...
  ↓
1 Gerät(e)
  ↓
Verbinde...
  ↓
Verbunden ✓ (grün)
```

**Wenn Probleme auftreten:**

| Anzeige | Bedeutung | Lösung |
|---------|-----------|--------|
| "Scanne..." | BLE-Scan läuft | Normal, warte 2-3 Sek |
| "0 Gerät(e)" | Nichts gefunden | Progressor eingeschaltet? In Reichweite? |
| "1 Gerät(e)" | Ein Gerät gefunden, aber kein Match | Siehst du die LED blinken? Richtiger Progressor? |
| "3 Gerät(e)" | Mehrere Geräte, keins passt | Handy-Bluetooth aus? |
| "Nicht gefunden" | Nach 20 Versuchen aufgegeben | Neustart: Activity beenden, neu starten |
| "Pairing-Fehler" | Verbindung fehlgeschlagen | Fenix neu starten |
| "Verbinde..." (bleibt hängen) | Pairing dauert zu lang | Warte 10 Sek, sonst Fenix neu starten |

### Schritt 4: Nach erfolgreicher Verbindung

Wenn "Verbunden" (grün) erscheint:

1. **Warte 2-3 Sekunden** (Progressor initialisiert)
2. Display zeigt:
   - **0.0 kg** (große Zahl) = Aktuelle Kraft
   - **Peak: 0.0 kg** = Maximale Kraft
   - **Batt: X.X V** = Batteriespannung
   - **BEREIT** = Status

3. **Zieh am Progressor** → Zahl sollte sich ändern!

## Troubleshooting

### "0 Gerät(e)" - BLE findet nichts

**Checkliste:**
- [ ] Bluetooth auf Fenix 6 aktiviert? (Einstellungen → Bluetooth)
- [ ] Progressor wirklich eingeschaltet? (LED blinkt?)
- [ ] In Reichweite? (max. 5-10m, kein Metall/Beton dazwischen)
- [ ] Fenix 6 neu gestartet?

**Fix:**
```
1. Fenix 6 ausschalten (LIGHT lange drücken → Ausschalten)
2. Progressor aus/ein
3. Fenix einschalten
4. Activity neu starten
```

### "Mehrere Geräte" aber keine Verbindung

**Bedeutet:** BLE-Scan funktioniert, aber Progressor_4760 wird nicht erkannt

**Mögliche Gründe:**
1. **Progressor bereits verbunden** mit Handy/anderem Gerät
   - Lösung: Bluetooth am Handy AUS, alle Apps schließen
   
2. **Falscher Progressor**
   - Hast du mehrere? Schalte die anderen aus
   
3. **Namens-Problem** (sehr unwahrscheinlich)
   - Der Code sucht nach "progressor" (case-insensitive)
   - "Progressor_4760" sollte gefunden werden
   - Falls nicht: Sag mir Bescheid für custom Fix

### Nach "Verbunden" passiert nichts

**Wenn die Kraft nicht angezeigt wird:**

Das ist normal! Die App ist verbunden, aber:
1. **Keine Messung läuft** - Das ist okay
2. **Zieh am Progressor** - Kraft sollte sich ändern
3. Falls nicht:
   - Warte 5 Sekunden (BLE-Initialisierung)
   - Progressor tarieren: Lass ihn los, warte 2 Sek
   - Zieh erneut

### App stürzt ab / Fenix 6 friert ein

**Selten, aber möglich bei BLE-Problemen:**

1. **Hard-Reset:**
   - LIGHT Taste 15 Sekunden gedrückt halten
   - Uhr startet neu
   
2. **Activity-Daten verloren?**
   - Leider ja, wenn während Activity
   - Speichere Activities regelmäßig ab

## Advanced: Logs anschauen (für Entwickler)

Falls du das Connect IQ SDK hast:

```bash
# Simuliere mit Console
monkeydo TindeqProgressor.prg fenix6

# In der Console siehst du dann:
# "=== Scan Results empfangen ==="
# "Gerät #1: Progressor_4760"
# "  -> Name lowercase: progressor_4760"
# "  -> progressor gefunden: true"
# "✓✓✓ PROGRESSOR GEFUNDEN ✓✓✓"
```

## Nach erfolgreichem Test:

Wenn alles funktioniert:

1. **Aktivität normal nutzen**
2. **Kraftwerte werden aufgezeichnet** in FIT-Daten
3. **In Garmin Connect auswertbar** als Custom Metric "tindeq_force"

## Bekannte Einschränkungen:

⚠️ **Nur eine BLE-Verbindung** - Tindeq App muss geschlossen sein  
⚠️ **10 Min Auto-Shutdown** - Progressor schaltet sich bei Inaktivität ab  
⚠️ **Keine Messung nach Reconnect** - Bei Verbindungsabbruch neu starten  
⚠️ **FIT-Daten nur während Activity** - Außerhalb wird nichts aufgezeichnet  

## Feedback erwünscht!

Wenn es funktioniert oder nicht - sag Bescheid was du siehst! 💪

Viel Erfolg!
