using Toybox.Application as App;
using Toybox.WatchUi as Ui;

class TindeqProgressorApp extends App.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state) {
    }

    function onStop(state) {
    }

    function getInitialView() {
        var view = new TindeqProgressorView();
        var delegate = new TindeqProgressorDelegate(view);
        return [view, delegate];
    }
}
