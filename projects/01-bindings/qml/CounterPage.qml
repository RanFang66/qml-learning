pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

Item {
    id: page

    property int value: 0

    ListModel {
        id: history
    }

    ListModel {
        id: undoHist
    }

    function change(delta) {
        undoHist.clear()

        var next = page.value + delta
        history.append({
            "delta": delta,
            "before": page.value,
            "after": next
        })
        page.value = next
    }

    function undo() {
        if (history.count === 0) {
            return
        }
        var idx = history.count - 1
        undoHist.append(history.get(idx))
        page.value = history.get(idx).before
        history.remove(idx)
    }

    function redo() {
        if (undoHist.count === 0) {
            return
        }
        var idx = undoHist.count - 1
        page.value = undoHist.get(idx).after
        history.append(undoHist.get(idx))
        undoHist.remove(idx)
    }

    function reset() {
        page.value = 0
        history.clear()
        undoHist.clear()
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 16

        Section {
            title: qsTr("计数器：值 + 历史")

            RowLayout {
                spacing: 12

                Label {
                    font.pixelSize: 48
                    font.bold: true
                    text: page.value.toString()
                }

                Item {
                    Layout.fillWidth: true
                }

                Button {
                    text: qsTr("-1")
                    onClicked: page.change(-1)
                }

                Button {
                    text: qsTr("+1")
                    onClicked: page.change(1)
                }

                Button {
                    text: qsTr("+10")
                    onClicked: page.change(10)
                }
            }

            RowLayout {
                spacing: 8

                Button {
                    text: qsTr("撤销")
                    enabled: history.count > 0
                    onClicked: page.undo()
                }

                Button {
                    text: qsTr("重做")
                    enabled: undoHist.count > 0
                    onClicked: page.redo()
                }

                Button {
                    text: qsTr("重置")
                    enabled: page.value !== 0 || history.count > 0 || undoHist.count > 0
                    onClicked: page.reset()
                }

                Item {
                    Layout.fillWidth: true
                }

                Label {
                    color: "#777"
                    text: qsTr("历史 %1 步").arg(history.count)
                }
            }
        }

        Section {
            title: qsTr("变化历史")

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: 100

                ListView {
                    id: historyView
                    anchors.fill: parent
                    clip: true
                    spacing: 4
                    model: history

                    delegate: Rectangle {
                        id: row

                        required property int index
                        required property int delta
                        required property int before
                        required property int after

                        width: historyView.width
                        height: 32
                        radius: 4
                        color: row.index % 2 === 0 ? "#fafafa" : "#f0f0f0"

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 10

                            Label {
                                Layout.preferredWidth: 90
                                text: (row.delta > 0 ? "+" : "") + row.delta
                                color: row.delta > 0 ? "#2e7d32" : "#c62828"
                                font.bold: true
                            }

                            Label {
                                Layout.fillWidth: true
                                text: row.before + " → " + row.after
                                color: "#444"
                            }

                            Label {
                                text: "#" + (row.index + 1)
                                color: "#999"
                            }
                        }
                    }
                }

                Label {
                    anchors.centerIn: parent
                    visible: history.count === 0
                    color: "#aaa"
                    text: qsTr("还没有操作")
                }
            }
        }
    }
}
