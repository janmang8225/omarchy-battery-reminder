# Omarchy Battery Reminder

A small Omarchy shell service with a terminal menu for battery-percentage reminders.

![Repository Views](https://visitor-badge.laobi.icu/badge?page_id=janmang8225.omarchy-battery-reminder&left_text=views)

## Features

- Add, view, edit, and remove reminders.
- Choose a threshold from 1% to 100%.
- Choose `Discharging`, `Charging`, or `Both` for each reminder.
- Set the check interval from 5 seconds to 1 hour (default: 30 seconds).
- Keep reminders and trigger state across shell restarts and reboots.
- Request a 10-second desktop notification timeout.
- No bar widget and no bar placement required.

## Requirements

- Omarchy 4.5 / 4.6+ with Quickshell 0.3.1 or compatible.
- Python 3 (standard library only) for the terminal menu.
- `notify-send` (provided by `libnotify`) for desktop notifications.

## Install

1. Add the plugin:

   ```sh
   omarchy plugin add https://github.com/janmang8225/omarchy-battery-reminder.git
   ```

   When Omarchy asks whether to enable it immediately, choose **No** for now.

2. Install the terminal command and create its initial configuration:

   ```sh
   cd ~/.config/omarchy/plugins/io.github.janmang8225.battery-reminder
   ./install.sh
   ```

3. Enable the plugin after the configuration exists:

   ```sh
   omarchy plugin enable io.github.janmang8225.battery-reminder
   ```

4. Open a new terminal and run:

   ```sh
   battery-reminder
   ```

The Omarchy plugin installer copies plugin files but does not run install hooks. The separate `install.sh` only creates the command symlink and initial user configuration. It does not use sudo or modify system files.

## Usage

Run `battery-reminder` to open the menu. You can add, list, edit, and remove reminders, and change the polling interval.

Each reminder has three settings:

- Battery percentage.
- Notification message.
- Direction: `Discharging`, `Charging`, or `Both`.

A reminder fires once when its threshold is reached in the selected direction. It rearms after the battery moves back across that threshold. Charging and discharging have separate trigger states when `Both` is selected.

## Configuration and state

- Configuration: `~/.config/battery-reminder/config.json`
- Trigger state: `~/.local/state/battery-reminder/state.json`

The TUI edits the configuration file. The Omarchy service watches it and applies changes without a shell restart.

## Remove

First remove the terminal command:

```sh
cd ~/.config/omarchy/plugins/io.github.janmang8225.battery-reminder
./uninstall.sh
```

Then remove the Omarchy plugin:

```sh
omarchy plugin remove io.github.janmang8225.battery-reminder
```

Your reminder configuration is preserved. Remove `~/.config/battery-reminder` and `~/.local/state/battery-reminder` manually only if you also want to delete your saved reminders and trigger state.

## Notes

- Notification timeout is requested as 10 seconds. The desktop notification daemon may override application-requested timeouts.
- The monitor runs inside Omarchy's long-lived shell process. It does not create a separate daemon or systemd timer.
- Omarchy plugins run with the user's permissions and are not sandboxed. Review the source before enabling it.
