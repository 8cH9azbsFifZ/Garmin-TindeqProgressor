# DEBUG: BLE-Geräte anzeigen

Um zu sehen welche BLE-Geräte gefunden werden, habe ich eine Debug-Funktion eingebaut.

## Was passiert jetzt:

Die App zeigt auf dem Display:
- **"X Geräte"** = Anzahl der gefundenen BLE-Geräte
- Wenn ein Gerät mit "Tindeq", "Progressor" oder "PRO-" gefunden wird → Verbindung

## Mögliche Anzeigen:

### "0 Geräte" 
❌ **Problem:** BLE-Scan findet nichts
**Lösung:**
1. Progressor wirklich eingeschaltet? (LED blinkt?)
2. Bluetooth auf Fenix 6 aktiviert?
3. Progressor in Reichweite? (max. 10m)

### "3 Geräte" (oder mehr)
✅ **Gut:** BLE-Scan funktioniert
❌ **Problem:** Progressor ist dabei, wird aber nicht erkannt
**Grund:** Falscher Name

### "Verbinde..."
✅ **Sehr gut:** Progressor gefunden!
**Nächster Schritt:** Warte auf "Verbunden" (grün)

## Wenn es immer noch nicht klappt:

**Option 1: Namen direkt im Code eintragen**

Sag mir den EXAKTEN Namen deines Progressors (aus der Tindeq App), dann passe ich den Code an.

**Option 2: Broadcast-Modus**

Ich kann eine Version erstellen, die sich mit dem ERSTEN gefundenen BLE-Gerät verbindet (gefährlich, aber zu Testzwecken okay).

**Option 3: UUID-basierte Suche**

Statt nach Namen suchen wir nach dem Progressor Service UUID. Das ist sicherer, aber komplexer.

---

Sag mir was du siehst!
