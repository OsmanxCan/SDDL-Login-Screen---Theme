// InfoWidgets.qml — bottom status bar
// Zero external QML modules. sessionModel accessed via ListView only (no ComboBox).
import QtQuick 2.15
import QtQuick.Layouts 1.15
import QtQuick.Controls 2.15

Item {
    id: root
    width: parent.width
    height: bar.implicitHeight

    property bool   online:     false
    property string wTemp:      "--"
    property string wIcon:      "🌤"
    property string wCity:      "..."
    property var    ticker:     ["🔒  Secure login", "⌨  Enter to sign in", "🖥  Select session below"]
    property int    tickerIdx:  0

    // Session tracking (index only — no ComboBox needed)
    property int    sessIdx:    0
    property string sessName:   sessionModel.count > 0 ? (sessionModel.get(root.sessIdx).name || "Session") : "Session"

    function ping() {
        var x = new XMLHttpRequest()
        x.open("HEAD","http://connectivitycheck.gstatic.com/generate_204",true)
        x.timeout = 4000
        x.onreadystatechange = function() {
            if (x.readyState !== XMLHttpRequest.DONE) return
            var was = root.online
            root.online = (x.status !== 0)
            if (!was && root.online) getWeather()
        }
        x.ontimeout = function() { root.online = false }
        x.onerror   = function() { root.online = false }
        try { x.send() } catch(e) {}
    }

    function iconFor(c) {
        if(c===0)return"☀";if(c<=2)return"🌤";if(c===3)return"☁"
        if(c>=45&&c<=48)return"🌫";if(c>=51&&c<=67)return"🌧"
        if(c>=71&&c<=77)return"❄";if(c>=80&&c<=82)return"🌦"
        if(c>=95)return"⛈";return"🌡"
    }
    function descFor(c) {
        if(c===0)return"Clear";if(c===1)return"Mainly clear"
        if(c===2)return"Partly cloudy";if(c===3)return"Overcast"
        if(c>=45&&c<=48)return"Foggy";if(c>=51&&c<=67)return"Rainy"
        if(c>=71&&c<=77)return"Snowy";if(c>=80&&c<=82)return"Showers"
        if(c>=95)return"Thunderstorm";return"Unknown"
    }

    function getWeather() {
        var x = new XMLHttpRequest()
        x.open("GET","https://api.open-meteo.com/v1/forecast?latitude=41.01&longitude=28.97&current_weather=true&timezone=auto",true)
        x.timeout = 7000
        x.onreadystatechange = function() {
            if(x.readyState!==XMLHttpRequest.DONE||x.status!==200)return
            try {
                var d=JSON.parse(x.responseText); var cw=d.current_weather
                root.wTemp=Math.round(cw.temperature)+"°"
                root.wIcon=root.iconFor(cw.weathercode)
                root.wCity=d.timezone?d.timezone.split("/").pop().replace(/_/g," "):"Local"
                root.ticker=[
                    root.wIcon+" "+root.wTemp+"  "+root.descFor(cw.weathercode),
                    "💨  "+Math.round(cw.windspeed)+" km/h wind",
                    "📍  "+root.wCity,
                    "🔒  Secure SDDM login",
                    "⌨  Enter to sign in"
                ]
            } catch(e) {}
        }
        try { x.send() } catch(e) {}
    }

    Timer { interval:5000;   running:true; repeat:true; triggeredOnStart:true; onTriggered: root.ping() }
    Timer { interval:600000; running:true; repeat:true; onTriggered: if(root.online) root.getWeather() }
    Timer { interval:4000;   running:true; repeat:true; onTriggered: tOut.start() }

    RowLayout {
        id: bar
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 14

        // Online status + weather
        Row {
            spacing: 6
            anchors.verticalCenter: parent.verticalCenter
            Rectangle {
                width:7; height:7; radius:4; anchors.verticalCenter: parent.verticalCenter
                color: root.online ? "#16A34A" : "#DC2626"
                Behavior on color { ColorAnimation { duration:500 } }
                SequentialAnimation on opacity {
                    running: root.online; loops: Animation.Infinite
                    NumberAnimation { to:0.3; duration:900 }
                    NumberAnimation { to:1.0; duration:900 }
                }
            }
            Text {
                text: root.online ? (root.wIcon+" "+root.wTemp+"  "+root.wCity) : "No Internet"
                font { family:"Segoe UI,Ubuntu,sans-serif"; pixelSize:12 }
                color: root.online ? "#1E3A5F" : "#DC2626"
                Behavior on color { ColorAnimation { duration:400 } }
            }
        }

        Rectangle { width:1; height:12; color:"#CBD5E1"; anchors.verticalCenter: parent.verticalCenter }

        // Animated ticker
        Item {
            width:240; height:20; anchors.verticalCenter: parent.verticalCenter
            Text {
                id: tickTxt
                anchors.centerIn: parent; width: parent.width
                text: root.ticker[root.tickerIdx] || ""
                font { family:"Segoe UI,Ubuntu,sans-serif"; pixelSize:12 }
                color:"#374151"; horizontalAlignment:Text.AlignHCenter; elide:Text.ElideRight
            }
            NumberAnimation { id:tOut; target:tickTxt; property:"opacity"; to:0; duration:260
                onStopped: { root.tickerIdx=(root.tickerIdx+1)%Math.max(1,root.ticker.length); tIn.start() } }
            NumberAnimation { id:tIn; target:tickTxt; property:"opacity"; to:1; duration:340 }
        }

        Rectangle { width:1; height:12; color:"#CBD5E1"; anchors.verticalCenter: parent.verticalCenter }

        // Session indicator (popup, no ComboBox)
        Item {
            width:120; height:28; anchors.verticalCenter: parent.verticalCenter

            Rectangle { anchors.fill:parent; radius:6; color:sMa.containsMouse?"#E2E8F0":"#F8FAFC"; border.color:"#1E3A5F"; border.width:1 }
            Row {
                anchors.centerIn:parent; spacing:5
                Text { text:"🖥"; font.pixelSize:11 }
                Text {
                    text: root.sessName
                    font { family:"Segoe UI,Ubuntu,sans-serif"; pixelSize:11 }
                    color:"#1E3A5F"; elide:Text.ElideRight; width:80
                }
            }
            MouseArea { id:sMa; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor; onClicked:sPop.open() }

            Popup {
                id: sPop
                x:0; y:-(Math.min(sessionModel.count,5)*36+10)
                width:150; padding:4
                background: Rectangle { color:"#FFFFFF"; radius:8; border.color:"#E2E8F0"; border.width:1 }

                ListView {
                    width:parent.width; height:contentHeight
                    model:sessionModel; spacing:2
                    delegate: ItemDelegate {
                        width:parent.width; height:34
                        contentItem: Text {
                            text:model.name || ("Session "+(index+1))
                            color:"#0D1B2A"
                            font { family:"Segoe UI,Ubuntu,sans-serif"; pixelSize:12 }
                            verticalAlignment:Text.AlignVCenter
                        }
                        background: Rectangle { radius:5; color:hovered?"#3A7CEB":"transparent" }
                        onClicked: {
                            root.sessIdx  = index
                            root.sessName = model.name || ("Session "+(index+1))
                            sPop.close()
                        }
                    }
                }
            }
        }

        Rectangle { width:1; height:12; color:"#CBD5E1"; anchors.verticalCenter: parent.verticalCenter }

        // Keyboard layout
        Row {
            spacing:5; anchors.verticalCenter:parent.verticalCenter
            Text { text:"⌨"; font.pixelSize:12; color:"#1E3A5F" }
            Text {
                text: (typeof keyboard !== "undefined" && keyboard.layouts.length > 0)
                      ? keyboard.layouts[keyboard.currentLayout].shortName.toUpperCase()
                      : "EN"
                font { family:"Segoe UI,Ubuntu,sans-serif"; pixelSize:12; weight:Font.Medium }
                color:"#1E3A5F"
            }
        }

        Rectangle { width:1; height:12; color:"#CBD5E1"; anchors.verticalCenter:parent.verticalCenter }

        // Power buttons
        Row {
            spacing:8; anchors.verticalCenter:parent.verticalCenter

            Item {
                width:28; height:28
                Rectangle { anchors.fill:parent; radius:6; color:rbMa.containsMouse?"#E2E8F0":"#F8FAFC"; border.color:"#1E3A5F"; border.width:1; Behavior on color{ColorAnimation{duration:150}} }
                Text { anchors.centerIn:parent; text:"↺"; font.pixelSize:15; color:"#1E3A5F" }
                MouseArea { id:rbMa; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor; onClicked:sddm.reboot() }
            }
            Item {
                width:28; height:28
                Rectangle { anchors.fill:parent; radius:6; color:pwMa.containsMouse?"#FEF2F2":"#F8FAFC"; border.color:pwMa.containsMouse?"#EF4444":"#CBD5E1"; border.width:1; Behavior on color{ColorAnimation{duration:150}} }
                Text { anchors.centerIn:parent; text:"⏻"; font.pixelSize:14; color:pwMa.containsMouse?"#EF4444":"#1E3A5F"; Behavior on color{ColorAnimation{duration:150}} }
                MouseArea { id:pwMa; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor; onClicked:sddm.powerOff() }
            }
        }
    }
}
