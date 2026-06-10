// Alchemist widget — hand-pixelled Edward Elric, no sprite sheet.
// Click Ed -> he claps -> sparks + transmutation circle -> `caelestia wallpaper -r`.
// Idle: gentle bob + antenna twitch. One transmutation at a time.
//
// Runs as its own quickshell instance:  qs -c alchemist
// (webp version preserved at shell.qml.webp-version)

import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick

ShellRoot {
    PanelWindow {
        id: win

        anchors { right: true; bottom: true }
        margins { right: 28; bottom: 28 }

        implicitWidth: 190
        implicitHeight: 190
        color: "transparent"

        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.namespace: "alchemist"
        exclusionMode: ExclusionMode.Ignore

        Process {
            id: transmute
            command: ["caelestia", "wallpaper", "-r"]
        }
        Timer {
            id: transmuteDelay
            interval: 550
            onTriggered: transmute.running = true
        }

        // shared pixel palette
        readonly property var pal: ({
            "o": "#221418",   // outline
            "h": "#f6c454",   // hair gold
            "H": "#d4972e",   // hair shadow
            "s": "#f8d0a8",   // skin
            "S": "#e0a878",   // skin shadow
            "g": "#e8a020",   // gold (eyes, belt)
            "r": "#b3262e",   // coat red
            "R": "#7e1a20",   // coat dark
            "k": "#26242c",   // black clothes
            "K": "#3a3844",   // clothes highlight
            "w": "#f0eee8",   // gloves
            "b": "#6a4430"    // boots
        })

        // ---- transmutation circle (behind Ed) ----
        Canvas {
            id: circle
            anchors.centerIn: parent
            width: 150
            height: 150
            opacity: 0
            antialiasing: true

            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                const cx = width / 2, cy = height / 2;
                const rOut = 64, rIn = 44;

                ctx.strokeStyle = "#7ee4ff";
                ctx.shadowColor = "#33ccff";
                ctx.shadowBlur = 14;
                ctx.lineWidth = 2.5;

                ctx.beginPath(); ctx.arc(cx, cy, rOut, 0, 2 * Math.PI); ctx.stroke();
                ctx.beginPath(); ctx.arc(cx, cy, rIn, 0, 2 * Math.PI); ctx.stroke();

                function tri(offset) {
                    ctx.beginPath();
                    for (let i = 0; i < 3; i++) {
                        const a = offset + i * (2 * Math.PI / 3);
                        const x = cx + rOut * Math.sin(a);
                        const y = cy - rOut * Math.cos(a);
                        i === 0 ? ctx.moveTo(x, y) : ctx.lineTo(x, y);
                    }
                    ctx.closePath(); ctx.stroke();
                }
                tri(0);
                tri(Math.PI);

                ctx.fillStyle = "#b8f0ff";
                for (let i = 0; i < 6; i++) {
                    const a = i * (Math.PI / 3);
                    ctx.beginPath();
                    ctx.arc(cx + rOut * Math.sin(a), cy - rOut * Math.cos(a), 3, 0, 2 * Math.PI);
                    ctx.fill();
                }
            }

            SequentialAnimation {
                id: flash
                NumberAnimation { target: circle; property: "opacity"; to: 1; duration: 180; easing.type: Easing.OutQuad }
                PauseAnimation { duration: 900 }
                NumberAnimation { target: circle; property: "opacity"; to: 0; duration: 450; easing.type: Easing.InQuad }
            }
            RotationAnimation {
                id: spin
                target: circle
                property: "rotation"
                duration: 1530
                direction: RotationAnimation.Clockwise
            }
        }

        // ---- Ed (body + independent arms) ----
        Item {
            id: ed
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 26
            width: body.width
            height: body.height
            property bool busy: false

            // idle bob
            SequentialAnimation on anchors.bottomMargin {
                running: !ed.busy
                loops: Animation.Infinite
                NumberAnimation { to: 29; duration: 1400; easing.type: Easing.InOutSine }
                NumberAnimation { to: 26; duration: 1400; easing.type: Easing.InOutSine }
            }

            scale: mouse.containsMouse && !ed.busy ? 1.08 : 1.0
            Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutBack } }

            // antenna (separate so it can twitch)
            PixelSprite {
                id: antenna
                palette: win.pal
                px: 5
                x: body.width / 2 - px
                y: -2 * px
                transformOrigin: Item.Bottom
                rows: [
                    ".hh",
                    "hh."
                ]
                SequentialAnimation on rotation {
                    running: true
                    loops: Animation.Infinite
                    NumberAnimation { to: 8; duration: 2200; easing.type: Easing.InOutSine }
                    NumberAnimation { to: -4; duration: 2600; easing.type: Easing.InOutSine }
                    PauseAnimation { duration: 1200 }
                }
            }

            // body: head, torso, coat, legs (no arms)
            PixelSprite {
                id: body
                palette: win.pal
                px: 5
                rows: [
                    "......hh......",
                    ".....hh.......",
                    "...ohhhhhho...",
                    "..ohhhhhhhho..",
                    ".ohhhhhhhhhho.",
                    ".ohhhhhhhhhho.",
                    ".ohHhhhhhhHho.",
                    ".ohssssssssho.",
                    ".ohsossssosho.",
                    "..ohssssssho..",
                    "...oossssoo...",
                    "....orrrro....",
                    "...orrrrrrro..",
                    "...orkkkkkro..",
                    "...orkkggkro..",
                    "...orrkkkrro..",
                    "...oRrrrrrRo..",
                    "....okkkko....",
                    "...obbo.obbo.."
                ]
            }

            // arms pivot at the shoulder (top of sprite)
            PixelSprite {
                id: armL
                palette: win.pal
                px: 5
                x: 0
                y: 11 * px
                transformOrigin: Item.Top
                rotation: -14
                rows: [
                    "orro",
                    "orro",
                    "orro",
                    "owwo",
                    ".oo."
                ]
            }
            PixelSprite {
                id: armR
                palette: win.pal
                px: 5
                x: body.width - 4 * px
                y: 11 * px
                transformOrigin: Item.Top
                rotation: 14
                rows: [
                    "orro",
                    "orro",
                    "orro",
                    "owwo",
                    ".oo."
                ]
            }

            // spark burst at the clap point
            Item {
                id: sparks
                x: body.width / 2
                y: 12 * 5
                Repeater {
                    model: 14
                    Rectangle {
                        id: spark
                        readonly property real ang: (index / 14) * 2 * Math.PI + (index % 3) * 0.31
                        readonly property real dist: 26 + (index % 5) * 7
                        width: index % 3 === 0 ? 6 : 4
                        height: width
                        color: index % 4 === 0 ? "#ffffff" : "#7ee4ff"
                        opacity: 0
                        x: 0; y: 0

                        ParallelAnimation {
                            id: burst
                            NumberAnimation { target: spark; property: "x"; from: 0; to: Math.cos(spark.ang) * spark.dist; duration: 480; easing.type: Easing.OutCubic }
                            NumberAnimation { target: spark; property: "y"; from: 0; to: Math.sin(spark.ang) * spark.dist - 12; duration: 480; easing.type: Easing.OutCubic }
                            SequentialAnimation {
                                NumberAnimation { target: spark; property: "opacity"; to: 1; duration: 60 }
                                NumberAnimation { target: spark; property: "opacity"; to: 0; duration: 420 }
                            }
                        }
                        Connections {
                            target: clap
                            function onSparkBurst() { burst.restart() }
                        }
                    }
                }
            }

            // the clap choreography
            SequentialAnimation {
                id: clap
                signal sparkBurst()

                ScriptAction { script: ed.busy = true }
                // wind up: arms out
                ParallelAnimation {
                    NumberAnimation { target: armL; property: "rotation"; to: -52; duration: 160; easing.type: Easing.OutQuad }
                    NumberAnimation { target: armR; property: "rotation"; to: 52; duration: 160; easing.type: Easing.OutQuad }
                }
                // CLAP: hands meet in front of chest
                ParallelAnimation {
                    NumberAnimation { target: armL; property: "rotation"; to: 38; duration: 110; easing.type: Easing.InCubic }
                    NumberAnimation { target: armR; property: "rotation"; to: -38; duration: 110; easing.type: Easing.InCubic }
                }
                ScriptAction {
                    script: {
                        clap.sparkBurst();
                        spin.from = circle.rotation;
                        spin.to = circle.rotation + 180;
                        flash.restart();
                        spin.restart();
                        transmuteDelay.restart();
                    }
                }
                PauseAnimation { duration: 750 }
                // release: back to idle
                ParallelAnimation {
                    NumberAnimation { target: armL; property: "rotation"; to: -14; duration: 280; easing.type: Easing.OutBack }
                    NumberAnimation { target: armR; property: "rotation"; to: 14; duration: 280; easing.type: Easing.OutBack }
                }
                ScriptAction { script: ed.busy = false }
            }
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (ed.busy) return;
                clap.restart();
            }
        }
    }
}
