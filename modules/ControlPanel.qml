import QtQuick
import "../config"
import "../services"
import "components"

Rectangle {
    id: root

    width: Theme.controlPanelWidth

    readonly property real rowHeight: Theme.controlPanelHeight * Theme.controlRowHeightRatio
    readonly property real rowGap: Theme.controlPanelHeight * Theme.rowSpacingRatio
    readonly property real iconWidth: grid.width * Theme.controlIconWidthRatio
    readonly property real widgetWidth: grid.width * Theme.controlWidgetWidthRatio

    readonly property real gridTopMargin: rowGap * 3
    readonly property real gridBottomMargin: rowGap * 3

    height: grid.implicitHeight + gridTopMargin + gridBottomMargin

    color: Theme.background
    border {
        width: Theme.borderWidth
        color: Theme.accent
    }

    Grid {
        id: grid
        columns: 2
        columnSpacing: root.width * Theme.columnSpacingRatio
        rowSpacing: root.rowGap

        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            topMargin: root.gridTopMargin
            leftMargin: root.width * Theme.controlPanelSideMarginRatio
            rightMargin: root.width * Theme.controlPanelSideMarginRatio - 60
        }

        // system
        Item {
            width: root.iconWidth
            height: root.rowHeight

            Text {
                anchors.centerIn: parent
                text: ""
                color: Theme.accent
                font {
                    family: Theme.iconFontFamily
                    pixelSize: Theme.iconSize
                }
            }
        }

        Select {
            width: root.widgetWidth
            height: root.rowHeight
            text: "SYSTEM"
            options: ["IDLE", "LOCK", "REBOOT", "POWEROFF"]
            selected: "IDLE"
            defaultSelection: "IDLE"
            resetAfterSelect: true

            onOptionSelected: function(value) {
                SystemActions.execute(value)
            }
        }

        // powerprofile
        Item {
            width: root.iconWidth
            height: root.rowHeight

            Text {
                anchors.centerIn: parent
                text: ""
                color: Theme.accent
                font {
                    family: Theme.iconFontFamily
                    pixelSize: Theme.iconSize
                }
            }
        }

        Select {
            width: root.widgetWidth
            height: root.rowHeight
            text: "BATTERY PROFILE"
            options: AsusProfile.profiles
            selected: AsusProfile.batteryProfile

            onOptionSelected: function(value) {
                AsusProfile.set(value)
            }
        }

        // wifi
        Item {
            width: root.iconWidth
            height: root.rowHeight

            Text {
                anchors.centerIn: parent
                text: ""
                color: Theme.accent
                font {
                    family: Theme.iconFontFamily
                    pixelSize: Theme.iconSize
                }
            }
        }

        WifiSelect {
            width: root.widgetWidth
            height: root.rowHeight
        }

        // bluetooth
        Item {
            width: root.iconWidth
            height: root.rowHeight

            Text {
                anchors.centerIn: parent
                text: "󰂯"
                color: Theme.accent
                font {
                    family: Theme.iconFontFamily
                    pixelSize: Theme.iconSize
                }
            }
        }

        Select {
            width: root.widgetWidth
            height: root.rowHeight
            text: "CONNECT DEVICE"
        }

        // microphone
        Item {
            width: root.iconWidth
            height: root.rowHeight

            Text {
                anchors.centerIn: parent
                text: "󰍬"
                color: Theme.accent
                font {
                    family: Theme.iconFontFamily
                    pixelSize: Theme.iconSize
                }
            }
        }

        Slider {
            width: root.widgetWidth
            height: root.rowHeight
            value: Microphone.value

            onMoved: function(value) {
                Microphone.set(value)
            }
        }

        // volume
        Item {
            width: root.iconWidth
            height: root.rowHeight

            Text {
                anchors.centerIn: parent
                text: "󰕾"
                color: Theme.accent
                font {
                    family: Theme.iconFontFamily
                    pixelSize: Theme.iconSize
                }
            }
        }

        Slider {
            width: root.widgetWidth
            height: root.rowHeight
            value: Volume.value

            onMoved: function(value) {
                Volume.set(value)
            }
        }

        // brightness
        Item {
            width: root.iconWidth
            height: root.rowHeight

            Text {
                anchors.centerIn: parent
                text: "󰃠"
                color: Theme.accent
                font {
                    family: Theme.iconFontFamily
                    pixelSize: Theme.iconSize
                }
            }
        }

        Slider {
            width: root.widgetWidth
            height: root.rowHeight
            value: Brightness.value

            onMoved: function(value) {
                Brightness.set(value)
            }
        }

        // temperature
        Item {
            width: root.iconWidth
            height: root.rowHeight

            Text {
                anchors.centerIn: parent
                text: ""
                color: Theme.accent
                font {
                    family: Theme.iconFontFamily
                    pixelSize: Theme.iconSize
                }
            }
        }

        Slider {
            width: root.widgetWidth
            height: root.rowHeight
            value: ScreenTemperature.value

            onMoved: function(value) {
                ScreenTemperature.set(value)
            }
        }

        // notification volume
        Item {
            width: root.iconWidth
            height: root.rowHeight

            Text {
                anchors.centerIn: parent
                text: ""
                color: Theme.accent
                font {
                    family: Theme.iconFontFamily
                    pixelSize: Theme.iconSize
                }
            }
        }

        Slider {
            width: root.widgetWidth
            height: root.rowHeight
            value: 50
        }
    }
}