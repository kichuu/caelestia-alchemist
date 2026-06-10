// Tiny pixel-art renderer: rows of characters -> crisp pixels.
// Each char in `rows` indexes into `palette`; '.' (or any unmapped char) = transparent.

import QtQuick

Canvas {
    id: root

    property var rows: []
    property var palette: ({})
    property real px: 5

    readonly property int gridW: {
        let m = 0;
        for (let i = 0; i < rows.length; i++) m = Math.max(m, rows[i].length);
        return m;
    }

    width: gridW * px
    height: rows.length * px
    antialiasing: false
    smooth: false

    onRowsChanged: requestPaint()
    onPaletteChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        ctx.imageSmoothingEnabled = false;
        for (let y = 0; y < rows.length; y++) {
            const row = rows[y];
            for (let x = 0; x < row.length; x++) {
                const c = palette[row[x]];
                if (!c) continue;
                ctx.fillStyle = c;
                ctx.fillRect(Math.floor(x * px), Math.floor(y * px), Math.ceil(px), Math.ceil(px));
            }
        }
    }
}
