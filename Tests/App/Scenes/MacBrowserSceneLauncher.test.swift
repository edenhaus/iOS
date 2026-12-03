@testable import HomeAssistant
@testable import Shared
import XCTest

final class MacBrowserSceneLauncherTests: XCTestCase {
    private let originalIsCatalyst = Current.isCatalyst
    private let originalMacNativeFeaturesOnly = Current.settingsStore.macNativeFeaturesOnly
    private let originalStartHidden = Current.settingsStore.macStartHidden

    override func setUpWithError() throws {
        try super.setUpWithError()
        MacBrowserSceneLauncher.resetInitialSceneConnectionForTesting()
        Current.settingsStore.macStartHidden = false
    }

    override func tearDownWithError() throws {
        Current.isCatalyst = originalIsCatalyst
        Current.settingsStore.macNativeFeaturesOnly = originalMacNativeFeaturesOnly
        Current.settingsStore.macStartHidden = originalStartHidden
        MacBrowserSceneLauncher.resetInitialSceneConnectionForTesting()
        try super.tearDownWithError()
    }

    func testStartHiddenIsOffUntilTurnedOn() {
        prefs.removeObject(forKey: "macStartHidden")
        XCTAssertFalse(Current.settingsStore.macStartHidden)
        Current.settingsStore.macStartHidden = true
        XCTAssertTrue(Current.settingsStore.macStartHidden)
        Current.settingsStore.macStartHidden = false
        XCTAssertFalse(Current.settingsStore.macStartHidden)
    }

    func testActionsOnInitialConnectionWhenStartingHiddenOnlyDestroyWindow() {
        Current.isCatalyst = true
        Current.settingsStore.macNativeFeaturesOnly = true
        let actions = MacBrowserSceneLauncher.actions(
            isInitialConnection: true,
            isUpdateRelaunch: false,
            startsHidden: true
        )
        XCTAssertFalse(actions.opensBrowser)
        XCTAssertTrue(actions.destroysEmptyWindow)
    }

    func testActionsReadStartHiddenFromSettings() {
        Current.isCatalyst = true
        Current.settingsStore.macNativeFeaturesOnly = true
        Current.settingsStore.macStartHidden = true
        XCTAssertFalse(MacBrowserSceneLauncher.actions(isInitialConnection: true, isUpdateRelaunch: false).opensBrowser)
        Current.settingsStore.macStartHidden = false
        XCTAssertTrue(MacBrowserSceneLauncher.actions(isInitialConnection: true, isUpdateRelaunch: false).opensBrowser)
    }

    func testMarkSceneConnectedReturnsTrueOnlyForInitialConnection() {
        XCTAssertTrue(MacBrowserSceneLauncher.markSceneConnected())
        XCTAssertFalse(MacBrowserSceneLauncher.markSceneConnected())
        XCTAssertFalse(MacBrowserSceneLauncher.markSceneConnected())
    }

    func testMarkSceneConnectedSetsHandledFlag() {
        XCTAssertFalse(MacBrowserSceneLauncher.didHandleInitialSceneConnection)
        MacBrowserSceneLauncher.markSceneConnected()
        XCTAssertTrue(MacBrowserSceneLauncher.didHandleInitialSceneConnection)
    }

    func testBrowserLaunchEnabledRequiresCatalystAndPreference() {
        Current.isCatalyst = true
        Current.settingsStore.macNativeFeaturesOnly = true
        XCTAssertTrue(MacBrowserSceneLauncher.isBrowserLaunchEnabled)
    }

    func testBrowserLaunchDisabledWhenPreferenceOff() {
        Current.isCatalyst = true
        Current.settingsStore.macNativeFeaturesOnly = false
        XCTAssertFalse(MacBrowserSceneLauncher.isBrowserLaunchEnabled)
    }

    func testBrowserLaunchDisabledWhenNotCatalyst() {
        Current.isCatalyst = false
        Current.settingsStore.macNativeFeaturesOnly = true
        XCTAssertFalse(MacBrowserSceneLauncher.isBrowserLaunchEnabled)
    }

    func testActionsOnInitialConnectionOpenBrowserAndDestroyWindow() {
        Current.isCatalyst = true
        Current.settingsStore.macNativeFeaturesOnly = true
        let actions = MacBrowserSceneLauncher.actions(isInitialConnection: true)
        XCTAssertTrue(actions.opensBrowser)
        XCTAssertTrue(actions.destroysEmptyWindow)
    }

    func testActionsOnReconnectionDestroyWindowWithoutReopeningBrowser() {
        Current.isCatalyst = true
        Current.settingsStore.macNativeFeaturesOnly = true
        let actions = MacBrowserSceneLauncher.actions(isInitialConnection: false)
        XCTAssertFalse(actions.opensBrowser)
        XCTAssertTrue(actions.destroysEmptyWindow)
    }

    func testActionsAfterUpdateRelaunchDestroyWindowWithoutOpeningBrowser() {
        Current.isCatalyst = true
        Current.settingsStore.macNativeFeaturesOnly = true
        let actions = MacBrowserSceneLauncher.actions(isInitialConnection: true, isUpdateRelaunch: true)
        XCTAssertFalse(actions.opensBrowser)
        XCTAssertTrue(actions.destroysEmptyWindow)
    }

    func testActionsAreNoOpWhenPreferenceOff() {
        Current.isCatalyst = true
        Current.settingsStore.macNativeFeaturesOnly = false
        let initial = MacBrowserSceneLauncher.actions(isInitialConnection: true)
        XCTAssertFalse(initial.opensBrowser)
        XCTAssertFalse(initial.destroysEmptyWindow)
        let reconnection = MacBrowserSceneLauncher.actions(isInitialConnection: false)
        XCTAssertFalse(reconnection.opensBrowser)
        XCTAssertFalse(reconnection.destroysEmptyWindow)
    }

    func testActionsAreNoOpWhenNotCatalyst() {
        Current.isCatalyst = false
        Current.settingsStore.macNativeFeaturesOnly = true
        let actions = MacBrowserSceneLauncher.actions(isInitialConnection: true)
        XCTAssertFalse(actions.opensBrowser)
        XCTAssertFalse(actions.destroysEmptyWindow)
    }
}
