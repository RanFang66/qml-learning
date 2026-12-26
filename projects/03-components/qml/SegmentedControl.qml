pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts


/*!
    \qmltype SegmentedControl
    \inqmlmodule ComponentGallery
    \brief An exclusive choice control built from a ButtonGroup of AppButtons.

    \qmlproperty var SegmentedControl::options
    This property holds the list of option labels. It is a required property.

    \qmlproperty int SegmentedControl::currentIndex
    This property holds the index of the currently selected option.

    \qmlsignal SegmentedControl::selected(int index)
    This signal is emitted when the user selects the option at \a index. The
    corresponding handler is \c onSelected.

    \sa AppButton, ButtonGroup
*/

RowLayout {
    id: root
    required property var options
    property int currentIndex
    signal selected(int index)

    spacing: Theme.spacingS

    ButtonGroup {
        id: optionsGroup
        exclusive: true
    }


    Repeater {
        model: root.options

        delegate: AppButton {
            id: item
            required property string modelData
            required property int index
            label: modelData
            checked: index == root.currentIndex
            variant: "secondary"
            checkable: true
            ButtonGroup.group: optionsGroup
            onClicked: {
                root.currentIndex = index
                root.selected(index)
            }
        }
    }


}