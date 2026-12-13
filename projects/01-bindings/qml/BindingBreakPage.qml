import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

Item {
    id: page

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 20

        Section {
            title: qsTr("A. 先绑定，再赋值：绑定永久破坏")

            Text {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                color: "#555"
                text: qsTr("蓝色块的 width 一开始绑定到容器宽度。点 width = 120 后，绑定会被破坏，除非用 Qt.binding() 显式重建。")
            }

            RowLayout {
                spacing: 12

                Slider {
                    id: boxSlider
                    Layout.preferredWidth: 240
                    from: 240
                    to: 640
                    value: 420
                }

                Label {
                    text: qsTr("容器宽度 %1 px").arg(boxSlider.value.toFixed(0))
                    color: "#666"
                }

                Item {
                    Layout.fillWidth: true
                }

                Button {
                    text: qsTr("width = 120")
                    onClicked: rectA.width = 120
                }

                Button {
                    text: qsTr("恢复绑定")
                    onClicked: rectA.width = Qt.binding(function() {
                        return boxA.width - 24
                    })
                }
            }

            Rectangle {
                id: boxA
                width: boxSlider.value
                height: 84
                radius: 6
                color: "#eef3fb"
                border.color: "#c9d8ef"

                Rectangle {
                    id: rectA
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    width: boxA.width - 24
                    height: 40
                    radius: 4
                    color: "#4f8ef7"
                }
            }
        }

        Section {
            title: qsTr("B. 用 Binding 元素：绑定可随时开关")

            Text {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                color: "#555"
                text: qsTr("橙色块没有写 width: ...，而是用 Binding 元素控制。关掉开关，width 立刻回到自己的值（200）；打开又恢复跟随容器。这是可撤销的绑定。")
            }

            RowLayout {
                spacing: 12

                Switch {
                    id: bindSwitch
                    checked: true
                    text: qsTr("绑定生效")
                }

                Label {
                    text: qsTr("当前宽度 %1 px").arg(rectB.width.toFixed(0))
                    color: "#666"
                }

                Item {
                    Layout.fillWidth: true
                }
            }

            Rectangle {
                id: boxB
                width: boxSlider.value
                height: 84
                radius: 6
                color: "#fdf3ea"
                border.color: "#f0d5bd"

                Rectangle {
                    id: rectB
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    width: 200
                    height: 40
                    radius: 4
                    color: "#f2994a"
                }

                Binding {
                    target: rectB
                    property: "width"
                    value: boxB.width - 24
                    when: bindSwitch.checked
                    restoreMode: Binding.RestoreBindingOrValue
                }
            }
        }

        Text {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            color: "#888"
            font.pixelSize: 12
            text: qsTr("结论：QML 的 width/height/x/y/color 等属性一旦被命令式赋过值，原来的绑定就没了。要「临时改、之后还能回去」，用 Binding + when，而不是直接赋值（assign）。")
        }

        Item {
            Layout.fillHeight: true
        }
    }
}
