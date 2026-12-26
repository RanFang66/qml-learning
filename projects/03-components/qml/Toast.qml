import QtQuick
import QtQuick.Controls.Basic

/*!
    \qmltype Toast
    \inqmlmodule ComponentGallery
    \brief A transient message bar that queues messages and auto-dismisses.

    The caller is responsible for positioning the Toast (for example at the
    bottom center of the window) using anchors.

    \qmlproperty string Toast::level
    This property holds the level of the currently shown message. One of
    \c "info" (default), \c "warn", or \c "error".

    \qmlproperty var Toast::messageQueue
    This property holds the messages that are queued but not yet shown.

    \qmlproperty int Toast::maxQueueSize
    This property holds the maximum number of queued messages. Messages beyond
    this limit are dropped.

    \qmlmethod void Toast::show(string message, string level)
    Queues \a message at the given \a level and starts showing the queue if it
    is idle. The default level is \c "info".

    \sa Theme
*/

Rectangle {
    id: root

    property string level: "info"
    readonly property color bgColor: root.level === "warn" ? Theme.colorWarnBg
                                    : root.level === "error" ?  Theme.colorErrorBg
                                    : Theme.colorInfoBg
    property var messageQueue: []
    readonly property int maxQueueSize: 5

    function pushMessage(text, level) {
        messageQueue.push({ level: level, text: text })
    }

    function popMessage() {
        if (messageQueue.length === 0) {
            return null
        }
        var msg = messageQueue[0]
        messageQueue = messageQueue.slice(1)
        return msg
    }

    function showNext() {
        if (messageQueue.length === 0) {
            opacity = 0
            return
        }
        let mesg = popMessage()
        level = mesg.level
        messageLabel.text = mesg.text
        opacity = 1
        hideTimer.restart()
    }

    function show(text, level) {
        if (messageQueue.length >= maxQueueSize) {
            return
        }
        pushMessage(text, level)
        if (!hideTimer.running) {
            showNext()
        }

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
        onTriggered: {
            if (root.messageQueue.length === 0) {
                root.opacity = 0
            } else {
                root.showNext()
            }
        }
    }
}    