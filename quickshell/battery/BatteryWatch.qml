import QtQuick
import Quickshell
import Quickshell.Services.UPower

// Warns at 15% and 5% while on battery. The warnings are normal notifications,
// so they show as toasts and stay in the notification center.
Scope {
    id: root

    readonly property var bat: UPower.displayDevice
    readonly property bool hasBattery: bat ? bat.isLaptopBattery === true : false
    readonly property int percent: bat ? Math.round(bat.percentage * 100) : 0
    readonly property bool onBattery: UPower.onBattery
    property int warned: 0 // 0 = nothing yet, 1 = low sent, 2 = critical sent

    function warn(urgency, title) {
        const icon = Quickshell.env("HOME") + "/.config/quickshell/battery/" + (urgency === "critical" ? "critical" : "low") + ".svg";
        Quickshell.execDetached(["notify-send", "-u", urgency, "-a", "Battery", "-i", icon, title, percent + "% left. Plug in your charger."]);
    }

    function check() {
        if (!onBattery) {
            warned = 0; // plugged in: warn again next time
            return ;
        }
        if (!hasBattery || percent <= 0)
            return ;

        // no battery, or UPower hasn't reported yet
        if (percent <= 5 && warned < 2) {
            warned = 2;
            warn("critical", "Battery critical");
        } else if (percent <= 15 && warned < 1) {
            warned = 1;
            warn("normal", "Battery low");
        }
    }

    onPercentChanged: check()
    onOnBatteryChanged: check()
    onHasBatteryChanged: check()
}
