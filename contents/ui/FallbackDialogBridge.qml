import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore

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
        dialog.visible = !dialog.visible;
    }

    function close() {
        dialog.visible = false;
    }

    PlasmaCore.Dialog {
        id: dialog
        type: PlasmaCore.Dialog.AppletPopup
        flags: Qt.WindowStaysOnTopHint
        backgroundHints: PlasmaCore.Dialog.StandardBackground
        hideOnWindowDeactivate: true
        visible: false
        visualParent: bridge.visualParentItem
        location: PlasmaCore.Types.Floating

        onVisibleChanged: {
            if (visible) {
                bridge.opened();
                requestActivate();
                fallbackView.focusDefault();
            }
        }

        mainItem: Item {
            readonly property bool lightMode: Kirigami.ColorUtils.brightnessForColor(Kirigami.Theme.textColor) === Kirigami.ColorUtils.Dark
            implicitWidth: fallbackView.implicitWidth + 24
            implicitHeight: fallbackView.implicitHeight + 24

            AwakeView {
                id: fallbackView
                anchors.fill: parent
                anchors.margins: 12
                isAwake: bridge.isAwake
                selectedMinutes: bridge.selectedMinutes
                totalDurationMs: bridge.totalDurationMs
                endTimeMs: bridge.endTimeMs
                nowMs: bridge.nowMs
                iconStyle: bridge.iconStyle
                otherInhibitions: bridge.otherInhibitions
                lightMode: parent.lightMode
                inkColor: Kirigami.Theme.textColor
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
