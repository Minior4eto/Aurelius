import QtQuick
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
    background: Rectangle {
        radius: 10
        color: chip.chosen ? chip.tint : Qt.alpha(chip.ink,chip.hovered ? .14 : .065)
        border.color: chip.visualFocus ? chip.ink : "transparent"
    }
    contentItem: Text {
        id: label
        text: chip.text
        font.pixelSize: 13
        color: chip.chosen ? Palette.foreground(chip.tint) : chip.ink
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
