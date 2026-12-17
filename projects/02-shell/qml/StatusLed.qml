pragma ComponentBehavior: Bound

import QtQuick

Item{
    id: root

    property bool online: false
    readonly property color ledColor: root.online ? UiConst.colorOnline : UiConst.colorOffline

    implicitWidth: UiConst.spacingM
    implicitHeight: UiConst.spacingM

    Rectangle {
        id: led
        opacity: 1.0
        anchors.centerIn: parent
        width: Math.min(parent.width, parent.height)
        height: width
        radius: width / 2
        color: root.ledColor
        border.color: Qt.darker(root.ledColor, 1.25)
        border.width: 1

        SequentialAnimation on opacity {
            running: root.online
            loops: Animation.Infinite
            onStopped: led.opacity = 1.0
            NumberAnimation {
                from: 1.0 
                to: 0.35
                duration: 700
            }
            NumberAnimation {
                from: 0.35
                to: 1.0
                duration: 700
            }
        }
    }
}
