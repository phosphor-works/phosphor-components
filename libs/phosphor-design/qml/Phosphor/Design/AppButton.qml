// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Templates as T

// One app in the bar or in the dock: the app that the user pinned, or an app that runs. A press
// starts the app or goes to its window.
//
// `source` is the icon of the app. The icon has its own colors, and the button does not tint it
// and does not make it dim. An app with no icon shows `iconName`, a line icon of the set. `art`
// is for an icon that is a drawing and not a file: the component fills the place of the icon, and
// it reads the app from `parent.app`.
//
// Shape and position show the state, and no text does. An app that runs has a dot below its
// icon, and the dot is wide when the app has more than one window. The app that has the focus has
// the pill of the current item behind its icon. An app that needs the user has the badge.
// `active` is the app whose panel is open.
//
//   AppButton { text: "Files"; source: icons.url("files"); running: true; onClicked: apps.activate(0) }
T.AbstractButton {
    id: root

    property url source
    property string iconName
    property Component art: null
    // The data of the app, for `art`.
    property var app: null
    property real size: 22
    property bool running: false
    property int windows: 1
    property bool focused: false
    property bool attention: false
    property bool active: false

    // The menu of the app: a press of the right button, or a long press.
    signal menuRequested

    readonly property bool _hasImage: source.toString() !== "" && art === null
    // Each icon is at the same height, with the place of the dot below it. An app that does not
    // run keeps that place empty, so the icons of a row are in one line.
    readonly property real _lift: Math.round(size * 0.1)

    implicitWidth: size + Math.round(size * 0.64)
    implicitHeight: size + Math.round(size * 0.46)
    hoverEnabled: true
    onPressAndHold: menuRequested()

    Accessible.role: Accessible.Button
    Accessible.name: text
    Accessible.description: focused ? qsTr("Has the focus") : running ? qsTr("Runs") : ""

    background: Rectangle {
        radius: Math.min(height / 2, Metrics.radiusControl + root.size * 0.2)
        color: root.focused || root.active ? Theme.selected : root.hovered ? Theme.hover : "transparent"

        Behavior on color {
            Tint {}
        }

        FocusRing {
            target: root
            around: parent.radius
        }
    }

    contentItem: Item {
        scale: root.down ? Metrics.pressScale : 1

        Behavior on scale {
            SnapSpring {
                epsilon: 0.002
            }
        }

        Image {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -root._lift
            visible: root._hasImage
            width: root.size
            height: root.size
            source: root.source
            sourceSize.width: Math.ceil(root.size * 2)
            sourceSize.height: Math.ceil(root.size * 2)
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            smooth: true
            mipmap: true
        }

        Icon {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -root._lift
            visible: !root._hasImage && root.art === null && root.iconName !== ""
            name: root.iconName
            size: Math.round(root.size * 0.82)
            color: root.focused || root.active ? Theme.accent : root.running ? Theme.text : Theme.muted
        }

        Loader {
            readonly property var app: root.app

            anchors.centerIn: parent
            anchors.verticalCenterOffset: -root._lift
            width: root.size
            height: root.size
            active: root.art !== null
            sourceComponent: root.art
        }

        // The dot of an app that runs. An app with more than one window has a wide dot.
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Math.max(1, Math.round(root.size * 0.06))
            visible: root.running
            width: Math.round(root.size * (root.windows > 1 ? 0.46 : 0.18))
            height: Math.max(3, Math.round(root.size * 0.12))
            radius: height / 2
            color: root.focused ? Theme.accent : Theme.muted

            Behavior on width {
                FlowSpring {}
            }
        }

        Badge {
            anchors.right: parent.right
            anchors.rightMargin: Math.round(root.size * 0.1)
            y: Math.round(root.size * 0.1)
            visible: root.attention
        }
    }

    TapHandler {
        acceptedButtons: Qt.RightButton
        onTapped: root.menuRequested()
    }
}
