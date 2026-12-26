import QtQuick
import QtQuick.Controls.Basic

/*!
    \qmltype IconButton
    \inqmlmodule ComponentGallery
    \inherits Button
    \brief A square icon button that renders a glyph with the application icon font.

    IconButton renders the glyph with the icon font loaded by \l Theme and
    colors it according to the button state.

    \qmlproperty string IconButton::glyph
    This property holds the glyph (text) displayed on the button. It is a
    required property.

    \sa AppButton, Theme
*/

Button {
    id: root

    required property string glyph

    hoverEnabled: true
    implicitWidth: Theme.iconButtonSize
    implicitHeight: Theme.iconButtonSize
    padding: 0

    contentItem: Text {
        text: root.glyph
        font.pixelSize: Theme.fontSizeTitle
        font.family: Theme.iconFontFamily
    
        color: !root.enabled ? Theme.colorMuted
            : (root.down || root.checked) ? Theme.colorAccent
            : root.hovered ? Theme.colorAccent
            : Theme.colorText
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    background: Rectangle {
        radius: Theme.radiusS
        color: !root.enabled ? Theme.colorTransparent
            : (root.down || root.checked) ? Theme.colorSurfacePressed
            : root.hovered ? Theme.colorSurfaceHover
            : Theme.colorTransparent
        border.width: root.visualFocus ? Theme.borderWidth : 0
        border.color: Theme.colorAccent    
    }
}
