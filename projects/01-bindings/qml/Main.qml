pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

ApplicationWindow {
    id: window

    width: 1040
    height: 760
    minimumWidth: 720
    minimumHeight: 560
    visible: true
    title: qsTr("P1 - 绑定试验台")

    readonly property var demoTitles: [qsTr("温度换算"), qsTr("联动演示"), qsTr("计数器"), qsTr("绑定破坏"), qsTr("生命周期")]

    ColumnLayout {
        anchors.fill: parent
        spacing: 0
        TabBar {
            id: bar
            Layout.fillWidth: true

            Repeater {
                model: window.demoTitles

                TabButton {
                    required property string modelData
                    text: modelData
                }
            }
        }

        StackLayout {
            id: stack
            Layout.fillWidth: true
            Layout.fillHeight: true
            currentIndex: bar.currentIndex

            ConverterPage {}
            LinkagePage {}
            CounterPage {}
            BindingBreakPage {}
            LifecyclePage {}
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 28
            color: "#f2f2f2"

            Label {
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: 12
                font.pixelSize: 12
                color: "#666"
                text: qsTr("Week 1 - P1 所有页面都遵循[单一数据源+绑定派生], 除用户输入外不做手工同步")
            }
        }
    }
}