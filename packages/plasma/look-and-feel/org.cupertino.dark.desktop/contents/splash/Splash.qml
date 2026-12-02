/*
    SPDX-License-Identifier: GPL-3.0-or-later
*/

import QtQuick

// Kit splash: window background, kit diamond logo (11x11, rx 2.6, rotated 45deg,
// text colour) and a thin accent progress bar driven by `stage` (0..stageCount).
Rectangle {
    id: root
    color: "#222326"

    property int stage
    readonly property int stageCount: 6

    Item {
        id: logo
        anchors.centerIn: parent
        width: 16
        height: 16
        opacity: root.stage >= 1 ? 1 : 0

        Rectangle {
            anchors.centerIn: parent
            width: 11
            height: 11
            radius: 2.6
            rotation: 45
            color: "#ECEDEF"
        }

        Behavior on opacity {
            NumberAnimation { duration: 400; easing.type: Easing.OutCubic }
        }
    }

    Rectangle {
        id: track
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: logo.bottom
        anchors.topMargin: 28
        width: 120
        height: 3
        radius: 1.5
        color: "#3A3D43"
        opacity: logo.opacity

        Rectangle {
            height: parent.height
            radius: parent.radius
            color: "#3B7BF0"
            width: parent.width * Math.min(1, root.stage / root.stageCount)

            Behavior on width {
                NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
            }
        }
    }
}
