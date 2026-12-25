---
name: mobile-simulator-resources
description: Use before booting any iOS simulator or Android emulator in mobile development (iOS Simulator tool attach/launch, xcrun simctl boot, opening Simulator.app, simulator-targeted xcodebuild test, emulator -avd, Gradle connectedAndroidTest), and when finishing work that used one. Boots without asking the user when machine resources allow, and shuts down the devices it booted.
---

# Start simulators and emulators based on resources

Waiting for approval while the user is busy slows the work down. So **do not wait for approval** to start a simulator or emulator: if the machine has room, start it yourself; if not, don't.

## When this applies

Every path that brings a device up: the iOS Simulator tool's `attach` and `launch` steps (`attach` also boots a simulator that is off), `xcrun simctl boot`, opening Simulator.app, a simulator-targeted `xcodebuild test`, `emulator -avd ...` on Android, and Gradle tasks that connect to an emulator (such as `connectedAndroidTest` and `installDebug`).

Building alone (`xcodebuild build`, `./gradlew assembleDebug`) starts no device and needs no check. Physical devices are also outside this rule.

## Steps

1. Run the check script right before starting a device:

   ```bash
   bash ~/.claude/skills/mobile-simulator-resources/scripts/check_resources.sh
   ```

   It checks three conditions and, if all hold, prints `OK` and exits 0:
   - At least 25% of memory is free.
   - The one-minute load average is below the number of cores minus 2.
   - Running iOS simulators plus Android emulators are below one device per 8 GB of memory (minimum 1).

   If the project's CLAUDE.md sets other thresholds, those win. Pass them with the `MIN_FREE_MEM_PCT`, `MAX_LOAD` and `MAX_DEVICES` environment variables.

2. On `OK`, start the device and do the work. Do not ask the user.

3. On `WAIT`, do not start a new device. In order:
   - Use a device that is already running and idle, if no other session is using it.
   - Otherwise run the script again after a few minutes (wait in the background, do not poll in a loop).
   - If it still says `WAIT`, continue with the work that needs no device. At the end, tell the user which check could not be done and why, with the script's output.

4. When finished, shut down the device **you started**:
   - iOS: `xcrun simctl shutdown <udid>`
   - Android: `adb -s emulator-<port> emu kill`

   Do not touch a device that another session started or that was running before you. Note which device you started when you start it (UDID or emulator port).

## Notes

- Agents working in parallel share one machine: each must run the script itself before starting a device.
- Whatever the check says, if the user names a device or says "start it now", the user's word wins.
