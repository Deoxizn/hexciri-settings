// Ported from thegoodkhiid/omarchy-settings (4ea9793), MIT License,
// Copyright (c) 2026 TumiAndrew.

import QtQuick
import QtQuick.Layouts

// Circular user profile avatar: renders ~/.face via AvatarImageProvider when
// available, or an accent-filled monogram using initials otherwise.
Item {
    id: avatar
    property string displayName: ""
    property url avatarUrl: ""
    property bool hasAvatar: false
    property int diameter: 36

    Layout.preferredWidth: diameter
    Layout.preferredHeight: diameter
    implicitWidth: diameter
    implicitHeight: diameter

    readonly property string initials: {
        const clean = String(displayName || "").trim()
        if (!clean) return "H"
        const parts = clean.split(/\s+/).filter(p => p.length > 0)
        if (parts.length >= 2)
            return (parts[0].charAt(0) + parts[parts.length - 1].charAt(0)).toUpperCase()
        return clean.charAt(0).toUpperCase()
    }

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: ui.accent
        border.width: 1
        border.color: ui.normalBorder

        Text {
            anchors.centerIn: parent
            visible: !(avatar.hasAvatar && img.status === Image.Ready)
            text: avatar.initials
            font.family: ui.font
            font.pixelSize: Math.max(12, Math.round(avatar.diameter * 0.42))
            font.weight: Font.Bold
            color: ui.bg
            textFormat: Text.PlainText
        }

        Image {
            id: img
            anchors.fill: parent
            visible: avatar.hasAvatar && status === Image.Ready
            source: avatar.hasAvatar ? avatar.avatarUrl : ""
            sourceSize.width: avatar.diameter * 2
            sourceSize.height: avatar.diameter * 2
            asynchronous: true
            smooth: true
            cache: false
        }
    }
}
