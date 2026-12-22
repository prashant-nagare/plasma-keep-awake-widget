// SPDX-License-Identifier: GPL-3.0-or-later
// Uses the user's installed macOS Golden Gate / Tahoe Liquid KDE native glass module.
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg
import org.kde.mac.tahoe.launcher as Tahoe
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

Item {
    id: bridge

    property Item visualParentItem: null
    property bool isAwake: false
    property int selectedMinutes: 0
    property double totalDurationMs: 0
    property double endTimeMs: 0
    property double nowMs: Date.now()
    property string iconStyle: "coffee"
    property var otherInhibitions: []
    property bool hasError: false

    readonly property alias popupVisible: dialog.visible

    signal toggleRequested()
    signal selectDurationRequested(int minutes)
    signal extendRequested(int extraMinutes)
    signal configureRequested()
    signal opened()

    function togglePrepared() {
        dialog.togglePrepared();
    }

    function close() {
        dialog.visible = false;
    }

    PlasmaCore.Dialog {
        id: dialog
        type: PlasmaCore.Dialog.AppletPopup
        flags: Qt.WindowStaysOnTopHint
        backgroundHints: PlasmaCore.Dialog.NoBackground
        hideOnWindowDeactivate: true
        visible: false
        visualParent: bridge.visualParentItem
        location: PlasmaCore.Types.Floating

        readonly property Tahoe.GlassSettings glassSettings: Tahoe.GlassSettings {
            window: dialog
            component: "control-center"
        }

        function togglePrepared() {
            if (visible) {
                visible = false;
                return;
            }
            if (controlGlass.cancelOpening()) {
                return;
            }
            controlGlass.claimPanelPopup();
            if (glassSettings.dynamicTinting) {
                controlGlass.prepareOpening();
            } else {
                visible = true;
            }
        }

        readonly property Tahoe.ControlGlass controlGlass: Tahoe.ControlGlass {
            window: dialog
            surfaces: popoverWrapper.surfaces
            maskWindow: true
            onOpeningPrepared: dialog.visible = true
        }

        onVisibleChanged: {
            if (visible) {
                bridge.opened();
                requestActivate();
                popoverView.focusDefault();
            }
        }

        mainItem: Item {
            id: popoverWrapper
            readonly property string contrastProfile: "status.menu"
            readonly property string appearanceCfg: Plasmoid.configuration.glassAppearance
            readonly property bool systemLight: Kirigami.ColorUtils.brightnessForColor(Kirigami.Theme.textColor) === Kirigami.ColorUtils.Dark
            readonly property bool lightMode: appearanceCfg === "light" || (appearanceCfg === "auto" && systemLight)
            readonly property bool goldenGate: material.hasElement("hint-clear-surface")
            readonly property color darkTint: goldenGate ? "#ffffff" : "#000000"
            readonly property color inkColor: lightMode ? "#121216" : "#ffffff"

            KSvg.Svg {
                id: material
                imagePath: "dialogs/background"
            }

            readonly property color surfaceFill: lightMode
                ? Qt.rgba(1, 1, 1, dialog.glassSettings.lightOpacity >= 0 ? dialog.glassSettings.lightOpacity : (goldenGate ? 0.60 : 0.55))
                : Qt.rgba(darkTint.r, darkTint.g, darkTint.b, dialog.glassSettings.darkOpacity >= 0 ? dialog.glassSettings.darkOpacity : (goldenGate ? 0.01 : 0.48))

            readonly property Tahoe.MaterialSample contrastMaterial: Tahoe.MaterialSample {
                source: dialog.glassSettings.dynamicTinting && dialog.visible ? surfaceRect : null
            }

            onSurfaceFillChanged: contrastMaterial.invalidate()

            readonly property var surfaces: [{
                x: surfaceRect.x,
                y: surfaceRect.y,
                width: surfaceRect.width,
                height: surfaceRect.height,
                radius: surfaceRect.radius,
                fill: surfaceFill
            }]

            implicitWidth: popoverView.implicitWidth + 44
            implicitHeight: popoverView.implicitHeight + 44

            Rectangle {
                id: surfaceRect
                readonly property color fillColor: popoverWrapper.surfaceFill
                readonly property color surfaceTint: Tahoe.AdaptiveContrast.componentSurfaceTint(
                    dialog.controlGlass,
                    surfaceRect,
                    fillColor
                )

                x: 10
                y: 10
                width: parent.width - 20
                height: parent.height - 20
                radius: 16
                color: popoverWrapper.surfaceFill

                Rectangle {
                    anchors.fill: parent
                    radius: parent.radius
                    color: surfaceRect.surfaceTint
                    visible: color.a > 0
                }

                LiquidGlassRim {
                    anchors.fill: parent
                    z: 10
                    cornerRadius: 16
                    lineWidth: 0.75
                    lightMode: popoverWrapper.lightMode
                    panelHighlight: false
                }

                AwakeView {
                    id: popoverView
                    anchors.fill: parent
                    anchors.margins: 12
                    isAwake: bridge.isAwake
                    selectedMinutes: bridge.selectedMinutes
                    totalDurationMs: bridge.totalDurationMs
                    endTimeMs: bridge.endTimeMs
                    nowMs: bridge.nowMs
                    iconStyle: bridge.iconStyle
                    otherInhibitions: bridge.otherInhibitions
                    lightMode: popoverWrapper.lightMode
                    inkColor: popoverWrapper.inkColor
                    hasError: bridge.hasError
                    onToggleRequested: bridge.toggleRequested()
                    onSelectDurationRequested: function(minutes) {
                        bridge.selectDurationRequested(minutes);
                    }
                    onExtendRequested: function(extraMinutes) {
                        bridge.extendRequested(extraMinutes);
                    }
                    onConfigureRequested: {
                        dialog.visible = false;
                        bridge.configureRequested();
                    }
                }
            }
        }
    }
}
