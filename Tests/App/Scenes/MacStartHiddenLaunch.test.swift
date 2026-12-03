@testable import HomeAssistant
@testable import Shared
import XCTest

final class MacStartHiddenLaunchTests: XCTestCase {
    private let originalIsCatalyst = Current.isCatalyst
    private let originalStartHidden = Current.settingsStore.macStartHidden

    override func tearDownWithError() throws {
        Current.isCatalyst = originalIsCatalyst
        Current.settingsStore.macStartHidden = originalStartHidden
        try super.tearDownWithError()
    }

    func testHidesAppWhenStartingHiddenOnMac() {
        XCTAssertTrue(MacStartHiddenLaunch.hidesApp(isCatalyst: true, isUpdateRelaunch: false, startsHidden: true))
    }

    func testDoesNotHideAppWhenSettingIsOff() {
        XCTAssertFalse(MacStartHiddenLaunch.hidesApp(isCatalyst: true, isUpdateRelaunch: false, startsHidden: false))
    }

    func testDoesNotHideAppAfterUpdateRelaunch() {
        XCTAssertFalse(MacStartHiddenLaunch.hidesApp(isCatalyst: true, isUpdateRelaunch: true, startsHidden: true))
    }

    func testDoesNotHideAppOutsideMac() {
        XCTAssertFalse(MacStartHiddenLaunch.hidesApp(isCatalyst: false, isUpdateRelaunch: false, startsHidden: true))
    }

    func testReadsStartHiddenFromSettings() {
        Current.isCatalyst = true
        Current.settingsStore.macStartHidden = true
        XCTAssertTrue(MacStartHiddenLaunch.hidesApp(isUpdateRelaunch: false))
        Current.settingsStore.macStartHidden = false
        XCTAssertFalse(MacStartHiddenLaunch.hidesApp(isUpdateRelaunch: false))
    }
}
