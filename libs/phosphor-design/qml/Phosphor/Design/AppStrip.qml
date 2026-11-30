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
//   AppStrip { model: apps.list; onActivated: index => apps.activate(index) }
Item {
    id: root

    property var model: []
    property real iconSize: 22
    property Component art: null
    property real spacing: Metrics.space2
    property int open: -1
    // The panel of the hidden apps is open.
    property bool moreOpen: false

    signal activated(int index)
    signal menuRequested(int index)
    signal moreRequested

    readonly property real _cell: iconSize + Math.round(iconSize * 0.64)
    readonly property real _full: model.length * _cell + Math.max(0, model.length - 1) * spacing
    // The number of apps that the row shows.
    readonly property int fit: {
        if (width >= _full - 0.5 || model.length === 0)
            return model.length;
        return Math.max(1, Math.min(model.length - 1, Math.floor((width - _cell) / (_cell + spacing))));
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

    implicitWidth: _full
    implicitHeight: iconSize + Math.round(iconSize * 0.46)

    Accessible.role: Accessible.ToolBar

    Row {
        id: row

        anchors.verticalCenter: parent.verticalCenter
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
