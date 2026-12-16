import Foundation
import Testing
import XCUIAutomation
import XCUIPromoKit
import XCUITestKit

/// Drives the Mac app through the Mac App Store screenshots and attaches each window capture to
/// the result bundle. `promokit mac-stills` exports them, and `promokit render` sets them on 16:10
/// canvases; anywhere else, the test skips.
@MainActor
@Suite(.terminatesApp, .tags(.promo))
struct MacStoreScreenshots {
  /// The same pilot as the iOS captures, VFR with over 100 hours, set through the argument domain
  /// so the first-launch welcome window never opens.
  private static let pilot: [String: DefaultsValue] = [
    "hours": "over100", "hasCompletedWelcome": true
  ]

  private static let bundleIdentifier = "codes.tim.FART"

  private let app = XCUIApplication()

  @Test
  func captureStills() async throws {
    guard ProcessInfo.processInfo.environment[PromoLaunch.localeVariable] != nil else {
      try Test.cancel("Only `promokit mac-stills` captures the Mac App Store stills.")
    }

    var defaults = Self.pilot
    defaults["NSRequiresAquaSystemAppearance"] = true
    app.launchArguments = PromoLaunch(flags: ["UI-TESTING"], defaults: defaults).arguments
    app.launch()

    let window = try await mainWindow()

    try await answerBaselineQuestions()
    try await answer(["nightToggle", "strongWindsToggle", "strongCrosswindsToggle"], with: true)
    try await waitForRisk("MODERATE RISK")
    try await capture(window, named: "results-moderate-risk")

    try await answer(
      ["nontoweredToggle", "shortRunwayToggle", "wetOrSoftFieldToggle", "runwayObstaclesToggle"],
      with: true
    )
    try await waitForRisk("HIGH RISK")
    try await capture(window, named: "results-high-risk")

    try await answer(
      [
        "nontoweredToggle", "shortRunwayToggle", "wetOrSoftFieldToggle", "runwayObstaclesToggle",
        "nightToggle", "strongWindsToggle", "strongCrosswindsToggle"
      ],
      with: false
    )
    try await waitForRisk("LOW RISK")
    try await capture(window, named: "results-low-risk")

    try await capturePilotProfileSettings(named: "pilot")
  }

  // MARK: - Steps

  private func mainWindow() async throws -> XCUIElement {
    let window = app.windows.containing(.staticText, identifier: "riskLevelText").firstMatch
    try #require(await window.wait(timeout: 10), "The main window did not open")
    return window
  }

  private func answerBaselineQuestions() async throws {
    try await answer(
      [
        "lessThan50InTypeToggle", "afterWorkToggle", "lessThan8HrSleepToggle",
        "wingsInLast6MoToggle"
      ],
      with: true
    )
  }

  private func capturePilotProfileSettings(named name: String) async throws {
    app.typeKey(",", modifierFlags: .command)
    let settings = app.windows.containing(.popUpButton, identifier: "ratingPicker").firstMatch
    try #require(await settings.wait(timeout: 10), "Settings did not open")
    try await capture(settings, named: name)
  }

  // MARK: - Helpers

  private func answer(_ identifiers: [String], with value: Bool) async throws {
    for identifier in identifiers {
      let control = app.checkBoxes[identifier].firstMatch
      let toggle = await control.wait(timeout: 2) ? control : app.switches[identifier]
      try #require(await toggle.wait(timeout: 5), "\(identifier) is not in the questionnaire")
      if isOn(toggle) != value { toggle.click() }
      try #require(
        isOn(toggle) == value,
        "\(identifier) did not switch \(value ? "on" : "off")"
      )
    }
  }

  private func isOn(_ toggle: XCUIElement) -> Bool {
    switch toggle.value {
      case let number as NSNumber: number.boolValue
      case let string as String: string == "1"
      default: false
    }
  }

  /// Waits for the results column to agree with the questionnaire, so no capture shows a
  /// score that disagrees with its filename.
  private func waitForRisk(_ riskLevel: String) async throws {
    let riskLevelText = app.staticTexts["riskLevelText"]
    try #require(await riskLevelText.wait(timeout: 5), "Results are not on screen")
    let settled = await riskLevelText.waitFor(
      NSPredicate(format: "value == %@ OR label == %@", riskLevel, riskLevel),
      timeout: 10
    )
    try #require(settled, "The risk level never became \(riskLevel)")
    try await Task.sleep(for: .seconds(2))  // let the gauge finish sweeping to the score
  }

  private func capture(_ window: XCUIElement, named name: String) async throws {
    try await PromoStill.capture(name, of: window, ownedBy: Self.bundleIdentifier)
  }
}
