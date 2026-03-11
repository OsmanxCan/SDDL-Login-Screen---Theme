// Clock.qml — minimal elegant time display for right panel
import QtQuick 2.15
import QtQuick.Layouts 1.15

Item {
    id: root
    height: col.implicitHeight

    property string _hm:  Qt.formatTime(new Date(), "hh:mm")
    property string _sec: Qt.formatTime(new Date(), "ss")
    property string _dt:  Qt.formatDate(new Date(), "dddd, MMMM d · yyyy")

    Timer {
        interval: 1000; running: true; repeat: true
        onTriggered: {
            var n = new Date()
            root._hm  = Qt.formatTime(n, "hh:mm")
            root._sec = Qt.formatTime(n, "ss")
            root._dt  = Qt.formatDate(n, "dddd, MMMM d · yyyy")
        }
    }

    ColumnLayout {
        id: col
        anchors.left: parent.left
        spacing: 2

        Row {
            spacing: 0
            Text {
                text: root._hm
                font { family:"Segoe UI Light,Ubuntu Light,sans-serif"; pixelSize:72; weight:Font.Light; letterSpacing:-2 }
                color: "#FFFFFF"
            }
            Text {
                text: ":" + root._sec
                anchors.bottom: parent.children[0] ? undefined : undefined
                font { family:"Segoe UI Light,Ubuntu Light,sans-serif"; pixelSize:28; weight:Font.Light }
                color: "#6BA3C8"
                anchors.baseline: parent.children[0].baseline
                baselineOffset: 0

            }
        }

        Text {
            text: root._dt
            font { family:"Segoe UI,Ubuntu,sans-serif"; pixelSize:15; letterSpacing:0.3 }
            color: "#7AADC8"
        }
    }
}
