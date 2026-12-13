import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

Item {
    id: page

    property real celsius: 25

    readonly property real fahrenheit: celsius * 9 / 5 + 32
    readonly property real kelvin: celsius + 273.15

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 20

        Section {
            title: qsTr("1. 单一数据源 + 只读派生")

            Text {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                color: "#555"
                text: qsTr("只有 celsius 是唯一真实状态，华氏度和开尔文都是从它算出来的绑定值， 改celsius下面两行会自动刷新")
            }

            RowLayout {
                Label {
                    text: qsTr("摄氏度")
                    Layout.preferredWidth: 96
                }
                Slider {
                    id: celsiusSlider
                    Layout.fillWidth: true
                    from: -40
                    to: 100
                    stepSize: 0.5

                    onMoved: page.celsius = value

                    Binding {
                        target: celsiusSlider
                        property: "value"
                        value: page.celsius
                        restoreMode: Binding.RestoreNone
                    }
                }

                Label {
                    Layout.preferredWidth: 80
                    horizontalAlignment: Text.AlignRight
                    font.bold: true
                    text: page.celsius.toFixed(1) + " °C"
                }
            }

            RowLayout {
                Label {
                    text: qsTr("华氏度")
                    Layout.preferredWidth: 96
                }
                TextField {
                    Layout.fillWidth: true
                    readOnly: true
                    text: page.fahrenheit.toFixed(1) + " °F"
                }
            }

            RowLayout {
                Label {
                    text: qsTr("开尔文")
                    Layout.preferredWidth: 96
                }
                TextField {
                    Layout.fillWidth: true
                    readOnly: true
                    text: page.kelvin.toFixed(2) + " K"
                }
            }
        }

        Section {
            title: qsTr("2. 反向输入：只修改 celsius，其他两个值自动刷新")

            Text {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                color: "#555"
                text: qsTr("在下面输入框输入摄氏度、华氏度或开尔文（回车生效），celsius 会自动刷新，另外两个值也跟着刷新")
            }

            RowLayout {
                Label {
                    text: qsTr("输入摄氏度")
                    Layout.preferredWidth: 96
                }
                TextField {
                    id: celsiusInput
                    Layout.fillWidth: true
                    placeholderText: qsTr("输入摄氏度，然后回车")
                    inputMethodHints: Qt.ImhFormattedNumbersOnly

                    onEditingFinished: {
                        var c = text.trim()
                        if (c != "" && !isNaN(Number(c))) {
                            page.celsius = Number(c)
                        }
                    }
                }
                Button {
                    text: qsTr("清空")
                    onClicked: {
                        celsiusInput.text = ""
                    }
                }
            }
            RowLayout {
                Label {
                    text: qsTr("输入华氏度")
                    Layout.preferredWidth: 96
                }
                TextField {
                    id: fahrenheitInput
                    Layout.fillWidth: true
                    placeholderText: qsTr("输入华氏度，然后回车")
                    inputMethodHints: Qt.ImhFormattedNumbersOnly

                    onEditingFinished: {
                        var f = Number(text)
                        if (!isNaN(f)) {
                            page.celsius = (f - 32) * 5 / 9
                        }
                    }
                }

                Button {
                    text: qsTr("清空")
                    onClicked: fahrenheitInput.text = ""
                }

                Text {
                    Layout.fillWidth: true
                    font.pixelSize: 12
                    color: "#888"
                    text: "page.celsius = (f - 32) * 5 / 9"
                }
            }

            RowLayout {
                Label {
                    text: qsTr("输入开尔文")
                    Layout.preferredWidth: 96
                }

                TextField {
                    id: kelvinInput
                    Layout.fillWidth: true
                    placeholderText: qsTr("请输入开尔文,然后回车")
                    inputMethodHints: Qt.ImhFormattedNumbersOnly

                    onEditingFinished: {
                        var k = Number(text)
                        if (!isNaN(k)) {
                            page.celsius = k - 273.15
                        }
                    }
                }

                Button {
                    text: qsTr("清空")
                    onClicked: kelvinInput.text = ""
                }

                Text {
                    Layout.fillWidth: true
                    font.pixelSize: 12
                    color: "#888"
                    text: "page.celsius = k - 273.15"
                }
            }

            Item { Layout.fillHeight: true }
        }
    }
}
