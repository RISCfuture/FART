import Foundation
import Testing
import XCUIAutomation
import XCUITestKit

@MainActor
class BasePage {
  private static let maxScrollToTopSwipes: UInt = 5

  let app: XCUIApplication

  init(app: XCUIApplication) {
    self.app = app
  }

  @discardableResult
  func waitForElement(_ identifier: String, timeout: TimeInterval = 10) async -> Bool {
    await app.descendants(matching: .any)[identifier].wait(timeout: timeout)
  }

  @discardableResult
  func scrollTo(_ identifier: String) async -> XCUIElement? {
    await scrollTo(app.descendants(matching: .any)[identifier])
  }

  /// Scrolls to an element in the collection view.
  /// First tries from current position, then from top.
  @discardableResult
  func scrollTo(_ element: XCUIElement) async -> XCUIElement? {
    let collectionView = app.collectionViews.firstMatch
    guard await collectionView.wait(timeout: 10) else { return nil }

    if let result = await collectionView.makeVisible(element: element) {
      return result
    }

    await scrollToTop()
    return await collectionView.makeVisible(element: element)
  }

  func scrollToTop() async {
    await app.collectionViews.firstMatch.swipeToTop(maxSwipes: Self.maxScrollToTopSwipes)
  }

  @discardableResult
  func setToggle(_ identifier: String, to value: Bool) async throws -> Self {
    let control = try #require(
      await scrollTo(app.switches[identifier]),
      "Could not find toggle: \(identifier)"
    )
    let didSet = await control.setSwitch(to: value, in: app)
    try #require(didSet, "Could not set toggle \(identifier) to \(value)")
    return self
  }

  func toggleValue(_ identifier: String) async -> Bool {
    let element = app.switches[identifier]
    guard await element.wait(timeout: 3) else { return false }
    return element.value as? String == "1"
  }

  /// Chooses an option from a menu-style picker, keeping the page object's chaining return.
  @discardableResult
  func selectPickerOption(picker: String, option: String) async throws -> Self {
    await settleInView(app.buttons[picker])
    let chosen = await app.selectPickerOption(option, in: picker)
    try #require(chosen != nil, "Could not choose \(option) in \(picker)")
    return self
  }

  /// Brings a picker into the safe band of the form, so a menu is never opened on a button the
  /// form is still scrolling.
  private func settleInView(_ picker: XCUIElement) async {
    guard let control = await scrollTo(picker) else { return }
    await app.scrollIntoSafeBand(control)
  }

  /// The digits in `text`, so an assertion can name the number it expects without minding the
  /// locale's grouping separator.
  func digits(in text: String) -> String {
    text.filter(\.isNumber)
  }

  func textLabel(_ identifier: String) async -> String? {
    let element = app.staticTexts[identifier]
    guard await element.wait(timeout: 5) else { return nil }
    return element.label
  }
}
