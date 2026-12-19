# ROBOT TWEAKS — iPhone customization studio

Includes live battery readout, charging and low-power status, system info, thermal status, app volume free space, brightness slider, flashlight switch (supported devices), haptic tester, gradient wallpaper editor and Photos export, accent theme selection, compact card setting, and preferences.

## Build on Codemagic from Windows

1. Upload the entire `RobotTweaks_iOS27` folder to the root of your GitHub repository.
2. Upload `codemagic.yaml` from this folder to the *repository root* (next to `RobotTweaks_iOS27`, not inside it).
3. Add the repository in Codemagic and run the `Robot Tweaks iOS` workflow.
4. Download the resulting unsigned IPA from build artifacts.

The unsigned IPA is a package, not a ready-to-install app. Signing and provisioning are required to install on an iPhone. No jailbreak, system-wide theme changes, remote shutdown, or protected iOS modifications are implemented. Xcode compilation has not been verified in this environment.
