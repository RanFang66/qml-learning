pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

/*!
    \qmltype GalleryPage
    \brief Simple Storybook: Display 8 components in groups with user interaction
*/

Item{
    id: page

    property string selectedSize: "Medium"

    ScrollView {
        id: scroll
        anchors.fill: parent
        clip: true
        contentWidth: availableWidth

        ColumnLayout {
            x: Theme.pageMargin
            y: Theme.pageMargin

            width: scroll.availableWidth - Theme.pageMargin * 2
            spacing: Theme.spacingL

            SectionHeader {
                text: qsTr("Buttons")
                subtitle: qsTr("AppButton (primary / secondary / danger / disabled) and IconButton")
            }

            Card {
                RowLayout {
                    spacing: Theme.spacingS
                    AppButton {
                        label: qsTr("Primary")
                        onClicked: toast.show(qsTr("Primary button clicked"), "info")
                    }
                    AppButton {
                        label: qsTr("Secondary")
                        variant: "secondary"
                        onClicked: toast.show(qsTr("Secondary button clicked"), "info")
                    }
                    AppButton {
                        label: qsTr("Danger")
                        variant: "danger"
                        onClicked: toast.show(qsTr("Danger button clicked"), "error")
                    }
                    AppButton {
                        label: qsTr("Disabled")
                        enabled: false
                    }
                    Item {
                        Layout.fillWidth: true
                    }
                    IconButton {
                        glyph: "↻"
                        onClicked: toast.show(qsTr("Refresh clicked"), "info")
                    }
                    IconButton {
                        glyph: "＋"
                        onClicked: toast.show(qsTr("Add clicked"), "info")
                    }
                    IconButton {
                        glyph: "x"
                        enabled: false
                    }
                }
            }

            Card {
                title: qsTr("ButtonGroup (Exclusive)")

                RowLayout {
                    spacing: Theme.spacingS

                    ButtonGroup {
                        id: sizeGroup
                        exclusive: true
                    }

                    AppButton {
                        label: qsTr("Small")
                        variant: "secondary"
                        checkable: true
                        ButtonGroup.group: sizeGroup
                        onClicked: page.selectedSize = label
                    }
                    AppButton {
                        label: qsTr("Medium")
                        variant: "secondary"
                        checkable: true
                        checked: true
                        ButtonGroup.group: sizeGroup
                        onClicked: page.selectedSize = label
                    }
                    AppButton {
                        label: qsTr("Large")
                        variant: "secondary"
                        checkable: true
                        ButtonGroup.group: sizeGroup
                        onClicked: page.selectedSize = label
                    }
                    Item {
                        Layout.fillWidth: true
                    }
                    Label {
                        text: qsTr("Selected: %1").arg(page.selectedSize)
                        color: Theme.colorMuted
                        font.pixelSize: Theme.fontSizeSmall
                    }

                }
            }

            SectionHeader {
                text: qsTr("Form")
                subtitle: qsTr("LabeledField: property alias text, signal accepted(), errorText")
            }

            Card {
                ColumnLayout {
                    spacing: Theme.spacingM

                    LabeledField {
                        id: nameField
                        label: qsTr("Device name")
                        placeholderText: qsTr("e.g. PLC-01")
                        onAccepted: toast.show(qsTr("Accepted device name: %1").arg(text), "info")
                    }

                    LabeledField {
                        label: qsTr("Device address")
                        text: "192.168.1."
                        errorText: qsTr("Incomplete IPv4 address")
                    }
                }
            }

            SectionHeader {
                text: qsTr("Status & Feedback")
                subtitle: qsTr("StatusLed, ConfirmDialog, Toast (info / warn / error)")
            }

            Card {
                RowLayout {
                    spacing: Theme.spacingL

                    RowLayout {
                        spacing: Theme.spacingS
                        StatusLed {
                            online: true
                        }
                        Label {
                            text: qsTr("Online")
                            color: Theme.colorText
                            font.pixelSize: Theme.fontSizeSmall
                        }
                    }

                    RowLayout {
                        spacing: Theme.spacingS
                        StatusLed {
                            online: false
                        }
                        Label {
                            text: qsTr("Offline")
                            color: Theme.colorMuted
                            font.pixelSize: Theme.fontSizeSmall
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    AppButton {
                        label: qsTr("Info")
                        onClicked: toast.show(qsTr("Configuration saved"), "info")
                    }

                    AppButton {
                        label: qsTr("Warn")
                        variant: "secondary"
                        onClicked: toast.show(qsTr("Connection is unstable"), "warn")
                    }

                    AppButton {
                        label: qsTr("Error")
                        variant: "danger"
                        onClicked: toast.show(qsTr("Failed to write register"), "error")
                    }

                    AppButton {
                        label: qsTr("Delete device...")
                        variant: "danger"
                        onClicked: deleteDialog.open()
                    }
                }
            }

            SectionHeader {
                text: qsTr("Cards")
                subtitle: qsTr("Card: default property alias content, optional title, SVG is embedded through RESOURCES")
            }
            RowLayout {
                spacing: Theme.spacingM

                Card {
                    title: qsTr("Online devices")
                    RowLayout {
                        spacing: Theme.spacingS
                        StatusLed {
                            online: true
                        }
                        Label {
                            text: "12 / 14"
                            color: Theme.colorSuccess
                            font.pixelSize: Theme.fontSizeDisplay
                            font.bold: true
                        }
                    }
                }

                Card {
                    title: qsTr("Active warning")
                    RowLayout {
                        spacing: Theme.spacingS
                        StatusLed {
                            online: false
                        }
                        Label {
                            text: "1"
                            color: Theme.colorWarning
                            font.pixelSize: Theme.fontSizeDisplay
                            font.bold: true
                        }
                    }
                }

                Card {
                    title: qsTr("Embedded SVG")
                    RowLayout {
                        spacing: Theme.spacingS
                        Image {
                            source: "qrc:/qt/qml/ComponentGallery/assets/icons/gear.svg"
                            sourceSize.width: Theme.iconButtonSize
                            sourceSize.height: Theme.iconButtonSize
                            fillMode: Image.PreserveAspectFit
                        }
                        Label {
                            text: qsTr("gear.svg (RESOURCES)")
                            color: Theme.colorMuted
                            font.pixelSize: Theme.fontSizeSmall
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                        }
                    }
                }
            }

            Item {
                Layout.preferredHeight: Theme.spacingXl
            }

        }
    }

    ConfirmDialog {
        id: deleteDialog

        title: qsTr("Delete device")
        message: qsTr("Remove \"PLC-01\" from the device list? This action cannot be undone")
        confirmText: qsTr("Delete")
        danger: true
        onConfirmed: toast.show(qsTr("Device deleted"), "error")
        onCanceled: toast.show(qsTr("Action cancelled"), "info")
    }

    Toast {
        id: toast
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.spacingL
    }
}
