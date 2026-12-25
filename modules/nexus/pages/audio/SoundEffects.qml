pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Caelestia.Config
import Caelestia.I18n
import Caelestia.Scheme
import qs.components
import qs.components.controls
import qs.services
import qs.utils
import qs.modules.nexus.common

PageBase {
    id: root

    title: Tr.tr("Sound effects")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        Variants {
            id: themeVariants

            model: Sounds.availableThemes

            MenuItem {
                required property string modelData

                text: modelData
                icon: modelData === GlobalConfig.sounds.theme ? "check" : ""
                activeIcon: "music_note"
            }
        }

        // General
        SectionHeader {
            first: true
            text: Tr.tr("General")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Enable sound effects")
            subtext: Tr.tr("Play system sound effects for shell events")
            checked: GlobalConfig.sounds.enabled
            onToggled: GlobalConfig.sounds.enabled = checked
        }

        SelectRow {
            label: Tr.tr("Sound theme")
            subtext: Tr.tr("Installed XDG sound theme under /usr/share/sounds")
            enabled: GlobalConfig.sounds.enabled
            menuItems: themeVariants.instances
            active: menuItems.find(i => i.text === GlobalConfig.sounds.theme) ?? null
            fallbackIcon: "music_note"
            fallbackText: GlobalConfig.sounds.theme || "ocean"
            onSelected: item => GlobalConfig.sounds.theme = item.text
        }

        SliderRow {
            icon: Icons.getVolumeIcon(GlobalConfig.sounds.volume, !GlobalConfig.sounds.enabled || GlobalConfig.sounds.volume <= 0)
            label: Tr.tr("Effects volume")
            valueLabel: Strings.percentOne(value)
            value: GlobalConfig.sounds.volume
            enabled: GlobalConfig.sounds.enabled
            onMoved: v => {
                GlobalConfig.sounds.volume = v;
                Sounds.playTest("audio-volume-change");
            }
        }

        RowButton {
            last: true
            icon: "play_arrow"
            text: Tr.tr("Preview theme sound")
            subtext: Tr.tr("Play theme demo sound with current volume")
            disabled: !GlobalConfig.sounds.enabled
            onClicked: Sounds.playTest("theme-demo")
        }

        // Event groups
        SectionHeader {
            text: Tr.tr("Event sounds")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Notifications")
            subtext: Tr.tr("Play sound for incoming notifications (respects Do Not Disturb)")
            enabled: GlobalConfig.sounds.enabled
            checked: GlobalConfig.sounds.notifications
            onToggled: GlobalConfig.sounds.notifications = checked
        }

        ToggleRow {
            text: Tr.tr("Transient notifications")
            subtext: Tr.tr("Also play sound for temporary transient notifications")
            enabled: GlobalConfig.sounds.enabled && GlobalConfig.sounds.notifications
            checked: GlobalConfig.sounds.transientNotifications
            onToggled: GlobalConfig.sounds.transientNotifications = checked
        }

        ToggleRow {
            text: Tr.tr("Volume changes")
            subtext: Tr.tr("Play feedback blip when adjusting output volume")
            enabled: GlobalConfig.sounds.enabled
            checked: GlobalConfig.sounds.volumeChange
            onToggled: GlobalConfig.sounds.volumeChange = checked
        }

        ToggleRow {
            text: Tr.tr("Power & battery")
            subtext: Tr.tr("Charger plug/unplug, low battery, and battery full")
            enabled: GlobalConfig.sounds.enabled
            checked: GlobalConfig.sounds.power
            onToggled: GlobalConfig.sounds.power = checked
        }

        ToggleRow {
            text: Tr.tr("Devices")
            subtext: Tr.tr("USB, audio hardware, and Bluetooth connect/disconnect")
            enabled: GlobalConfig.sounds.enabled
            checked: GlobalConfig.sounds.devices
            onToggled: GlobalConfig.sounds.devices = checked
        }

        ToggleRow {
            text: Tr.tr("Session & lock screen")
            subtext: Tr.tr("Login, logout, lock/unlock, and authentication errors")
            enabled: GlobalConfig.sounds.enabled
            checked: GlobalConfig.sounds.session
            onToggled: GlobalConfig.sounds.session = checked
        }

        ToggleRow {
            last: true
            text: Tr.tr("Screenshot & recording")
            subtext: Tr.tr("Screen capture shutter and recording start/stop")
            enabled: GlobalConfig.sounds.enabled
            checked: GlobalConfig.sounds.screenshot
            onToggled: GlobalConfig.sounds.screenshot = checked
        }
    }
}
