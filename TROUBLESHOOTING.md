# Troubleshooting Guide - BLE Verbindungsprobleme

## Problem: "Suche..." aber keine Verbindung

### Schritt 1: Progressor prüfen

✅ **Ist der Progressor eingeschaltet?**
- Grüne LED muss **blinken** (nicht dauerhaft leuchten!)
- Blinken = bereit zum Pairing
- Dauerlicht = bereits verbunden (mit anderem Gerät!)

✅ **Tindeq App geschlossen?**
- **WICHTIG:** Schließe die Tindeq App komplett auf dem Handy
- Der Progressor kann nur mit EINEM Gerät gleichzeitig verbunden sein
- iPhone: App komplett schließen (aus Multitasking entfernen)
- Android: App Force-Stop in Einstellungen

✅ **Batterie ausreichend?**
- Schwache Batterie = schwaches BLE Signal
- Bei unter 3.2V kann die Verbindung instabil sein

### Schritt 2: Fenix 6 Bluetooth prüfen

1. **MENU** halten auf der Uhr
2. **Einstellungen** → **Phone** → **Bluetooth**
3. Muss **EIN** sein

### Schritt 3: BLE Scan manuell starten

**Während der Activity läuft und das Data Field sichtbar ist:**

1. Drücke die **SELECT-Taste** (mittlere rechte Taste)
2. Warte 5-10 Sekunden
3. Status sollte zu "Scanne..." wechseln

### Schritt 4: Progressor zurücksetzen

Falls immer noch keine Verbindung:

1. **Progressor ausschalten** (gedrückt halten)
2. **5 Sekunden warten**
3. **Progressor einschalten**
4. Warte bis grüne LED **blinkt**
5. Auf der Fenix: **SELECT** drücken (Scan starten)

### Schritt 5: Fenix 6 Bluetooth zurücksetzen

1. **MENU** halten → **Einstellungen** → **System** → **Reset**
2. **Bluetooth-Geräte löschen**
3. Uhr neu starten (LIGHT gedrückt halten bis Neustart)
4. Activity neu starten

---

## Problem: "Verbunden" aber keine Daten

### Mögliche Ursachen:

**1. Messung nicht gestartet**
- **SELECT-Taste drücken** um Messung zu starten
- Status muss "MESSUNG" zeigen (nicht "BEREIT")

**2. Profil-Registrierung fehlgeschlagen**
- Das ist ein Code-Problem
- Logs im Simulator prüfen (siehe unten)

**3. Notifications nicht aktiviert**
- Der Code versucht automatisch Notifications zu aktivieren
- Kann fehlschlagen bei BLE-Timeouts

---

## Debugging: Logs anschauen

Da die App auf der Uhr läuft, kannst du die Logs leider nicht direkt sehen. 

### Workaround: Simulator testen

1. **Kompiliere für Simulator:**
```bash
monkeyc -d fenix6 -f monkey.jungle -o TindeqProgressor.prg -y ~/key.der
```

2. **Starte Simulator:**
```bash
connectiq
```

3. **Lade App im Simulator:**
```bash
monkeydo TindeqProgressor.prg fenix6
```

4. **Console beobachten** - dort siehst du alle `Sys.println()` Ausgaben:
- "Starte BLE Scan..."
- "Gerät gefunden: XXX"
- "Progressor gefunden: XXX"
- "Verbunden mit Progressor"
- etc.

**WICHTIG:** BLE funktioniert im Simulator nur mit **Nordic nRF52840 USB Dongle**!

---

## Bekannte Probleme

### Problem: Progressor wird nicht im Scan gefunden

**Mögliche Ursachen:**
1. **Name stimmt nicht**
   - Prüfe mit nRF Connect App (Android/iOS) wie der Progressor heißt
   - Eventuell heißt er nicht "Progressor" sondern "Tindeq-XXXX"?
   
2. **BLE Signal zu schwach**
   - Progressor näher an die Uhr bringen (<1 Meter)
   - Andere BLE-Geräte in der Nähe entfernen

3. **Garmin BLE-Limit erreicht**
   - Max. 3 Services gleichzeitig
   - Andere Connect IQ Apps mit BLE deinstallieren

### Problem: Verbindung bricht immer wieder ab

**Lösungen:**
1. **Auto-Shutdown deaktivieren**
   - Der Progressor schaltet sich nach 10 Min. ab
   - Während der Activity regelmäßig messen (SELECT drücken)

2. **Abstand verringern**
   - Progressor maximal 1-2 Meter von der Uhr entfernt
   - Keine Hindernisse dazwischen

---

## Code-Änderungen prüfen

Falls die neue Version nicht funktioniert, prüfe:

### 1. Wurde die neue .prg Datei kopiert?

```bash
# Neu kompilieren
monkeyc -d fenix6 -f monkey.jungle -o TindeqProgressor.prg -y ~/key.der

# Auf Uhr kopieren (via Android File Transfer)
# GARMIN/APPS/TindeqProgressor.prg
```

### 2. Alte Version löschen?

Manchmal hilft es, die alte Version zu löschen:
1. Via Android File Transfer
2. Navigiere zu GARMIN/APPS/
3. Lösche alte TindeqProgressor.prg
4. Kopiere neue Version
5. Uhr trennen und neu starten

---

## Erweiterte Diagnostik

### Mit nRF Connect testen

1. **Installiere nRF Connect** (Android/iOS)
2. **Scanne** nach BLE-Geräten
3. **Progressor** sollte erscheinen als:
   - Name: "Progressor" oder "Tindeq-XXXX"
   - Services: `7e4e1701-...` (Progressor Service)

4. **Verbinde** in nRF Connect
5. **Prüfe Services:**
   - Progressor Service UUID: `7e4e1701-1ea6-40c9-9dcc-13d34ffead57`
   - Data Point Char: `7e4e1703-1ea6-40c9-9dcc-13d34ffead57`
   - Control Point Char: `7e4e1702-1ea6-40c9-9dcc-13d34ffead57`

Wenn nRF Connect verbinden kann, ist der Progressor OK → Problem liegt bei Garmin App

Wenn nRF Connect NICHT verbinden kann → Problem beim Progressor

---

## Checkliste Kurzfassung

✅ Progressor eingeschaltet (grüne LED blinkt)  
✅ Tindeq App geschlossen  
✅ Fenix 6 Bluetooth EIN  
✅ Activity gestartet  
✅ Data Field hinzugefügt  
✅ SELECT gedrückt (Scan starten)  
✅ Progressor näher als 1 Meter  
✅ 10-20 Sekunden gewartet  

**Wenn das alles stimmt und es immer noch nicht geht:**
- Neue .prg Version verwenden (mit Auto-Scan)
- Beide Geräte neu starten
- Mit nRF Connect testen

---

## Häufige Fehler

### "Scan-Fehler"
→ Bluetooth auf Fenix aus und wieder ein

### "Pairing-Fehler"
→ Progressor aus/ein, dann erneut scannen

### "Profil-Fehler"
→ Code-Problem, neue Version kompilieren

### "Nicht gefunden"
→ Progressor heißt evtl. anders, mit nRF Connect prüfen

---

**Wenn gar nichts hilft:**

Probiere eine noch einfachere Version ohne Auto-Scan:
1. Entferne den `startScanning()` Aufruf aus `initialize()`
2. Starte Scan NUR über SELECT-Taste
3. Das gibt dir mehr Kontrolle über den Timing

Oder schreibe mir welche Fehlermeldung du siehst!
