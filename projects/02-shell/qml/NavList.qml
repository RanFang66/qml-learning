pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

ColumnLayout {
    id: root

    property int currentIndex: 0
    property var entries: []
    signal activated(int index)

    spacing: UiConst.spacingXs

    Repeater {
        model: root.entries
        
        delegate: ItemDelegate {
            id: item

            required property string modelData
            required property int index
            Layout.fillWidth: true    
            text: (index + 1) + "." + modelData
            highlighted: index === root.currentIndex
            onClicked: root.activated(index)
        }
    }

}
