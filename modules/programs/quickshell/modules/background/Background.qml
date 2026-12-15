pragma ComponentBehavior: Bound

import qs.modules.common
import qs.modules.widgets

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: root

    anchors {
        top: true
        bottom: true
        right: true
        left: true
    }

    WlrLayershell.namespace: "quickshell:background"
    WlrLayershell.layer: WlrLayer.Background
    exclusionMode: ExclusionMode.Ignore

    color: "transparent"

    property point cursorNormalized: Qt.point(0.5, 0.5)
    property real angle: Math.PI / 4

    // Wallpaper being transitioned to, "" when idle
    property string incomingPath: ""
    property real progress: 0
    property url transitionShader: "./edge.frag.qsb"

    readonly property size decodeSize: Qt.size(screen.width * screen.devicePixelRatio, screen.height * screen.devicePixelRatio)

    property var effectPool: []

    function getNextEffect() {
        if (root.effectPool.length === 0) {
            let effects = ["./pixel_rand.frag.qsb", "./diamon_sweep.frag.qsb", "./hexagon_expand.frag.qsb", "./edge.frag.qsb"];
            for (let i = effects.length - 1; i > 0; i--) {
                const j = Math.floor(Math.random() * (i + 1));
                [effects[i], effects[j]] = [effects[j], effects[i]];
            }
            root.effectPool = effects;
        }
        return root.effectPool.pop();
    }

    function setWallpaper(path: string) {
        console.log("set walllpaper", path);
        if (!path || path === (root.incomingPath || wallpaperLayer.source)) {
            console.log("ignored", path);
            return;
        }

        // Interrupted mid-animation: the old target becomes the current wallpaper
        const animating = anim.running;
        anim.stop();
        if (animating)
            root.commit();

        root.incomingPath = ""; // drop a layer that is still loading
        root.progress = 0;
        root.transitionShader = root.getNextEffect();
        root.incomingPath = path;
    }

    function commit() {
        if (!root.incomingPath)
            return;
        wallpaperLayer.source = root.incomingPath;
        root.incomingPath = "";
    }

    function setCursorPosition(x: real, y: real) {
        root.cursorNormalized = Qt.point(x / width, y / height);
    }

    IpcHandler {
        target: "wallpaper"
        function set(path: string): void {
            root.setWallpaper(path);
        }
        function setCursor(x: real, y: real): void {
            root.setCursorPosition(x, y);
        }
        function setAngle(deg: real): void {
            root.angle = deg * Math.PI / 180;
        }
    }

    FileView {
        id: wallpaperFileView
        path: Quickshell.statePath("wallpaper.txt")
        blockWrites: true
        onLoaded: {
            if (!wallpaperFileView.loaded)
                return;
            root.setWallpaper(wallpaperFileView.text().trim());
        }
    }

    NumberAnimation {
        id: anim
        target: root
        property: "progress"
        from: 0
        to: 1
        duration: 2000
        easing.type: Easing.OutQuart
        onFinished: root.commit()
    }

    Pixelate {
        anchors.fill: parent
        pixelSize: height / 480
        levels: 16
        color: Appearance.material.mySurface

        Item {
            anchors.fill: parent

            // WallpaperLayer: always visible, holds the single buffer
            WallpaperImage {
                id: wallpaperLayer
                anchors.fill: parent
                sourceSize: root.decodeSize
            }

            // TransitionLayer: only exists while changing wallpaper
            Loader {
                id: transitionLayer
                anchors.fill: parent
                active: root.incomingPath !== ""

                sourceComponent: Item {
                    WallpaperImage {
                        id: incoming
                        anchors.fill: parent
                        visible: false
                        asynchronous: true
                        source: root.incomingPath
                        sourceSize: root.decodeSize
                        onStatusChanged: {
                            if (status === Image.Ready) {
                                wallpaperFileView.setText(root.incomingPath);
                                anim.restart();
                            } else if (status === Image.Error) {
                                root.incomingPath = "";
                            }
                        }
                    }

                    ShaderEffectSource {
                        id: fromTexture
                        sourceItem: wallpaperLayer
                        visible: false
                    }

                    ShaderEffectSource {
                        id: toTexture
                        sourceItem: incoming
                        visible: false
                    }

                    ShaderEffect {
                        anchors.fill: parent
                        visible: incoming.status === Image.Ready

                        property var fromSource: fromTexture
                        property var toSource: toTexture
                        property real t: root.progress
                        property point cursor: root.cursorNormalized
                        property real angle: root.angle
                        property point size: Qt.point(root.width, root.height)
                        property real aspect: root.width / root.height

                        fragmentShader: root.transitionShader
                    }
                }
            }
        }
    }

    component WallpaperImage: Image {
        fillMode: Image.PreserveAspectCrop
        autoTransform: true
    }
}
