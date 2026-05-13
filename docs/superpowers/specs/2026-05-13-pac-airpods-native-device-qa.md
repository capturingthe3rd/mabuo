# PAC AirPods-Native Device QA

## Required Device

- iPhone paired with AirPods Pro 3
- Mabuo development build installed

## Checks

- AirPods connected before opening Mabuo shows an AirPods/PAC status.
- Opening Today does not start listening.
- Tapping Talk to PAC asks for microphone/speech permissions if needed.
- With permissions accepted, PAC listens through the active route.
- Speaking "how many sets left" in a workout returns a spoken/text response.
- Speaking "start rest timer" starts the rest timer and speaks confirmation.
- Speaking "log this set" logs the next set and keeps undo available.
- Speaking "end session" opens the confirmation dialog instead of ending immediately.
- Removing AirPods while listening stops listening or falls back safely.
- Muted PAC mode keeps the experience visual/text-only.
- Siri phrases appear in Shortcuts after install.
- Siri phrase "Start PAC workout in Mabuo" opens Mabuo.

## Known Limits

- No custom "Hey PAC" wake word.
- No AirPods-only app runtime.
- No custom stem gesture control.
- No always-listening mode.
