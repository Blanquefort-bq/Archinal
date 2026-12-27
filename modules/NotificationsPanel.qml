import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import "../config"
import "../services"


///komentarz któ©ego nie wolno usuwać. Istnieje zrobiony skrypt do powiadomień systemowych (bateria, bluetooth, trzeba go odszukać jeśli chemy dodawać nowe powiadomienia systemowe.  plik znajduje sie ~/.local/bin/notify-watch.sh)
Rectangle {
    id: panelRoot

    readonly property int cardPad: Theme.popupPadding ?? 12
    readonly property int groupGap: 10
    readonly property int stackOffset: 15
    readonly property int maxStackLayers: 3

    property string focusedApp: ""
    property var rawNotifications: []

    function extractList(src) {
        if (!src)
            return []
        if (Array.isArray(src))
            return src.slice()
        if (typeof src.count === "number" && typeof src.get === "function") {
            const arr = []
            for (let i = 0; i < src.count; i++) {
                arr.push(src.get(i))
            }
            return arr
        }
        if (src.values !== undefined && Array.isArray(src.values))
            return src.values.slice()
        return []
    }

    function syncHistory() {
        panelRoot.rawNotifications = extractList(Notifications.history)
    }

    Component.onCompleted: syncHistory()

    Connections {
        target: Notifications
        function onHistoryUpdated() {
            panelRoot.syncHistory()
        }
    }

    readonly property var groupedApps: {
        const list = rawNotifications
        const map = {}
        const order = []

        const systemAliases = [
            "system",
            "bluetooth",
            "power",
            "upower",
            "battery",
            "network",
            "networkmanager",
            "audio",
            "pipewire",
            "wireplumber",
            "volume",
            "brightness",
            "notify-send"
        ]

        for (let i = 0; i < list.length; i++) {
            const n = list[i]
            if (!n)
                continue

            const rawApp = (n.appName && n.appName.length > 0) ? n.appName : "System"
            const isSystem = systemAliases.indexOf(rawApp.toLowerCase()) !== -1
            const app = isSystem ? "System" : rawApp

            if (!map[app]) {
                map[app] = []
                order.push(app)
            }
            map[app].push(n)
        }

        const groups = []
        for (let j = 0; j < order.length; j++) {
            const appName = order[j]
            groups.push({
                appName: appName,
                items: map[appName],
                count: map[appName].length
            })
        }
        return groups
    }

    readonly property var focusedItems: {
        if (focusedApp === "")
            return []
        for (let i = 0; i < groupedApps.length; i++) {
            if (groupedApps[i].appName === focusedApp)
                return groupedApps[i].items
        }
        return []
    }

    onRawNotificationsChanged: {
        if (focusedApp !== "" && focusedItems.length === 0) {
            focusedApp = ""
        }
    }

    color: Theme.background
    border {
        width: Theme.borderWidth
        color: Theme.accent
    }

    Text {
        anchors.centerIn: parent
        visible: panelRoot.groupedApps.length === 0
        text: "Brak gołębi mój Panie"
        color: Theme.primary
        font {
            family: Theme.fontFamily
            pixelSize: Theme.fontSize - 2
        }
    }

    Flickable {
        id: groupsFlick
        anchors {
            fill: parent
            margins: Theme.notificationPanelPadding ?? 14
        }
        visible: panelRoot.groupedApps.length > 0
        contentWidth: width
        contentHeight: groupsColumn.implicitHeight
        flickableDirection: Flickable.VerticalFlick
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ScrollBar.vertical: ScrollBar {
            policy: groupsFlick.contentHeight > groupsFlick.height ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff
        }

        Column {
            id: groupsColumn
            width: groupsFlick.width
            spacing: panelRoot.groupGap

            Repeater {
                model: panelRoot.groupedApps

                delegate: Item {
                    id: groupDelegate
                    required property var modelData

                    readonly property int visibleCount: Math.min(panelRoot.maxStackLayers, modelData.items.length)
                    readonly property int baseCardHeight: 96
                    readonly property int shiftX: panelRoot.stackOffset
                    readonly property int shiftY: panelRoot.stackOffset

                    width: groupsColumn.width
                    implicitHeight: baseCardHeight + (visibleCount - 1) * shiftY + 2
                    height: implicitHeight

                    Repeater {
                        model: groupDelegate.visibleCount

                        delegate: Rectangle {
                            id: stackedCard
                            required property int index

                            readonly property int depth: index
                            readonly property var itemData: index < groupDelegate.modelData.items.length
                                ? groupDelegate.modelData.items[index]
                                : null
                            readonly property int maxShiftW: (groupDelegate.visibleCount - 1) * groupDelegate.shiftX

                            visible: itemData !== null
                            width: Math.max(180, groupDelegate.width - maxShiftW)
                            height: groupDelegate.baseCardHeight
                            x: depth * groupDelegate.shiftX
                            y: depth * groupDelegate.shiftY
                            z: groupDelegate.visibleCount - depth

                            color: Theme.background
                            border {
                                width: Theme.borderWidth
                                color: (itemData && itemData.urgency === "critical")
                                    ? Theme.checker
                                    : (depth === 0 ? Theme.accent : Theme.primary)
                            }

                            MouseArea {
                                anchors.fill: parent
                                z: 0
                                cursorShape: Qt.PointingHandCursor
                                onClicked: panelRoot.focusedApp = groupDelegate.modelData.appName
                            }

                            RowLayout {
                                z: 1
                                anchors {
                                    fill: parent
                                    margins: panelRoot.cardPad
                                }
                                spacing: 12

                                Rectangle {
                                    Layout.preferredWidth: 52
                                    Layout.preferredHeight: 52
                                    Layout.alignment: Qt.AlignTop
                                    color: Theme.background
                                    border.width: 0
                                    clip: true

                                    readonly property string imgSrc: {
                                        const d = stackedCard.itemData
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
                                        id: gThumb
                                        anchors.fill: parent
                                        source: parent.imgSrc
                                        fillMode: Image.PreserveAspectCrop
                                        asynchronous: true
                                        smooth: true
                                        visible: status === Image.Ready
                                    }

                                    Text {
                                        anchors.centerIn: parent
                                        visible: gThumb.status !== Image.Ready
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
                                                const d = stackedCard.itemData || {}
                                                const app = d.appName || groupDelegate.modelData.appName
                                                const sender = d.summary || ""
                                                const subColor = String(Theme.primary)
                                                const badge = groupDelegate.modelData.count > 1
                                                    ? " <font size='2' color='" + subColor + "'>[" + groupDelegate.modelData.count + "]</font>"
                                                    : ""
                                                if (sender.length > 0) {
                                                    return "<b>" + app + "</b><font size='2' color='" + subColor + "'>:" + sender + "</font>" + badge
                                                }
                                                return "<b>" + app + "</b>" + badge
                                            }
                                        }

                                        Text {
                                            visible: stackedCard.depth === 0
                                            text: "X"
                                            color: groupCloseArea.containsMouse ? Theme.primary : Theme.accent
                                            font {
                                                family: Theme.fontFamily
                                                pixelSize: Theme.fontSize - 2
                                                bold: true
                                            }
                                            Layout.alignment: Qt.AlignTop

                                            MouseArea {
                                                id: groupCloseArea
                                                z: 20
                                                anchors {
                                                    fill: parent
                                                    margins: -6
                                                }
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: {
                                                    if (stackedCard.itemData && stackedCard.itemData.id !== undefined) {
                                                        Notifications.dismissNotification(stackedCard.itemData.id)
                                                    }
                                                }
                                            }
                                        }
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        text: (stackedCard.itemData && stackedCard.itemData.body) ? stackedCard.itemData.body : ""
                                        color: Theme.accent
                                        wrapMode: Text.WordWrap
                                        maximumLineCount: 2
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
        }
    }

    Rectangle {
        id: focusOverlay
        anchors {
            fill: parent
            margins: Theme.borderWidth
        }
        z: 50
        visible: panelRoot.focusedApp !== ""
        color: Theme.background

        MouseArea {
            anchors.fill: parent
            onClicked: panelRoot.focusedApp = ""
        }

        ColumnLayout {
            anchors {
                fill: parent
                margins: Theme.notificationPanelPadding ?? 14
            }
            spacing: 12

            RowLayout {
                Layout.fillWidth: true

                Text {
                    Layout.fillWidth: true
                    textFormat: Text.StyledText
                    color: Theme.accent
                    font {
                        family: Theme.fontFamily
                        pixelSize: Theme.fontSize
                    }
                    text: "<b>" + panelRoot.focusedApp + "</b> <font size='2' color='" + String(Theme.primary) + "'>(" + panelRoot.focusedItems.length + ")</font>"
                }

                Text {
                    text: "X"
                    color: overlayCloseArea.containsMouse ? Theme.primary : Theme.accent
                    font {
                        family: Theme.fontFamily
                        pixelSize: Theme.fontSize
                        bold: true
                    }

                    MouseArea {
                        id: overlayCloseArea
                        anchors {
                            fill: parent
                            margins: -8
                        }
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: panelRoot.focusedApp = ""
                    }
                }
            }

            Flickable {
                id: expandedFlick
                Layout.fillWidth: true
                Layout.fillHeight: true
                contentWidth: width
                contentHeight: expandedColumn.implicitHeight
                flickableDirection: Flickable.VerticalFlick
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                ScrollBar.vertical: ScrollBar {
                    policy: expandedFlick.contentHeight > expandedFlick.height ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff
                }

                Column {
                    id: expandedColumn
                    width: expandedFlick.width
                    spacing: Theme.popupSpacing ?? 8

                    Repeater {
                        model: panelRoot.focusedItems

                        delegate: Rectangle {
                            id: expandedCard
                            required property var modelData

                            width: expandedColumn.width
                            implicitHeight: Math.max(82, expRow.implicitHeight + panelRoot.cardPad * 2)
                            height: implicitHeight

                            color: Theme.background
                            border {
                                width: Theme.borderWidth
                                color: modelData.urgency === "critical" ? Theme.checker : Theme.accent
                            }

                            RowLayout {
                                id: expRow
                                anchors {
                                    fill: parent
                                    margins: panelRoot.cardPad
                                }
                                spacing: 12

                                Rectangle {
                                    Layout.preferredWidth: 56
                                    Layout.preferredHeight: 56
                                    Layout.alignment: Qt.AlignTop
                                    color: Theme.background
                                    border.width: 0
                                    clip: true

                                    readonly property string imgSrc: {
                                        const d = expandedCard.modelData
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
                                        id: eThumb
                                        anchors.fill: parent
                                        source: parent.imgSrc
                                        fillMode: Image.PreserveAspectCrop
                                        asynchronous: true
                                        smooth: true
                                        visible: status === Image.Ready
                                    }

                                    Text {
                                        anchors.centerIn: parent
                                        visible: eThumb.status !== Image.Ready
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
                                                const d = expandedCard.modelData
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
                                            text: "X"
                                            color: expCloseArea.containsMouse ? Theme.primary : Theme.accent
                                            font {
                                                family: Theme.fontFamily
                                                pixelSize: Theme.fontSize - 2
                                                bold: true
                                            }
                                            Layout.alignment: Qt.AlignTop

                                            MouseArea {
                                                id: expCloseArea
                                                anchors {
                                                    fill: parent
                                                    margins: -6
                                                }
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: Notifications.dismissNotification(expandedCard.modelData.id)
                                            }
                                        }
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        visible: (expandedCard.modelData.body || "").length > 0
                                        text: expandedCard.modelData.body || ""
                                        color: Theme.accent
                                        wrapMode: Text.WordWrap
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
        }
    }
}