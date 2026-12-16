import Foundation
import Testing
import XCUIAutomation
import XCUIPromoKit
import XCUITestKit

/// Captures the stills `promo/storyboard.json` sets as App Store screenshots and cuts the
/// creative assets from. `promokit stills` runs it; anywhere else, the test skips.
@MainActor
@Suite(.terminatesApp, .tags(.promo))
final class StoreScreenshots {
  private var usesSplitView = false

  @Test
  func captureStills() async throws {
    guard ProcessInfo.processInfo.environment[PromoStill.directoryVariable] != nil else {
      try Test.cancel("Only `promokit stills` captures the App Store stills.")
    }

    let app = XCUIApplication()
    app.launchArguments = PromoLaunch(flags: ["UI-TESTING"]).arguments
    app.launch()

    try #require(await app.buttons["ratingPicker"].wait(timeout: 10))
    usesSplitView = await !app.buttons["Results"].wait(timeout: 5)
    app.buttons["ratingPicker"].tap()
    app.buttons["ratingVFR"].tap()
    app.buttons["hoursPicker"].tap()
    app.buttons["hoursOver100"].tap()

    app.buttons["Questions"].firstMatch.tap()
    scrollToTop(in: app)
    try await set(app: app, name: "lessThan50InTypeToggle", value: true)
    try await set(app: app, name: "lessThan15InLast90Toggle", value: false)
    try await set(app: app, name: "afterWorkToggle", value: true)
    try await set(app: app, name: "lessThan8HrSleepToggle", value: true)
    try await set(app: app, name: "dualInLast90Toggle", value: false)
    try await set(app: app, name: "wingsInLast6MoToggle", value: true)
    scrollToTop(in: app)
    try await Task.sleep(for: .seconds(30))  // wait for Apple Intelligence banner to self-dismiss
    try capture(.questions)

    try await set(app: app, name: "ifrCurrentToggle", value: false)
    try await set(app: app, name: "nightToggle", value: false)
    try await set(app: app, name: "strongWindsToggle", value: false)
    try await set(app: app, name: "strongCrosswindsToggle", value: false)
    try await set(app: app, name: "mountainousToggle", value: false)

    try await set(app: app, name: "nontoweredToggle", value: false)
    try await set(app: app, name: "shortRunwayToggle", value: false)
    try await set(app: app, name: "wetOrSoftFieldToggle", value: false)
    try await set(app: app, name: "runwayObstaclesToggle", value: false)

    let flightTypePicker = try #require(
      await app.collectionViews.firstMatch.makeVisible(element: app.buttons["flightTypePicker"])
    )
    flightTypePicker.tap()
    app.buttons["flightTypeVFR"].tap()

    try await set(app: app, name: "vfrCeilingUnder3000Toggle", value: false)
    try await set(app: app, name: "vfrVisibilityUnder5Toggle", value: false)
    try await set(app: app, name: "vfrFlightPlanToggle", value: false)
    try await set(app: app, name: "vfrFlightFollowingToggle", value: false)
    try await set(app: app, name: "noDestWxToggle", value: false)

    try await showResults(in: app, expecting: "LOW RISK")
    try capture(.resultsLowRisk)

    app.buttons["Questions"].firstMatch.tap()
    scrollToTop(in: app)
    try await set(app: app, name: "nightToggle", value: true)
    try await set(app: app, name: "strongWindsToggle", value: true)
    try await set(app: app, name: "strongCrosswindsToggle", value: true)

    try await showResults(in: app, expecting: "MODERATE RISK")
    try capture(.resultsModerateRisk)

    app.buttons["Questions"].firstMatch.tap()
    scrollToTop(in: app)
    try await set(app: app, name: "nontoweredToggle", value: true)
    try await set(app: app, name: "shortRunwayToggle", value: true)
    try await set(app: app, name: "wetOrSoftFieldToggle", value: true)
    try await set(app: app, name: "runwayObstaclesToggle", value: true)

    try await showResults(in: app, expecting: "HIGH RISK")
    try capture(.resultsHighRisk)

    try await showPilotProfile(in: app)
    try capture(.pilot)
  }

  /// Captures a still for `promokit stills`. The split view keeps the results beside the
  /// questionnaire, so it leaves out the questionnaire on its own.
  private func capture(_ shot: Shot) throws {
    guard !(usesSplitView && shot == .questions) else { return }
    try PromoStill.capture(shot.rawValue)
  }

  /// Shows the Pilot Profile, its score badge carrying the questionnaire's high-risk total.
  private func showPilotProfile(in app: XCUIApplication) async throws {
    scrollToTop(in: app)
    app.buttons["Pilot"].firstMatch.tap()
    try #require(
      await app.buttons["ratingPicker"].wait(timeout: 10),
      "Pilot Profile is not on screen"
    )
  }

  /// Sets a toggle, failing the test if it does not take. A lost tap would otherwise go unnoticed
  /// and skew every score that follows it.
  private func set(app: XCUIApplication, name: String, value: Bool) async throws {
    let control = try #require(
      await app.collectionViews.firstMatch.makeVisible(element: app.switches[name]),
      "\(name) is not in the questionnaire"
    )
    let didSet = await control.setSwitch(to: value, in: app)
    try #require(didSet, "\(name) did not switch \(value ? "on" : "off")")
  }

  /// Brings the results on screen and waits for the risk level the caller expects, so a
  /// screenshot is never taken of a screen that disagrees with its own filename.
  ///
  /// The compact layout reaches the results through a tab; the regular layout keeps them in the
  /// split view's detail column, where there is no tab to tap. Scrolling the questionnaire
  /// minimizes the tab bar, so the tab only becomes reachable again after scrolling back to the
  /// top.
  private func showResults(in app: XCUIApplication, expecting riskLevel: String) async throws {
    scrollToTop(in: app)

    let riskLevelText = app.staticTexts["riskLevelText"]
    let resultsTab = app.buttons["Results"]
    if await resultsTab.wait(timeout: ScaledTimeouts.short) {
      // The tab bar is one of the translucent bars that can swallow a plain tap, so escalate
      // until the results actually render.
      await resultsTab.firstMatch.tap(
        untilExists: riskLevelText,
        using: XCUIElement.TapStrategy.escalating
      )
    }

    try #require(await riskLevelText.wait(timeout: 5), "Results are not on screen")

    let settled = await riskLevelText.waitFor(
      NSPredicate(format: "label == %@", riskLevel),
      timeout: 10
    )
    try #require(settled, "The risk level never became \(riskLevel)")

    try await Task.sleep(for: .seconds(2))  // let the gauge finish sweeping to the score
  }

  /// Scrolls the questionnaire back to its top.
  ///
  /// Scrolls the form itself rather than tapping the status bar to scroll-to-top: on iPadOS 26 a
  /// tap delivered to SpringBoard's status bar pulls a full-screen app into a window, and every
  /// screenshot taken after it shows the app floating over the desktop with the dock visible.
  private func scrollToTop(in app: XCUIApplication) {
    let collectionView = app.collectionViews.firstMatch
    guard collectionView.exists else { return }

    for _ in 0..<5 { collectionView.swipeDown() }
  }

  /// The stills `promo/storyboard.json` captions, which also sets their order in the listing.
  private enum Shot: String {
    case resultsModerateRisk = "results-moderate-risk"
    case questions
    case resultsHighRisk = "results-high-risk"
    case resultsLowRisk = "results-low-risk"
    case pilot
  }
}
