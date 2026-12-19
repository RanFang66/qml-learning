pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts


Item{
    id: page

    property string userMode: qsTr("Operator")

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: UiConst.pageMargin
        spacing: UiConst.spacingM

        Label {
            text: qsTr("Settings")
            font.pixelSize: UiConst.fontSizeTitle
            font.bold: true
            color: UiConst.colorText
        }


        Rectangle {
            Layout.fillWidth: true
            implicitHeight: settingsColumn.implicitHeight + UiConst.spacingM * 2
            radius:UiConst.radiusM
            color: UiConst.colorPanel
            border.color: UiConst.colorBorder

            ColumnLayout {
                id: settingsColumn
                anchors.fill: parent
                anchors.margins: UiConst.spacingM
                spacing: UiConst.spacingM

                RowLayout {
                    Layout.fillWidth: true
                    spacing: UiConst.spacingM
                    Label {
                        text: qsTr("User Mode")
                        color: UiConst.colorText
                        font.pixelSize: UiConst.fontSizeBody
                        Layout.fillWidth: true
                    }
                    ComboBox {
                        model: [qsTr("Operator"), qsTr("Engineer")]
                        onActivated: (index) => page.userMode = textAt(index)
                    }
                }

                CheckBox {
                    text: qsTr("Automatically connect to devices on startup")
                    checked: true
                }

                CheckBox {
                    text: qsTr("Require confirmation for dangerous operations")
                    checked: true
                }

                CheckBox {
                    text: qsTr("Enable debug logs")
                }
            }
        }
        

        Label {
            text: qsTr("Current user mode: %1").arg(page.userMode)
            color: UiConst.colorMuted
            font.pixelSize: UiConst.fontSizeSmall
        }

        Item {
            Layout.fillHeight: true
        }
    }
}
