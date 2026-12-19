pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

Item{
    id: page

    property string filterText: ""

    ListModel {
        id: devices
        ListElement {
            name: "PLC-01 (Modbus RTU)"
            address: "COM3 9600 8N1"
            online: true
        }

        ListElement {
            name: "Temperature Controller-02"
            address: "192.168.1.21:502"
            online: true
        }

        ListElement {
            name: "Serial port gateway-03"
            address: "/dev/ttyUSB0"
            online: false
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: UiConst.pageMargin
        spacing: UiConst.spacingM

        Label {
            text: qsTr("Devices List")
            font.pixelSize: UiConst.fontSizeTitle
            font.bold: true
            color: UiConst.colorText
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: UiConst.spacingS

            TextField {
                id: searchField
                Layout.fillWidth: true
                focus: true
                placeholderText: qsTr("Search devices (Enter to confirm, Esc to clear)")
                Keys.onReturnPressed: page.filterText = text
                Keys.onEscapePressed: {
                    text = ""
                    page.filterText = ""
                }
            }
            Button {
                text: qsTr("Confirm")
                onClicked: page.filterText = searchField.text
            }
        }

        Label {
            color: UiConst.colorMuted
            font.pixelSize: UiConst.fontSizeSmall
            text: page.filterText === ""
                ? qsTr("Showing all devices, total: %1").arg(devices.count)
                : qsTr("Filter text [%1], %2 matched").arg(page.filterText).arg(page.matchCount())
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: UiConst.spacingS

            Repeater {
                model: devices
                
                delegate: Rectangle {
                    id: row
                    
                    required property string name
                    required property string address
                    required property bool online

                    readonly property bool matched: page.filterText === ""
                        || row.name.toLowerCase().indexOf(page.filterText.toLowerCase()) !== -1
                    
                    visible: row.matched

                    Layout.fillWidth: true
                    implicitHeight: UiConst.listRowHeight
                    radius: UiConst.radiusM
                    color: UiConst.colorPanel
                    border.color: UiConst.colorBorder

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: UiConst.spacingM
                        anchors.rightMargin: UiConst.spacingM
                        spacing: UiConst.spacingM

                        StatusLed {
                            online: row.online
                            Layout.preferredWidth: UiConst.spacingM
                            Layout.preferredHeight: UiConst.spacingM
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0
                            Label {
                                text: row.name
                                color: UiConst.colorText
                                font.pixelSize: UiConst.fontSizeBody
                                font.bold: true
                            }
                            Label {
                                text: row.address
                                color: UiConst.colorMuted
                                font.pixelSize: UiConst.fontSizeCaption
                            }
                        }

                        Label {
                            text: row.online ? qsTr("Online") : qsTr("Offline")
                            color: row.online ? UiConst.colorOnline : UiConst.colorOffline
                            font.pixelSize: UiConst.fontSizeSmall
                        }
                    }
                }
            }
        }

        Item {
            Layout.fillHeight: true
        }
    }

    function matchCount() {
        let n = 0
        for (let i = 0; i < devices.count; ++i) {
            const d = devices.get(i)
            if (page.filterText === "" || d.name.toLowerCase().indexOf(page.filterText.toLowerCase()) !== -1) {
                ++n
            }
        }
        return n
    }
}
