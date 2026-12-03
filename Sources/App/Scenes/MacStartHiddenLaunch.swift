import Shared

/// Decides whether the Mac app keeps itself hidden as it starts ("Start the app hidden" in General settings,
/// `SettingsStore.macStartHidden`).
///
/// Hidden, no window comes to the front, and under "Open Home Assistant UI in browser" the browser is not
/// opened either (see `MacBrowserSceneLauncher`). The app stays hidden until the user clicks its Dock icon or
/// uses the menu bar item. A relaunch after a background update is left alone: it already restores whether a
/// window was visible before the update (see `UpdateRelaunchMode`).
enum MacStartHiddenLaunch {
    static func hidesApp(
        isCatalyst: Bool = Current.isCatalyst,
        isUpdateRelaunch: Bool = UpdateRelaunchMode.launch != nil,
        startsHidden: Bool = Current.settingsStore.macStartHidden
    ) -> Bool {
        isCatalyst && startsHidden && !isUpdateRelaunch
    }
}
