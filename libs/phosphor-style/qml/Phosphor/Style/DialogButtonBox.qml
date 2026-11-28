// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Templates as T
import Phosphor.Design

// The buttons of a dialog, at its right edge. The button that accepts is the last one, on each
// desktop. It has the accent ground, and the button that cancels has no ground. The box sets the
// two grounds from the role of each button, for `standardButtons` and for a button that the dialog
// declares itself.
T.DialogButtonBox {
    id: control

    // Qt clears `highlighted` on each button when the box is complete. Thus a binding in a delegate
    // does not stay, and the box sets the grounds after that.
    function _mark() {
        for (let i = 0; i < count; ++i) {
            const button = itemAt(i);
            if (!button || button.highlighted === undefined)
                continue;
            const role = button.T.DialogButtonBox.buttonRole;
            button.highlighted = role === T.DialogButtonBox.AcceptRole || role === T.DialogButtonBox.YesRole || role === T.DialogButtonBox.ApplyRole;
            button.flat = role === T.DialogButtonBox.RejectRole || role === T.DialogButtonBox.NoRole;
        }
    }

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset, implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset, implicitContentHeight + topPadding + bottomPadding)
    spacing: Metrics.gap
    padding: Metrics.space20
    topPadding: Metrics.space4
    alignment: Qt.AlignRight
    buttonLayout: T.DialogButtonBox.GnomeLayout
    Component.onCompleted: Qt.callLater(_mark)
    onCountChanged: Qt.callLater(_mark)

    delegate: Button {}

    contentItem: ListView {
        implicitWidth: contentWidth
        implicitHeight: Metrics.controlHeight
        model: control.contentModel
        spacing: control.spacing
        orientation: ListView.Horizontal
        boundsBehavior: Flickable.StopAtBounds
        snapMode: ListView.SnapToItem
    }
}
