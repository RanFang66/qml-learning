pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

ColumnLayout {
    id: root

    property int currentIndex: 0
    property var entries: []
    focus: true
    signal activated(int index)

    spacing: UiConst.spacingXs

    Keys.onUpPressed: activated((currentIndex - 1 + entries.length) % entries.length)
    Keys.onDownPressed: activated((currentIndex + 1) % entries.length)
    

    Repeater {
        model: root.entries
        
        delegate: ItemDelegate {
            id: item
            required property string modelData
            required property int index
            Layout.fillWidth: true
            text: (index + 1) + ". " + modelData
            highlighted: index === root.currentIndex
            onClicked: root.activated(index)

            contentItem: Text {
                text: item.text
                font: item.font
                color: item.highlighted ? UiConst.colorToastText : UiConst.colorSidebarText
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
            }

            background: Rectangle {
                radius: UiConst.radiusS
                color: item.highlighted ? UiConst.colorSidebarActive : "transparent"
            }
        }
    }

}
