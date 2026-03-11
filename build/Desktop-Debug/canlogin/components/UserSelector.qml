// UserSelector.qml — SDDM user pills, guaranteed to show real system users
import QtQuick 2.15

Item {
    id: root
    property string selectedUser:         ""
    property string selectedUserRealName: ""
    property int    selectedIndex:        0

    width:  parent.width
    // Height = pill height, always visible even with 0 users (shows placeholder)
    height: 52

    function pickUser(idx) {
        if (idx < 0 || idx >= sddm.users.count) return
        selectedIndex         = idx
        userListView.currentIndex = idx
        var u                 = sddm.users.get(idx)
        selectedUser          = u.name     || ""
        selectedUserRealName  = u.realName || u.name || ""
    }

    Component.onCompleted: {
        // Pick last logged-in user first, else first user
        var start = (sddm.users.lastIndex >= 0 && sddm.users.lastIndex < sddm.users.count)
                    ? sddm.users.lastIndex : 0
        if (sddm.users.count > 0) pickUser(start)
    }

    // In case model populates after onCompleted
    Timer {
        interval: 200; running: true; repeat: false
        onTriggered: {
            if (root.selectedUser === "" && sddm.users.count > 0)
                root.pickUser(0)
        }
    }

    // ── The list ──────────────────────────────────────────────────────────────
    ListView {
        id: userListView
        anchors.fill: parent
        orientation: ListView.Horizontal
        spacing: 8
        clip: true
        model: sddm.users
        currentIndex: root.selectedIndex

        // Centre pills; allow left scroll if overflow
        preferredHighlightBegin: 0
        preferredHighlightEnd: width

        // Horizontally centre pills when they fit
        leftMargin:  contentWidth < width ? (width - contentWidth) / 2 : 0
        rightMargin: leftMargin

        // No results placeholder
        Text {
            anchors.centerIn: parent
            visible: sddm.users.count === 0
            text: "No users found"
            font { family:"Segoe UI,Ubuntu,sans-serif"; pixelSize:14 }
            color: "#9CA3AF"
        }

        delegate: Item {
            id: pill
            property bool isSel: index === root.selectedIndex
            width:  nameLabel.implicitWidth + avatarCircle.width + 36
            height: 48

            // Card bg
            Rectangle {
                anchors.fill: parent
                radius: 12
                color:        pill.isSel ? "#FFFFFF"    : "#E8EEF6"
                border.color: pill.isSel ? "#3A7CEB"    : "#D1D5DB"
                border.width: pill.isSel ? 2 : 1
                Behavior on color        { ColorAnimation { duration: 160 } }
                Behavior on border.color { ColorAnimation { duration: 160 } }
            }

            Row {
                anchors.centerIn: parent
                spacing: 9

                // Avatar
                Rectangle {
                    id: avatarCircle
                    width: 28; height: 28; radius: 14
                    anchors.verticalCenter: parent.verticalCenter
                    color: pill.isSel ? "#3A7CEB" : "#94A3B8"
                    clip: true

                    Image {
                        id: avatarImg
                        anchors.fill: parent
                        source: (model.icon !== undefined && model.icon !== "") ? model.icon : ""
                        fillMode: Image.PreserveAspectCrop
                        smooth: true
                        visible: status === Image.Ready
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: avatarImg.status !== Image.Ready
                        text: {
                            var n = model.realName || model.name || "?"
                            return n.charAt(0).toUpperCase()
                        }
                        font { family:"Segoe UI,Ubuntu,sans-serif"; pixelSize:12; weight:Font.Bold }
                        color: "#FFFFFF"
                    }
                }

                // Name
                Text {
                    id: nameLabel
                    anchors.verticalCenter: parent.verticalCenter
                    text: model.realName || model.name || ("User " + (index + 1))
                    font {
                        family: "Segoe UI, Ubuntu, sans-serif"
                        pixelSize: 14
                        weight: pill.isSel ? Font.Medium : Font.Normal
                    }
                    color: pill.isSel ? "#1E40AF" : "#374151"
                    Behavior on color { ColorAnimation { duration: 160 } }
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.pickUser(index)
            }
        }
    }
}
