import QtQuick

Rectangle {
    id: root
    property int stage: 0
    gradient: Gradient {
        GradientStop { position: 0; color: "#00053d" }
        GradientStop { position: 1; color: "#0042d9" }
    }
    Image {
        id: logo
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -height / 2
        source: "logo.svg"
        width: 260; height: 109
        sourceSize: Qt.size(520, 218)
    }
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: logo.bottom
        anchors.topMargin: 60
        width: 260; height: 4; radius: 2; color: "#30ffffff"
        Rectangle {
            height: 4; radius: 2; color: "#4cc2ff"
            width: parent.width * Math.min(1, root.stage / 6)
            Behavior on width { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
        }
    }
}
