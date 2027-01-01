import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Every installed theme, as previews to pick from.
SettingsPage {
    id: page
    pane: "appearance"
    lists: ["themes"]

    readonly property var themes: backend.lists.themes || []
    property string modeFilter: "all"
    readonly property var darkThemes: themes.filter(t => t.mode !== "light")
    readonly property var lightThemes: themes.filter(t => t.mode === "light")
    readonly property var shownThemes: modeFilter === "light" ? lightThemes : (modeFilter === "dark" ? darkThemes : themes)
    readonly property string current: backend.values["appearance.theme"] || ""
    readonly property bool switching: backend.busy.indexOf("appearance.theme") >= 0
    readonly property bool installing: backend.busy.indexOf("theme.install") >= 0

    SettingsGroup {
        title: ""
        separated: false
        footer: page.switching ? qsTr("Applying “%1” to the desktop…").arg(page.current)
                               : qsTr("A theme sets the colors, wallpaper, and fonts of everything at once.")

        Item {
            width: parent.width
            implicitHeight: filterBar.implicitHeight + grid.implicitHeight + 36

            RowLayout {
                id: filterBar
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: ui.s(12)
                spacing: ui.s(6)
                OmaButton {
                    text: qsTr("All (%1)").arg(page.themes.length)
                    bordered: page.modeFilter === "all"
                    onClicked: page.modeFilter = "all"
                }
                OmaButton {
                    text: qsTr("Dark (%1)").arg(page.darkThemes.length)
                    bordered: page.modeFilter === "dark"
                    onClicked: page.modeFilter = "dark"
                }
                OmaButton {
                    text: qsTr("Light (%1)").arg(page.lightThemes.length)
                    bordered: page.modeFilter === "light"
                    onClicked: page.modeFilter = "light"
                }
                Item { Layout.fillWidth: true }
            }

            GridLayout {
                id: grid
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: filterBar.bottom
                anchors.topMargin: ui.s(10)
                anchors.leftMargin: ui.s(12)
                anchors.rightMargin: ui.s(12)
                columns: Math.max(2, Math.floor(width / 150))
                columnSpacing: 10
                rowSpacing: 12

                Repeater {
                    model: page.shownThemes
                    delegate: ColumnLayout {
                        id: tile
                        required property var modelData
                        readonly property bool selected: modelData.name === page.current
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        spacing: ui.s(6)

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: width * 0.6
                            radius: theme.radius
                            color: ui.bg
                            border.width: tile.selected ? 3 : (themeHover.hovered || tile.activeFocus ? 2 : 1)
                            border.color: tile.selected ? ui.accent : themeHover.hovered || tile.activeFocus ? ui.muted : ui.normalBorder
                            clip: true

                            Image {
                                anchors.fill: parent
                                anchors.margins: parent.border.width
                                source: tile.modelData.preview
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                sourceSize.width: 320
                                smooth: true
                            }
                            Spinner {
                                anchors.centerIn: parent
                                running: tile.selected && page.switching
                                visible: running
                            }
                            Row {
                                anchors.left: parent.left
                                anchors.bottom: parent.bottom
                                anchors.margins: ui.s(6)
                                spacing: ui.s(3)
                                visible: !!(tile.modelData.background || tile.modelData.accent)
                                Repeater {
                                    model: [tile.modelData.background, tile.modelData.foreground, tile.modelData.accent, tile.modelData.color1].filter(c => !!c)
                                    delegate: Rectangle {
                                        required property string modelData
                                        width: ui.s(8)
                                        height: ui.s(8)
                                        radius: width / 2
                                        color: modelData
                                        border.width: 1
                                        border.color: Qt.rgba(0, 0, 0, 0.35)
                                    }
                                }
                            }
                            HoverHandler { id: themeHover; cursorShape: Qt.PointingHandCursor }
                            TapHandler { onTapped: backend.set("appearance.theme", tile.modelData.name) }
                        }
                        Text {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: tile.modelData.name
                            color: tile.selected ? ui.fg : ui.muted
                            font.pixelSize: ui.small
                            font.weight: tile.selected ? Font.DemiBold : Font.Normal
                            elide: Text.ElideRight
                            textFormat: Text.PlainText
                        }
                        activeFocusOnTab: true
                        Keys.onReturnPressed: backend.set("appearance.theme", modelData.name)
                        Keys.onSpacePressed: backend.set("appearance.theme", modelData.name)
                        Accessible.role: Accessible.RadioButton
                        Accessible.name: modelData.name
                    }
                }
            }
        }
    }


    SettingsGroup {
        title: qsTr("Add a Theme")
        footer: qsTr("Find themes at github.com/Deoxizn/hexciri/themes. Paste the theme's git address; it is downloaded and applied.")
        SettingRow {
            id: themeUrlRow
            label: qsTr("From a git URL")
            busy: page.installing
            OmaField {
                id: themeUrl
                width: Math.max(ui.s(120), Math.min(Math.round(280 * ui.scale), themeUrlRow.controlRoom - installTheme.width - ui.s(8)))
                placeholderText: "https://github.com/…"
                onAccepted: installTheme.clicked()
            }
            OmaButton {
                id: installTheme
                text: qsTr("Install")
                enabled: themeUrl.text.trim().length > 0 && !page.installing
                onClicked: backend.act("theme.install", [themeUrl.text.trim()], ["themes"], "appearance")
            }
        }
    }

    SettingsGroup {
        visible: page.themes.some(t => t.custom)
        title: qsTr("Themes You Added")
        Repeater {
            model: page.themes.filter(t => t.custom)
            delegate: SettingRow {
                required property var modelData
                label: modelData.name
                sublabel: modelData.stock ? qsTr("Your changes to a built-in theme") : qsTr("Installed by you")
                OmaButton {
                    text: modelData.stock ? qsTr("Remove Changes") : qsTr("Remove")
                    enabled: !modelData.current
                    tooltip: modelData.current ? qsTr("Switch to another theme first") : ""
                    onClicked: { removeTheme.target = modelData; removeTheme.open() }
                }
            }
        }
    }

    Connections {
        target: backend
        function onActionFinished(action, error) { if (action === "theme.install" && error.length === 0) themeUrl.text = "" }
    }

    OmaDialog {
        id: removeTheme
        property var target: ({ name: "", slug: "", stock: false })
        title: qsTr("Remove “%1”?").arg(target.name)
        acceptText: qsTr("Remove")
        onAccepted: backend.act("theme.remove", [target.slug], ["themes"])
        Text {
            Layout.fillWidth: true
            text: removeTheme.target.stock ? qsTr("The built-in theme stays; only your changes to it are deleted.")
                                          : qsTr("Its folder in ~/.config/hexciri/themes is deleted.")
            horizontalAlignment: Text.AlignLeft
            color: ui.muted
            font.family: ui.font
            font.pixelSize: ui.small
            wrapMode: Text.Wrap
            textFormat: Text.PlainText
        }
    }
}
