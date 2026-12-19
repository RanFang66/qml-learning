pragma ComponentBehavior: Bound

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

    // Go compact mode when the width of the app is lower than the breakpoint
    readonly property bool compact: width < UiConst.compactBreakpoint

    readonly property var navEntries: [qsTr("Overview"), qsTr("Devices"), qsTr("Logs"), qsTr("Settings")]
    property int currentPage: 0
    property date now: new Date()
    property bool deviceOnline: true


    Component.onCompleted: toast.show(qsTr("Shell is ready. Press F1 to show shortcuts"), "INFO")
    
    
    
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }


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
        toast.show(qsTr("Switched to [%1]").arg(navEntries[index]), "INFO")
//        console.log("goToPage:", index, navEntries[index]) 
    }




    Drawer {
        id: drawer

        width: Math.min(UiConst.sidebarWidth, root.width * 0.75)
        height: root.height
        interactive: root.compact

        background: Rectangle {
            color: UiConst.colorSidebar
        }

        onOpened: drawerNav.forceActiveFocus()
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: UiConst.spacingS
            spacing: UiConst.spacingS

            Label {
                text: qsTr("Navigation")
                font.pixelSize: UiConst.fontSizeCaption
                color: UiConst.colorSidebarText
                Layout.leftMargin: UiConst.spacingS
                Layout.topMargin: UiConst.spacingS
            }

            NavList {
                id: drawerNav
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

        background: Rectangle  {
            color: UiConst.colorPanel
            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                color: UiConst.colorBorder
            }
        }
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: UiConst.spacingS
            anchors.rightMargin: UiConst.spacingM
            spacing: UiConst.spacingS

            ToolButton {
                visible: root.compact
                text: "☰"
                onClicked: drawer.open()
            }

            Label {
                text: root.navEntries[root.currentPage]
                font.pixelSize: UiConst.fontSizeTitle
                font.bold: true
                color: UiConst.colorText
            }

            Item {
                Layout.fillWidth: true
            }

            StatusLed {
                online: root.deviceOnline
                Layout.preferredWidth: UiConst.spacingM
                Layout.preferredHeight: UiConst.spacingM 
            }
            
            Label {
                text: root.deviceOnline ? qsTr("Connected") : qsTr("Disconnected")
                color: root.deviceOnline ? UiConst.colorOnline : UiConst.colorOffline
                font.pixelSize: UiConst.fontSizeSmall
            }
            Switch {
                id: connectSwitch
                text: root.deviceOnline ? qsTr("Disconnect") : qsTr("Connect")
                checked: root.deviceOnline
                onToggled: root.deviceOnline = checked
            }

            Label {
                Layout.leftMargin: UiConst.spacingM
                text: Qt.formatTime(root.now, "hh:mm:ss")
                font.pixelSize: UiConst.fontSizeSmall
                font.family: "monospace"
                color: UiConst.colorText
            }

            Label {
                Layout.leftMargin: UiConst.spacingM
                text: qsTr("Operator · Local")
                font.pixelSize: UiConst.fontSizeSmall
                color: UiConst.colorMuted
            }
        }
    }

    Rectangle {
        id: toast
        z: 100
        visible: opacity > 0
        opacity: 0
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: UiConst.spacingL
        width: Math.min(toastLabel.implicitWidth + UiConst.spacingXL * 2, parent.width - UiConst.spacingXL * 2)
        height: UiConst.toastHeight
        radius: height / 2
        color: toast.level === "INFO" ? UiConst.colorInfo : (toast.level === "WARN" ? UiConst.colorWarn : UiConst.colorError)

        property string level: "INFO"

        function show(text, level) {
            toast.level = level
            toastLabel.text = qsTr("[%1] %2").arg(level).arg(text)
            opacity = 1
            hideTimer.restart()
        }

        Behavior on opacity {
            NumberAnimation {
                duration: 150
            }
        }

        Label {
            id: toastLabel
            anchors.centerIn: parent
            width: parent.width - UiConst.spacingXL
            horizontalAlignment: Text.AlignHCenter
            color: UiConst.colorText
            font.pixelSize: UiConst.fontSizeSmall
            elide: Text.ElideRight
        }

        Timer {
            id: hideTimer
            interval: UiConst.toastDuration
            onTriggered: toast.opacity = 0
        }
    }

    footer: Rectangle {
        height: UiConst.footerHeight
        color: UiConst.colorPanel

        Rectangle {
            anchors.top: parent.top
            width: parent.width
            height: 1
            color: UiConst.colorBorder
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: UiConst.spacingM
            anchors.rightMargin: UiConst.spacingM
            spacing: UiConst.spacingM

            Label {
                text: qsTr("Ready · %1 / %2 page").arg(root.currentPage + 1).arg(root.navEntries.length)
                color: UiConst.colorMuted
                font.pixelSize: UiConst.fontSizeSmall
            }

            Item {
                Layout.fillWidth: true
            }
            Label {
                text: qsTr("Content Area: %1 x %2").arg(Math.round(stackView.width)).arg(Math.round(stackView.height))
                color: UiConst.colorMuted
                font.pixelSize: UiConst.fontSizeSmall
            }
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Rectangle {
            id: sidebar
            visible: !root.compact
            Layout.fillHeight:true
            Layout.preferredWidth: root.compact ? 0 : UiConst.sidebarWidth
            color: UiConst.colorSidebar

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
                    color: UiConst.colorSidebarText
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
        LogsPage {
            onLogsCleared: toast.show(qsTr("Logs have been cleared"), "INFO")
        }
    }
    Component {
        id: settingsComp;
        SettingsPage {}
    }

    Shortcut {
        sequence: "Ctrl + 1"
        onActivated: root.goToPage(0)
    }
    Shortcut {
        sequence: "Ctrl + 2"
        onActivated: root.goToPage(1)
    }
    Shortcut {
        sequence: "Ctrl + 3"
        onActivated: root.goToPage(2)
    }
    Shortcut {
        sequence: "Ctrl + 4"
        onActivated: root.goToPage(3)
    }
    Shortcut {
        sequence: "F1"
        onActivated: helpDialog.open()
    }

    Dialog {
        id: helpDialog
        title: qsTr("Keyboard Shortcuts")
        modal: true
        x: Math.round((root.width - width) / 2)
        y: Math.round((root.height - height) / 2)
        standardButtons: Dialog.Close

        ColumnLayout {
            spacing: UiConst.spacingS
            Label {
                text: qsTr("Ctrl+1 ... Ctrl+4       Switch page")
            }
            Label {
                text: qsTr("F1                      Open this help dialog")
            }
            Label {
                text: qsTr("Esc                     Close dialog / Clear input field")
            }
            Label {
                text: qsTr("Tab                     Move focus between controls")
            }
        }
    }

}
