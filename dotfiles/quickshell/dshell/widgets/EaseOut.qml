import QtQuick
import qs

// Strong ease-out (Theme.easeOut): entrances, press feedback, expanding.
NumberAnimation {
    duration: Theme.fastMs
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Theme.easeOut
}
