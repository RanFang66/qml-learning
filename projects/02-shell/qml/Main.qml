import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

ApplicationWindow {
    id: root
    width: 1280
    height: 800
    minimumWidth: 720
    minimumHeight: 480
    visible: true
    title: qsTr("Dashboard Shell")
    color: UiConst.colorBg

    // Go compact mode when the width of app is lower then break point
    readonly property bool compact: width < UiConst.compactBreakpoint

    readonly property var navEntries: [qsTr("Overview"), qsTr("Devices"), qsTr("Logs"), qsTr("Settings")]
    property int currentPage: 0


    onCompactChanged: {
        if (!compact) {
            drawer.close()
        }
    }

    function pageComponent(index) {
        switch (index) {
            case 0: return overviewComp
            case 1: return devicesComp
            case 2: return logsComp
            case 3: return settingsComp
            default: return overviewComp
        }
    }

    function goToPage(index) {
        if (index < 0 || index >= navEntries.length || index === currentPage)
            return 

        currentPage = index
        stackView.replaceCurrentItem(pageComponent(index))
        drawer.close()
//        console.log("goToPage:", index, navEntries[index]) 
    }




    Drawer {
        id: drawer

        width: Math.min(UiConst.sidebarWidth, root.width * 0.75)
        height: root.height
        interactive: root.compact

        background: Rectangle {
            color: UiConst.colorPanel
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: UiConst.spacingS
            spacing: UiConst.spacingS

            Label {
                text: qsTr("Navigation")
                font.pixelSize: UiConst.fontSizeCaption
                color: UiConst.colorMuted
                Layout.leftMargin: UiConst.spacingS
                Layout.topMargin: UiConst.spacingS
            }

            NavList {
                Layout.fillWidth: true
                Layout.fillHeight:true
                currentIndex: root.currentPage
                entries: root.navEntries

                onActivated: (index) => root.goToPage(index)
            }
        }
    }

    header: ToolBar {
        height: UiConst.toolbarHeight
        ToolButton {
            visible: root.compact
            text: "☰"
            onClicked: drawer.open()
        }   
    }

    footer: Rectangle {
        height: UiConst.footerHeight
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Rectangle {
            id: sidebar
            visible: !root.compact
            Layout.fillHeight:true
            Layout.preferredWidth: root.compact ? 0 : UiConst.sidebarWidth
            color: UiConst.colorPanel

            Rectangle {
                anchors.right: parent.right
                height: parent.height
                width: 1
                color: UiConst.colorBorder
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: UiConst.spacingS
                spacing: UiConst.spacingS
                
                Label {
                    text: qsTr("Navigation")
                    font.pixelSize: UiConst.fontSizeCaption
                    color: UiConst.colorMuted
                    Layout.leftMargin: UiConst.spacingS
                    Layout.topMargin: UiConst.spacingS
                }

                NavList {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    currentIndex: root.currentPage
                    entries: root.navEntries

                    onActivated: (index) => root.goToPage(index)
                }
            }
        }



        StackView {
            id: stackView

            Layout.fillWidth: true
            Layout.fillHeight: true
            initialItem: overviewComp

            pushEnter: Transition {
                NumberAnimation { property: "opacity"; from: 0.0; to: 1.0; duration: 160 }
            }
            pushExit: Transition {
                NumberAnimation { property: "opacity"; from: 1.0; to: 0.0; duration: 160 }
            }
            popEnter: Transition {
                NumberAnimation { property: "opacity"; from: 0.0; to: 1.0; duration: 160 }
            }            
            popExit: Transition {
                NumberAnimation { property: "opacity"; from: 1.0; to: 0.0; duration: 160 }
            }
            replaceEnter: Transition {
                NumberAnimation { property: "opacity"; from: 0.0; to: 1.0; duration: 160 }
            }            
            replaceExit: Transition {
                NumberAnimation { property: "opacity"; from: 1.0; to: 0.0; duration: 160 }
            }

        }
    }

    Component {
        id: overviewComp;
        OverviewPage {}
    }
    Component {
        id: devicesComp;
        DevicesPage {}
    }
    Component {
        id: logsComp;
        LogsPage {}
    }
    Component {
        id: settingsComp;
        SettingsPage {}
    }
}
