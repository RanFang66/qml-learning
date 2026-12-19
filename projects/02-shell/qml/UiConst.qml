pragma Singleton

pragma ComponentBehavior: Bound

import QtQuick


// Global size/color/font-size constant declaration
QtObject {
    // SPACING
    readonly property int spacingXs:    4
    readonly property int spacingS:     8
    readonly property int spacingM:     12
    readonly property int spacingL:     16
    readonly property int spacingXL:    24


    // RADIUS
    readonly property int radiusS:      4
    readonly property int radiusM:      8

    // FONT SIZE
    readonly property int fontSizeCaption:  18
    readonly property int fontSizeSmall:    12
    readonly property int fontSizeBody:     14
    readonly property int fontSizeTitle:    18
    readonly property int fontSizeDisplay:  24


    // COLOR
    // Surface
    readonly property color colorBg:                "#f4f6f9"
    readonly property color colorPanel:             "#ffffff"
    readonly property color colorSidebar:           "#1f2937"
    readonly property color colorToastBg:           "#111827"
    readonly property color colorSidebarActive:     "#374151"


    // Text
    readonly property color colorSidebarText:       "#e5e7eb"
    readonly property color colorText:              "#1f2937"
    readonly property color colorToastText:         "#f9fafb"
    readonly property color colorMuted:             "#6b7280"

    
    // Border
    readonly property color colorBorder:            "#e5e7eb"
    
    // Accent
    readonly property color colorAccent:            "#2563eb"

    // Status
    readonly property color colorOnline:            "#16a34a"
    readonly property color colorOffline:           "#9ca3af"
    readonly property color colorWarn:              "#d97706"
    readonly property color colorInfo:              "#2563eb"
    readonly property color colorError:             "#ee4567"
    
    

    // SHELL LAYOUT
    readonly property int sidebarWidth:         200
    readonly property int toolbarHeight:        48
    readonly property int footerHeight:         28
    readonly property int compactBreakpoint:    900
    readonly property int toastDuration:        2500
    readonly property int pageMargin:           20
    readonly property int statCardHeight:       92
    readonly property int elideWidth:           180
    readonly property int gridBreakpointSm:     520
    readonly property int logTableBreakpoint:   780
    readonly property int gridBreakpointMd:     820
    readonly property int listRowHeight:        52
    readonly property int tableLevelWidth:      48
    readonly property int toastHeight:          36
}
