import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

Item {
    id: root

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property var defaultConfig: ({
        intervalSeconds: 30,
        notificationTimeoutMs: 10000,
        reminders: []
    })

    function readJson(file, fallback) {
        try {
            const value = file.text()
            return value && value.trim().length ? JSON.parse(value) : fallback
        } catch (error) {
            console.warn("Battery Reminder: could not read JSON:", error)
            return fallback
        }
    }

    readonly property var config: readJson(configFile, defaultConfig)

    FileView {
        id: configFile
        path: root.home + "/.config/battery-reminder/config.json"
        watchChanges: true
        onFileChanged: reload()
    }

    FileView {
        id: stateFile
        path: root.home + "/.local/state/battery-reminder/state.json"
        atomicWrites: true
    }

    function notify(messages) {
        if (!messages.length)
            return

        const timeout = Math.max(1000, Number(config.notificationTimeoutMs) || 10000)
        const visibleMessages = messages.slice(0, 10)
        if (messages.length > visibleMessages.length)
            visibleMessages.push("And " + (messages.length - visibleMessages.length) + " more reminder(s).")

        Quickshell.execDetached([
            "notify-send",
            "-a", "Battery Reminder",
            "-t", String(timeout),
            "Battery reminder",
            visibleMessages.join("\n")
        ])
    }

    function checkBattery() {
        const battery = UPower.displayDevice
        if (!battery || !battery.ready)
            return

        const percentage = Math.round(battery.percentage)
        const charging = battery.state === UPowerDeviceState.Charging
            || battery.state === UPowerDeviceState.PendingCharge
            || battery.state === UPowerDeviceState.FullyCharged
        const discharging = battery.state === UPowerDeviceState.Discharging
            || battery.state === UPowerDeviceState.PendingDischarge

        if (!charging && !discharging)
            return

        const reminders = Array.isArray(config.reminders) ? config.reminders : []
        const states = readJson(stateFile, ({}))
        let changed = false
        const notifications = []

        for (const reminder of reminders) {
            if (!reminder || reminder.enabled === false)
                continue

            const id = String(reminder.id || "")
            const threshold = Number(reminder.percentage)
            const direction = String(reminder.direction || "both")
            const message = String(reminder.message || "Battery reminder")

            if (!id || !Number.isInteger(threshold) || threshold < 1 || threshold > 100)
                continue

            const state = states[id] || { charging: false, discharging: false }

            // Rearm each direction only after the battery returns across the threshold.
            if (percentage <= threshold && state.charging) {
                state.charging = false
                changed = true
            }
            if (percentage >= threshold && state.discharging) {
                state.discharging = false
                changed = true
            }

            const canCharge = direction === "charging" || direction === "both"
            const canDischarge = direction === "discharging" || direction === "both"

            if (charging && canCharge && percentage >= threshold && !state.charging) {
                notifications.push(message)
                state.charging = true
                changed = true
            }
            if (discharging && canDischarge && percentage <= threshold && !state.discharging) {
                notifications.push(message)
                state.discharging = true
                changed = true
            }

            states[id] = state
        }

        if (changed)
            stateFile.setText(JSON.stringify(states))

        // One notification process per poll, even when many reminders match.
        notify(notifications)
    }

    Timer {
        id: pollTimer
        interval: Math.max(5, Number(root.config.intervalSeconds) || 30) * 1000
        repeat: true
        running: configFile.loaded && stateFile.loaded
        triggeredOnStart: true
        onTriggered: root.checkBattery()
    }
}
