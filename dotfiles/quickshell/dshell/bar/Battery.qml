import QtQuick
import Quickshell.Services.UPower
import qs

// Hidden on machines without a laptop battery.
BarText {
    id: root

    readonly property UPowerDevice device: UPower.displayDevice
    readonly property real level: device.percentage
    readonly property bool charging: device.state === UPowerDeviceState.Charging
        || device.state === UPowerDeviceState.FullyCharged
        || device.state === UPowerDeviceState.PendingCharge

    readonly property string icon: charging ? "\uf0e7"
        : level > 0.85 ? "\uf240"
        : level > 0.6 ? "\uf241"
        : level > 0.35 ? "\uf242"
        : level > 0.1 ? "\uf243"
        : "\uf244"

    visible: device.ready && device.isLaptopBattery
    text: `${icon} ${Math.round(level * 100)}%`
    color: charging ? Theme.good
        : level <= 0.11 ? Theme.bad
        : level <= 0.25 ? Theme.warn
        : Theme.fg
}
