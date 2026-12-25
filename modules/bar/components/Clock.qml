pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import Caelestia.I18n
import Caelestia.Scheme
import qs.components
import qs.services

StyledRect {
    id: root

    readonly property color colour: Colours.palette.tertiary
    readonly property int padding: Config.bar.clock.background ? Tokens.padding.medium : Tokens.padding.extraSmall
    readonly property var font: Tokens.font.body.builders.small.scale(1.1)

    implicitHeight: Math.max(28, Tokens.sizes.bar.innerWidth - 8)
    implicitWidth: layout.implicitWidth + root.padding * 2

    color: Config.bar.clock.background ? Colours.tPalette.surfaceContainer : Qt.alpha(Colours.tPalette.surfaceContainer, 0)
    radius: Tokens.rounding.full

    RowLayout {
        id: layout

        anchors.centerIn: parent
        spacing: Tokens.spacing.small

        Loader {
            Layout.alignment: Qt.AlignVCenter
            asynchronous: true
            active: Config.bar.clock.showIcon
            visible: active

            sourceComponent: MaterialIcon {
                text: "calendar_month"
                color: root.colour
            }
        }

        Loader {
            Layout.alignment: Qt.AlignVCenter
            asynchronous: true
            active: Config.bar.clock.showDate
            visible: active

            sourceComponent: RowLayout {
                spacing: Tokens.spacing.extraSmall

                StyledText {
                    Layout.alignment: Qt.AlignVCenter
                    text: Time.format("ddd d")
                    font: Tokens.font.body.builders.small.scale(0.95).build()
                    color: root.colour
                }

                StyledRect {
                    Layout.alignment: Qt.AlignVCenter
                    Layout.leftMargin: Tokens.padding.extraSmall / 2
                    Layout.rightMargin: Tokens.padding.extraSmall / 2
                    implicitWidth: 1
                    implicitHeight: Tokens.sizes.bar.innerWidth * 0.45
                    color: Colours.palette.outlineVariant
                }
            }
        }

        StyledText {
            Layout.alignment: Qt.AlignVCenter
            text: Config.bar.clock.showSeconds ? `${Time.hourStr}:${Time.minuteStr}:${Time.format("ss")}` : `${Time.hourStr}:${Time.minuteStr}`
            font: root.font.build()
            color: root.colour
        }

        Loader {
            Layout.alignment: Qt.AlignVCenter
            asynchronous: true
            active: Units.twelveHourClock
            visible: active

            sourceComponent: StyledText {
                text: Time.amPmStr.toLowerCase()
                font: Tokens.font.body.builders.small.scale(0.9).build()
                color: root.colour
            }
        }
    }
}
