# Battery diagnostics (0.2.1)

No OCR, screen recording, private frameworks, or background services are used.

- **Battery (system API)** is the automatic reading from `UIDevice.batteryLevel`. The
  benchmark CSV's `battery_percent` is this same source, rounded for display and left
  blank when UIKit returns an unknown value.
- **Compare battery reading → Status bar** records a number you enter from the
  status bar. It is a timestamped reference, not a second live sensor.
- **External diagnostic** allows a manual reading or a JSON sample from another
  tool. For a usb-paired iPad, `idevicediagnostics` is one possible data source;
  available measurements depend on the iPadOS version. Only import a documented
  state-of-charge percentage; do not substitute battery health, design capacity,
  or assume any diagnostic value matches the status bar.

Save the following shape to a JSON file in Files and use **Compare battery reading
→ Import diagnostic JSON**. Replace the example with your device's reading and
measurement time. The app validates the integer percentage and the ISO-8601 timestamp.

```json
{"percent":18,"capturedAt":"2026-12-08T01:41:00Z"}
```

Reference samples are shown separately and do not overwrite the live readout or
benchmark CSV. Without external input the app continues using UIKit as usual.
