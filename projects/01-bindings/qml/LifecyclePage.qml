pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts


Item {
    id: page

    ListModel {
        id: logModel
    }

    function log(message) {
        logModel.append({ "message": message})
        console.log("[P1] " + message)
    }

    Component.onCompleted: log("LifecyclePage 根对象 onCompleted")

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 16

        Section {
            title: qsTr("创建顺序：父对象先完成，子对象后完成")
            Text {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                color: "#555"
                text: qsTr("打开控制台能看到打印顺序；同时页面日志会实时追加")
            }

            RowLayout {
                spacing: 8

                Button {
                    text: qsTr("创建子组件")
                    enabled: !loader.active
                    onClicked: loader.active = true
                }

                Button {
                    text: qsTr("销毁子组件")
                    enabled: loader.active
                    onClicked: loader.active = false
                }

                Button {
                    text: qsTr("清空日志")
                    onClicked: logModel.clear()
                }

                Item {
                    Layout.fillWidth: true
                }

                Label {
                    color: "#777"
                    text: qsTr("日志 %1 条").arg(logModel.count)
                }
            }
        }

        Section {
            title: qsTr("动态创建(Loader + Component)")
            
            Loader {
                id: loader
                Layout.fillWidth: true
                active: false

                sourceComponent: Component {
                    Rectangle {
                        implicitHeight: 64
                        radius: 6
                        color: "#eaf7ee"
                        border.color: "#bfe3c9"

                        Component.onCompleted: page.log("Loader 内子组件 onCompleted")
                        Component.onDestruction: page.log("Loader 内子组件 onDestruction")

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 8
                            Label {
                                text: qsTr("我是被 Loader 动态创建的子组件")
                                color: "#2e7d32"
                                Layout.fillWidth: true
                            }
                            Label {
                                text: qsTr("active = true")
                                color: "#6c9"
                            }
                        }
                    }
                }
            }
        }

        Section {
            title: qsTr("日志")

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: 140

                ListView {
                    id: logView
                    anchors.fill: parent
                    clip: true
                    spacing: 2
                    model: logModel

                    delegate: Label {
                        required property string message
                        width: logView.width
                        height: 26
                        leftPadding: 8
                        verticalAlignment: Text.AlignVCenter
                        color: "#333"
                        font.pixelSize: 12
                        text: message
                    }

                    onCountChanged: positionViewAtEnd()
                }

                Label {
                    anchors.centerIn: parent
                    visible: logModel.count === 0
                    color: "#aaa"
                    text: qsTr("暂无日志")
                }
            }
        }
    }
}