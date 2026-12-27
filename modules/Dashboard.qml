import QtQuick
import Quickshell
import Quickshell.Wayland
import "../services"
import "../config"

PanelWindow {
    visible: DashboardController.opened
    focusable: true

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    WlrLayershell.layer: WlrLayer.Overlay
    color: Theme.background

    Item {
        anchors.fill: parent

        ControlPanel {
            id: controlPanel

            anchors {
                top: parent.top
                right: parent.right
                topMargin: 10.5
                rightMargin: 10
            }
        }

        NotificationsPanel {
            id: notificationsPanel

            anchors {
                top: controlPanel.bottom
                left: controlPanel.left
                right: controlPanel.right
                bottom: parent.bottom
                topMargin: 10
                bottomMargin: 10
            }
        }
    }
}