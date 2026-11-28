// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Templates as T

// A row of a SettingGroup that opens to show more settings of the same item. The header has the
// name at the left. `trailing` holds a control at the right, for example the switch of the item.
// A press on the header opens and closes the row, and the chevron shows the state.
//
//   SettingGroup {
//       ExpandRow {
//           text: "Window opens"
//           trailing: Switch { checked: true }
//           SettingRow { text: "Duration"; SpinBox { value: 200; suffix: "ms" } }
//       }
//   }
Item {
    id: root

    property string text
    property bool expanded: false
    property alias trailing: trailingSlot.data
    default property alias content: body.data

    width: parent ? parent.width : implicitWidth
    implicitWidth: Metrics.pageWidth
    implicitHeight: Metrics.rowHeight + reveal.height

    // The line above each row, but not above the first row of its group.
    Rectangle {
        width: parent.width
        height: Metrics.lineWidth
        color: Theme.line
        visible: root.parent !== null && root.parent.children[0] !== root
    }

    T.AbstractButton {
        id: header

        width: parent.width
        height: Metrics.rowHeight
        onClicked: root.expanded = !root.expanded

        Accessible.role: Accessible.Button
        Accessible.name: root.text
        Accessible.description: root.expanded ? qsTr("Open") : qsTr("Closed")

        contentItem: Item {
            Icon {
                id: chevron

                anchors.verticalCenter: parent.verticalCenter
                name: "chevronRight"
                size: Metrics.iconSmall
                color: header.hovered ? Theme.text : Theme.muted
                rotation: root.expanded ? 90 : 0

                Behavior on rotation {
                    SnapSpring {}
                }
            }

            Text {
                anchors.left: chevron.right
                anchors.leftMargin: Metrics.space8
                anchors.right: parent.right
                anchors.rightMargin: trailingSlot.width + Metrics.space16
                anchors.verticalCenter: parent.verticalCenter
                text: root.text
                elide: Text.ElideRight
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textBody
                font.weight: Metrics.weightBody
            }
        }

        background: Item {
            FocusRing {
                target: header
                around: Metrics.radiusInner
                anchors.margins: 0
            }
        }
    }

    Item {
        id: trailingSlot

        anchors.right: parent.right
        y: (Metrics.rowHeight - height) / 2
        width: childrenRect.width
        height: childrenRect.height
    }

    Item {
        id: reveal

        y: Metrics.rowHeight
        width: parent.width
        height: root.expanded ? body.implicitHeight : 0
        clip: true
        visible: height > 0.5

        Behavior on height {
            FlowSpring {}
        }

        Column {
            id: body

            x: Metrics.iconSmall + Metrics.space8
            width: parent.width - x
            opacity: root.expanded ? 1 : 0

            Behavior on opacity {
                Fade {}
            }
        }
    }
}
