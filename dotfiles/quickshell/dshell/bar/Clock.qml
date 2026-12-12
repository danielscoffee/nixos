import QtQuick
import Quickshell

BarText {
    text: "\uf017 " + Qt.formatDateTime(clock.date, "ddd d MMM  HH:mm")

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
