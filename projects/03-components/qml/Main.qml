import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

ApplicationWindow {
    id : root

    width: 1100
    height: 760

    minimumWidth: 720
    minimumHeight: 480
    visible: true
    title: qsTr("Component Gallery · P3")
    color: Theme.colorBg

    header: ToolBar {
        height: Theme.toolbarHeight

        background: Rectangle {
            color: Theme.colorSurface
            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: Theme.dividerHeight
                color: Theme.colorBorder
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Theme.spacingM
            anchors.rightMargin: Theme.spacingM
            spacing: Theme.spacingS

            Label {
                text: qsTr("Component Gallery")
                color: Theme.colorText
                font.pixelSize: Theme.fontSizeTitle
                font.bold: true
            }

            Label {
                text: qsTr("P3 · Components Library and Theme")
                color: Theme.colorMuted
                font.pixelSize: Theme.fontSizeSmall
                Layout.leftMargin: Theme.spacingS
            }

            Item {
                Layout.fillWidth: true
            }

            Label {
                text: Theme.dark ?  qsTr("Dark theme") : qsTr("Light theme")
                color: Theme.colorMuted
                font.pixelSize: Theme.fontSizeSmall
            }

            Switch {
                id: themeSwitch
                checked: Theme.dark
                onToggled: Theme.dark = checked
            }
        }
    }

    GalleryPage {
        anchors.fill: parent
    }
}

