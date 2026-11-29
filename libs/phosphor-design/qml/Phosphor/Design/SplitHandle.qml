// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick

// The handle of a divider between two areas. The user moves it with the pointer or with the arrow
// keys. `moved` gives the distance since the last signal, and `nudged` gives one step of the
// keyboard: -1 or 1. The handle does not move itself: the app sets its position from the size of
// the two areas.
//
// `orientation` is the direction of the divider line. A vertical line moves left and right.
Item {
    id: root

    property int orientation: Qt.Vertical
    property string label

    signal moved(real delta)
    signal nudged(int direction)

    readonly property bool vertical: orientation === Qt.Vertical
    readonly property bool pressed: drag.active
    readonly property bool visualFocus: activeFocus && _keyboard
    property bool _keyboard: false
    property real _last: 0

    implicitWidth: vertical ? 12 : 32
    implicitHeight: vertical ? 32 : 12
    activeFocusOnTab: true

    Accessible.role: Accessible.Separator
    Accessible.name: label

    Keys.onPressed: event => {
        const back = vertical ? Qt.Key_Left : Qt.Key_Up;
        const forward = vertical ? Qt.Key_Right : Qt.Key_Down;
        if (event.key !== back && event.key !== forward)
            return;
        _keyboard = true;
        nudged(event.key === back ? -1 : 1);
        event.accepted = true;
    }
    onActiveFocusChanged: {
        if (activeFocus && (focusReason === Qt.TabFocusReason || focusReason === Qt.BacktabFocusReason))
            _keyboard = true;
        else if (!activeFocus)
            _keyboard = false;
    }

    Rectangle {
        anchors.fill: parent
        radius: Metrics.radiusInner
        color: drag.active ? Theme.accent : hover.hovered ? Theme.track : Theme.surface
        border.width: Metrics.lineWidth
        border.color: Theme.line

        Behavior on color {
            Tint {}
        }

        Icon {
            anchors.centerIn: parent
            name: "grip"
            size: Metrics.iconSmall
            rotation: root.vertical ? 0 : 90
            color: drag.active ? Theme.ink : Theme.muted
        }

        FocusRing {
            target: root
            around: parent.radius
        }
    }

    HoverHandler {
        id: hover

        cursorShape: root.vertical ? Qt.SplitHCursor : Qt.SplitVCursor
    }

    DragHandler {
        id: drag

        target: null
        xAxis.enabled: root.vertical
        yAxis.enabled: !root.vertical
        onActiveChanged: {
            root._last = 0;
            if (active)
                root._keyboard = false;
        }
        onTranslationChanged: {
            if (!active)
                return;
            const now = root.vertical ? translation.x : translation.y;
            root.moved(now - root._last);
            root._last = now;
        }
    }
}
