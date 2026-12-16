import QtQuick
import QtQuick.Layouts

// 可复用的小节容器， 一个标题+一条分割线+任意内容
ColumnLayout {
    id: root

    required property string title  // if not input title property, fault will occur: Required property title was not initialized

    spacing: 8

    Text  {
        text: root.title
        font.pixelSize: 16
        font.bold: true
        color: "#222"
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: "#dcdcdc"
    }

    ColumnLayout {
        id: body
        Layout.fillWidth: true;
        spacing: 8
    }

    // 将 ColumnLayout 的 data 属性暴露为默认属性，这样可以直接在 Section 内部添加子项
    default property alias content: body.data
}