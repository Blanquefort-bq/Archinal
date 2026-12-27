pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import "../config"

QtObject {
    id: root

    signal historyUpdated()

    property bool dnd: false
    property real notificationVolume: 1.0

    property var activePopups: []
    property var history: []

    readonly property var groupedHistory: _buildGroups(history)

    readonly property int unreadCount: {
        let count = 0
        for (let i = 0; i < history.length; i++) {
            if (history[i].unread) count++
        }
        return count
    }

    property int _nextId: 1

    readonly property NotificationServer server: NotificationServer {
        bodySupported: true
        bodyMarkupSupported: false
        imageSupported: true
        actionsSupported: true
        keepOnReload: true

        onNotification: function(notif) {
            root._handleIncoming(notif)
        }
    }

    function _urgencyName(notif) {
        if (notif.urgency === NotificationUrgency.Critical || notif.urgency === 2) return "critical"
        if (notif.urgency === NotificationUrgency.Low || notif.urgency === 0) return "low"
        return "normal"
    }

    function _extractActions(notif) {
        const list = []
        if (!notif.actions) return list
        for (let i = 0; i < notif.actions.length; i++) {
            const a = notif.actions[i]
            list.push({
                id: a.identifier !== undefined ? a.identifier : String(i),
                label: a.text !== undefined ? a.text : String(a)
            })
        }
        return list
    }

    function _handleIncoming(notif) {
        const id = (notif.replacesId && notif.replacesId > 0) ? notif.replacesId : root._nextId++
        const urgency = root._urgencyName(notif)
        const isTransient = Boolean(notif.transient)

        const entry = {
            id: id,
            appName: notif.appName || "System",
            summary: notif.summary || "",
            body: notif.body || "",
            urgency: urgency,
            timestamp: Date.now(),
            actions: root._extractActions(notif),
            image: notif.image || notif.appIcon || "",
            unread: !isTransient,
            transient: isTransient,
            notif: notif
        }

        const nextHistory = root.history.filter(item => item.id !== id)
        nextHistory.unshift(entry)
        root.history = nextHistory
        root.historyUpdated()

        if (!root.dnd || urgency === "critical") {
            const nextPopups = root.activePopups.filter(item => item.id !== id)
            nextPopups.unshift(entry)
            const maxVisible = (Theme.popupMaxVisible !== undefined && Theme.popupMaxVisible > 0)
                ? Theme.popupMaxVisible
                : 4
            if (nextPopups.length > maxVisible) {
                nextPopups.length = maxVisible
            }
            root.activePopups = nextPopups
        }

        if (!root.dnd && !isTransient && root.notificationVolume > 0) {
            root._playSound(urgency)
        }
    }

    function _playSound(urgency) {
        const file = urgency === "critical"
            ? Theme.notificationSoundCritical
            : Theme.notificationSoundNormal

        if (!file || file.length === 0) return

        if (Theme.notificationSoundPlayerCmd === "paplay") {
            Quickshell.execDetached(["paplay", file])
        } else {
            Quickshell.execDetached([Theme.notificationSoundPlayerCmd, file])
        }
    }

    function _buildGroups(list) {
        const map = {}
        const order = []

        for (let i = 0; i < list.length; i++) {
            const item = list[i]
            const key = item.appName || "System"
            if (!map[key]) {
                map[key] = { appName: key, unreadCount: 0, items: [] }
                order.push(key)
            }
            map[key].items.push(item)
            if (item.unread) map[key].unreadCount++
        }

        return order.map(key => map[key])
    }

    function dismissPopup(id) {
        root.activePopups = root.activePopups.filter(item => item.id !== id)
    }

    function dismissNotification(id) {
        const item = root.history.find(x => x.id === id) || root.activePopups.find(x => x.id === id)
        if (item && item.notif && item.notif.dismiss) {
            item.notif.dismiss()
        }
        dismissPopup(id)
        root.history = root.history.filter(item => item.id !== id)
        root.historyUpdated()
    }

    function invokeAction(id, actionId) {
        const item = root.history.find(x => x.id === id) || root.activePopups.find(x => x.id === id)
        if (item && item.notif && item.notif.invoke) {
            item.notif.invoke(actionId)
        }
        dismissPopup(id)
    }

    function markAppRead(appName) {
        root.history = root.history.map(item => {
            if (item.appName === appName) {
                return Object.assign({}, item, { unread: false })
            }
            return item
        })
        root.historyUpdated()
    }

    function clearApp(appName) {
        root.history = root.history.filter(item => item.appName !== appName)
        root.historyUpdated()
    }

    function clearAll() {
        root.history = []
        root.activePopups = []
        root.historyUpdated()
    }
}