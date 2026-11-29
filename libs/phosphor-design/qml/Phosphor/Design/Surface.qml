// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick

// A surface of the shell that does not touch the bar: a panel that is not attached, a dialog. A
// surface that touches the bar is a part of ShellBody.
//
// Set `edge` to false when a surface pack draws the corners, the border and the glow of the
// surface. The surface is then a rectangle with no radius and no line, and the pack gives it its
// shape.
Rectangle {
    default property alias content: slot.data
    property real padding: Metrics.pad
    property bool edge: true

    implicitWidth: slot.childrenRect.width + 2 * padding
    implicitHeight: slot.childrenRect.height + 2 * padding
    radius: edge ? Metrics.radiusSurface : 0
    color: Theme.shellSurface
    border.width: edge ? Metrics.lineWidth : 0
    border.color: Theme.line

    Item {
        id: slot

        anchors.fill: parent
        anchors.margins: parent.padding
    }
}
