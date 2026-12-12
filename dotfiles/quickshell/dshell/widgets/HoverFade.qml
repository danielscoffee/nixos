import QtQuick
import qs

// Hover colour change: CSS `ease` (Theme.ease).
ColorAnimation {
    duration: Theme.fastMs
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Theme.ease
}
