import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

/*!
    \qmltype Card
    \brief Card container, optional title

    \b API
    \list
    \li \c property string title
    \li \c default property alias content
    \endlist
*/


Rectangle {
    id: root

    property string title: ""
    default property alias content: body.data

    Layout.fillWidth: true
    implicitWidth: Theme.cardMinWidth
    implicitHeight: layout.implicitHeight + Theme.spacingL * 2
    radius: Theme.radiusL
    color: Theme.colorSurface
    border.width: Theme.borderWidth
    border.color: Theme.colorBorder

    ColumnLayout {
        id: layout

        anchors.fill: parent
        anchors.margins: Theme.spacingL
        spacing: Theme.spacingM

        Label {
            visible: root.title !== ""
            text: root.title
            color: Theme.colorText
            font.pixelSize: Theme.fontSizeTitle
            font.bold: true
            Layout.fillWidth: true
        }

        ColumnLayout {
            id: body
            Layout.fillWidth: true
            spacing: Theme.spacingS
        }
    }
}
