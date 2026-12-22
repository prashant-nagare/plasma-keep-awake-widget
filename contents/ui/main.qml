pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.private.batterymonitor as PowerMonitor
import "AwakeLogic.js" as AwakeLogic

PlasmoidItem {
    id: root

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    compactRepresentation: null

    readonly property bool inPanel: Plasmoid.formFactor === PlasmaCore.Types.Horizontal
        || Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property bool useGlassStyle: Plasmoid.configuration.glassAppearance !== "plasma"
    readonly property bool popupVisible: !!(dialogLoader.item && dialogLoader.item["popupVisible"])

    // Keep Awake state
    readonly property bool isAwake: inhibition.isManuallyInhibited
    property int activeMinutes: 0
    property double totalDurationMs: 0
    property double endTimeMs: 0
    property double nowMs: Date.now()
    property bool ownedInhibition: false

    readonly property var otherInhibitions: AwakeLogic.filterOtherInhibitions(
        inhibition.requestedInhibitions,
        "Keep Awake"
    )
    readonly property bool isTimed: isAwake && endTimeMs > 0
    readonly property string compactTimerText: isTimed
        ? AwakeLogic.formatRemainingCompact(endTimeMs - nowMs)
        : ""
    readonly property string activeTooltipText: AwakeLogic.buildTooltip(
        isAwake,
        endTimeMs,
        nowMs,
        otherInhibitions.length
    )
    readonly property string panelIconSource: {
        var style = Plasmoid.configuration.iconStyle;
        var base = "cup";
        if (style === "eye") {
            base = "eye";
        } else if (style === "sun") {
            base = "sun";
        }
        return Qt.resolvedUrl("icons/" + base + (isAwake ? "-on.svg" : "-off.svg"));
    }

    PowerMonitor.InhibitionControl {
        id: inhibition
    }

    Connections {
        target: inhibition
        function onIsManuallyInhibitedChanged() {
            if (!inhibition.isManuallyInhibited) {
                root.endTimeMs = 0;
                root.totalDurationMs = 0;
                root.ownedInhibition = false;
            }
        }
    }

    Timer {
        id: countdownTimer
        interval: 1000
        repeat: true
        running: root.isAwake && root.endTimeMs > 0
        onTriggered: {
            root.nowMs = Date.now();
            if (root.nowMs >= root.endTimeMs) {
                root.deactivate();
            }
        }
    }

    function activate(minutes) {
        var mins = Math.max(0, Math.floor(minutes || 0));
        activeMinutes = mins;
        totalDurationMs = mins > 0 ? mins * 60000 : 0;
        nowMs = Date.now();
        endTimeMs = mins > 0 ? nowMs + totalDurationMs : 0;

        if (!inhibition.isManuallyInhibited) {
            ownedInhibition = true;
            const reason = mins > 0 ? ("Keep Awake (" + mins + " min)") : "Keep Awake";
            inhibition.inhibit(reason);
        }
    }

    function deactivate() {
        endTimeMs = 0;
        totalDurationMs = 0;
        ownedInhibition = false;
        if (inhibition.isManuallyInhibited) {
            inhibition.uninhibit();
        }
    }

    function toggle() {
        if (isAwake) {
            deactivate();
        } else {
            activate(Plasmoid.configuration.defaultDurationMinutes);
        }
    }

    function extendTimer(extraMinutes) {
        var mins = Math.max(1, Math.floor(extraMinutes || 15));
        if (!isAwake || endTimeMs <= 0) {
            return;
        }
        var addMs = mins * 60000;
        nowMs = Date.now();
        endTimeMs = Math.max(endTimeMs, nowMs) + addMs;
        totalDurationMs = Math.max(totalDurationMs, endTimeMs - nowMs);
    }

    function togglePopup() {
        const item = dialogLoader.item;
        if (item && typeof item["togglePrepared"] === "function") {
            item["togglePrepared"]();
        }
    }

    Component.onCompleted: {
        activeMinutes = Plasmoid.configuration.defaultDurationMinutes;
    }

    Component.onDestruction: {
        if (ownedInhibition && inhibition.isManuallyInhibited) {
            inhibition.uninhibit();
        }
    }

    Connections {
        target: Plasmoid
        function onActivated() {
            if (root.inPanel) {
                root.togglePopup();
            }
        }
    }

    PlasmaCore.Action {
        id: toggleAction
        text: root.isAwake ? i18n("Allow Sleep") : i18n("Keep Awake")
        icon.name: root.isAwake ? "system-suspend" : "preferences-desktop-screensaver"
        onTriggered: root.toggle()
    }

    PlasmaCore.Action {
        id: thirtyMinAction
        text: i18n("Keep Awake for 30 Minutes")
        icon.name: "chronometer"
        onTriggered: root.activate(30)
    }

    PlasmaCore.Action {
        id: oneHourAction
        text: i18n("Keep Awake for 1 Hour")
        icon.name: "chronometer"
        onTriggered: root.activate(60)
    }

    PlasmaCore.Action {
        id: indefiniteAction
        text: i18n("Keep Awake Indefinitely")
        icon.name: "preferences-desktop-screensaver"
        onTriggered: root.activate(0)
    }

    Plasmoid.contextualActions: [
        toggleAction,
        thirtyMinAction,
        oneHourAction,
        indefiniteAction
    ]

    fullRepresentation: RowLayout {
        id: rep
        spacing: 0

        readonly property int padLeft: Math.max(0, Plasmoid.configuration.panelPaddingLeft)
        readonly property int padRight: Math.max(0, Plasmoid.configuration.panelPaddingRight)

        Layout.minimumWidth: root.inPanel ? implicitWidth : 288
        Layout.minimumHeight: root.inPanel ? implicitHeight : 210
        Layout.preferredWidth: root.inPanel ? implicitWidth : (inlineView.implicitWidth + 24)
        Layout.preferredHeight: root.inPanel ? implicitHeight : (inlineView.implicitHeight + 24)
        Layout.maximumWidth: root.inPanel ? implicitWidth : Number.POSITIVE_INFINITY
        Layout.maximumHeight: root.inPanel ? implicitHeight : Number.POSITIVE_INFINITY
        Layout.fillWidth: !root.inPanel
        Layout.fillHeight: true

        // Outer spacing before button in panel
        Item {
            visible: root.inPanel && rep.padLeft > 0
            Layout.preferredWidth: rep.padLeft
            Layout.minimumWidth: rep.padLeft
            Layout.maximumWidth: rep.padLeft
            Layout.fillHeight: true
        }

        // Top-bar panel button
        QQC.AbstractButton {
            id: panelBtn
            visible: root.inPanel
            Layout.preferredWidth: implicitWidth
            Layout.minimumWidth: implicitWidth
            Layout.maximumWidth: implicitWidth
            Layout.fillHeight: true

            readonly property bool inTopBar: Plasmoid.location === PlasmaCore.Types.TopEdge
            readonly property color inkForeground: (inkLoader.status === Loader.Ready && inkLoader.item)
                ? inkLoader.item["foreground"]
                : Kirigami.Theme.textColor
            readonly property bool showTimer: root.isTimed
                && Plasmoid.configuration.showTimerInPanel
                && root.compactTimerText.length > 0

            implicitWidth: Math.max(30, Math.ceil(panelContent.implicitWidth) + (showTimer ? 16 : 14))
            implicitHeight: Math.max(24, Math.ceil(panelContent.implicitHeight) + 6)
            activeFocusOnTab: true
            hoverEnabled: true
            background: null
            contentItem: null
            Accessible.name: root.activeTooltipText

            Keys.onReturnPressed: clicked()
            onClicked: {
                tip.hideImmediately();
                if (Plasmoid.configuration.clickBehavior === "toggle") {
                    root.toggle();
                } else {
                    root.togglePopup();
                }
            }

            TapHandler {
                acceptedButtons: Qt.MiddleButton
                onTapped: {
                    tip.hideImmediately();
                    if (Plasmoid.configuration.clickBehavior === "toggle") {
                        root.togglePopup();
                    } else {
                        root.toggle();
                    }
                }
            }

            HoverHandler {
                id: pointer
            }

            // Optional Golden Gate / Tahoe WallpaperInk bridge
            Loader {
                id: inkLoader
                property bool failed: false
                active: root.useGlassStyle && panelBtn.inTopBar && !failed
                source: Qt.resolvedUrl("TahoeInkBridge.qml")
                onStatusChanged: if (status === Loader.Error) failed = true
            }

            Binding {
                target: inkLoader.item
                property: "targetItem"
                value: panelBtn
                when: inkLoader.item !== null
            }
            Binding {
                target: inkLoader.item
                property: "baseColor"
                value: Kirigami.Theme.textColor
                when: inkLoader.item !== null
            }
            Binding {
                target: inkLoader.item
                property: "active"
                value: panelBtn.inTopBar
                when: inkLoader.item !== null
            }

            // Translucent hover / selected / active pill capsule
            Rectangle {
                readonly property bool lightText: Kirigami.ColorUtils.brightnessForColor(Kirigami.Theme.textColor) === Kirigami.ColorUtils.Light
                anchors.centerIn: parent
                width: parent.width
                height: Math.min(parent.height, 24)
                radius: height / 2
                color: lightText ? "white" : "#e3e7ee"
                opacity: panelBtn.pressed ? 0.25 : 0.18
                visible: panelBtn.pressed || pointer.hovered || root.popupVisible || panelBtn.visualFocus
            }

            Loader {
                id: tipLoader
                property bool failed: false
                active: panelBtn.inTopBar && root.useGlassStyle && !failed
                source: Qt.resolvedUrl("TahoeToolTipBridge.qml")
                onStatusChanged: if (status === Loader.Error) failed = true
            }

            Binding {
                target: tipLoader.item
                property: "tipText"
                value: tip.mainText
                when: tipLoader.item !== null
            }

            PlasmaCore.ToolTipArea {
                id: tip
                anchors.fill: parent
                location: Plasmoid.location ?? PlasmaCore.Types.Floating
                active: panelBtn.inTopBar && !root.popupVisible
                mainText: root.activeTooltipText
                mainItem: (tipLoader.status === Loader.Ready) ? (tipLoader.item as Item) : null
            }

            RowLayout {
                id: panelContent
                anchors.centerIn: parent
                spacing: 5

                Item {
                    Layout.preferredWidth: 18
                    Layout.preferredHeight: 18

                    Kirigami.Icon {
                        anchors.centerIn: parent
                        width: 16
                        height: 16
                        roundToIconSize: false
                        source: root.panelIconSource
                        isMask: true
                        color: panelBtn.inkForeground
                        opacity: root.isAwake ? 1.0 : 0.85
                    }

                    // Warm amber indicator dot when Keep Awake is active
                    Rectangle {
                        visible: root.isAwake && Plasmoid.configuration.highlightActiveIcon
                        width: 5
                        height: 5
                        radius: 2.5
                        color: "#ff9f0a"
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.rightMargin: -1
                        anchors.topMargin: 0
                        border.width: 0.5
                        border.color: Qt.rgba(0, 0, 0, 0.28)
                    }
                }

                QQC.Label {
                    visible: panelBtn.showTimer
                    text: root.compactTimerText
                    color: panelBtn.inkForeground
                    font.family: "SF Pro Text"
                    font.pixelSize: 11
                    font.weight: Font.Medium
                    font.features: ({ "tnum": 1 })
                }
            }
        }

        // Outer spacing after button in panel
        Item {
            visible: root.inPanel && rep.padRight > 0
            Layout.preferredWidth: rep.padRight
            Layout.minimumWidth: rep.padRight
            Layout.maximumWidth: rep.padRight
            Layout.fillHeight: true
        }

        // Desktop / plasmawindowed Golden Gate Liquid Glass card
        Rectangle {
            id: inlineCard
            visible: !root.inPanel
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumWidth: 288
            Layout.minimumHeight: inlineView.implicitHeight + 24
            implicitWidth: inlineView.implicitWidth + 24
            implicitHeight: inlineView.implicitHeight + 24

            readonly property string appearanceCfg: Plasmoid.configuration.glassAppearance
            readonly property bool systemLight: Kirigami.ColorUtils.brightnessForColor(Kirigami.Theme.textColor) === Kirigami.ColorUtils.Dark
            readonly property bool lightMode: appearanceCfg === "light" || (appearanceCfg === "auto" && systemLight)
            readonly property color inkColor: lightMode ? "#121216" : "#ffffff"

            radius: 20
            color: lightMode ? Qt.rgba(1, 1, 1, 0.68) : Qt.rgba(0.08, 0.09, 0.12, 0.58)

            // Subtle vertical Liquid Glass sheen
            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                gradient: Gradient {
                    orientation: Gradient.Vertical
                    GradientStop {
                        position: 0.0
                        color: Qt.rgba(1, 1, 1, inlineCard.lightMode ? 0.28 : 0.12)
                    }
                    GradientStop {
                        position: 0.45
                        color: Qt.rgba(1, 1, 1, inlineCard.lightMode ? 0.05 : 0.02)
                    }
                    GradientStop {
                        position: 1.0
                        color: Qt.rgba(1, 1, 1, inlineCard.lightMode ? 0.14 : 0.05)
                    }
                }
            }

            LiquidGlassRim {
                anchors.fill: parent
                z: 10
                cornerRadius: parent.radius
                lineWidth: 1.0
                lightMode: inlineCard.lightMode
                glowStrength: 0.9
            }

            AwakeView {
                id: inlineView
                anchors.fill: parent
                anchors.margins: 12
                desktopMode: true
                isAwake: root.isAwake
                selectedMinutes: root.activeMinutes
                totalDurationMs: root.totalDurationMs
                endTimeMs: root.endTimeMs
                nowMs: root.nowMs
                iconStyle: Plasmoid.configuration.iconStyle
                otherInhibitions: root.otherInhibitions
                lightMode: inlineCard.lightMode
                inkColor: inlineCard.inkColor
                hasError: inhibition.isManuallyInhibitedError
                onToggleRequested: root.toggle()
                onSelectDurationRequested: function(minutes) {
                    root.activate(minutes);
                }
                onExtendRequested: function(extraMinutes) {
                    root.extendTimer(extraMinutes);
                }
                onConfigureRequested: Plasmoid.internalAction("configure").trigger()
            }
        }
    }

    // Floating popover loader (Golden Gate Liquid Glass with stock Plasma fallback)
    Loader {
        id: dialogLoader
        property bool forceFallback: false

        source: (root.useGlassStyle && !forceFallback)
            ? Qt.resolvedUrl("GoldenGateDialogBridge.qml")
            : Qt.resolvedUrl("FallbackDialogBridge.qml")

        onStatusChanged: {
            if (status === Loader.Error && !forceFallback) {
                forceFallback = true;
            }
        }
    }

    Binding {
        target: dialogLoader.item
        property: "visualParentItem"
        value: root
        when: dialogLoader.item !== null
    }
    Binding {
        target: dialogLoader.item
        property: "isAwake"
        value: root.isAwake
        when: dialogLoader.item !== null
    }
    Binding {
        target: dialogLoader.item
        property: "selectedMinutes"
        value: root.activeMinutes
        when: dialogLoader.item !== null
    }
    Binding {
        target: dialogLoader.item
        property: "totalDurationMs"
        value: root.totalDurationMs
        when: dialogLoader.item !== null
    }
    Binding {
        target: dialogLoader.item
        property: "endTimeMs"
        value: root.endTimeMs
        when: dialogLoader.item !== null
    }
    Binding {
        target: dialogLoader.item
        property: "nowMs"
        value: root.nowMs
        when: dialogLoader.item !== null
    }
    Binding {
        target: dialogLoader.item
        property: "iconStyle"
        value: Plasmoid.configuration.iconStyle
        when: dialogLoader.item !== null
    }
    Binding {
        target: dialogLoader.item
        property: "otherInhibitions"
        value: root.otherInhibitions
        when: dialogLoader.item !== null
    }
    Binding {
        target: dialogLoader.item
        property: "hasError"
        value: inhibition.isManuallyInhibitedError
        when: dialogLoader.item !== null
    }

    Connections {
        target: dialogLoader.item
        ignoreUnknownSignals: true

        function onToggleRequested() {
            root.toggle();
        }
        function onSelectDurationRequested(minutes) {
            root.activate(minutes);
        }
        function onExtendRequested(extraMinutes) {
            root.extendTimer(extraMinutes);
        }
        function onConfigureRequested() {
            Plasmoid.internalAction("configure").trigger();
        }
        function onOpened() {
            root.nowMs = Date.now();
        }
    }
}
