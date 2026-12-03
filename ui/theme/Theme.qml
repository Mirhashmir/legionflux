import QtQuick

// Centralizes the color palette for the light and dark UI themes.
QtObject {
    required property bool isDark

    readonly property color bg: isDark ? "#11111B" : "#F0F2F5"
    readonly property color card: isDark ? "#181825" : "#FFFFFF"
    readonly property color text: isDark ? "#CDD6F4" : "#121212"
    readonly property color subText: isDark ? "#A6ADC8" : "#555555"
    readonly property color border: isDark ? "#313244" : "#89B4FA"
    readonly property color accent: "#8CC63F"
    readonly property color error: isDark ? "#D14E4E" : "#D32F2F"
    readonly property color accentForeground: "#11111B"
    readonly property color hover: Qt.rgba(text.r, text.g, text.b, 0.1)
    readonly property color errorHover: Qt.rgba(error.r, error.g, error.b, 0.15)
}
