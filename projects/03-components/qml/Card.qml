import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

/*!
    \qmltype Card
    \inqmlmodule ComponentGallery
    \brief A themed card container with an optional title.

    Card lays out its children (the default property) in an internal
    ColumnLayout.

    \qmlproperty string Card::title
    This property holds the optional card title. When empty, no title is shown.

    \qmlproperty list<QtObject> Card::content
    This is the default property. Children declared inside \c Card are placed
    into the internal \l ColumnLayout.

    \qmlproperty bool Card::flat
    This property holds whether the card is rendered without a border. The
    default is \c false.

    \sa SectionHeader, Theme
*/


Rectangle {
    id: root

    property string title: ""
    default property alias content: body.data
    property bool flat: false

    Layout.fillWidth: true
    implicitWidth: Theme.cardMinWidth
    implicitHeight: layout.implicitHeight + Theme.spacingL * 2
    radius: Theme.radiusL
    color: Theme.colorSurface
    border.width: flat ? 0 : Theme.borderWidth
    border.color: flat ? Theme.colorTransparent : Theme.colorBorder
    

    ColumnLayout {
        id: layout

        anchors.fill: parent
        anchors.margins: Theme.spacingL
        spacing: Theme.spacingM

        Label {
            visible: root.title !== ""
            text: root.title
            color: Theme.colorText
            font.pixelSize: Theme.fontSizeTitle
            font.bold: true
            Layout.fillWidth: true
        }

        ColumnLayout {
            id: body
            Layout.fillWidth: true
            spacing: Theme.spacingS
        }
    }
}
