// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick

// The dock: the apps on a surface of their own, at one edge of the screen. `edge` is "bottom",
// "top", "left" or "right". At the left and at the right edge, the apps are in a column.
// It is for a user who wants the apps away from the bar. It has the same apps and the same states
// as the row of apps in the bar, with larger icons.
//
// The dock is a shell body with a short bar, so a panel opens from an app as it opens from a chip
// of the bar: the dock and the panel are one shape. When the panel is wider than the dock, the
// dock becomes wider for the time that the panel is open, and the apps stay in its center. Put the
// panel inside as the content, and set `open` to the app that it belongs to.
//
// `hidden` moves the dock out of the screen, past its edge. The shell sets it for a dock that
// hides behind a window, and clears it when the pointer is at the edge.
//
//   Dock {
//       model: apps.list
//       open: apps.shown
//       contentWidth: windows.width
//       contentHeight: windows.implicitHeight
//       WindowList { id: windows }
//   }
Item {
    id: root

    property var model: []
    property real iconSize: 40
    property Component art: null
    property string edge: "bottom"
    // The app whose panel is open, by its position. A value below 0 opens no panel.
    property int open: -1
    property bool moreOpen: false
    property bool hidden: false
    property real contentWidth: 0
    property real contentHeight: 0
    default property alias content: body.content
    readonly property alias strip: strip

    signal activated(int index)
    signal menuRequested(int index)
    signal moreRequested

    readonly property real _pad: Metrics.space8
    readonly property bool _vertical: edge === "left" || edge === "right"
    readonly property bool _open: open >= 0 || moreOpen
    // The size of the item, of the row of apps and of the panel along the dock.
    readonly property real _room: (_vertical ? height : width) - 2 * Metrics.pad
    readonly property real _apps: (_vertical ? strip.implicitHeight : strip.implicitWidth) + 2 * _pad
    readonly property real _panel: _vertical ? contentHeight : contentWidth
    // The length of the dock with no panel, and the length that holds the panel and its two fillets.
    readonly property real _rest: Math.min(_room, _apps)
    readonly property real _wanted: _open ? Math.min(_room, Math.max(_rest, _panel + 2 * 30)) : _rest
    property real _length: _wanted
    readonly property real _thickness: (_vertical ? strip.implicitWidth : strip.implicitHeight) + 2 * _pad
    readonly property real _margin: Metrics.space10
    // The distance that takes the dock out of the screen.
    property real _away: hidden ? _thickness + 2 * _margin : 0

    implicitWidth: _vertical ? _thickness + 2 * _margin : _apps + 2 * Metrics.pad
    implicitHeight: _vertical ? _apps + 2 * Metrics.pad : _thickness + 2 * _margin

    Behavior on _length {
        FlowSpring {}
    }
    Behavior on _away {
        FlowSpring {}
    }

    ShellBody {
        id: body

        anchors.fill: parent
        edge: root.edge
        bar: root._vertical ? Qt.rect(root.edge === "right" ? root.width - root._margin - root._thickness : root._margin, (root.height - root._length) / 2, root._thickness, root._length) : Qt.rect((root.width - root._length) / 2, root.edge === "bottom" ? root.height - root._margin - root._thickness : root._margin, root._length, root._thickness)
        transform: Translate {
            x: root.edge === "left" ? -root._away : root.edge === "right" ? root._away : 0
            y: root.edge === "top" ? -root._away : root.edge === "bottom" ? root._away : 0
        }
        open: root.open >= 0 || root.moreOpen
        source: root.moreOpen ? strip.moreItem : root.open >= 0 ? strip.itemAt(root.open) : strip
        contentWidth: root.contentWidth
        contentHeight: root.contentHeight

        barContent: AppStrip {
            id: strip

            anchors.centerIn: parent
            vertical: root._vertical
            width: root._vertical ? implicitWidth : Math.min(implicitWidth, root._rest - 2 * root._pad)
            height: root._vertical ? Math.min(implicitHeight, root._rest - 2 * root._pad) : implicitHeight
            model: root.model
            iconSize: root.iconSize
            art: root.art
            spacing: Metrics.space4
            open: root.open
            moreOpen: root.moreOpen
            onActivated: index => root.activated(index)
            onMenuRequested: index => root.menuRequested(index)
            onMoreRequested: root.moreRequested()
        }
    }
}
