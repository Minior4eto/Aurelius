import QtQuick
import QtQuick.Controls.impl as Controls

Controls.IconImage {
    required property string glyph
    property int extent: 16
    width: extent
    height: extent
    sourceSize: Qt.size(extent,extent)
    source: Qt.resolvedUrl("icons/" + glyph + ".svg")
}
