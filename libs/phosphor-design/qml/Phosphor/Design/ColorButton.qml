// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Templates as T

// A color that the user can change. The button shows the color and its value. A press asks the app
// for its color picker. `text` is the name for a screen reader.
T.Button {
    id: control

    property color color: Theme.accent
    property bool showValue: true
    // The color comes from the color scheme and not from the user. The button then shows the word
    // and not the value.
    property bool automatic: false

    readonly property string _value: color.a < 1 ? color.toString().toUpperCase() : ("#" + color.toString().slice(-6).toUpperCase())

    implicitWidth: implicitContentWidth + leftPadding + rightPadding
    implicitHeight: Metrics.controlHeight
    leftPadding: Metrics.space6
    rightPadding: showValue ? Metrics.padControl : Metrics.space6
    scale: down ? Metrics.pressScale : 1

    Accessible.name: text
    Accessible.description: automatic ? qsTr("Automatic") : _value

    Behavior on scale {
        SnapSpring {
            epsilon: 0.002
        }
    }

    contentItem: Row {
        spacing: Metrics.space8

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 18
            height: 18
            radius: 9
            color: control.color
            border.width: Metrics.lineWidth
            border.color: Theme.line
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: control.showValue
            text: control.automatic ? qsTr("Automatic") : control._value
            color: control.enabled && !control.automatic ? Theme.text : Theme.muted
            font.family: control.automatic ? Metrics.fontUi : Metrics.fontMono
            font.pixelSize: Metrics.textLabel
            font.weight: Metrics.weightBody
        }
    }

    background: Rectangle {
        radius: Metrics.radiusControl - 1
        opacity: control.enabled ? 1 : Theme.disabled
        color: control.hovered ? Theme.track : Theme.field

        Behavior on color {
            Tint {}
        }

        FocusRing {
            target: control
            around: parent.radius
        }
    }
}
