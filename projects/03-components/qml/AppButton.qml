import QtQuick
import QtQuick.Controls.Basic


/*!
    \qmltype AppButton
    \brief Custom button bound with theme
    \b API
    \list
    \li \c required property string label ---- text on button
    \li \c property string variant ---- "primary" / "secondary" / "danger"
    \li inherited from Button: \c enabled \c checkable / \c checked \c onClicked
    \endlist
    Theme color cover: disabled, pressed, checked, hovered (need hoverEnabled: true), visualFocus
*/
Button {
    id: root

    required property string label
    property string variant: "primary" // primary | secondary | danger

    hoverEnabled: true
    implicitHeight: Theme.controlHeight
    leftPadding: Theme.spacingL
    rightPadding: Theme.spacingL
    topPadding: Theme.spacingS
    bottomPadding: Theme.spacingS

    readonly property color baseColor: variant === "danger" ? Theme.colorDanger
                                        : variant === "secondary" ? Theme.colorSurface
                                        : Theme.colorAccent
    readonly property color hoverColor: variant === "danger" ? Theme.colorDangerHover
                                        : variant === "secondary" ? Theme.colorSurfaceHover
                                        : Theme.colorAccentHover
    readonly property color pressColor: variant === "danger" ? Theme.colorDangerPressed
                                        : variant === "secondary" ? Theme.colorSurfacePressed
                                        : Theme.colorAccentPressed
    readonly property color labelColor: variant === "secondary" ? Theme.colorText
                                        : variant === "danger" ? Theme.colorOnDanger
                                        : Theme.colorOnAccent

    contentItem: Text {
        text: root.label
        font.pixelSize: Theme.fontSizeBody
        font.bold: true
        color: root.labelColor
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    background: Rectangle {
        radius: Theme.radiusS
        color: !root.enabled ? Theme.colorSurfacePressed
            : (root.down || root.checked) ? root.pressColor
            : root.hovered ? root.hoverColor
            : root.baseColor
        border.width: root.variant === "secondary" ? Theme.borderWidth : 0
        border.color: root.visualFocus ? Theme.colorAccent : Theme.colorBorder
        opacity: root.enabled ? 1.0 : Theme.disabledOpacity
    }
}
