import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../config"
import "../services"

PanelWindow {
    id: popupWindow

    readonly property int popupW: Theme.popupWidth ?? 360
    readonly property int popupPad: Theme.popupPadding ?? 12
    readonly property int popupGap: Theme.popupSpacing ?? 8
    readonly property int _barH: (Theme.barHeight !== undefined && !isNaN(Theme.barHeight)) ? Theme.barHeight : 0
    readonly property int topOffset: Theme.popupTopOffset ?? (_barH + 12)
    readonly property int sideMargin: Theme.popupSideMargin ?? 16

    visible: Notifications.activePopups.length > 0

    anchors {
        top: true
        right: true
    }

    margins {
        top: topOffset
        right: sideMargin
    }

    implicitWidth: popupW
    implicitHeight: Math.max(1, popupColumn.implicitHeight)

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-notifications-popups"

    Column {
        id: popupColumn
        width: popupWindow.popupW
        spacing: popupWindow.popupGap

        Repeater {
            model: Notifications.activePopups

            delegate: Rectangle {
                id: card
                required property var modelData

                width: parent.width
                implicitHeight: Math.max(76, contentRow.implicitHeight + popupWindow.popupPad * 2)
                height: implicitHeight

                color: Theme.background
                border {
                    width: Theme.borderWidth
                    color: (modelData && modelData.urgency === "critical") ? Theme.checker : Theme.accent
                }

                Timer {
                    id: expireTimer
                    interval: Theme.popupDefaultTimeoutMs ?? 3000
                    repeat: false
                    onTriggered: {
                        if (card.modelData && card.modelData.id !== undefined) {
                            Notifications.dismissPopup(card.modelData.id)
                        }
                    }
                }

                Component.onCompleted: {
                    if (card.modelData && card.modelData.urgency !== "critical" && expireTimer.interval > 0) {
                        expireTimer.start()
                    }
                }

                MouseArea {
                    id: cardArea
                    anchors.fill: parent
                    z: 0
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: expireTimer.stop()
                    onExited: {
                        if (card.modelData && card.modelData.urgency !== "critical" && expireTimer.interval > 0) {
                            expireTimer.restart()
                        }
                    }
                    onClicked: {
                        if (card.modelData && card.modelData.id !== undefined) {
                            Notifications.dismissPopup(card.modelData.id)
                        }
                    }
                }

                RowLayout {
                    id: contentRow
                    z: 1
                    anchors {
                        fill: parent
                        margins: popupWindow.popupPad
                    }
                    spacing: 12

                    Rectangle {
                        Layout.preferredWidth: 56
                        Layout.preferredHeight: 56
                        Layout.alignment: Qt.AlignTop
                        color: Theme.secondary
                        border {
                            width: Theme.borderWidth
                            color: Theme.primary
                        }
                        clip: true

                        readonly property string imgSrc: {
                            const d = card.modelData
                            if (!d) return ""
                            if (d.image && d.image.length > 0)
                                return d.image
                            if (d.appIcon && d.appIcon.length > 0)
                                return d.appIcon.startsWith("/")
                                    ? "file://" + d.appIcon
                                    : "image://icon/" + d.appIcon
                            return ""
                        }

                        Image {
                            id: thumb
                            anchors.fill: parent
                            source: parent.imgSrc
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            smooth: true
                            visible: status === Image.Ready
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: thumb.status !== Image.Ready
                            text: "󰂚"
                            color: Theme.accent
                            font {
                                family: Theme.iconFontFamily
                                pixelSize: Theme.iconSize
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignTop
                        spacing: 4

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Text {
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                                textFormat: Text.StyledText
                                color: Theme.accent
                                font {
                                    family: Theme.fontFamily
                                    pixelSize: Theme.fontSize - 2
                                }
                                text: {
                                    const d = card.modelData || {}
                                    const app = d.appName || "System"
                                    const sender = d.summary || ""
                                    const subColor = String(Theme.primary)
                                    if (sender.length > 0) {
                                        return "<b>" + app + "</b><font size='2' color='" + subColor + "'>:" + sender + "</font>"
                                    }
                                    return "<b>" + app + "</b>"
                                }
                            }

                            Text {
                                id: closeBtn
                                text: "X"
                                color: closeArea.containsMouse ? Theme.primary : Theme.accent
                                font {
                                    family: Theme.fontFamily
                                    pixelSize: Theme.fontSize - 2
                                    bold: true
                                }
                                Layout.alignment: Qt.AlignTop

                                MouseArea {
                                    id: closeArea
                                    z: 10
                                    anchors {
                                        fill: parent
                                        margins: -6
                                    }
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (card.modelData && card.modelData.id !== undefined) {
                                            Notifications.dismissPopup(card.modelData.id)
                                        }
                                    }
                                }
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            visible: (card.modelData && card.modelData.body ? card.modelData.body : "").length > 0
                            text: (card.modelData && card.modelData.body) ? card.modelData.body : ""
                            color: Theme.accent
                            wrapMode: Text.WordWrap
                            maximumLineCount: 4
                            elide: Text.ElideRight
                            font {
                                family: Theme.fontFamily
                                pixelSize: Theme.fontSize - 4
                            }
                        }
                    }
                }
            }
        }
    }
}