import Foundation
import Testing
import XCUIAutomation
import XCUIPromoKit
import XCUITestKit

/// Plays the App Store preview's script while `promokit record risk-loop` films the simulator.
///
/// The take keeps each stretch worth showing (a held shot, a tap and its effect) and files it
/// under the scene `promo/storyboard.json` frames. Outside `promokit record`, the test skips.
///
/// Every toggle the camera sees is one of the first four in the questionnaire, so nothing scrolls
/// on screen. Points are for a VFR pilot with over 100 hours: low up to 20, moderate to 25, high
/// from 26.
@MainActor
@Suite(.terminatesApp, .tags(.promo))
struct PreviewRecording {
  private static let tapSettle: TimeInterval = 0.6
  private static let tabSettle: TimeInterval = 1.2
  private static let resultsSettle: TimeInterval = 1.6
  private static let tapLanding: TimeInterval = 0.3

  /// Off camera: strong wind, strong crosswind and mountains, less a recent WINGS phase, for 9.
  /// In questionnaire order, since reaching each one only scrolls down.
  private static let openingAnswers = [
    "wingsInLast6MoToggle", "strongWindsToggle", "strongCrosswindsToggle", "mountainousToggle"
  ]
  /// 9 + 5 + 4 + 5 = 23.
  private static let climbToModerate = [
    "lessThan50InTypeToggle", "afterWorkToggle", "lessThan8HrSleepToggle"
  ]
  /// 23 + 3 = 26.
  private static let tipIntoHigh = ["lessThan15InLast90Toggle"]

  private let app = XCUIApplication()

  /// Opens and closes on the same low-risk Results screen at 9 points, so the preview loops
  /// without a seam.
  @Test
  func recordPreview() async throws {
    let take = try PromoTake(app: app, tapLanding: Self.tapLanding)
    app.launchArguments = PromoLaunch(flags: ["UI-TESTING", "PROMO-RECORDING"]).arguments
    app.launch()

    try await setUpOpeningShot()
    try take.startRolling()

    await take.scene("opening") { await take.hold(1.5) }
    try await take.scene("climb") {
      try await showQuestions(using: take)
      for toggle in Self.climbToModerate { try await flip(toggle, using: take) }
    }
    try await take.scene("moderate") {
      try await showResults(expecting: "MODERATE RISK", using: take)
      await take.hold(1.5)
    }
    try await take.scene("tip") {
      try await showQuestions(using: take)
      for toggle in Self.tipIntoHigh { try await flip(toggle, using: take) }
    }
    try await take.scene("high") {
      try await showResults(expecting: "HIGH RISK", using: take)
      await take.hold(2.0)
    }
    try await take.scene("unwind") {
      try await showQuestions(using: take)
      for toggle in (Self.climbToModerate + Self.tipIntoHigh).reversed() {
        try await flip(toggle, using: take)
      }
    }
    try await take.scene("closing") {
      try await showResults(expecting: "LOW RISK", using: take)
      await take.hold(1.5)
    }

    try take.finish()
  }

  // MARK: - Steps

  /// Sets the opening answers and shows Results, off camera, where scrolling to reach the toggles
  /// doesn't matter.
  private func setUpOpeningShot() async throws {
    try #require(await app.buttons["ratingPicker"].wait(timeout: 10))
    app.buttons["hoursPicker"].tap()
    app.buttons["hoursOver100"].tap()

    app.buttons["Questions"].firstMatch.tap()
    for toggle in Self.openingAnswers {
      let control = try #require(
        await app.collectionViews.firstMatch.makeVisible(element: app.switches[toggle]),
        "\(toggle) is not in the questionnaire"
      )
      let didSwitch = await control.setSwitch(to: true, in: app)
      try #require(didSwitch, "\(toggle) did not switch on")
    }
    scrollToTop()
    app.buttons["Results"].firstMatch.tap()
    try await waitForRisk("LOW RISK")
    // Wait for the Apple Intelligence banner to self-dismiss.
    try await Task.sleep(for: .seconds(30))
  }

  private func showQuestions(using take: PromoTake) async throws {
    restoreTabBar(showing: "Questions")
    await take.tap(app.buttons["Questions"].firstMatch, settle: Self.tabSettle)
  }

  private func showResults(expecting riskLevel: String, using take: PromoTake) async throws {
    restoreTabBar(showing: "Results")
    await take.tap(app.buttons["Results"].firstMatch, settle: Self.resultsSettle)
    try await waitForRisk(riskLevel)
  }

  private func flip(_ identifier: String, using take: PromoTake) async throws {
    let toggle = app.switches[identifier]
    try #require(toggle.isHittable, "\(identifier) is not on screen without scrolling")
    let didSwitch = await take.setSwitch(toggle, to: !toggle.isOn, settle: Self.tapSettle)
    try #require(didSwitch, "\(identifier) did not switch")
  }

  // MARK: - Helpers

  /// Brings back a tab bar that minimized when a switch nudged the form. This happens between
  /// kept stretches, so the camera never sees it.
  private func restoreTabBar(showing tab: String) {
    guard !app.buttons[tab].firstMatch.isHittable else { return }
    scrollToTop()
  }

  private func waitForRisk(_ riskLevel: String) async throws {
    let settled = await app.staticTexts["riskLevelText"].waitFor(
      NSPredicate(format: "label == %@", riskLevel),
      timeout: 10
    )
    try #require(settled, "The risk level never became \(riskLevel)")
  }

  private func scrollToTop() {
    let collectionView = app.collectionViews.firstMatch
    guard collectionView.exists else { return }

    for _ in 0..<5 { collectionView.swipeDown() }
  }
}
