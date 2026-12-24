# OP Battery Info

Extended battery statistics for the stock Settings > Battery > Battery Health page.

## Target

- iPhone 6s
- iOS 15.8.8
- Dopamine, rootless
- arm64

## Planned display

- Battery health to two decimal places, with threshold-based color
- Charge cycle count
- Design capacity and current full-charge capacity
- Capacity lost in mAh and wear percentage
- Battery condition
- Runtime estimates based on locally sampled battery drain

## Battery health colors

- Above 85%: green
- 80% through 85%: yellow
- 50% to below 80%: orange
- Below 50%: red

The color helper returns the matching iOS system color. Invalid or unavailable capacity data uses the secondary label color.

## Current 0.1.0 status

This is the first development foundation, not a finished installable release.

- Theos package metadata and Settings-only injection filter are present.
- The battery reader checks AppleSmartBattery and AppleARMPMUCharger.
- Capacity fields are read defensively; missing values are shown as unavailable.
- The health percentage and color helper are implemented.
- The Settings hook currently detects candidate Battery Health controllers and logs the data. It deliberately does not alter an unverified private Settings controller.

## Next steps

1. Confirm the exact Battery Health controller and row layout on iOS 15.8.8.
2. Insert the information rows into that existing page and apply the health color to its percentage label.
3. Test values against the device's battery diagnostics, including replacement-battery behavior.
4. Add local usage sampling and runtime estimates only after collecting enough observations.

## Build

Requires Theos and an iOS SDK. Build with make clean package and THEOS_PACKAGE_SCHEME=rootless.

The repository now includes a GitHub Actions workflow that builds the rootless .deb on pushes to main. The first CI result is pending. The package has not yet been tested on a device.
