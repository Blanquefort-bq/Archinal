import QtQuick
import QtQuick.Layouts
import "../config"
import "../services"

Rectangle {
    id: card

    required property var modelData
    property int cardPad: Theme.popupPadding ?? 12
    property int bodyMaxLines: 4
    property bool enableTimeout: true
    property int timeoutMs: Theme.popupDefaultTimeoutMs ?? 3000
    property bool dismissHistoryOnClose: false

    signal clicked(var data)
    signal closed(var data)

    readonly property bool isCritical: Boolean(card.modelData && card.modelData.urgency === "critical")
    readonly property string bodyText: (card.modelData && card.modelData.body) ? String(card.modelData.body) : ""

    function resolveImageSource(data) {
        if (!data)
            return ""
        if (data.image && String(data.image).length > 0)
            return String(data.image)
        if (data.appIcon && String(data.appIcon).length > 0) {
            const icon = String(data.appIcon)
            return icon.startsWith("/") ? ("file://" + icon) : ("image://icon/" + icon)
        }
        return ""
    }

    function formatHeader(data) {
        const d = data || {}
        const app = (d.appName && String(d.appName).length > 0) ? String(d.appName) : "System"
        const sender = (d.summary && String(d.summary).length > 0) ? String(d.summary) : ""
        const subColor = String(Theme.primary)
        if (sender.length > 0)
            return "<b>" + app + "</b><font size='2' color='" + subColor + "'>:" + sender + "</font>"
        return "<b>" + app + "</b>"
    }

    implicitHeight: Math.max(76, contentRow.implicitHeight + cardPad * 2)
    height: implicitHeight

    color: Theme.background
    border {
        width: Theme.borderWidth
        color: card.isCritical ? Theme.checker : Theme.accent
    }

    Timer {
        id: expireTimer
        interval: card.timeoutMs
        repeat: false
        onTriggered: {
            if (!card.enableTimeout)
                return
            if (card.modelData && card.modelData.id !== undefined)
                Notifications.dismissPopup(card.modelData.id)
        }
    }

    Component.onCompleted: {
        if (card.enableTimeout && !card.isCritical && card.timeoutMs > 0)
            expireTimer.start()
    }

    onEnableTimeoutChanged: {
        if (!enableTimeout) {
            expireTimer.stop()
        } else if (!card.isCritical && card.timeoutMs > 0) {
            expireTimer.restart()
        }
    }

    MouseArea {
        id: cardArea
        anchors.fill: parent
        z: 0
        hoverEnabled: card.enableTimeout
        cursorShape: Qt.PointingHandCursor
        onEntered: {
            if (card.enableTimeout)
                expireTimer.stop()
        }
        onExited: {
            if (card.enableTimeout && !card.isCritical && card.timeoutMs > 0)
                expireTimer.restart()
        }
        onClicked: card.clicked(card.modelData)
    }

    RowLayout {
        id: contentRow
        z: 1
        anchors {
            fill: parent
            margins: card.cardPad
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

            readonly property string imgSrc: card.resolveImageSource(card.modelData)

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
                    id: headerLabel
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    textFormat: Text.StyledText
                    color: Theme.accent
                    font {
                        family: Theme.fontFamily
                        pixelSize: Theme.fontSize - 2
                    }
                    text: card.formatHeader(card.modelData)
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
                        onClicked: card.closed(card.modelData)
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                visible: card.bodyText.length > 0
                text: card.bodyText
                color: Theme.accent
                wrapMode: Text.WordWrap
                maximumLineCount: card.bodyMaxLines
                elide: Text.ElideRight
                font {
                    family: Theme.fontFamily
                    pixelSize: Theme.fontSize - 4
                }
            }
        }
    }
}