// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick

// The handles of an item that the user makes larger or smaller: a dot at each corner and a pill at
// the middle of each side. Put it inside the item. It fills the item and draws the handles on the
// edge.
//
// `moved` gives the name of the handle and the distance since the last signal. The names are
// "topLeft", "top", "topRight", "right", "bottomRight", "bottom", "bottomLeft" and "left". The
// handles do not change the item: the app sets the new size, because the app knows the limits and
// the positions that a side stops at.
//
// The handles are for the pointer. An item that the user also changes with the keyboard does that
// itself, for example with the arrow keys.
//
//   ZoneFrame {
//       active: true
//       ResizeHandles { onMoved: (handle, dx, dy) => zone.resize(handle, dx, dy) }
//   }
Item {
    id: root

    property bool corners: true
    property bool sides: true
    property color color: Theme.accent
    // The handle below the pointer or in a drag. It is empty when there is none.
    property string current

    signal moved(string handle, real dx, real dy)

    readonly property var _handles: [
        {
            "name": "topLeft",
            "fx": 0,
            "fy": 0,
            "cursor": Qt.SizeFDiagCursor
        },
        {
            "name": "top",
            "fx": 0.5,
            "fy": 0,
            "cursor": Qt.SizeVerCursor
        },
        {
            "name": "topRight",
            "fx": 1,
            "fy": 0,
            "cursor": Qt.SizeBDiagCursor
        },
        {
            "name": "right",
            "fx": 1,
            "fy": 0.5,
            "cursor": Qt.SizeHorCursor
        },
        {
            "name": "bottomRight",
            "fx": 1,
            "fy": 1,
            "cursor": Qt.SizeFDiagCursor
        },
        {
            "name": "bottom",
            "fx": 0.5,
            "fy": 1,
            "cursor": Qt.SizeVerCursor
        },
        {
            "name": "bottomLeft",
            "fx": 0,
            "fy": 1,
            "cursor": Qt.SizeBDiagCursor
        },
        {
            "name": "left",
            "fx": 0,
            "fy": 0.5,
            "cursor": Qt.SizeHorCursor
        }
    ]

    anchors.fill: parent

    Repeater {
        model: root._handles

        Item {
            id: handle

            required property var modelData
            readonly property bool corner: modelData.fx !== 0.5 && modelData.fy !== 0.5
            readonly property bool upright: modelData.fx !== 0.5
            readonly property bool lit: drag.active || hover.hovered || root.current === modelData.name
            property point _last: Qt.point(0, 0)

            // A side handle goes away when its side is too short for it and the two corners.
            visible: corner ? root.corners : root.sides && (upright ? root.height : root.width) >= 64
            x: Math.round(modelData.fx * root.width - width / 2)
            y: Math.round(modelData.fy * root.height - height / 2)
            width: 24
            height: 24

            Rectangle {
                anchors.centerIn: parent
                width: handle.corner ? (handle.lit ? 14 : 10) : handle.upright ? (handle.lit ? 8 : 6) : (handle.lit ? 26 : 20)
                height: handle.corner ? width : handle.upright ? (handle.lit ? 26 : 20) : (handle.lit ? 8 : 6)
                radius: Math.min(width, height) / 2
                color: root.color
                border.width: Metrics.lineWidth
                border.color: Theme.desktop

                Behavior on width {
                    SnapSpring {}
                }
                Behavior on height {
                    SnapSpring {}
                }
            }

            HoverHandler {
                id: hover

                cursorShape: handle.modelData.cursor
            }

            DragHandler {
                id: drag

                target: null
                onActiveChanged: handle._last = Qt.point(0, 0)
                onActiveTranslationChanged: {
                    if (!active)
                        return;
                    const dx = activeTranslation.x - handle._last.x;
                    const dy = activeTranslation.y - handle._last.y;
                    handle._last = Qt.point(activeTranslation.x, activeTranslation.y);
                    root.moved(handle.modelData.name, dx, dy);
                }
            }
        }
    }
}
