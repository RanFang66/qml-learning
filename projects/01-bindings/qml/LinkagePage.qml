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
            title: qsTr("一个滑块，四处联动，零手工同步")

            Text {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                color: "#555"
                text: qsTr("下面的进度条、百分比、色块颜色，全部直接绑定到滑块的 value，整个界面不使用 onValueChanged")
            }

            Slider {
                id: slider
                Layout.fillWidth: true
                from: 0
                to: 100
                value: 40
            }

            RowLayout {
                spacing: 16

                ProgressBar {
                    Layout.fillWidth: true
                    value: slider.value / 100
                }

                Label {
                    Layout.preferredWidth: 64
                    horizontalAlignment: Text.AlignRight
                    font.bold: true
                    text: slider.value.toFixed(0) + " %"
                }
            }

            RowLayout {
                spacing: 16

                Rectangle {
                    implicitWidth: 120
                    implicitHeight: 56
                    radius: 6
                    gradient: Gradient{
                        orientation: Gradient.Horizontal
                        GradientStop {position: 0.0; color: Qt.hsla(0.6 - slider.value / 100 * 0.6, 0.65, 0.5, 1.0)}
                        GradientStop {position: 1.0; color: Qt.hsla(0.1 + slider.value / 100 * 0.4, 0.65, 0.5, 1.0)}
                    }
                    // color: Qt.hsla(0.6 - slider.value / 100 * 0.6, 0.65, 0.55, 1.0)
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 56
                    radius: 6
                    color: "#f5f5f5"

                    Rectangle {
                        width: parent.width * slider.value / 100
                        height: parent.height
                        radius: parent.radius
                        gradient: Gradient{
                            orientation: Gradient.Horizontal
                            GradientStop {position: 0.0; color: Qt.hsla(0.55 - slider.value / 100 * 0.55, 0.8, 0.6, 1.0)}
                            GradientStop {position: 1.0 - 0.5 * (slider.value / 100); color: Qt.hsla(0.1 + slider.value / 100 * 0.4, 0.8, 0.6, 1.0)}
                        }
                        // color: Qt.hsla(0.6 - slider.value / 100 * 0.6, 0.65, 0.55, 1.0)
                    }
                }
            }
        }

        Section {
            title: qsTr("换个数据源，界面不用改")

            Text {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                color: "#555"
                text: qsTr("这些按钮只修改 slider.value，其他视觉变化都是由绑定派生而来")
            }

            RowLayout {
                spacing: 8
                Button {
                    text: qsTr("0%")
                    onClicked: slider.value = 0
                }

                Button {
                    text: qsTr("25%")
                    onClicked: slider.value = 25
                }

                Button {
                    text: qsTr("50%")
                    onClicked: slider.value = 50
                }

                Button {
                    text: qsTr("75%")
                    onClicked: slider.value = 75
                }

                Button {
                    text: qsTr("100%")
                    onClicked: slider.value = 100
                }
            }
        }

        Item {
            Layout.fillHeight: true
        }
    }
}
