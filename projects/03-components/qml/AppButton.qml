import QtQuick
import QtQuick.Controls.Basic


/*!
    \qmltype AppButton
    \inqmlmodule ComponentGallery
    \inherits Button
    \brief A button themed by the application theme.

    AppButton is a \l Button with application-themed colors and several style
    variants. Its colors react to the button state: disabled, pressed,
    checked, hovered (requires \c hoverEnabled), and keyboard focus
    (\c visualFocus).

    \qmlproperty string AppButton::label
    This property holds the text displayed on the button. It is a required
    property.

    \qmlproperty string AppButton::variant
    This property holds the style variant of the button. One of
    \c "primary", \c "secondary", \c "danger", or \c "ghost". The default is
    \c "primary".

    \sa IconButton, ConfirmDialog, Theme
*/
Button {
    id: root

    required property string label
    property string variant: "primary" // primary | secondary | danger | ghost

    hoverEnabled: true
    implicitHeight: Theme.controlHeight
    leftPadding: Theme.spacingL
    rightPadding: Theme.spacingL
    topPadding: Theme.spacingS
    bottomPadding: Theme.spacingS

    readonly property color baseColor: variant === "ghost" ?  Theme.colorTransparent
                                        : variant === "danger" ? Theme.colorDanger
                                        : variant === "secondary" ? Theme.colorSurface
                                        : Theme.colorAccent
    readonly property color hoverColor: variant === "ghost" ? Theme.colorSurface
                                        : variant === "danger" ? Theme.colorDangerHover
                                        : variant === "secondary" ? Theme.colorSurfaceHover
                                        : Theme.colorAccentHover
    readonly property color pressColor: variant === "danger" ? Theme.colorDangerPressed
                                        : variant === "secondary" || variant === "ghost" ? Theme.colorSurfacePressed
                                        : Theme.colorAccentPressed
    readonly property color labelColor: variant === "ghost" ? Theme.colorOnGhost
                                        : variant === "secondary" ? Theme.colorText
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
