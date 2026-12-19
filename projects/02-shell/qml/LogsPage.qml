pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

Item{
    id: page

    readonly property bool compact: width < UiConst.logTableBreakpoint
    signal logsCleared()

    ListModel {
        id: logs
        ListElement {
            time: "09:00:01"
            level: "INFO"
            message: "Program started, configuration loaded successfully"
        }
        ListElement {
            time: "09:00:03"
            level: "INFO"
            message: "Device PLC-01 connected"
        }
        ListElement {
            time: "09:00:08"
            level: "WARN"
            message: "Temperature controller response timeout, retrying..."
        }
        ListElement {
            time: "09:00:10"
            level: "INFO"
            message: "Temperature controller reconnected"
        }
        ListElement {
            time: "09:01:22"
            level: "INFO"
            message: "Sampling period: 1000 ms, 14 devices in total"
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: UiConst.pageMargin
        spacing: UiConst.spacingM

        RowLayout {
            Layout.fillWidth: true
            spacing: UiConst.spacingS

            Label {
                text: qsTr("Operation Logs")
                font.pixelSize: UiConst.fontSizeTitle
                font.bold: true
                color: UiConst.colorText
                Layout.fillWidth: true
            }

            Label {
                text: qsTr("%1 logs").arg(logs.count)
                color: UiConst.colorMuted
                font.pixelSize: UiConst.fontSizeSmall
            }

            Button {
                text: qsTr("Clear")
                enabled: logs.count > 0
                onClicked: {
                    logs.clear()
                    page.logsCleared()
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: UiConst.radiusM
            color: UiConst.colorPanel
            border.color: UiConst.colorBorder

            ListView {
                id: logView
                anchors.fill: parent
                anchors.margins: UiConst.spacingS
                clip: true
                spacing: UiConst.spacingXs
                model:logs

                delegate: ColumnLayout {
                    id: logRow

                    required property string time
                    required property string level
                    required property string message
                    required property int index

                    width: logView.width
                    spacing: UiConst.spacingS
                    RowLayout {
                        spacing: UiConst.spacingS
                        Layout.fillWidth: true 
                        Label {
                            text: logRow.time
                            color: UiConst.colorMuted
                            font.pixelSize: UiConst.fontSizeSmall
                            font.family: "monospace"
                        }

                        Label {
                            text: logRow.level
                            color: logRow.level === "WARN" ? UiConst.colorWarn : UiConst.colorOnline
                            font.pixelSize: UiConst.fontSizeSmall
                            font.bold: true
                            Layout.preferredWidth: UiConst.tableLevelWidth
                        }

                        Label {
                            text: logRow.message
                            visible: !page.compact
                            Layout.fillWidth: true
                            color: UiConst.colorText
                            font.pixelSize: UiConst.fontSizeSmall
                            elide: Text.ElideRight
                        }
                    }


                        
                    Label {
                        text: logRow.message
                        visible: page.compact
                        Layout.fillWidth: true
                        color: UiConst.colorText
                        font.pixelSize: UiConst.fontSizeSmall
                        elide: Text.ElideRight
                    }
                    
                }
            }

            Label {
                anchors.centerIn: parent
                visible: logs.count === 0
                color: UiConst.colorMuted
                text: qsTr("Logs have been cleared")
            }
        }

        Item {
            Layout.fillHeight: true
        }
    }
}
