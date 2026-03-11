// main.qml — can-lock v8
import QtQuick 2.15
import QtQuick.Layouts 1.15
import QtQuick.Controls 2.15
import SddmComponents 2.0
import QtMultimedia 6.0
import "components"

Item {
    id: root
    width: 1920; height: 1080
    property bool loginFailed: false
    property int  sessionIdx: 0

    TextConstants { id: tc }

    Component.onCompleted: {
        sessionIdx = (sessionModel.lastIndex >= 0) ? sessionModel.lastIndex : 0
        pwField.forceActiveFocus()
    }

    function doLogin() {
        if (userSel.selectedUser === "") return
        sddm.login(userSel.selectedUser, pwField.text, root.sessionIdx)
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.loginFailed  = true
            errBanner.visible = true
            errIn.restart()
            pwField.text = ""
            pwField.forceActiveFocus()
            shakeCard.restart()
        }
        function onLoginSucceeded() { exitFade.restart() }
    }

    // ══════════════════════════════════════════════════════════════════════════
    // LEFT PANEL
    // ══════════════════════════════════════════════════════════════════════════
    Item {
        id: leftPanel
        x: 0; y: 0
        width: root.width * 0.46
        height: root.height
        clip: true

        // 1. Koyu base
        Rectangle { anchors.fill: parent; color: "#0A1628" }

        // 2. Video player
        MediaPlayer {
            id: bgVideo
            source: Qt.resolvedUrl("background.mp4")
            loops: MediaPlayer.Infinite
            audioOutput: AudioOutput { volume: 0 }
            videoOutput: bgVideoOut
            Component.onCompleted: bgVideo.play()
            onErrorOccurred: function(error, errorString) {
                console.log("Video error:", error, errorString)
            }
        }

        // 3. Video output — fade-in
        VideoOutput {
            id: bgVideoOut
            anchors.fill: parent
            fillMode: VideoOutput.PreserveAspectCrop
            opacity: 0

            NumberAnimation on opacity {
                id: videoFadeIn
                from: 0; to: 0.55
                duration: 1800
                easing.type: Easing.OutCubic
                running: false
            }

            Connections {
                target: bgVideo
                function onPlaybackStateChanged() {
                    if (bgVideo.playbackState === MediaPlayer.PlayingState)
                        videoFadeIn.running = true
                }
            }
        }

        // 4. Koyu gradient overlay
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop { position: 0.0; color: "#CC030B1E" }
                GradientStop { position: 0.5; color: "#CC05102A" }
                GradientStop { position: 1.0; color: "#EE020810" }
            }
        }

        // 5. Glow blob A — electric blue
        Item {
            id: blobA; width: 460; height: 460
            SequentialAnimation on x { loops: Animation.Infinite; running: true
                NumberAnimation { to: leftPanel.width*0.04; duration: 10000; easing.type: Easing.InOutSine }
                NumberAnimation { to: leftPanel.width*0.30; duration: 10000; easing.type: Easing.InOutSine } }
            SequentialAnimation on y { loops: Animation.Infinite; running: true
                NumberAnimation { to: leftPanel.height*0.05; duration: 12000; easing.type: Easing.InOutSine }
                NumberAnimation { to: leftPanel.height*0.28; duration: 12000; easing.type: Easing.InOutSine } }
            Rectangle { anchors.centerIn: parent; width:460; height:460; radius:230; color:"#253A7CEB" }
            Rectangle { anchors.centerIn: parent; width:320; height:320; radius:160; color:"#353A7CEB" }
            Rectangle { anchors.centerIn: parent; width:180; height:180; radius: 90; color:"#454A8CFF" }
            Rectangle { anchors.centerIn: parent; width: 80; height: 80;  radius: 40; color:"#555AACFF" }
        }

        // 6. Glow blob B — indigo
        Item {
            id: blobB; width: 520; height: 520
            x: leftPanel.width*0.2; y: leftPanel.height*0.35
            SequentialAnimation on x { loops: Animation.Infinite; running: true
                NumberAnimation { to: leftPanel.width*0.15; duration: 13000; easing.type: Easing.InOutSine }
                NumberAnimation { to: leftPanel.width*0.48; duration: 13000; easing.type: Easing.InOutSine } }
            SequentialAnimation on y { loops: Animation.Infinite; running: true
                NumberAnimation { to: leftPanel.height*0.38; duration: 11000; easing.type: Easing.InOutSine }
                NumberAnimation { to: leftPanel.height*0.62; duration: 11000; easing.type: Easing.InOutSine } }
            Rectangle { anchors.centerIn: parent; width:520; height:520; radius:260; color:"#204F46F3" }
            Rectangle { anchors.centerIn: parent; width:360; height:360; radius:180; color:"#305040E8" }
            Rectangle { anchors.centerIn: parent; width:210; height:210; radius:105; color:"#406040E0" }
            Rectangle { anchors.centerIn: parent; width: 90; height: 90;  radius: 45; color:"#506850FF" }
        }

        // 7. Glow blob C — cyan
        Item {
            id: blobC; width: 400; height: 400
            x: leftPanel.width*0.0; y: leftPanel.height*0.60
            SequentialAnimation on x { loops: Animation.Infinite; running: true
                NumberAnimation { to: leftPanel.width*0.00; duration:  9000; easing.type: Easing.InOutSine }
                NumberAnimation { to: leftPanel.width*0.32; duration:  9000; easing.type: Easing.InOutSine } }
            SequentialAnimation on y { loops: Animation.Infinite; running: true
                NumberAnimation { to: leftPanel.height*0.57; duration: 13000; easing.type: Easing.InOutSine }
                NumberAnimation { to: leftPanel.height*0.76; duration: 13000; easing.type: Easing.InOutSine } }
            Rectangle { anchors.centerIn: parent; width:400; height:400; radius:200; color:"#2522D3EE" }
            Rectangle { anchors.centerIn: parent; width:270; height:270; radius:135; color:"#351060CC" }
            Rectangle { anchors.centerIn: parent; width:140; height:140; radius: 70; color:"#4518A0DD" }
        }

        // 8. Right-edge fade to white
        Rectangle {
            anchors { top: parent.top; bottom: parent.bottom; right: parent.right }
            width: 90
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "#00000000" }
                GradientStop { position: 1.0; color: "#FFF5F6FA" }
            }
        }

        // 9. Tagline + clock — bottom-left
        Column {
            anchors {
                left:   parent.left;   leftMargin:   68
                bottom: parent.bottom; bottomMargin: 88
                right:  parent.right;  rightMargin:  96
            }
            spacing: 28

            // ✅ BUG FIX: İç Column'da yanlış anchors ve boş spacing kaldırıldı
            Column {
                spacing: 10
                Text {
                    text: "WELCOME BACK"
                    font { family: "Segoe UI,Ubuntu,sans-serif"; pixelSize: 12; letterSpacing: 3.5 }
                    color: "#88BBDDFF"
                }
                Text {
                    text: "Sign in to\nyour account"
                    font { family: "Segoe UI Light,Ubuntu Light,sans-serif"
                           pixelSize: 52; weight: Font.Light; letterSpacing: -1.5 }
                    color: "#FFFFFF"
                    lineHeightMode: Text.FixedHeight; lineHeight: 60
                }
            }

            Clock { width: parent.width }
        }
    }

    // ══════════════════════════════════════════════════════════════════════════
    // RIGHT PANEL
    // ══════════════════════════════════════════════════════════════════════════
    Rectangle {
        id: rightPanel
        anchors { left: leftPanel.right; right: root.right; top: root.top; bottom: root.bottom }
        color: "#F5F6FA"

        // Top accent stripe
        Rectangle {
            anchors { top: parent.top; left: parent.left; right: parent.right }
            height: 3
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "#3A7CEB" }
                GradientStop { position: 1.0; color: "#4F46F3" }
            }
        }

        // ✅ BUG FIX: Shake için wrapper — anchors.centerIn ve x animation çakışmasını önler
        Item {
            id: cardWrapper
            anchors.centerIn: parent
            width:  Math.min(rightPanel.width * 0.70, 430)
            height: loginCard.height

            Item {
                id: loginCard
                anchors.horizontalCenter: parent.horizontalCenter
                width:  parent.width
                height: formCol.implicitHeight

                Column {
                    id: formCol
                    width: parent.width
                    spacing: 0

                    Text {
                        width: parent.width
                        text: "Get Started Now"
                        font { family: "Segoe UI,Ubuntu,sans-serif"; pixelSize: 32; weight: Font.DemiBold }
                        color: "#0D1B2A"
                    }
                    Item { width: 1; height: 8 }

                    Text {
                        width: parent.width
                        text: "Please sign in to your account to continue."
                        font { family: "Segoe UI,Ubuntu,sans-serif"; pixelSize: 14 }
                        color: "#6B7280"
                    }
                    Item { width: 1; height: 34 }

                    Text {
                        width: parent.width
                        text: "Account"
                        font { family: "Segoe UI,Ubuntu,sans-serif"; pixelSize: 13; weight: Font.Medium }
                        color: "#374151"
                    }
                    Item { width: 1; height: 10 }

                    UserSelector {
                        id: userSel
                        width: parent.width
                        height: 52
                    }
                    Item { width: 1; height: 26 }

                    Text {
                        width: parent.width
                        text: "Password"
                        font { family: "Segoe UI,Ubuntu,sans-serif"; pixelSize: 13; weight: Font.Medium }
                        color: "#374151"
                    }
                    Item { width: 1; height: 8 }

                    Item {
                        width: parent.width; height: 50
                        Rectangle {
                            anchors.fill: parent; radius: 10; color: "#FFFFFF"
                            border.color: root.loginFailed    ? "#EF4444"
                                        : pwField.activeFocus ? "#3A7CEB"
                                        : "#D1D5DB"
                            border.width: pwField.activeFocus ? 2 : 1
                            Behavior on border.color { ColorAnimation { duration: 180 } }
                        }
                        TextField {
                            id: pwField
                            anchors { fill: parent; leftMargin: 16; rightMargin: 48 }
                            echoMode: eyeBtn.showPass ? TextInput.Normal : TextInput.Password
                            placeholderText: "Enter your password"
                            font { family: "Segoe UI,Ubuntu,sans-serif"; pixelSize: 14 }
                            color: "#0D1B2A"; placeholderTextColor: "#9CA3AF"
                            background: Item {}
                            selectionColor: "#3A7CEB"; selectedTextColor: "#FFFFFF"
                            Keys.onReturnPressed: root.doLogin()
                            Keys.onEnterPressed:  root.doLogin()
                            onTextChanged: {
                                if (root.loginFailed) { root.loginFailed = false; errBanner.visible = false }
                            }
                        }
                        Item {
                            id: eyeBtn
                            property bool showPass: false
                            anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
                            width: 40; height: 40
                            Text { anchors.centerIn: parent; text: eyeBtn.showPass ? "🙈" : "👁"; font.pixelSize: 16; opacity: 0.40 }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: eyeBtn.showPass = !eyeBtn.showPass }
                        }
                    }
                    Item { width: 1; height: 8 }

                    Item {
                        id: errBanner
                        visible: false
                        width: parent.width; height: 38
                        Rectangle {
                            anchors.fill: parent; radius: 8
                            color: "#FEF2F2"; border.color: "#FECACA"; border.width: 1
                        }
                        Text {
                            anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
                            text: "⚠  Incorrect password. Please try again."
                            font { family: "Segoe UI,Ubuntu,sans-serif"; pixelSize: 12 }
                            color: "#DC2626"
                        }
                        NumberAnimation { id: errIn; target: errBanner; property: "opacity"; from: 0; to: 1; duration: 260 }
                    }

                    Item {
                        width: 1
                        height: errBanner.visible ? 6 : 18
                        Behavior on height { NumberAnimation { duration: 200 } }
                    }

                    Item {
                        width: parent.width; height: 50
                        Rectangle { anchors { fill: parent; margins: -5; topMargin: 3 } radius: 17; color: "#1A3A7CEB" }
                        Rectangle { anchors { fill: parent; margins: -2; topMargin: 1 } radius: 13; color: "#223A7CEB" }
                        Rectangle {
                            anchors.fill: parent; radius: 12
                            color: signMa.pressed       ? "#2563EB"
                                 : signMa.containsMouse ? "#4A8AFF"
                                 : "#3A7CEB"
                            Behavior on color { ColorAnimation { duration: 130 } }
                            Rectangle {
                                anchors { top: parent.top; left: parent.left; right: parent.right }
                                height: parent.height * 0.45; radius: parent.radius; color: "#18FFFFFF"
                            }
                        }
                        Text {
                            anchors.centerIn: parent
                            text: "Log in"
                            font { family: "Segoe UI,Ubuntu,sans-serif"; pixelSize: 16; weight: Font.Medium }
                            color: "#FFFFFF"
                        }
                        scale: signMa.pressed ? 0.97 : 1.0
                        Behavior on scale { NumberAnimation { duration: 90 } }
                        MouseArea {
                            id: signMa; anchors.fill: parent
                            hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: root.doLogin()
                        }
                    }
                    Item { width: 1; height: 28 }

                    Rectangle { width: parent.width; height: 1; color: "#E5E7EB" }
                    Item { width: 1; height: 16 }

                    Text {
                        width: parent.width
                        text: "Desktop Session"
                        font { family: "Segoe UI,Ubuntu,sans-serif"; pixelSize: 12; weight: Font.Medium }
                        color: "#6B7280"
                    }
                    Item { width: 1; height: 10 }

                    Flow {
                        width: parent.width
                        spacing: 8
                        Repeater {
                            model: sessionModel
                            delegate: Item {
                                property bool isSel: index === root.sessionIdx
                                width: sLbl.implicitWidth + 28; height: 38
                                Rectangle {
                                    anchors.fill: parent; radius: 10
                                    color:        isSel ? "#EFF6FF" : "#FFFFFF"
                                    border.color: isSel ? "#3A7CEB" : "#E5E7EB"
                                    border.width: isSel ? 2 : 1
                                    Behavior on color        { ColorAnimation { duration: 140 } }
                                    Behavior on border.color { ColorAnimation { duration: 140 } }
                                }
                                Text {
                                    id: sLbl; anchors.centerIn: parent
                                    text: model.name || ("Session " + (index + 1))
                                    font { family: "Segoe UI,Ubuntu,sans-serif"; pixelSize: 13; weight: isSel ? Font.Medium : Font.Normal }
                                    color: isSel ? "#3A7CEB" : "#374151"
                                    Behavior on color { ColorAnimation { duration: 140 } }
                                }
                                MouseArea {
                                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                    onClicked: root.sessionIdx = index
                                }
                            }
                        }
                    }
                    Item { width: 1; height: 24 }

                    // Divider
                    Rectangle { width: parent.width; height: 1; color: "#E5E7EB" }
                    Item { width: 1; height: 16 }

                    // Power buttons
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 12

                        // Reboot
                        Item {
                            width: 110; height: 38

                            Rectangle {
                                anchors.fill: parent; radius: 10
                                color: rbMa2.pressed       ? "#DBEAFE"
                                     : rbMa2.containsMouse ? "#EFF6FF"
                                     : "#FFFFFF"
                                border.color: rbMa2.containsMouse ? "#3A7CEB" : "#E5E7EB"
                                border.width: 1
                                Behavior on color        { ColorAnimation { duration: 130 } }
                                Behavior on border.color { ColorAnimation { duration: 130 } }
                            }
                            Row {
                                anchors.centerIn: parent; spacing: 6
                                Text { text: "↺"; font.pixelSize: 15; color: "#3A7CEB"; anchors.verticalCenter: parent.verticalCenter }
                                Text {
                                    text: "Reboot"
                                    font { family: "Segoe UI,Ubuntu,sans-serif"; pixelSize: 13 }
                                    color: "#374151"; anchors.verticalCenter: parent.verticalCenter
                                }
                            }
                            MouseArea {
                                id: rbMa2; anchors.fill: parent
                                hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: sddm.reboot()
                            }
                        }

                        // Shutdown
                        Item {
                            width: 110; height: 38

                            Rectangle {
                                anchors.fill: parent; radius: 10
                                color: pwMa2.pressed       ? "#FEE2E2"
                                     : pwMa2.containsMouse ? "#FEF2F2"
                                     : "#FFFFFF"
                                border.color: pwMa2.containsMouse ? "#EF4444" : "#E5E7EB"
                                border.width: 1
                                Behavior on color        { ColorAnimation { duration: 130 } }
                                Behavior on border.color { ColorAnimation { duration: 130 } }
                            }
                            Row {
                                anchors.centerIn: parent; spacing: 6
                                Text { text: "⏻"; font.pixelSize: 14; color: pwMa2.containsMouse ? "#EF4444" : "#6B7280"; anchors.verticalCenter: parent.verticalCenter
                                    Behavior on color { ColorAnimation { duration: 130 } } }
                                Text {
                                    text: "Shutdown"
                                    font { family: "Segoe UI,Ubuntu,sans-serif"; pixelSize: 13 }
                                    color: "#374151"; anchors.verticalCenter: parent.verticalCenter
                                }
                            }
                            MouseArea {
                                id: pwMa2; anchors.fill: parent
                                hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: sddm.powerOff()
                            }
                        }

                        // Sleep
                        Item {
                            width: 110; height: 38

                            Rectangle {
                                anchors.fill: parent; radius: 10
                                color: slMa.pressed       ? "#F3E8FF"
                                     : slMa.containsMouse ? "#FAF5FF"
                                     : "#FFFFFF"
                                border.color: slMa.containsMouse ? "#9333EA" : "#E5E7EB"
                                border.width: 1
                                Behavior on color        { ColorAnimation { duration: 130 } }
                                Behavior on border.color { ColorAnimation { duration: 130 } }
                            }
                            Row {
                                anchors.centerIn: parent; spacing: 6
                                Text { text: "☾"; font.pixelSize: 13; color: "#9333EA"; anchors.verticalCenter: parent.verticalCenter }
                                Text {
                                    text: "Sleep"
                                    font { family: "Segoe UI,Ubuntu,sans-serif"; pixelSize: 13 }
                                    color: "#374151"; anchors.verticalCenter: parent.verticalCenter
                                }
                            }
                            MouseArea {
                                id: slMa; anchors.fill: parent
                                hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: sddm.suspend()
                            }
                        }
                    }
                    Item { width: 1; height: 8 }
                }
            }
        }

        InfoWidgets {
            anchors { bottom: parent.bottom; bottomMargin: 20; horizontalCenter: parent.horizontalCenter }
            width: parent.width * 0.85
        }
    }

    // ✅ BUG FIX: Shake target loginCard (wrapper içinde, anchor conflict yok)
    SequentialAnimation {
        id: shakeCard
        property real baseX: loginCard.x
        NumberAnimation { target: loginCard; property: "x"; to: loginCard.x + 14; duration: 55 }
        NumberAnimation { target: loginCard; property: "x"; to: loginCard.x - 28; duration: 55 }
        NumberAnimation { target: loginCard; property: "x"; to: loginCard.x + 21; duration: 45 }
        NumberAnimation { target: loginCard; property: "x"; to: loginCard.x - 14; duration: 45 }
        NumberAnimation { target: loginCard; property: "x"; to: loginCard.x + 7;  duration: 40 }
        NumberAnimation { target: loginCard; property: "x"; to: loginCard.x;      duration: 40 }
    }

    // Fade overlay
    Rectangle {
        id: veil; anchors.fill: parent; color: "#F5F6FA"; opacity: 1; z: 99
        NumberAnimation on opacity { from: 1; to: 0; duration: 1100; easing.type: Easing.OutCubic; running: true }
        NumberAnimation { id: exitFade; target: veil; property: "opacity"; from: 0; to: 1; duration: 600; easing.type: Easing.InCubic }
    }
}
