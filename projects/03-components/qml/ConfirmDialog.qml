import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

/*!
    \qmltype ConfirmDialog
    \inqmlmodule ComponentGallery
    \inherits Dialog
    \brief A modal confirmation dialog with themed buttons.

    ConfirmDialog uses \l AppButton for its footer buttons. The \c title is
    inherited from \l Dialog.

    \qmlproperty string ConfirmDialog::message
    This property holds the message text shown in the dialog body. It is a
    required property.

    \qmlproperty string ConfirmDialog::confirmText
    This property holds the label of the confirm button. The default is
    \c "Confirm".

    \qmlproperty string ConfirmDialog::cancelText
    This property holds the label of the cancel button. The default is
    \c "Cancel".

    \qmlproperty bool ConfirmDialog::danger
    This property holds whether the confirm button uses the danger variant.
    The default is \c false.

    \qmlsignal ConfirmDialog::confirmed()
    This signal is emitted when the user clicks the confirm button, before the
    dialog closes. The corresponding handler is \c onConfirmed.

    \qmlsignal ConfirmDialog::canceled()
    This signal is emitted when the user clicks the cancel button, before the
    dialog closes. The corresponding handler is \c onCanceled.

    \sa AppButton, Dialog
*/

Dialog {
    id: root

    required property string message
    property string confirmText: qsTr("Confirm")
    property string cancelText: qsTr("Cancel")
    property bool danger: false
    signal confirmed()
    signal canceled()

    modal: true
    width: Theme.dialogWidth
    x: Math.round((parent.width - width) / 2)
    y: Math.round((parent.height - height) / 2)
    standardButtons: Dialog.NoButton

    background: Rectangle {
        radius: Theme.radiusL
        color: Theme.colorSurface
        border.width: Theme.borderWidth
        border.color: Theme.colorBorder
    }

    contentItem: Label {
        text: root.message
        color: Theme.colorText
        font.pixelSize: Theme.fontSizeBody
        wrapMode: Text.WordWrap
    }

    footer: RowLayout {
        spacing: Theme.spacingS
        Item {
            Layout.fillWidth: true
        }
        AppButton {
            label: root.cancelText
            variant: "secondary"
            onClicked: {
                root.canceled()
                root.close()
            }
        }

        AppButton {
            label: root.confirmText
            variant: root.danger ? "danger" : "primary"
            onClicked: {
                root.confirmed()
                root.close()
            }
        }
    }
}
