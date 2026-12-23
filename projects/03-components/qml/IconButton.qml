import QtQuick
import QtQuick.Controls.Basic

/*!
    \qmltype IconButton
    \brief square icon button

    \b API
    \list
    \li \c required property string glyph -- display text
    \li inherited from button: \c enabled \c onClicked, \c checkable / \c checked 
    \endlist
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
