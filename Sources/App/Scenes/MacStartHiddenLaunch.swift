import Shared

/// Decides whether the Mac app keeps itself hidden as it starts ("Start the app hidden" in General settings,
/// `SettingsStore.macStartHidden`).
///
/// The setting applies to every launch of the app, at login or by hand. Hidden, no window comes to the front,
/// and under "Open Home Assistant UI in browser" the browser is not opened either (see
/// `MacBrowserSceneLauncher`). Opening the app again once it is running (Dock icon, Finder, Spotlight, the menu
/// bar item) always shows the window or opens the browser: macOS sends that as a reopen, which ends the hidden
/// start. A relaunch after a background update is left alone: it already restores whether a window was visible
/// before the update (see `UpdateRelaunchMode`).
enum MacStartHiddenLaunch {
    static func hidesApp(
        isCatalyst: Bool = Current.isCatalyst,
        isUpdateRelaunch: Bool = UpdateRelaunchMode.launch != nil,
        startsHidden: Bool = Current.settingsStore.macStartHidden
    ) -> Bool {
        isCatalyst && startsHidden && !isUpdateRelaunch
    }
}
