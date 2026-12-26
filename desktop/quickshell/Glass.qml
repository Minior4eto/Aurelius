import QtQuick
import "Style.js" as Style

Item {
    id: pane
    required property var theme
    property real radius: Math.min(height/2,theme.corner)
    property bool dense: false
    property bool elevated: true
    readonly property real strength: theme.shine
    // Nested translucent silhouettes avoid offscreen blur buffers on software rendering.
    Repeater {
        model: pane.elevated ? 4 : 0
        Rectangle {
            required property int index
            anchors.fill: parent
            anchors.margins: -index-1
            anchors.topMargin: -index+1
            anchors.bottomMargin: -index-3
            radius: pane.radius+index+1
            color: pane.theme.shadow
        }
    }
    Rectangle {
        anchors.fill: parent
        radius: pane.radius
        color: Qt.alpha(pane.theme.base, Math.max(pane.dense ? .96 : 0,pane.theme.alpha))
        border.color: pane.theme.outline
        Rectangle {
            anchors.fill: parent; anchors.margins: 1
            radius: Math.max(0,pane.radius-1)
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.alpha("white",pane.strength*(pane.theme.dark ? .14 : .55)) }
                GradientStop { position: .55; color: Qt.alpha(pane.theme.secondary,.035*pane.strength) }
                GradientStop { position: 1; color: Qt.alpha(pane.theme.primary,.10*pane.strength) }
            }
            border.color: Qt.alpha("white",pane.strength*(pane.theme.dark ? .085 : .46))
        }
    }
    Behavior on radius { Motion { duration: Style.glide } }
}
