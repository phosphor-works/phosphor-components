// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick

// The apps in a row: the apps that the user pinned and the apps that run. It is a widget of the
// bar, and it is the content of the dock.
//
// `model` is a list of { name, source, iconName, running, windows, focused, attention }, the
// properties of AppButton. `open` is the app whose panel is open, by its position. `art` draws
// the icon of each app that has no icon file.
//
// When the row is narrower than its apps, it shows the apps that fit, and one button for the
// others. The row keeps its order and takes apps from its end. The app that has the focus always
// shows: it takes the last place when its own place is not in the row. `moreRequested` asks the
// owner to show the hidden apps, and `hidden` is the list of them.
//
// `vertical` puts the apps in a column, for a bar or a dock at the left or at the right edge.
//
//   AppStrip { model: apps.list; onActivated: index => apps.activate(index) }
Item {
    id: root

    property var model: []
    property real iconSize: 22
    property Component art: null
    property real spacing: Metrics.space2
    property bool vertical: false
    property int open: -1
    // The panel of the hidden apps is open.
    property bool moreOpen: false

    signal activated(int index)
    signal menuRequested(int index)
    signal moreRequested

    // The size of one app along the row, and the size of the row across.
    readonly property real _cell: vertical ? iconSize + Math.round(iconSize * 0.46) : iconSize + Math.round(iconSize * 0.64)
    readonly property real _cross: vertical ? iconSize + Math.round(iconSize * 0.64) : iconSize + Math.round(iconSize * 0.46)
    readonly property real _full: model.length * _cell + Math.max(0, model.length - 1) * spacing
    readonly property real _room: vertical ? height : width
    // The number of apps that the row shows.
    readonly property int fit: {
        if (_room >= _full - 0.5 || model.length === 0)
            return model.length;
        return Math.max(1, Math.min(model.length - 1, Math.floor((_room - _cell) / (_cell + spacing))));
    }
    // The positions in `model` of the apps that the row shows, in their order.
    readonly property var shown: {
        const list = [];
        for (let i = 0; i < fit; ++i)
            list.push(i);
        const focus = model.findIndex(app => app.focused === true);
        if (fit < model.length && focus >= fit && fit > 0)
            list[fit - 1] = focus;
        return list;
    }
    readonly property var hidden: model.filter((app, index) => !shown.includes(index))
    readonly property alias moreItem: more

    // The button of an app, for the owner that opens a panel from it.
    function itemAt(index: int): Item {
        // A binding that calls this function runs again when the row makes its buttons.
        if (buttons.count === 0)
            return null;
        const at = shown.indexOf(index);
        return at >= 0 ? buttons.itemAt(at) : more;
    }

    implicitWidth: vertical ? _cross : _full
    implicitHeight: vertical ? _full : _cross

    Accessible.role: Accessible.ToolBar

    Grid {
        id: row

        x: root.vertical ? (parent.width - width) / 2 : 0
        y: root.vertical ? 0 : (parent.height - height) / 2
        columns: root.vertical ? 1 : root.model.length + 1
        spacing: root.spacing

        Repeater {
            id: buttons

            model: root.shown

            AppButton {
                required property int modelData

                app: root.model[modelData] ?? ({})
                size: root.iconSize
                art: root.art
                text: app.name ?? ""
                source: app.source ?? ""
                iconName: app.iconName ?? ""
                running: app.running === true
                windows: app.windows ?? 1
                focused: app.focused === true
                attention: app.attention === true
                active: modelData === root.open
                onClicked: root.activated(modelData)
                onMenuRequested: root.menuRequested(modelData)
            }
        }

        // The apps that do not fit. The badge shows that one of them needs the user.
        AppButton {
            id: more

            visible: root.fit < root.model.length
            size: root.iconSize
            text: qsTr("More apps")
            iconName: "more"
            running: false
            attention: root.hidden.some(app => app.attention === true)
            active: root.moreOpen
            onClicked: root.moreRequested()
        }
    }
}
