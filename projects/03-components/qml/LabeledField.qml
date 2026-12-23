import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

/*!
    \qmltype LabeledField
    \brief Text input control with label, placeholder and error prompt

    \b API
    \list
    \li \c required property string label
    \li \c property alias text
    \li \c property string placeholderText
    \li \c property string errorText
    \li \c signal accepted()
    \endlist
*/

ColumnLayout {
    id: root

    required property string label
    property alias text: field.text
    property string placeholderText: ""
    property string errorText: ""
    signal accepted()

    Layout.fillWidth: true
    spacing: Theme.spacingXs

    Label {
        text: root.label
        color: Theme.colorText
        font.pixelSize: Theme.fontSizeSmall
        font.bold: true
    }

    TextField {
        id: field

        Layout.fillWidth: true
        implicitHeight: Theme.controlHeight
        placeholderText: root.placeholderText
        placeholderTextColor: Theme.colorMuted
        color: Theme.colorText
        selectionColor: Theme.colorAccent
        selectedTextColor: Theme.colorOnAccent
        font.pixelSize: Theme.fontSizeBody
        leftPadding: Theme.spacingS
        rightPadding: Theme.spacingS

        background: Rectangle {
            radius: Theme.radiusS
            color: Theme.colorSurface
            border.width: Theme.borderWidth
            border.color: root.errorText !== "" ? Theme.colorDanger
                        : field.activeFocus ? Theme.colorAccent
                        : Theme.colorBorder
        }

        onAccepted: root.accepted()
    }

    Label {
        visible: root.errorText !== ""
        text: root.errorText
        color: Theme.colorDanger
        font.pixelSize: Theme.fontSizeCaption
        Layout.fillWidth: true
        wrapMode: Text.WordWrap
    }
}