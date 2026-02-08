using Toybox.WatchUi as Ui;
using Toybox.BluetoothLowEnergy as Ble;

class TindeqProgressorDelegate extends Ui.BehaviorDelegate {
    hidden var mView;
    
    function initialize(view) {
        BehaviorDelegate.initialize();
        mView = view;
    }
    
    function onSelect() {
        // Select-Taste: Start/Stop Messung oder Scan
        if (mView.mIsConnected) {
            if (mView.mIsMeasuring) {
                mView.stopMeasurement();
            } else {
                mView.startMeasurement();
            }
        } else {
            // Starte BLE Scan manuell
            mView.mConnectionStatus = "Starte Scan...";
            Ui.requestUpdate();
            mView.startScanning();
        }
        return true;
    }
    
    function onBack() {
        // Stoppe Messung bei Back
        if (mView.mIsMeasuring) {
            mView.stopMeasurement();
        }
        return false; // Erlaube normales Back-Verhalten
    }
}
