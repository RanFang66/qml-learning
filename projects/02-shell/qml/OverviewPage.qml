pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts


Item{
    id: page

    component StatCard: Rectangle {
        id: card

        property string title: ""
        property string value: ""
        property color accent: UiConst.colorAccent

        Layout.fillWidth: true
        implicitHeight: UiConst.statCardHeight
        radius: UiConst.radiusM
        color: UiConst.colorPanel
        border.color: UiConst.colorBorder

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: UiConst.spacingM
            spacing: UiConst.spacingXs

            Label {
                text: card.title
                color: UiConst.colorMuted
                font.pixelSize: UiConst.fontSizeSmall
            }

            Label {
                text: card.value
                color: card.accent
                font.pixelSize: UiConst.fontSizeDisplay
                font.bold: true
                Layout.fillWidth: true
            }
        }
    }

    TextMetrics {
        id: titleMetrics
        font.pixelSize: UiConst.fontSizeTitle
        font.bold: true
        text: qsTr("Devices Overview")
    }

    TextMetrics {
        id: elideMetrics
        font.pixelSize: UiConst.fontSizeSmall
        elide: Text.ElideRight
        elideWidth: UiConst.elideWidth
        text: qsTr("This is a very long device name, to demonstrate TextMetrics display")
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: UiConst.pageMargin
        spacing: UiConst.spacingL
        
        Label {
            text: qsTr("Devices Overview")
            font.pixelSize: UiConst.fontSizeTitle
            font.bold: true
            color: UiConst.colorText
        }

        GridLayout {
            Layout.fillWidth: true
            columns: width < UiConst.gridBreakpointSm ? 1: (width < UiConst.gridBreakpointMd ? 2 : 3)
            rowSpacing: UiConst.spacingM
            columnSpacing: UiConst.spacingM

            StatCard {
                title: qsTr("Online Devices")
                value: "12 / 14"
                accent: UiConst.colorOnline
            }

            StatCard {
                title: qsTr("Activated Warnings")
                value: "1"
                accent: UiConst.colorWarn
            }

            StatCard {
                title: qsTr("Running")
                value: "3 h 42 min"
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: infoColumn.implicitHeight + UiConst.spacingM * 2
            radius: UiConst.radiusM
            color: UiConst.colorPanel
            border.color: UiConst.colorBorder

            ColumnLayout {
                id: infoColumn
                anchors.fill: parent
                anchors.margins: UiConst.spacingM
                spacing: UiConst.spacingXs

                Label {
                    text: qsTr("Content area size: %1 x %2").arg(Math.round(page.width)).arg(Math.round(page.height))
                    color: UiConst.colorText
                    font.pixelSize: UiConst.fontSizeBody
                }

                Label {
                    text: qsTr("Screen: %1 x %2, device pixel ratio: %3").arg(Screen.width).arg(Screen.height).arg(Screen.devicePixelRatio.toFixed(2))
                    color: UiConst.colorMuted
                    font.pixelSize: UiConst.fontSizeSmall
                }

                Label {
                    text: qsTr("TextMetrics: title [devices overview] width %1 px; long name abbreviated as %2")
                    .arg(Math.round(titleMetrics.advanceWidth))
                    .arg(elideMetrics.elidedText)
                    color: UiConst.colorMuted
                    font.pixelSize: UiConst.fontSizeSmall
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                }
            }
        }
        Item {
            Layout.fillHeight: true
        }
    }
}
