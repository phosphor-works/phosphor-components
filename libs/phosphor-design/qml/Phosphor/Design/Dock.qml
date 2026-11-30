// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick

// The dock: the apps on a surface of their own, at one edge of the screen. `edge` is "bottom",
// "top", "left" or "right". At the left and at the right edge, the apps are in a column.
//
// `model` is the model of AppStrip. A dock has groups with a line between them: the apps that the
// user pinned, the other apps that run, and places such as the trash.
//
// The icons near the pointer become larger, up to `magnify`, and the dock becomes longer with
// them. The name of the app below the pointer shows next to its icon. A dock shows no other text.
//
// The dock is a shell body with a short bar, so a panel opens from an app as it opens from a chip
// of the bar: the dock and the panel are one shape. When the panel is longer than the dock, the
// dock becomes longer for the time that the panel is open, and the apps stay in its center. Put
// the panel inside as the content, and set `open` to the app that it belongs to.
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
    property real magnify: 1.4
    // The position of the pointer along the dock, for a still picture. See AppStrip.
    property real pointer: -1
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
    readonly property real _apps: strip.extent + 2 * _pad
    readonly property real _panel: _vertical ? contentHeight : contentWidth
    // The length of the dock with no panel, and the length that holds the panel and its two fillets.
    readonly property real _rest: Math.min(_room, _apps)
    readonly property real _wanted: _open ? Math.min(_room, Math.max(_rest, _panel + 2 * 30)) : _rest
    // The dock follows its icons at once. It moves on a spring only for a panel.
    property real _extra: _wanted - _rest
    readonly property real _length: _rest + Math.max(0, _extra)
    readonly property real _thickness: (_vertical ? strip.implicitWidth : strip.implicitHeight) + 2 * _pad
    readonly property real _margin: Metrics.space10
    // The distance that takes the dock out of the screen.
    property real _away: hidden ? _thickness + 2 * _margin : 0
    readonly property Item _hovered: strip.hoveredIndex >= 0 && !_open ? strip.itemAt(strip.hoveredIndex) : null

    implicitWidth: _vertical ? _thickness + 2 * _margin : strip.implicitWidth + 2 * _pad + 2 * Metrics.pad
    implicitHeight: _vertical ? strip.implicitHeight + 2 * _pad + 2 * Metrics.pad : _thickness + 2 * _margin

    Behavior on _extra {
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
        open: root._open
        source: root.moreOpen ? strip.moreItem : root.open >= 0 ? strip.itemAt(root.open) : strip
        contentWidth: root.contentWidth
        contentHeight: root.contentHeight

        transform: Translate {
            x: root.edge === "left" ? -root._away : root.edge === "right" ? root._away : 0
            y: root.edge === "top" ? -root._away : root.edge === "bottom" ? root._away : 0
        }

        barContent: AppStrip {
            id: strip

            anchors.centerIn: parent
            vertical: root._vertical
            edge: root.edge
            // The row has the length of its apps at rest. Larger icons go past its ends, and the
            // dock follows them.
            width: root._vertical ? implicitWidth : Math.min(implicitWidth, root._room - 2 * root._pad)
            height: root._vertical ? Math.min(implicitHeight, root._room - 2 * root._pad) : implicitHeight
            model: root.model
            iconSize: root.iconSize
            art: root.art
            spacing: Metrics.space4
            magnify: root._open ? 1 : root.magnify
            pointer: root.pointer
            open: root.open
            moreOpen: root.moreOpen
            onActivated: index => root.activated(index)
            onMenuRequested: index => root.menuRequested(index)
            onMoreRequested: root.moreRequested()
        }
    }

    // The name of the app below the pointer, at the side of its icon that is away from the edge.
    Rectangle {
        id: label

        readonly property point at: {
            const item = root._hovered;
            if (!item)
                return Qt.point(0, 0);
            // The position changes with the size of the icons, so the binding reads it.
            const depends = [item.x, item.y, item.width, item.height, strip.extent, strip.origin, strip.x, strip.y, body.bar];
            return root.mapFromItem(item, item.width / 2, item.height / 2);
        }
        readonly property real reach: (root._hovered ? (root._vertical ? root._hovered.width : root._hovered.height) / 2 : 0) + Metrics.space8

        visible: root._hovered !== null && !root.hidden
        x: root._vertical ? (root.edge === "left" ? at.x + reach : at.x - reach - width) : Math.max(Metrics.space4, Math.min(root.width - width - Metrics.space4, at.x - width / 2))
        y: root._vertical ? at.y - height / 2 : (root.edge === "bottom" ? at.y - reach - height : at.y + reach)
        width: name.implicitWidth + 2 * Metrics.space10
        height: Metrics.controlHeight - Metrics.space4
        radius: height / 2
        color: Theme.shellSurface
        border.width: Metrics.lineWidth
        border.color: Theme.line

        Text {
            id: name

            anchors.centerIn: parent
            text: strip.hoveredIndex >= 0 ? (root.model[strip.hoveredIndex] ?? ({})).name ?? "" : ""
            color: Theme.text
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textLabel
            font.weight: Metrics.weightStrong
        }
    }
}
