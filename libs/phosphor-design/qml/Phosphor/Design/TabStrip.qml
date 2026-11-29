// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick

// The tabs of a window in a row, with the button that adds a tab. Use it in the title bar of a
// window, or below it when the desktop draws the title bar.
//
// `model` is a list of { text, status, value, chip, chipTone }, the properties of WindowTab. The
// tabs share the width, and no tab is wider than 220 or narrower than 110. When they do not fit,
// the row scrolls, and the current tab stays in view. The user moves a tab along the row with the
// pointer, and `moved` gives the old and the new position.
//
//   TabStrip { model: session.tabs; current: session.index; onPicked: index => session.index = index }
Item {
    id: root

    property var model: []
    property int current: 0
    property bool addVisible: true

    signal picked(int index)
    signal closed(int index)
    signal moved(int from, int to)
    signal added

    readonly property real _gap: Metrics.space2
    readonly property real _room: width - (addVisible ? add.width + Metrics.space4 : 0)
    readonly property real _tab: Math.max(110, Math.min(220, model.length > 0 ? (_room - (model.length - 1) * _gap) / model.length : 220))

    function _reveal() {
        const left = current * (_tab + _gap);
        let at = view.contentX;
        if (left < at)
            at = left;
        else if (left + _tab > at + view.width)
            at = left + _tab - view.width;
        view.contentX = Math.max(0, Math.min(Math.max(0, view.contentWidth - view.width), at));
    }

    implicitWidth: 480
    implicitHeight: Metrics.controlHeight

    onCurrentChanged: _reveal()
    onWidthChanged: _reveal()
    Component.onCompleted: _reveal()

    Accessible.role: Accessible.PageTabList

    Flickable {
        id: view

        width: Math.min(root._room, contentWidth)
        height: parent.height
        contentWidth: row.width
        clip: true
        interactive: false
        onWidthChanged: root._reveal()
        onContentWidthChanged: root._reveal()

        Behavior on contentX {
            FlowSpring {}
        }

        Row {
            id: row

            height: parent.height
            spacing: root._gap

            Repeater {
                model: root.model

                WindowTab {
                    id: tab

                    required property int index
                    required property var modelData

                    width: root._tab
                    height: row.height
                    text: modelData.text ?? ""
                    status: modelData.status ?? ""
                    value: modelData.value ?? -1
                    chip: modelData.chip ?? ""
                    chipTone: modelData.chipTone ?? "neutral"
                    current: index === root.current
                    onClicked: root.picked(index)
                    onCloseRequested: root.closed(index)

                    // A drag past the middle of the next tab moves this tab one place.
                    DragHandler {
                        target: null
                        xAxis.enabled: true
                        yAxis.enabled: false
                        onTranslationChanged: {
                            const steps = Math.round(translation.x / (root._tab + root._gap));
                            const to = Math.max(0, Math.min(root.model.length - 1, tab.index + steps));
                            if (active && to !== tab.index)
                                root.moved(tab.index, to);
                        }
                    }
                }
            }
        }

        // The wheel moves the row when the tabs do not fit.
        WheelHandler {
            onWheel: event => {
                const delta = event.angleDelta.y !== 0 ? event.angleDelta.y : event.angleDelta.x;
                view.contentX = Math.max(0, Math.min(view.contentWidth - view.width, view.contentX - delta));
            }
        }
    }

    IconButton {
        id: add

        x: view.width + Metrics.space4
        anchors.verticalCenter: parent.verticalCenter
        visible: root.addVisible
        iconName: "plus"
        text: qsTr("New tab")
        onClicked: root.added()
    }
}
