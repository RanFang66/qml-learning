
import QtQuick
import QtQuick.Controls.Basic


/*!
    \qmltype StatusLed
    \inqmlmodule ComponentGallery
    \brief A connection status indicator LED.

    StatusLed shows a round dot that pulses (breathes) while \c online is
    true, and stays static gray while offline.

    \qmlproperty bool StatusLed::online
    This property holds whether the device is online. It is a required
    property. When true, the dot pulses; when false, it is static and gray.

    \sa Theme
*/
Item{
    id: root

    required property bool online
    readonly property color ledColor: root.online ?  Theme.colorSuccess : Theme.colorOffline

    implicitWidth: Theme.ledSize
    implicitHeight: Theme.ledSize

    Rectangle {
        id: dot

        anchors.centerIn: parent
        width: Math.min(parent.width, parent.height)
        height: width
        radius: width / 2
        color: root.ledColor
        opacity: 1.0
        
        SequentialAnimation {
            running: root.online
            loops: Animation.Infinite
            onStopped: dot.opacity = 1.0
            NumberAnimation {
                target: dot
                property: "opacity"
                from: 1.0
                to: Theme.pulseMinOpacity
                duration: Theme.pulseDuration
            }
            NumberAnimation {
                target: dot
                property: "opacity"
                from: Theme.pulseMinOpacity
                to: 1.0
                duration: Theme.pulseDuration
            }
        }
    }
}
