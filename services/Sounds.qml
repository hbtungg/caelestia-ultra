pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import Quickshell.Services.Notifications
import Caelestia.Config
import Caelestia.Services

Singleton {
    id: root

    property bool ready: false
    property bool indexed: false
    property bool pendingLogin: false
    property list<string> availableThemes: ["ocean"]

    property var _themeFiles: ({})
    property var _fallbackFiles: ({})
    property var _lastPlayed: ({})

    function resolveSound(name: string): string {
        if (!name)
            return "";
        const key = name.endsWith(".oga") ? name.slice(0, -4) : name;
        return root._themeFiles[key] || root._fallbackFiles[key] || "";
    }

    function play(name: string, cooldownMs = 200, cooldownKey = "", ignoreReady = false): void {
        if (!GlobalConfig.sounds.enabled)
            return;
        if (!ignoreReady && !root.ready)
            return;

        const key = cooldownKey || name;
        const now = Date.now();
        if (cooldownMs > 0 && root._lastPlayed[key] && (now - root._lastPlayed[key]) < cooldownMs)
            return;

        const path = resolveSound(name);
        if (!path)
            return;

        const vol = Math.max(0, Math.min(1, GlobalConfig.sounds.volume));
        if (vol <= 0)
            return;

        root._lastPlayed[key] = now;
        Quickshell.execDetached(["env", "LC_NUMERIC=C", "pw-play", "--media-role", "Notification", "--volume", vol.toFixed(2), path]);
    }

    function playNotification(urgency: int, isTransient: bool): void {
        if (!GlobalConfig.sounds.notifications)
            return;
        if (isTransient && !GlobalConfig.sounds.transientNotifications)
            return;

        let soundName = "message-new-instant";
        if (urgency === NotificationUrgency.Low)
            soundName = "dialog-information";
        else if (urgency === NotificationUrgency.Critical)
            soundName = "dialog-error-critical";

        play(soundName, 250, "notif", false);
    }

    function playVolumeChange(): void {
        if (!GlobalConfig.sounds.volumeChange)
            return;
        play("audio-volume-change", 80, "volume", false);
    }

    function playPowerPlug(): void {
        if (!GlobalConfig.sounds.power)
            return;
        play("power-plug", 500, "power-plug", false);
    }

    function playPowerUnplug(): void {
        if (!GlobalConfig.sounds.power)
            return;
        play("power-unplug", 500, "power-plug", false);
    }

    function playBatteryLow(critical: bool): void {
        if (!GlobalConfig.sounds.power)
            return;
        play(critical ? "battery-caution" : "battery-low", 2000, "battery-warn", false);
    }

    function playBatteryFull(): void {
        if (!GlobalConfig.sounds.power)
            return;
        play("battery-full", 5000, "battery-full", false);
    }

    function playDeviceAdded(): void {
        if (!GlobalConfig.sounds.devices)
            return;
        play("device-added", 500, "device", false);
    }

    function playDeviceRemoved(): void {
        if (!GlobalConfig.sounds.devices)
            return;
        play("device-removed", 500, "device", false);
    }

    function playLogin(): void {
        if (!GlobalConfig.sounds.enabled || !GlobalConfig.sounds.session)
            return;
        if (!root.indexed) {
            root.pendingLogin = true;
            return;
        }
        play("desktop-login", 5000, "login", true);
    }

    function playLogout(): void {
        if (!GlobalConfig.sounds.session)
            return;
        play("desktop-logout", 1000, "logout", true);
    }

    function playLock(): void {
        if (!GlobalConfig.sounds.session)
            return;
        play("service-logout", 500, "lock", false);
    }

    function playUnlock(): void {
        if (!GlobalConfig.sounds.session)
            return;
        play("service-login", 500, "lock", false);
    }

    function playAuthFailed(): void {
        if (!GlobalConfig.sounds.session)
            return;
        play("dialog-warning-auth", 400, "auth-fail", false);
    }

    function playScreenshot(): void {
        if (!GlobalConfig.sounds.screenshot)
            return;
        const soundName = resolveSound("screen-capture") ? "screen-capture" : (resolveSound("camera-shutter") ? "camera-shutter" : "completion-success");
        play(soundName, 300, "screenshot", false);
    }

    function playScreenshotFailed(): void {
        if (!GlobalConfig.sounds.screenshot)
            return;
        play("outcome-failure", 300, "screenshot", false);
    }

    function playTest(name = "theme-demo"): void {
        play(name, 150, "test", true);
    }

    function reloadTheme(): void {
        root.indexed = false;
        fileIndexer.running = false;
        fileIndexer.running = true;
    }

    Component.onCompleted: {
        themeScanner.running = true;
        fileIndexer.running = true;
    }

    Timer {
        id: startupGuard

        interval: 2000
        running: true
        onTriggered: root.ready = true
    }

    Connections {
        function onThemeChanged(): void {
            root.reloadTheme();
        }

        target: GlobalConfig.sounds
    }

    // Scan installed sound themes under /usr/share/sounds/*/stereo
    Process {
        id: themeScanner

        property list<string> found: []

        command: ["sh", "-c", "for d in /usr/share/sounds/*/stereo; do [ -d \"$d\" ] && basename \"$(dirname \"$d\")\"; done | sort -u"]
        stdout: SplitParser {
            onRead: line => {
                const t = line.trim();
                if (t)
                    themeScanner.found.push(t);
            }
        }
        onExited: {
            if (themeScanner.found.length > 0)
                root.availableThemes = themeScanner.found;
            themeScanner.found = [];
        }
    }

    // Index active theme + freedesktop fallback into O(1) lookup maps
    Process {
        id: fileIndexer

        property var nextTheme: ({})
        property var nextFallback: ({})

        command: ["sh", "-c", "theme=\"$1\"; for f in \"/usr/share/sounds/$theme/stereo/\"*.oga; do [ -e \"$f\" ] && printf 'T\t%s\n' \"$f\"; done; for f in /usr/share/sounds/freedesktop/stereo/*.oga; do [ -e \"$f\" ] && printf 'F\t%s\n' \"$f\"; done", "sh", GlobalConfig.sounds.theme || "ocean"]
        stdout: SplitParser {
            onRead: line => {
                const idx = line.indexOf("\t");
                if (idx < 0)
                    return;
                const kind = line.slice(0, idx);
                const fullPath = line.slice(idx + 1).trim();
                const slash = fullPath.lastIndexOf("/");
                const fileName = slash >= 0 ? fullPath.slice(slash + 1) : fullPath;
                if (!fileName.endsWith(".oga"))
                    return;
                const key = fileName.slice(0, -4);
                if (kind === "T")
                    fileIndexer.nextTheme[key] = fullPath;
                else if (kind === "F")
                    fileIndexer.nextFallback[key] = fullPath;
            }
        }
        onStarted: {
            fileIndexer.nextTheme = {};
            fileIndexer.nextFallback = {};
        }
        onExited: {
            root._themeFiles = fileIndexer.nextTheme;
            root._fallbackFiles = fileIndexer.nextFallback;
            root.indexed = true;
            if (root.pendingLogin) {
                root.pendingLogin = false;
                root.playLogin();
            }
        }
    }

    // Monitor USB & sound device hotplug events
    Process {
        id: udevMonitor

        running: GlobalConfig.sounds.enabled && GlobalConfig.sounds.devices
        command: ["udevadm", "monitor", "--udev", "--subsystem-match=usb", "--subsystem-match=sound"]
        stdout: SplitParser {
            onRead: line => {
                if (!root.ready || !line.startsWith("UDEV"))
                    return;

                const parts = line.trim().split(/\s+/);
                if (parts.length < 5)
                    return;

                const action = parts[2];
                const devPath = parts[3];
                const subsystem = parts[4];

                // Ignore noisy USB interface sub-events (e.g. /1-2:1.0)
                if (subsystem === "(usb)") {
                    const lastSeg = devPath.slice(devPath.lastIndexOf("/") + 1);
                    if (lastSeg.includes(":"))
                        return;
                }

                if (action === "add")
                    root.playDeviceAdded();
                else if (action === "remove")
                    root.playDeviceRemoved();
            }
        }
    }

    // Monitor Bluetooth device connect/disconnect
    Variants {
        model: Bluetooth.devices.values

        Connections {
            required property BluetoothDevice modelData

            function onConnectedChanged(): void {
                if (!root.ready)
                    return;
                if (modelData.connected)
                    root.playDeviceAdded();
                else
                    root.playDeviceRemoved();
            }

            target: modelData
        }
    }

    // Monitor screen recording start/stop
    Connections {
        function onRunningChanged(): void {
            if (!root.ready || !GlobalConfig.sounds.screenshot)
                return;
            if (Recorder.running)
                root.play("service-login", 400, "recorder", false);
            else
                root.play("completion-success", 400, "recorder", false);
        }

        target: Recorder
    }

    InternalIpc.Handler {
        function play(name: string): void {
            root.playTest(name || "theme-demo");
        }

        function listThemes(): string {
            return root.availableThemes.join("\n");
        }

        target: "sounds"
    }
}
