import QtQuick

QtObject {
    id: root
    property string main: "Roboto Flex"
    property string numbers: "Rubik"
    property string title: "Gabarito"
    property string iconMaterial: "Material Symbols Rounded"
    property string iconPixel: "PixelartIcons"
    property string iconNerd: "JetBrainsMono Nerd Font Propo"
    property string monospace: "JetBrains Mono NF"
    property string reading: "Readex Pro"
    property string expressive: "Space Grotesk"
    property string pixel: "Pixelify Sans"
    property string pixel2: "Silkscreen"
    property string clock: "DSEG7 Classic Mini"
    function fallback(...names) {
        const font = names.map(x => root[x]).join(", ");
        console.log(font);
        return font;
    }
}
