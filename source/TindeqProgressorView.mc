using Toybox.WatchUi as Ui;
using Toybox.Graphics as Gfx;
using Toybox.System as Sys;
using Toybox.Lang as Lang;
using Toybox.BluetoothLowEnergy as Ble;
using Toybox.ActivityRecording as Recording;

class TindeqProgressorView extends Ui.View {
    
    // BLE UUIDs für Tindeq Progressor
    const PROGRESSOR_SERVICE_UUID = "7e4e1701-1ea6-40c9-9dcc-13d34ffead57";
    const DATA_POINT_CHAR_UUID = "7e4e1703-1ea6-40c9-9dcc-13d34ffead57";
    const CTRL_POINT_CHAR_UUID = "7e4e1702-1ea6-40c9-9dcc-13d34ffead57";
    
    // TLV Command Tags (aus Tindeq API)
    const CMD_TARE_SCALE = 0x64;
    const CMD_START_WEIGHT_MEAS = 0x65;
    const CMD_STOP_WEIGHT_MEAS = 0x66;
    const CMD_START_PEAK_RFD_MEAS = 0x67;
    const CMD_START_PEAK_RFD_MEAS_SERIES = 0x68;
    const CMD_ADD_CALIB_POINT = 0x69;
    const CMD_SAVE_CALIB = 0x6A;
    const CMD_GET_APP_VERSION = 0x6B;
    const CMD_GET_ERROR_INFORMATION = 0x6C;
    const CMD_CLR_ERROR_INFORMATION = 0x6D;
    const CMD_SLEEP = 0x6E;
    const CMD_GET_BATTERY_VOLTAGE = 0x6F;
    
    // TLV Response Tags
    const RSP_WEIGHT = 0xC8;
    const RSP_PEAK_RFD = 0xC9;
    const RSP_PEAK_RFD_SERIES = 0xCA;
    const RSP_LOW_PWR_WARNING = 0xCB;
    const RSP_APP_VERSION = 0xCC;
    const RSP_ERROR_INFO = 0xCD;
    const RSP_BATTERY_VOLTAGE = 0xCE;
    
    hidden var mBleDelegate;
    hidden var mDevice;
    hidden var mDataCharacteristic;
    hidden var mCtrlCharacteristic;
    
    hidden var mCurrentForce;
    hidden var mPeakForce;
    hidden var mIsConnected;
    hidden var mIsMeasuring;
    hidden var mBatteryVoltage;
    hidden var mConnectionStatus;

    hidden var mBleInitialized;
    hidden var mUpdateCounter;
    hidden var mSession;
    hidden var mIsRecording;

    function initialize() {
        View.initialize();

        mCurrentForce = 0.0;
        mPeakForce = 0.0;
        mIsConnected = false;
        mIsMeasuring = false;
        mBatteryVoltage = 0.0;
        mConnectionStatus = "Start...";
        mBleInitialized = false;
        mUpdateCounter = 0;
        mSession = null;
        mIsRecording = false;

        // BLE-Initialisierung erfolgt beim ersten onUpdate()
    }
    
    function startScanning() {
        try {
            Sys.println("Starte BLE Scan...");
            Ble.setScanState(Ble.SCAN_STATE_SCANNING);
            mConnectionStatus = "Scanne...";
            Ui.requestUpdate();
        } catch (e) {
            Sys.println("Fehler beim Scan-Start: " + e.getErrorMessage());
            mConnectionStatus = "Scan-Fehler";
        }
    }
    
    function onShow() {
        // View wird angezeigt - starte BLE wenn noch nicht geschehen
    }

    function onHide() {
        // View wird versteckt
    }

    function onUpdate(dc) {
        dc.setColor(Gfx.COLOR_BLACK, Gfx.COLOR_BLACK);
        dc.clear();

        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;
        var centerY = height / 2;

        mUpdateCounter++;

        // BLE-Initialisierung: NUR Delegate, KEIN Profil!
        if (!mBleInitialized && mUpdateCounter == 5) {
            mConnectionStatus = "Init BLE...";
            try {
                mBleDelegate = new TindeqBleDelegate(self);
                Ble.setDelegate(mBleDelegate);
                mBleInitialized = true;
                mConnectionStatus = "BLE OK";
                Sys.println("BLE-Delegate gesetzt");
            } catch (e) {
                mConnectionStatus = "BLE-Fehler!";
                mBleInitialized = true;
            }
        }

        // Automatisches Scanning - OHNE vorherige Profil-Registrierung!
        if (mBleInitialized && mUpdateCounter == 10 && !mIsConnected) {
            try {
                Sys.println("=== Starte BLE Scan (OHNE Profil) ===");
                Ble.setScanState(Ble.SCAN_STATE_SCANNING);
                mConnectionStatus = "Scanne...";
                Sys.println("setScanState aufgerufen");
            } catch (e) {
                mConnectionStatus = "Scan-Fehler!";
                Sys.println("SCAN CRASH: " + e.getErrorMessage());
            }
        }

        // Titel
        dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
        dc.drawText(centerX, 20, Gfx.FONT_LARGE, "TINDEQ", Gfx.TEXT_JUSTIFY_CENTER);
        dc.drawText(centerX, 50, Gfx.FONT_MEDIUM, "PROGRESSOR", Gfx.TEXT_JUSTIFY_CENTER);

        // Status
        dc.setColor(mIsConnected ? Gfx.COLOR_GREEN : Gfx.COLOR_ORANGE, Gfx.COLOR_TRANSPARENT);
        dc.drawText(centerX, 90, Gfx.FONT_MEDIUM, mConnectionStatus, Gfx.TEXT_JUSTIFY_CENTER);

        if (mIsConnected) {
            // Aktuelle Kraft (groß in der Mitte)
            dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
            var forceText = mCurrentForce.format("%.1f");
            dc.drawText(centerX, centerY - 30, Gfx.FONT_NUMBER_HOT, forceText, Gfx.TEXT_JUSTIFY_CENTER);
            dc.drawText(centerX, centerY + 20, Gfx.FONT_LARGE, "kg", Gfx.TEXT_JUSTIFY_CENTER);

            // Peak Force
            dc.setColor(Gfx.COLOR_YELLOW, Gfx.COLOR_TRANSPARENT);
            dc.drawText(centerX, height - 70, Gfx.FONT_MEDIUM, "Peak: " + mPeakForce.format("%.1f") + " kg", Gfx.TEXT_JUSTIFY_CENTER);

            // Batterie
            if (mBatteryVoltage > 0) {
                dc.drawText(centerX, height - 45, Gfx.FONT_SMALL, "Batterie: " + mBatteryVoltage.format("%.1f") + " V", Gfx.TEXT_JUSTIFY_CENTER);
            }

            // Status
            var statusText = mIsMeasuring ? "MESSUNG AKTIV" : "BEREIT";
            dc.setColor(mIsMeasuring ? Gfx.COLOR_GREEN : Gfx.COLOR_LT_GRAY, Gfx.COLOR_TRANSPARENT);
            dc.drawText(centerX, height - 20, Gfx.FONT_MEDIUM, statusText, Gfx.TEXT_JUSTIFY_CENTER);
        } else {
            // Verbindungshinweis
            dc.setColor(Gfx.COLOR_LT_GRAY, Gfx.COLOR_TRANSPARENT);
            dc.drawText(centerX, centerY + 20, Gfx.FONT_MEDIUM, "Progressor", Gfx.TEXT_JUSTIFY_CENTER);
            dc.drawText(centerX, centerY + 50, Gfx.FONT_SMALL, "einschalten...", Gfx.TEXT_JUSTIFY_CENTER);
        }
    }
    
    // Wird von BLE Delegate aufgerufen
    function onDeviceConnected(device) {
        mDevice = device;
        mIsConnected = true;
        mConnectionStatus = "Verbunden";
        
        Sys.println("Device verbunden, Setup starten...");
        
        // Registriere den Progressor Service
        var serviceUuid = Ble.stringToUuid(PROGRESSOR_SERVICE_UUID);
        var dataCharUuid = Ble.stringToUuid(DATA_POINT_CHAR_UUID);
        var ctrlCharUuid = Ble.stringToUuid(CTRL_POINT_CHAR_UUID);
        
        try {
            var profile = {
                :uuid => serviceUuid,
                :characteristics => [
                    {
                        :uuid => dataCharUuid,
                        :descriptors => [Ble.cccdUuid()]
                    },
                    {
                        :uuid => ctrlCharUuid
                    }
                ]
            };
            
            Sys.println("Registriere Profil...");
            Ble.registerProfile(profile);
            
            // Direkt danach Services vom Device holen
            // (Profile Registration ist synchron auf älteren APIs)
            Sys.println("Hole Services...");
            onProfileRegistered(device);
            
        } catch (e) {
            Sys.println("Fehler beim Setup: " + e.getErrorMessage());
            mConnectionStatus = "Setup-Fehler";
            Ui.requestUpdate();
        }
        
        Ui.requestUpdate();
    }
    
    function onProfileRegistered(device) {
        Sys.println("Profil registriert - Hole Services vom Device...");

        if (device == null) {
            Sys.println("FEHLER: Device ist null!");
            mConnectionStatus = "Device null";
            Ui.requestUpdate();
            return;
        }

        // Hole Service direkt vom Device
        var serviceUuid = Ble.stringToUuid(PROGRESSOR_SERVICE_UUID);
        var service = device.getService(serviceUuid);
        
        if (service == null) {
            Sys.println("FEHLER: Service nicht gefunden!");
            mConnectionStatus = "Service fehlt";
            Ui.requestUpdate();
            return;
        }
        
        Sys.println("✓ Service gefunden");
        
        // Hole Characteristics
        var characteristics = service.getCharacteristics();
        
        if (characteristics == null || characteristics.size() == 0) {
            Sys.println("FEHLER: Keine Characteristics!");
            mConnectionStatus = "Char fehlt";
            Ui.requestUpdate();
            return;
        }
        
        Sys.println("Durchsuche " + characteristics.size() + " Characteristics...");
        
        for (var i = 0; i < characteristics.size(); i++) {
            var char = characteristics[i];
            var uuid = char.getUuid().toString().toLower();
            
            Sys.println("  Char " + i + ": " + uuid);
            
            if (uuid.equals(DATA_POINT_CHAR_UUID.toLower())) {
                mDataCharacteristic = char;
                Sys.println("  -> DATA_POINT gefunden!");
                
                // Enable notifications
                var cccd = char.getDescriptor(Ble.cccdUuid());
                if (cccd != null) {
                    Sys.println("  -> Enable Notifications");
                    cccd.requestWrite([0x01, 0x00]b);
                }
            } else if (uuid.equals(CTRL_POINT_CHAR_UUID.toLower())) {
                mCtrlCharacteristic = char;
                Sys.println("  -> CTRL_POINT gefunden!");
            }
        }
        
        // Prüfe ob wir alles haben
        if (mDataCharacteristic == null || mCtrlCharacteristic == null) {
            Sys.println("WARNUNG: Nicht alle Characteristics gefunden!");
            Sys.println("  Data: " + (mDataCharacteristic != null ? "OK" : "FEHLT"));
            Sys.println("  Ctrl: " + (mCtrlCharacteristic != null ? "OK" : "FEHLT"));
        }
        
        // Hole Geräteinformationen
        if (mCtrlCharacteristic != null) {
            Sys.println("Sende initiale Commands...");
            sendCommand(CMD_GET_BATTERY_VOLTAGE);
            sendCommand(CMD_TARE_SCALE);
            mConnectionStatus = "Bereit";
        } else {
            mConnectionStatus = "Setup fehlerhaft";
        }
        
        Ui.requestUpdate();
    }
    
    function onDataReceived(characteristic, value) {
        if (value.size() < 3) {
            return;
        }
        
        var tag = value[0];
        var length = value[1];
        
        if (tag == RSP_WEIGHT && length >= 8) {
            // Parse float (little endian)
            var weightBytes = value.slice(2, 6);
            mCurrentForce = bytesToFloat(weightBytes);
            
            // Aktualisiere Peak
            if (mCurrentForce > mPeakForce) {
                mPeakForce = mCurrentForce;
            }
            
            Ui.requestUpdate();
        } else if (tag == RSP_BATTERY_VOLTAGE && length >= 4) {
            var voltageBytes = value.slice(2, 6);
            mBatteryVoltage = bytesToFloat(voltageBytes);
            Ui.requestUpdate();
        }
    }
    
    function startMeasurement() {
        if (mIsConnected && mCtrlCharacteristic != null) {
            mIsMeasuring = true;
            mPeakForce = 0.0;
            sendCommand(CMD_START_WEIGHT_MEAS);

            // Starte Activity Recording
            if (mSession == null && Recording has :createSession) {
                mSession = Recording.createSession({
                    :name => "Tindeq Training",
                    :sport => Recording.SPORT_TRAINING,
                    :subSport => Recording.SUB_SPORT_STRENGTH_TRAINING
                });
                mSession.start();
                mIsRecording = true;
                Sys.println("Activity Recording gestartet");
            }

            Ui.requestUpdate();
        }
    }

    function stopMeasurement() {
        if (mIsConnected && mCtrlCharacteristic != null) {
            mIsMeasuring = false;
            sendCommand(CMD_STOP_WEIGHT_MEAS);

            // Stoppe Activity Recording
            if (mSession != null && mIsRecording) {
                mSession.stop();
                mSession.save();
                mSession = null;
                mIsRecording = false;
                Sys.println("Activity Recording gestoppt und gespeichert");
            }

            Ui.requestUpdate();
        }
    }

    function recordForceData() {
        // Zeichne aktuelle Kraft in der Activity auf
        if (mSession != null && mIsRecording && mCurrentForce != null) {
            // Nutze generisches Datenfeld oder Custom Field
            // Recording.fit().setField() - kommt auf die API Version an
        }
    }
    
    function sendCommand(cmd) {
        if (mCtrlCharacteristic != null) {
            var data = [cmd]b;
            mCtrlCharacteristic.requestWrite(data, {:writeType => Ble.WRITE_TYPE_DEFAULT});
        }
    }
    
    function bytesToFloat(bytes) {
        // Konvertiere 4 Bytes (little endian) zu Float
        // Vereinfachte Konvertierung - funktioniert für positive Werte
        var intVal = bytes[0] | (bytes[1] << 8) | (bytes[2] << 16) | (bytes[3] << 24);
        
        // IEEE 754 Single Precision
        var sign = (intVal >> 31) == 0 ? 1 : -1;
        var exponent = ((intVal >> 23) & 0xFF) - 127;
        var mantissa = (intVal & 0x7FFFFF) | 0x800000;
        
        var result = sign * (mantissa / 8388608.0) * Math.pow(2, exponent);
        
        return result;
    }
    
    function onDeviceDisconnected() {
        mIsConnected = false;
        mIsMeasuring = false;
        mConnectionStatus = "Getrennt";
        mDevice = null;
        mDataCharacteristic = null;
        mCtrlCharacteristic = null;
        Ui.requestUpdate();
    }
}

// BLE Delegate Class
class TindeqBleDelegate extends Ble.BleDelegate {
    hidden var mView;
    hidden var mScanAttempts;
    
    function initialize(view) {
        BleDelegate.initialize();
        mView = view;
        mScanAttempts = 0;
    }
    
    function onScanResults(scanResults) {
        Sys.println("=== Scan Results empfangen ===");
        
        if (scanResults == null) {
            Sys.println("FEHLER: scanResults ist null!");
            return;
        }
        
        var result = scanResults.next();
        var deviceCount = 0;
        
        while (result != null) {
            if (result instanceof Ble.ScanResult) {
                var deviceName = result.getDeviceName();
                deviceCount++;
                
                Sys.println("Gerät #" + deviceCount + ": " + (deviceName != null ? deviceName : "[KEIN NAME]"));
                
                // Zeige gefundene Geräte auf Display
                mView.mConnectionStatus = deviceCount + " Gerät(e)";
                Ui.requestUpdate();
                
                // Suche nach Progressor
                if (deviceName != null) {
                    // Konvertiere zu lowercase für case-insensitive Vergleich
                    var nameLower = deviceName.toLower();
                    
                    Sys.println("  -> Name lowercase: " + nameLower);
                    
                    // Prüfe ob "progressor" IRGENDWO im Namen vorkommt
                    var foundProgressor = (nameLower.find("progressor") != null);
                    var foundTindeq = (nameLower.find("tindeq") != null);
                    
                    Sys.println("  -> progressor gefunden: " + foundProgressor);
                    Sys.println("  -> tindeq gefunden: " + foundTindeq);
                    
                    if (foundProgressor || foundTindeq) {
                        Sys.println("✓✓✓ PROGRESSOR GEFUNDEN: " + deviceName + " ✓✓✓");
                        
                        // Stoppe Scan
                        Ble.setScanState(Ble.SCAN_STATE_OFF);
                        
                        mView.mConnectionStatus = "Verbinde...";
                        Ui.requestUpdate();
                        
                        try {
                            Sys.println("Starte Pairing mit " + deviceName + "...");
                            // pairDevice gibt das Device-Objekt direkt zurück!
                            var device = Ble.pairDevice(result);
                            
                            if (device != null) {
                                Sys.println("✓ Device-Objekt erhalten: " + device);
                                // Device wird in onConnectedStateChanged weitergegeben
                            } else {
                                Sys.println("⚠ pairDevice gab null zurück");
                                mView.mConnectionStatus = "Pair-Fehler";
                                Ui.requestUpdate();
                            }
                        } catch (e) {
                            Sys.println("PAIRING-FEHLER: " + e.getErrorMessage());
                            mView.mConnectionStatus = "Pairing: " + e.getErrorMessage();
                            Ui.requestUpdate();
                        }
                        
                        return;
                    }
                }
            }
            result = scanResults.next();
        }
        
        // Kein Progressor gefunden
        Sys.println("Scan durchlaufen, " + deviceCount + " Gerät(e) gefunden, kein Progressor dabei");
        
        mScanAttempts++;
        if (mScanAttempts > 20) {
            Sys.println("❌ Progressor nicht gefunden nach 20 Versuchen");
            Ble.setScanState(Ble.SCAN_STATE_OFF);
            mView.mConnectionStatus = "Nicht gefunden";
            Ui.requestUpdate();
        }
    }
    
    function onConnectedStateChanged(device, state) {
        Sys.println("Verbindungsstatus geändert: " + state);
        
        if (state == Ble.CONNECTION_STATE_CONNECTED) {
            Sys.println("✓ Verbunden mit Progressor");
            mScanAttempts = 0;
            mView.onDeviceConnected(device);
        } else if (state == Ble.CONNECTION_STATE_DISCONNECTED) {
            Sys.println("✗ Verbindung getrennt");
            mView.onDeviceDisconnected();
        }
    }
    
    function onProfileRegister(uuid, status) {
        Sys.println("Profil-Registrierung: " + status);
        
        if (status == Ble.STATUS_SUCCESS) {
            Sys.println("✓ Profil erfolgreich registriert");
            
            // Warte auf Device in onConnectedStateChanged
            // Dort holen wir dann die Services
        } else {
            Sys.println("✗ Profil-Registrierung fehlgeschlagen: " + status);
            mView.mConnectionStatus = "Profil-Fehler";
            Ui.requestUpdate();
        }
    }
    
    function onCharacteristicChanged(characteristic, value) {
        mView.onDataReceived(characteristic, value);
    }
    
    function onCharacteristicRead(characteristic, status, value) {
        if (status == Ble.STATUS_SUCCESS) {
            mView.onDataReceived(characteristic, value);
        } else {
            Sys.println("Characteristic Read Fehler: " + status);
        }
    }
    
    function onCharacteristicWrite(characteristic, status) {
        if (status == Ble.STATUS_SUCCESS) {
            Sys.println("✓ Write erfolgreich");
        } else {
            Sys.println("✗ Write fehlgeschlagen: " + status);
        }
    }
    
    function onDescriptorWrite(descriptor, status) {
        if (status == Ble.STATUS_SUCCESS) {
            Sys.println("✓ Descriptor Write erfolgreich (Notifications aktiviert)");
        } else {
            Sys.println("✗ Descriptor Write fehlgeschlagen: " + status);
        }
    }
    
    function onScanStateChange(scanState, status) {
        if (scanState == Ble.SCAN_STATE_SCANNING) {
            Sys.println("→ Scanne nach Progressor...");
            mView.mConnectionStatus = "Scanne...";
            Ui.requestUpdate();
        } else if (scanState == Ble.SCAN_STATE_OFF) {
            Sys.println("Scan gestoppt");
        }
        
        if (status != Ble.STATUS_SUCCESS) {
            Sys.println("Scan-Fehler: " + status);
            mView.mConnectionStatus = "Scan-Fehler";
            Ui.requestUpdate();
        }
    }
}
