import QtQuick
import "Style.js" as Style
import QtQuick.Controls
import "Palette.js" as Palette

Button {
    id: chip
    required property color ink
    required property color tint
    property bool chosen: false
    implicitWidth: Math.max(50, label.implicitWidth + 26)
    implicitHeight: 34
    hoverEnabled: true
    scale: down ? .96 : hovered ? 1.025 : 1
    Behavior on scale { Motion {} }
    background: Rectangle {
        radius: 10
        color: chip.chosen ? chip.tint : Qt.alpha(chip.ink,chip.hovered ? .14 : .065)
        Behavior on color { ColorAnimation { duration: Style.quick } }
        border.color: chip.visualFocus ? chip.ink : "transparent"
    }
    contentItem: Text {
        id: label
        text: chip.text
        font.family: Style.family
        font.pixelSize: Style.body
        font.weight: chip.chosen ? Font.DemiBold : Font.Normal
        color: chip.chosen ? Palette.foreground(chip.tint) : chip.ink
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
