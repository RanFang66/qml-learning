import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

/*!
    \qmltype LabeledField
    \inqmlmodule ComponentGallery
    \brief A text field with a label, placeholder and optional error text.

    \qmlproperty string LabeledField::label
    This property holds the field label. It is a required property.

    \qmlproperty string LabeledField::text
    This property holds the text entered in the field. It is an alias to the
    internal \l TextField's \c text property.

    \qmlproperty string LabeledField::placeholderText
    This property holds the placeholder text shown when the field is empty.

    \qmlproperty string LabeledField::errorText
    When non-empty, this property is shown below the field and the field
    border turns to the danger color.

    \qmlproperty bool LabeledField::echoModePassword
    This property holds whether the field masks input as a password.

    \qmlsignal LabeledField::accepted()
    This signal is emitted when the user presses Return or Enter. The
    corresponding handler is \c onAccepted.

    \sa TextField, Theme
*/

ColumnLayout {
    id: root

    required property string label
    property alias text: field.text
    property string placeholderText: ""
    property string errorText: ""
    property bool echoModePassword: false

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
        echoMode: root.echoModePassword ? TextInput.Password : TextInput.Normal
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