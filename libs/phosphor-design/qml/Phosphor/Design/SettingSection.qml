// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick

// A part of a page that has a name: a heading, then its groups. The heading has the same left edge
// as the cards. `trailing` holds a control at the right of the heading, for example the switch
// that turns the section on. Set `active` to false and the groups show that they have no effect.
//
//   SettingSection {
//       text: "Gaps"
//       SettingGroup {
//           SettingRow { text: "Between windows"; SpinBox { value: 8; suffix: "px" } }
//       }
//   }
Column {
    id: root

    property string text
    property bool active: true
    property alias trailing: trailingSlot.data
    default property alias groups: body.data

    width: parent ? parent.width : implicitWidth
    spacing: Metrics.space8

    Accessible.role: Accessible.Grouping
    Accessible.name: text

    Item {
        width: parent.width
        implicitWidth: heading.implicitWidth + trailingSlot.width + Metrics.space16 + Metrics.padCard
        implicitHeight: Math.max(Metrics.lineHeading, trailingSlot.height)

        Text {
            id: heading

            anchors.left: parent.left
            anchors.right: trailingSlot.left
            anchors.rightMargin: Metrics.space16
            anchors.verticalCenter: parent.verticalCenter
            text: root.text
            elide: Text.ElideRight
            color: Theme.text
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textHeading
            font.weight: Metrics.weightStrong

            Accessible.role: Accessible.Heading
            Accessible.name: text
        }

        Item {
            id: trailingSlot

            // The control has the same right edge as the controls of the cards below it.
            anchors.right: parent.right
            anchors.rightMargin: Metrics.padCard
            anchors.verticalCenter: parent.verticalCenter
            width: childrenRect.width
            height: childrenRect.height
        }
    }

    Column {
        id: body

        width: parent.width
        spacing: Metrics.gapLoose
        enabled: root.active
        opacity: root.active ? 1 : Theme.disabled

        Behavior on opacity {
            Fade {}
        }
    }
}
