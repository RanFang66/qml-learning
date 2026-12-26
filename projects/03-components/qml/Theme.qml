pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick


/*!
    \qmltype Theme
    \brief Global singleton theme: light / dark, two color palette + spacing/radius/font size/size token
    Switch between light and dark theme through Theme.dark; All properties are readonly
    All components using tokens and don't use magic numbers 
*/
QtObject {
    property FontLoader iconFont: FontLoader {
        source: "qrc:/qt/qml/ComponentGallery/assets/fonts/unscii.ttf"
    }
    readonly property string iconFontFamily: iconFont.name
    readonly property int iconFontStatus: iconFont.status

    // true = dark theme, false = light theme
    property bool dark: false

    // Surface
    readonly property color colorBg:                dark ? "#111827" : "#f4f6f9"
    readonly property color colorSurface:           dark ? "#1f2937" : "#ffffff"
    readonly property color colorSurfaceHover:      dark ? "#374151" : "#f3f4f6"
    readonly property color colorSurfacePressed:    dark ? "#4b5563" : "#e5e7eb"

    // Text
    readonly property color colorText:              dark ? "#f3f4f6" : "#1f2937"
    readonly property color colorMuted:             dark ? "#9ca3af" : "#6b7280"
    readonly property color colorOnAccent:          dark ? "#111827" : "#ffffff"
    readonly property color colorOnDanger:          dark ? "#111827" : "#ffffff"
    readonly property color colorOnGhost:           dark ? "#dad4d5" : "#101213"
    readonly property color colorToastText:         "#ffffff"
    readonly property color colorTransparent:       "transparent"

    // Border
    readonly property color colorBorder:            dark ? "#374151" : "#e5e7eb"

    // Accent / Danger
    readonly property color colorAccent:            dark ? "#60a5fa" : "#2563eb"
    readonly property color colorAccentHover:       dark ? "#93c5fd" : "#1d4ed8"
    readonly property color colorAccentPressed:     dark ? "#bfdbfe" : "#1e40af"
    readonly property color colorDanger:            dark ? "#f87171" : "#dc2626"
    readonly property color colorDangerHover:       dark ? "#fca5a5" : "#b91c1c"
    readonly property color colorDangerPressed:     dark ? "#fecaca" : "#991b1b"

    // Status
    readonly property color colorSuccess:           dark ? "#34d399" : "#16a34a"
    readonly property color colorWarning:           dark ? "#fbbf24" : "#d97706"
    readonly property color colorOffline:           dark ? "#6b7280" : "#9ca3af"
    readonly property color colorInfoBg:            "#1d4ed8"
    readonly property color colorWarnBg:            "#b45309"
    readonly property color colorErrorBg:           "#b91c1c"

    // Spacing
    readonly property int spacingXs:                4
    readonly property int spacingS:                 8
    readonly property int spacingM:                 12
    readonly property int spacingL:                 16
    readonly property int spacingXl:                24
    readonly property int pageMargin:               20

    // Radius / Border
    readonly property int radiusS:                  4
    readonly property int radiusM:                  8
    readonly property int radiusL:                  12
    readonly property int borderWidth:              1

    // Typography
    readonly property int fontSizeCaption:          11
    readonly property int fontSizeSmall:            12
    readonly property int fontSizeBody:             14
    readonly property int fontSizeTitle:            18
    readonly property int fontSizeDisplay:          22

    // Sizes
    readonly property int toolbarHeight:            48
    readonly property int controlHeight:            36
    readonly property int iconButtonSize:           36
    readonly property int ledSize:                  12
    readonly property int dialogWidth:              380
    readonly property int toastHeight:              36
    readonly property int toastMaxWidth:            420
    readonly property int cardMinWidth:             160
    readonly property int dividerHeight:            1

    // Motion
    readonly property int animationFast:            150
    readonly property int pulseDuration:            700
    readonly property int toastDuration:            2500
    readonly property real pulseMinOpacity:         0.35
    readonly property real disabledOpacity:         0.45
}
