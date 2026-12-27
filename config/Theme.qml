pragma Singleton

import QtQuick

QtObject {
    // colours
    readonly property color background: "#000000"
    readonly property color accent: "#CFCFCF"
    readonly property color primary: "#575757"
    readonly property color secondary: "#292929"
    readonly property color checker: '#b90000'


    // fonts
    readonly property string fontFamily: "JetBrains Mono"
    readonly property string iconFontFamily: "JetBrainsMono Nerd Font"

    readonly property int fontSize: 18
    readonly property int iconSize: 22

    // bar
    readonly property int barHeight: 70
    readonly property int trayBar: 16

    // border
    readonly property int borderWidth: 2

    // control panel
    readonly property int controlPanelWidth: 340
    readonly property int controlPanelHeight: 500
    readonly property int controlIconWidth: 40
    readonly property int controlRowHeight: 40
   

    readonly property real controlPanelWidthRatio: 0.25
    readonly property real controlPanelHeightRatio: 0.55
    readonly property real controlPanelTopMarginRatio: 0.08
    readonly property real controlPanelSideMarginRatio: 0.025
    readonly property real controlPanelBottomMarginRatio: 0.02
    readonly property real controlRowHeightRatio: 0.068
    readonly property real rowSpacingRatio: 0.0081
    readonly property real columnSpacingRatio: 0.025
    readonly property real controlIconWidthRatio: 0.12
    readonly property real controlWidgetWidthRatio: 0.7

    // slider
    readonly property int controlHeight: 40
    readonly property int sliderWidth: 320
    readonly property real sliderHeightRatio: 0.85

    // components
    readonly property real componentTextMarginRatio: 0.03
    readonly property real componentSubTextMarginRatio: 0.015
    

    // notifications
    readonly property int popupWidth: 360
    readonly property int popupMaxVisible: 5
    readonly property int popupDefaultTimeoutMs: 4500
    readonly property int popupCriticalTimeoutMs: 0
    readonly property int popupPadding: 12
    readonly property int popupSpacing: 8
    readonly property int popupTopOffset: barHeight + 12
    readonly property int popupSideMargin: 16

    readonly property int notificationPanelWidth: 420
    readonly property int notificationPanelMaxHeight: 640
    readonly property int notificationPanelPadding: 14
    readonly property int notificationAnimDuration: 180

    readonly property string notificationSoundNormal: ""
    readonly property string notificationSoundCritical: ""
    readonly property string notificationSoundPlayerCmd: "pw-play"
}

