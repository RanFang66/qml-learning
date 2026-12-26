import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts


/*!
    \qmltype SectionHeader
    \inqmlmodule ComponentGallery
    \brief A section heading with an optional subtitle and a divider line.

    \qmlproperty string SectionHeader::text
    This property holds the heading text. It is a required property.

    \qmlproperty string SectionHeader::subtitle
    This property holds the optional subtitle text shown below the heading.

    \sa Card
*/

ColumnLayout {
    id: root

    required property string text
    property string subtitle: ""

    Layout.fillWidth: true
    spacing: Theme.spacingXs

    Label {
        text: root.text
        color: Theme.colorText
        font.pixelSize: Theme.fontSizeDisplay
        font.bold: true
        Layout.fillWidth: true
    }

    Label {
        visible: root.subtitle !== ""
        text: root.subtitle
        color: Theme.colorMuted
        font.pixelSize: Theme.fontSizeSmall
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: Theme.dividerHeight
        color: Theme.colorBorder
    }
}
