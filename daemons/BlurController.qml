import QtQuick
import Quickshell
import Caelestia.Config
import Caelestia.Scheme
import qs.services

Scope {
    id: root

    property bool cooldownPending
    property real lastBaseTransparency

    function toHyprRgba(c: color, alphaHex: string): string {
        const hex = c.toString().replace("#", "");
        const rgb = hex.length === 8 ? hex.slice(2) : hex;
        return `rgba(${rgb}${alphaHex})`;
    }

    function syncBorderColours(): void {
        const active1 = toHyprRgba(Colours.palette.primary, "ff");
        const active2 = toHyprRgba(Colours.palette.tertiary, "ff");
        const inactive = toHyprRgba(Colours.palette.outlineVariant, "aa");
        const secondary = toHyprRgba(Colours.palette.secondary, "ff");
        const container = toHyprRgba(Colours.palette.primaryContainer, "ff");
        const cmd = `eval hl.config({ general = { col = { active_border = { colors = { "${active1}", "${active2}" }, angle = 45 }, inactive_border = "${inactive}" } }, group = { col = { border_active = "${secondary}", border_inactive = "${inactive}", border_locked_active = "${container}", border_locked_inactive = "${inactive}" }, groupbar = { col = { active = "${active1}", inactive = "${inactive}", locked_active = "${container}", locked_inactive = "${inactive}" } } } })`;
        Hypr.extras.batchMessage([cmd]);
    }

    function reloadHyprRules(): void {
        const rule = `eval hl.layer_rule({ match = { namespace = "caelestia-drawers" }, %1 = %2 })`;
        const blur = Tokens.transparency.enabled && Tokens.transparency.blurEnabled;
        Hypr.extras.batchMessage([rule.arg("blur").arg(blur), rule.arg("ignore_alpha").arg(Math.max(0, Tokens.transparency.base - 0.03))]);
        syncBorderColours();
    }

    function requestReloadHyprRules(): void {
        if (cooldownTimer.running) {
            cooldownPending = true;
        } else {
            reloadHyprRules();
            cooldownTimer.restart();
        }
    }

    Component.onCompleted: root.requestReloadHyprRules()

    Connections {
        function onConfigReloaded(): void {
            root.reloadHyprRules();
        }

        target: Hypr
    }

    Connections {
        function onChanged(): void {
            root.syncBorderColours();
        }

        target: Colours.palette
    }

    Connections {
        function onEnabledChanged(): void {
            if (enabled)
                root.requestReloadHyprRules();
            else
                cAnimCompleteTimer.start();
        }

        function onBlurEnabledChanged(): void {
            root.requestReloadHyprRules();
        }

        function onBaseChanged(): void {
            if (root.lastBaseTransparency > Tokens.transparency.base)
                root.requestReloadHyprRules();
            else
                cAnimCompleteTimer.start();
            root.lastBaseTransparency = Tokens.transparency.base;
        }

        target: Tokens.transparency
    }

    Timer {
        id: cooldownTimer

        interval: 30
        onTriggered: {
            if (root.cooldownPending) {
                root.cooldownPending = false;
                root.reloadHyprRules();
                restart();
            }
        }
    }

    Timer {
        id: cAnimCompleteTimer

        interval: Tokens.anim.durations.expressiveSlowEffects
        onTriggered: root.requestReloadHyprRules()
    }
}
