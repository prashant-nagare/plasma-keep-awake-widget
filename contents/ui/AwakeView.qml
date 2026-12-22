pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "AwakeLogic.js" as AwakeLogic

Item {
    id: view

    property bool isAwake: false
    property int selectedMinutes: 0
    property double totalDurationMs: 0
    property double endTimeMs: 0
    property double nowMs: Date.now()
    property string iconStyle: "coffee"
    property var otherInhibitions: []
    property bool lightMode: false
    property color inkColor: "#ffffff"
    property bool desktopMode: false
    property bool hasError: false

    signal toggleRequested()
    signal selectDurationRequested(int minutes)
    signal extendRequested(int extraMinutes)
    signal configureRequested()

    readonly property bool useCurveText: GraphicsInfo.api !== GraphicsInfo.Software
    readonly property bool isTimed: isAwake && endTimeMs > 0
    readonly property real remainingMs: isTimed ? Math.max(0, endTimeMs - nowMs) : 0
    readonly property real progressFraction: (isTimed && totalDurationMs > 0)
        ? Math.max(0.0, Math.min(1.0, remainingMs / totalDurationMs))
        : 0.0
    readonly property string iconSource: {
        var base = "cup";
        if (iconStyle === "eye") {
            base = "eye";
        } else if (iconStyle === "sun") {
            base = "sun";
        }
        return Qt.resolvedUrl("icons/" + base + (isAwake ? "-on.svg" : "-off.svg"));
    }

    implicitWidth: 288
    implicitHeight: layout.implicitHeight

    function focusDefault() {
        masterSwitch.forceActiveFocus();
    }

    ColumnLayout {
        id: layout
        width: parent.width
        spacing: 8

        // ── Header row (macOS Golden Gate / Tahoe MacSwitchHeader style) ──
        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            Layout.rightMargin: 4
            Layout.topMargin: 2
            spacing: 10

            // Circular status badge
            Rectangle {
                Layout.preferredWidth: 32
                Layout.preferredHeight: 32
                Layout.alignment: Qt.AlignVCenter
                radius: 16
                color: view.isAwake
                    ? "#ff9f0a"
                    : (view.lightMode ? Qt.rgba(0, 0, 0, 0.09) : Qt.rgba(1, 1, 1, 0.16))
                border.width: 1
                border.color: view.isAwake
                    ? Qt.rgba(1, 1, 1, 0.28)
                    : (view.lightMode ? Qt.rgba(0, 0, 0, 0.08) : Qt.rgba(1, 1, 1, 0.16))

                Behavior on color {
                    ColorAnimation { duration: 150 }
                }

                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: 17
                    height: 17
                    roundToIconSize: false
                    source: view.iconSource
                    isMask: true
                    color: view.isAwake ? "#1d1d1f" : view.inkColor
                    opacity: view.isAwake ? 1.0 : 0.85
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 1

                QQC.Label {
                    Layout.fillWidth: true
                    text: i18n("Keep Awake")
                    color: view.inkColor
                    renderType: view.useCurveText ? Text.CurveRendering : Text.QtRendering
                    font.family: "SF Pro Text"
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }

                QQC.Label {
                    Layout.fillWidth: true
                    text: AwakeLogic.buildStatusSubtitle(view.isAwake, view.endTimeMs, view.nowMs)
                    color: view.inkColor
                    opacity: 0.68
                    renderType: view.useCurveText ? Text.CurveRendering : Text.QtRendering
                    font.family: "SF Pro Text"
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }

                QQC.Label {
                    Layout.fillWidth: true
                    visible: view.isTimed
                    text: AwakeLogic.formatEndTime(view.endTimeMs)
                    color: view.inkColor
                    opacity: 0.52
                    renderType: view.useCurveText ? Text.CurveRendering : Text.QtRendering
                    font.family: "SF Pro Text"
                    font.pixelSize: 10
                    font.features: ({ "tnum": 1 })
                    elide: Text.ElideRight
                }
            }

            // Native macOS pill toggle switch (matches MacSwitchHeader.qml)
            QQC.AbstractButton {
                id: masterSwitch
                Layout.preferredWidth: 50
                Layout.preferredHeight: 24
                Layout.alignment: Qt.AlignVCenter
                checkable: true
                checked: view.isAwake
                hoverEnabled: true
                activeFocusOnTab: true
                Accessible.name: i18n("Keep screen awake")
                Accessible.checked: view.isAwake
                onClicked: view.toggleRequested()
                Keys.onReturnPressed: view.toggleRequested()

                background: Rectangle {
                    radius: 12
                    color: view.isAwake
                        ? "#008aff"
                        : (view.lightMode ? Qt.rgba(0, 0, 0, 0.18) : Qt.rgba(1, 1, 1, 0.22))
                    border.width: masterSwitch.visualFocus ? 1.5 : 0
                    border.color: "#ffffff"

                    Behavior on color {
                        ColorAnimation { duration: 140 }
                    }

                    Rectangle {
                        x: view.isAwake ? parent.width - width - 2 : 2
                        y: 2
                        width: 30
                        height: 20
                        radius: 10
                        color: "#ffffff"

                        Behavior on x {
                            NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
                        }
                    }
                }
            }
        }

        // Hairline divider
        Rectangle {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            Layout.rightMargin: 4
            implicitHeight: 1
            color: view.inkColor
            opacity: 0.14
        }

        // ── Duration presets ──────────────────────────────────────────────
        QQC.Label {
            Layout.leftMargin: 4
            Layout.rightMargin: 4
            text: i18n("Duration")
            color: view.inkColor
            opacity: 0.60
            renderType: view.useCurveText ? Text.CurveRendering : Text.QtRendering
            font.family: "SF Pro Text"
            font.pixelSize: 12
            font.weight: Font.DemiBold
        }

        GridLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            Layout.rightMargin: 4
            columns: 3
            rowSpacing: 6
            columnSpacing: 6

            Repeater {
                model: AwakeLogic.PRESETS

                delegate: QQC.AbstractButton {
                    id: presetBtn
                    required property var modelData

                    readonly property bool isSelected: view.isAwake && view.selectedMinutes === modelData.minutes
                    readonly property bool isDefault: !view.isAwake && view.selectedMinutes === modelData.minutes

                    Layout.fillWidth: true
                    Layout.preferredHeight: 32
                    hoverEnabled: true
                    activeFocusOnTab: true
                    Accessible.name: modelData.label
                    Accessible.checkable: true
                    Accessible.checked: isSelected
                    onClicked: view.selectDurationRequested(modelData.minutes)

                    background: Rectangle {
                        radius: 10
                        color: {
                            if (presetBtn.isSelected) {
                                return presetBtn.hovered ? "#1a96ff" : "#008aff";
                            }
                            if (view.lightMode) {
                                return presetBtn.down
                                    ? Qt.rgba(0, 0, 0, 0.16)
                                    : (presetBtn.hovered ? Qt.rgba(0, 0, 0, 0.11) : Qt.rgba(0, 0, 0, 0.06));
                            }
                            return presetBtn.down
                                ? Qt.rgba(1, 1, 1, 0.24)
                                : (presetBtn.hovered ? Qt.rgba(1, 1, 1, 0.18) : Qt.rgba(1, 1, 1, 0.11));
                        }
                        border.width: 1
                        border.color: {
                            if (presetBtn.isSelected) {
                                return Qt.rgba(1, 1, 1, 0.32);
                            }
                            if (presetBtn.isDefault) {
                                return view.lightMode ? Qt.rgba(0, 138/255, 1, 0.45) : Qt.rgba(1, 1, 1, 0.28);
                            }
                            return view.lightMode ? Qt.rgba(0, 0, 0, 0.08) : Qt.rgba(1, 1, 1, 0.14);
                        }

                        Behavior on color {
                            ColorAnimation { duration: 120 }
                        }
                    }

                    contentItem: QQC.Label {
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: presetBtn.modelData.label
                        color: presetBtn.isSelected ? "#ffffff" : view.inkColor
                        renderType: view.useCurveText ? Text.CurveRendering : Text.QtRendering
                        font.family: "SF Pro Text"
                        font.pixelSize: 12
                        font.weight: presetBtn.isSelected ? Font.DemiBold : Font.Medium
                        elide: Text.ElideRight
                    }
                }
            }
        }

        // ── Timed countdown progress bar + quick extend (+15m) ────────────
        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            Layout.rightMargin: 4
            Layout.topMargin: 2
            visible: view.isTimed
            spacing: 8

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 4
                Layout.alignment: Qt.AlignVCenter
                radius: 2
                color: view.lightMode ? Qt.rgba(0, 0, 0, 0.14) : Qt.rgba(1, 1, 1, 0.18)

                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: Math.max(4, Math.round(parent.width * view.progressFraction))
                    radius: 2
                    color: "#008aff"

                    Behavior on width {
                        NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
                    }
                }
            }

            QQC.AbstractButton {
                id: extendBtn
                Layout.preferredWidth: extendLbl.implicitWidth + 14
                Layout.preferredHeight: 22
                hoverEnabled: true
                Accessible.name: i18n("Add 15 minutes")
                onClicked: view.extendRequested(15)

                background: Rectangle {
                    radius: 11
                    color: view.lightMode
                        ? (extendBtn.hovered ? Qt.rgba(0, 0, 0, 0.12) : Qt.rgba(0, 0, 0, 0.06))
                        : (extendBtn.hovered ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(1, 1, 1, 0.12))
                    border.width: 1
                    border.color: view.lightMode ? Qt.rgba(0, 0, 0, 0.08) : Qt.rgba(1, 1, 1, 0.16)
                }

                contentItem: QQC.Label {
                    id: extendLbl
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: "+15m"
                    color: view.inkColor
                    renderType: view.useCurveText ? Text.CurveRendering : Text.QtRendering
                    font.family: "SF Pro Text"
                    font.pixelSize: 11
                    font.weight: Font.Medium
                    font.features: ({ "tnum": 1 })
                }
            }
        }

        // ── Error banner ──────────────────────────────────────────────────
        Rectangle {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            Layout.rightMargin: 4
            implicitHeight: errorLbl.implicitHeight + 10
            visible: view.hasError
            radius: 8
            color: Qt.rgba(1, 0.23, 0.19, 0.20)
            border.width: 1
            border.color: Qt.rgba(1, 0.23, 0.19, 0.40)

            QQC.Label {
                id: errorLbl
                anchors.fill: parent
                anchors.margins: 5
                wrapMode: Text.WordWrap
                text: i18n("Power management inhibition unavailable")
                color: view.inkColor
                renderType: view.useCurveText ? Text.CurveRendering : Text.QtRendering
                font.family: "SF Pro Text"
                font.pixelSize: 11
            }
        }

        // ── Other active app inhibitions ──────────────────────────────────
        Rectangle {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            Layout.rightMargin: 4
            visible: view.otherInhibitions && view.otherInhibitions.length > 0
            implicitHeight: 1
            color: view.inkColor
            opacity: 0.14
        }

        QQC.Label {
            Layout.leftMargin: 4
            Layout.rightMargin: 4
            visible: view.otherInhibitions && view.otherInhibitions.length > 0
            text: i18n("Also Keeping Awake")
            color: view.inkColor
            opacity: 0.60
            renderType: view.useCurveText ? Text.CurveRendering : Text.QtRendering
            font.family: "SF Pro Text"
            font.pixelSize: 12
            font.weight: Font.DemiBold
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            Layout.rightMargin: 4
            visible: view.otherInhibitions && view.otherInhibitions.length > 0
            spacing: 4

            Repeater {
                model: view.otherInhibitions

                delegate: RowLayout {
                    id: inhibitionRow
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: 6

                    Rectangle {
                        Layout.preferredWidth: 6
                        Layout.preferredHeight: 6
                        Layout.alignment: Qt.AlignVCenter
                        radius: 3
                        color: "#34c759"
                    }

                    QQC.Label {
                        Layout.fillWidth: true
                        text: inhibitionRow.modelData.reason && inhibitionRow.modelData.reason.length > 0
                            ? (inhibitionRow.modelData.displayName + " — " + inhibitionRow.modelData.reason)
                            : inhibitionRow.modelData.displayName
                        color: view.inkColor
                        opacity: 0.78
                        renderType: view.useCurveText ? Text.CurveRendering : Text.QtRendering
                        font.family: "SF Pro Text"
                        font.pixelSize: 11
                        elide: Text.ElideRight
                    }
                }
            }
        }

        // ── Footer divider + Settings link (matches BatteryView.qml) ─────
        Rectangle {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            Layout.rightMargin: 4
            implicitHeight: 1
            color: view.inkColor
            opacity: 0.14
        }

        QQC.AbstractButton {
            id: settingsBtn
            Layout.fillWidth: true
            Layout.preferredHeight: 32
            hoverEnabled: true
            activeFocusOnTab: true
            Accessible.name: i18n("Widget Settings")
            onClicked: view.configureRequested()

            background: Rectangle {
                radius: 8
                color: view.inkColor
                opacity: settingsBtn.hovered || settingsBtn.activeFocus ? 0.10 : 0
            }

            contentItem: QQC.Label {
                leftPadding: 6
                rightPadding: 6
                verticalAlignment: Text.AlignVCenter
                text: i18n("Widget Settings…")
                color: view.inkColor
                opacity: settingsBtn.hovered ? 1.0 : 0.85
                renderType: view.useCurveText ? Text.CurveRendering : Text.QtRendering
                font.family: "SF Pro Text"
                font.pixelSize: 13
            }
        }
    }
}
