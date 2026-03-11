// UserSelector.qml — null-safe for test mode
import QtQuick 2.15

Item {
    id: root
    property string selectedUser:         ""
    property string selectedUserRealName: ""
    property int    selectedIndex:        -1

    width:  parent.width
    height: 52

    // ── Güvenli erişim yardımcıları ───────────────────────────────────────
    function userCount() {
        try { return sddm.users.count } catch(e) { return 0 }
    }

    function getUser(idx) {
        try { return sddm.users.get(idx) } catch(e) { return null }
    }

    function lastUser() {
        try { return sddm.lastUser || "" } catch(e) { return "" }
    }

    function pickUser(idx) {
        if (idx < 0 || idx >= userCount()) return
        var u = getUser(idx)
        if (!u) return
        selectedIndex        = idx
        selectedUser         = u.name     || ""
        selectedUserRealName = u.realName || u.name || ""
        userListView.currentIndex = idx
    }

    function tryInitialPick() {
        var count = userCount()
        if (count === 0) return
        var last = lastUser()
        if (last !== "") {
            for (var i = 0; i < count; i++) {
                var u = getUser(i)
                if (u && u.name === last) { pickUser(i); return }
            }
        }
        pickUser(0)
    }

    Component.onCompleted: tryInitialPick()

    // Model geç yüklenirse yakala
    Connections {
        target: sddm.users
        function onCountChanged() {
            if (root.selectedIndex < 0 && userCount() > 0)
                root.tryInitialPick()
        }
    }

    // Placeholder — ListView dışında
    Text {
        anchors.centerIn: parent
        visible: userCount() === 0
        text: "No users found"
        font { family: "Segoe UI, Ubuntu, sans-serif"; pixelSize: 14 }
        color: "#9CA3AF"
    }

    ListView {
        id: userListView
        anchors.fill:  parent
        orientation:   ListView.Horizontal
        spacing:       8
        clip:          true
        model:         sddm.users
        currentIndex:  root.selectedIndex
        visible:       userCount() > 0

        property real sidePad: 0
        onWidthChanged:        recalcPad()
        onContentWidthChanged: recalcPad()
        function recalcPad() {
            sidePad = (contentWidth < width) ? (width - contentWidth) / 2 : 4
        }
        leftMargin:  sidePad
        rightMargin: sidePad

        delegate: Item {
            id: pill
            property bool isSel: index === root.selectedIndex
            width:  nameLabel.implicitWidth + avatarCircle.width + 36
            height: 48

            Rectangle {
                anchors.fill: parent; radius: 12
                color:        pill.isSel ? "#FFFFFF" : "#E8EEF6"
                border.color: pill.isSel ? "#3A7CEB" : "#D1D5DB"
                border.width: pill.isSel ? 2 : 1
                Behavior on color        { ColorAnimation { duration: 160 } }
                Behavior on border.color { ColorAnimation { duration: 160 } }
            }

            Row {
                anchors.centerIn: parent
                spacing: 9

                Rectangle {
                    id: avatarCircle
                    width: 28; height: 28; radius: 14
                    anchors.verticalCenter: parent.verticalCenter
                    color: pill.isSel ? "#3A7CEB" : "#94A3B8"
                    clip:  true

                    Image {
                        id: avatarImg
                        anchors.fill: parent
                        source:   (model.icon !== undefined && model.icon !== "") ? model.icon : ""
                        fillMode: Image.PreserveAspectCrop
                        smooth:   true
                        visible:  status === Image.Ready
                    }
                    Text {
                        anchors.centerIn: parent
                        visible: avatarImg.status !== Image.Ready
                        text: {
                            var n = model.realName || model.name || "?"
                            return n.charAt(0).toUpperCase()
                        }
                        font { family: "Segoe UI, Ubuntu, sans-serif"; pixelSize: 12; weight: Font.Bold }
                        color: "#FFFFFF"
                    }
                }

                Text {
                    id: nameLabel
                    anchors.verticalCenter: parent.verticalCenter
                    text: model.realName || model.name || ("User " + (index + 1))
                    font {
                        family:    "Segoe UI, Ubuntu, sans-serif"
                        pixelSize: 14
                        weight:    pill.isSel ? Font.Medium : Font.Normal
                    }
                    color: pill.isSel ? "#1E40AF" : "#374151"
                    Behavior on color { ColorAnimation { duration: 160 } }
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape:  Qt.PointingHandCursor
                onClicked:    root.pickUser(index)
            }
        }
    }
}
