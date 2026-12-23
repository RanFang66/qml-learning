import QtQuick
import QtQuick.Controls.Basic

/*!
    \qmltype Toast
    \brief toast can disappear automatically, background color change with level

    \b API
    \list
    \li \c function show(message, level) -- level: "info"(default) / "warn" / "error"
    \li \c property string level -- current level(readonly)
    \endlist
    The caller need to put the toast in the middle-bottom of container through anchors
*/

Rectangle {
    id: root

    property string level: "info"
    readonly property color bgColor: root.level === "warn" ? Theme.colorWarnBg
                                    : root.level === "error" ?  Theme.colorErrorBg
                                    : Theme.colorInfoBg
    
    function show(message, level) {
        root.level = level || "info"
        messageLabel.text = message
        root.opacity = 1
        hideTimer.restart()
    }

    z: 100
    visible: opacity > 0
    opacity: 0
    width: messageLabel.width + Theme.spacingXl * 2
    height: Theme.toastHeight
    radius: height / 2
    color: root.bgColor

    Behavior on opacity {
        NumberAnimation {
            duration: Theme.animationFast
        }
    }

    Label {
        id: messageLabel
        anchors.centerIn: parent
        width : Math.min(implicitWidth, Theme.toastMaxWidth)
        horizontalAlignment: Text.AlignHCenter
        color: Theme.colorToastText
        font.pixelSize: Theme.fontSizeSmall
        elide: Text.ElideRight
    }

    Timer {
        id: hideTimer
        interval: Theme.toastDuration
        onTriggered: root.opacity = 0
    }
}    