import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

/*!
    \qmltype ConfirmDialog
    \brief Confirm dialog: title: \c title, text: \c message(mandatory), Button: AppButton

    \b API
    \list
    \li \c required property string message
    \li \c property string confirmText / cancelText
    \li \c property bool danger  -- button theme style 
    \li \c signal confirmed() / signal canceled()
    \li \c title (inherited from Dialog) \c open() / \c close()
    \endlist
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
