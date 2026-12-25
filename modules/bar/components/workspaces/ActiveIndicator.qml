pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Config
import Caelestia.Scheme
import qs.components
import qs.components.effects

StyledRect {
    id: root

    required property Workspace activeWs
    required property Item mask
    property alias contentColour: colouriser.colorizationColor

    property real start
    property real end

    function runAnim(): void {
        if (!activeWs)
            return;

        const newStart = activeWs.x;
        const goingLeft = newStart < start;
        const leadingDuration = Tokens.anim.durations.expressiveDefaultSpatial;
        const trailingDuration = leadingDuration * (Config.bar.workspaces.activeTrail ? 1.5 : 1);

        startAnim.stop();
        endAnim.stop();
        startAnim.to = newStart;
        endAnim.to = newStart + activeWs.width;
        startAnim.duration = goingLeft ? leadingDuration : trailingDuration;
        endAnim.duration = goingLeft ? trailingDuration : leadingDuration;
        startAnim.start();
        endAnim.start();
    }

    onActiveWsChanged: runAnim()
    Component.onCompleted: runAnim()

    clip: true
    x: start + mask.x
    anchors.top: parent?.top
    anchors.bottom: parent?.bottom
    implicitWidth: Math.max(0, end - start)
    radius: Tokens.rounding.full
    color: Colours.palette.primary

    Anim on start {
        id: startAnim
    }

    Anim on end {
        id: endAnim
    }

    Connections {
        function onXChanged(): void {
            root.runAnim();
        }

        function onWidthChanged(): void {
            root.runAnim();
        }

        target: root.activeWs ?? null
    }

    Colouriser {
        id: colouriser

        source: root.mask
        sourceColor: Colours.palette.onSurface
        colorizationColor: Colours.palette.onPrimary

        x: -parent.start
        y: 0
        implicitWidth: root.mask.width
        implicitHeight: root.mask.height

        anchors.verticalCenter: parent.verticalCenter
    }
}
