import QtQuick
import QtQuick.Controls as QQC
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

KCM.SimpleKCM {
    id: configPage

    property string cfg_clickBehavior: "menu"
    property int cfg_defaultDurationMinutes: 0
    property string cfg_iconStyle: "coffee"
    property bool cfg_showTimerInPanel: true
    property bool cfg_highlightActiveIcon: true
    property string cfg_glassAppearance: "auto"
    property int cfg_panelPaddingLeft: 2
    property int cfg_panelPaddingRight: 2

    readonly property var clickOptions: [
        { label: i18n("Open Golden Gate menu"), value: "menu" },
        { label: i18n("Toggle Keep Awake immediately"), value: "toggle" }
    ]

    readonly property var durationOptions: [
        { label: i18n("Indefinitely"), value: 0 },
        { label: i18n("15 minutes"), value: 15 },
        { label: i18n("30 minutes"), value: 30 },
        { label: i18n("1 hour"), value: 60 },
        { label: i18n("2 hours"), value: 120 },
        { label: i18n("4 hours"), value: 240 }
    ]

    readonly property var iconOptions: [
        { label: i18n("Coffee Cup"), value: "coffee" },
        { label: i18n("Eye"), value: "eye" },
        { label: i18n("Sun / Moon"), value: "sun" }
    ]

    readonly property var appearanceOptions: [
        { label: i18n("Auto (Golden Gate Liquid Glass)"), value: "auto" },
        { label: i18n("Dark Liquid Glass"), value: "dark" },
        { label: i18n("Light Liquid Glass"), value: "light" },
        { label: i18n("Standard Plasma Dialog"), value: "plasma" }
    ]

    function indexForValue(list, value) {
        for (let i = 0; i < list.length; i++) {
            if (list[i].value === value) {
                return i;
            }
        }
        return 0;
    }

    Kirigami.FormLayout {
        QQC.ComboBox {
            id: clickCombo
            Kirigami.FormData.label: i18n("Left-click action:")
            model: configPage.clickOptions
            textRole: "label"
            currentIndex: configPage.indexForValue(configPage.clickOptions, configPage.cfg_clickBehavior)
            onActivated: configPage.cfg_clickBehavior = configPage.clickOptions[currentIndex].value
        }

        QQC.Label {
            text: i18n("Middle-click always performs the opposite action.")
            opacity: 0.65
            font.pointSize: Kirigami.Theme.smallFont.pointSize
        }

        QQC.ComboBox {
            id: durationCombo
            Kirigami.FormData.label: i18n("Default duration:")
            model: configPage.durationOptions
            textRole: "label"
            currentIndex: configPage.indexForValue(configPage.durationOptions, configPage.cfg_defaultDurationMinutes)
            onActivated: configPage.cfg_defaultDurationMinutes = configPage.durationOptions[currentIndex].value
        }

        Item {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Appearance")
        }

        QQC.ComboBox {
            id: iconCombo
            Kirigami.FormData.label: i18n("Menu bar icon:")
            model: configPage.iconOptions
            textRole: "label"
            currentIndex: configPage.indexForValue(configPage.iconOptions, configPage.cfg_iconStyle)
            onActivated: configPage.cfg_iconStyle = configPage.iconOptions[currentIndex].value
        }

        QQC.CheckBox {
            Kirigami.FormData.label: i18n("Active state:")
            text: i18n("Show amber indicator dot when active")
            checked: configPage.cfg_highlightActiveIcon
            onToggled: configPage.cfg_highlightActiveIcon = checked
        }

        QQC.CheckBox {
            text: i18n("Show countdown timer next to the icon")
            checked: configPage.cfg_showTimerInPanel
            onToggled: configPage.cfg_showTimerInPanel = checked
        }

        QQC.ComboBox {
            id: appearanceCombo
            Kirigami.FormData.label: i18n("Glass theme:")
            model: configPage.appearanceOptions
            textRole: "label"
            currentIndex: configPage.indexForValue(configPage.appearanceOptions, configPage.cfg_glassAppearance)
            onActivated: configPage.cfg_glassAppearance = configPage.appearanceOptions[currentIndex].value
        }

        Item {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Panel Spacing")
        }

        QQC.SpinBox {
            Kirigami.FormData.label: i18n("Left padding (px):")
            from: 0
            to: 24
            value: configPage.cfg_panelPaddingLeft
            onValueModified: configPage.cfg_panelPaddingLeft = value
        }

        QQC.SpinBox {
            Kirigami.FormData.label: i18n("Right padding (px):")
            from: 0
            to: 24
            value: configPage.cfg_panelPaddingRight
            onValueModified: configPage.cfg_panelPaddingRight = value
        }
    }
}
