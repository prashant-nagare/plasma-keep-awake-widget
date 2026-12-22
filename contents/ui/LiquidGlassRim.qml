// SPDX-License-Identifier: GPL-3.0-or-later
// Visual rim geometry inspired by macOS Golden Gate / Tahoe Liquid KDE.
import QtQuick

Canvas {
    id: rim

    property real cornerRadius: 16
    property real lineWidth: 1.0
    property bool lightMode: false
    property real glowStrength: 1.0
    property bool panelHighlight: true

    antialiasing: true

    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onCornerRadiusChanged: requestPaint()
    onLineWidthChanged: requestPaint()
    onLightModeChanged: requestPaint()
    onGlowStrengthChanged: requestPaint()
    onPanelHighlightChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();

        const inset = rim.lineWidth / 2;
        const w = width - 2 * inset;
        const h = height - 2 * inset;
        if (w <= 0 || h <= 0) {
            return;
        }

        const r = Math.max(0, Math.min(cornerRadius - inset, w / 2, h / 2));
        const x = inset;
        const y = inset;

        function traceRoundedRect() {
            ctx.beginPath();
            ctx.moveTo(x + r, y);
            ctx.lineTo(x + w - r, y);
            ctx.arcTo(x + w, y, x + w, y + r, r);
            ctx.lineTo(x + w, y + h - r);
            ctx.arcTo(x + w, y + h, x + w - r, y + h, r);
            ctx.lineTo(x + r, y + h);
            ctx.arcTo(x, y + h, x, y + h - r, r);
            ctx.lineTo(x, y + r);
            ctx.arcTo(x, y, x + r, y, r);
            ctx.closePath();
        }

        // Neutral dark keyline keeps the fine glass edge visible on bright wallpapers
        traceRoundedRect();
        ctx.lineWidth = rim.lineWidth;
        ctx.strokeStyle = "rgba(0, 0, 0, 0.34)";
        ctx.stroke();

        // Diagonal specular highlight + opposing refraction glint
        const edge = ctx.createLinearGradient(0, 0, width * 0.32, height);
        edge.addColorStop(0.0, rim.lightMode ? "rgba(255, 255, 255, 0.88)" : "rgba(255, 255, 255, 0.78)");
        edge.addColorStop(0.32, rim.lightMode ? "rgba(232, 244, 255, 0.42)" : "rgba(220, 238, 255, 0.30)");
        edge.addColorStop(0.50, "rgba(255, 255, 255, 0.08)");
        edge.addColorStop(0.72, "rgba(0, 0, 0, 0.12)");
        edge.addColorStop(1.0, rim.lightMode ? "rgba(255, 255, 255, 0.60)" : "rgba(255, 255, 255, 0.56)");

        traceRoundedRect();
        ctx.lineWidth = rim.lineWidth;
        ctx.strokeStyle = edge;
        ctx.stroke();

        if (!rim.panelHighlight || rim.glowStrength <= 0) {
            return;
        }

        // Clipped inner top/bottom glass rim glow
        const reach = Math.max(1, Math.min(h / 2, r * 0.72));
        const stop = Math.min(0.48, reach / height);
        const ends = ctx.createLinearGradient(0, 0, 0, height);
        ends.addColorStop(0.0, "rgba(255, 255, 255, 0.85)");
        ends.addColorStop(stop, "rgba(255, 255, 255, 0.0)");
        ends.addColorStop(1.0 - stop, "rgba(255, 255, 255, 0.0)");
        ends.addColorStop(1.0, "rgba(255, 255, 255, 0.65)");

        ctx.save();
        traceRoundedRect();
        ctx.clip();
        ctx.strokeStyle = ends;
        ctx.globalAlpha = 0.09 * rim.glowStrength;
        ctx.lineWidth = rim.lineWidth + 4.0;
        ctx.stroke();
        ctx.globalAlpha = 0.15 * rim.glowStrength;
        ctx.lineWidth = rim.lineWidth + 1.8;
        ctx.stroke();
        ctx.restore();
    }
}
