// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick

// The dock: the apps on a surface of their own, at the bottom or at the top edge of the screen.
// It is for a user who wants the apps away from the bar. It has the same apps and the same states
// as the row of apps in the bar, with larger icons.
//
// The dock is a shell body with a short bar, so a panel opens from an app as it opens from a chip
// of the bar. The panel is not attached to the dock, because it can be wider than the dock. Put
// the panel inside as the content, and set `open` to the app that it belongs to.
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
    property real contentWidth: 0
    property real contentHeight: 0
    default property alias content: body.content
    readonly property alias strip: strip

    signal activated(int index)
    signal menuRequested(int index)
    signal moreRequested

    readonly property real _pad: Metrics.space8
    readonly property real _barWidth: Math.min(width - 2 * Metrics.pad, strip.implicitWidth + 2 * _pad)
    readonly property real _barHeight: strip.implicitHeight + 2 * _pad

    implicitWidth: strip.implicitWidth + 2 * _pad + 2 * Metrics.pad
    implicitHeight: _barHeight + 2 * Metrics.space10

    ShellBody {
        id: body

        anchors.fill: parent
        edge: root.edge
        fused: false
        bar: Qt.rect((root.width - root._barWidth) / 2, root.edge === "bottom" ? root.height - Metrics.space10 - root._barHeight : Metrics.space10, root._barWidth, root._barHeight)
        open: root.open >= 0 || root.moreOpen
        source: root.moreOpen ? strip.moreItem : root.open >= 0 ? strip.itemAt(root.open) : strip
        contentWidth: root.contentWidth
        contentHeight: root.contentHeight

        barContent: AppStrip {
            id: strip

            x: root._pad
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 2 * root._pad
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
