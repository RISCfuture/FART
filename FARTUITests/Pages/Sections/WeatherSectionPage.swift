import XCUIAutomation
import XCUITestKit

class WeatherSectionPage: BasePage {

  // MARK: - Field Accessors

  var vfrCeilingUnder3000Toggle: XCUIElement { app.switches["vfrCeilingUnder3000Toggle"] }
  var vfrVisibilityUnder5Toggle: XCUIElement { app.switches["vfrVisibilityUnder5Toggle"] }
  var vfrFlightPlanToggle: XCUIElement { app.switches["vfrFlightPlanToggle"] }
  var vfrFlightFollowingToggle: XCUIElement { app.switches["vfrFlightFollowingToggle"] }
  var ifrLowCeilingToggle: XCUIElement { app.switches["ifrLowCeilingToggle"] }
  var ifrLowVisibilityToggle: XCUIElement { app.switches["ifrLowVisibilityToggle"] }
  var ifrApproachTypePicker: XCUIElement { app.buttons["ifrApproachTypePicker"] }

  // MARK: - Flight Type

  @discardableResult
  func selectVFR() async throws -> Self {
    try await selectPickerOption(picker: "flightTypePicker", option: "flightTypeVFR")
    // Wait for VFR-specific fields to render after flight type switch
    await app.switches["vfrCeilingUnder3000Toggle"].wait(timeout: 5)
    return self
  }

  @discardableResult
  func selectIFR() async throws -> Self {
    try await selectPickerOption(picker: "flightTypePicker", option: "flightTypeIFR")
    // Wait for IFR-specific fields to render after flight type switch
    await app.switches["ifrLowCeilingToggle"].wait(timeout: 5)
    return self
  }

  // MARK: - VFR Toggles

  @discardableResult
  func setVFRCeilingUnder3000(_ value: Bool) async throws -> Self {
    try await setToggle("vfrCeilingUnder3000Toggle", to: value)
  }

  @discardableResult
  func setVFRVisibilityUnder5(_ value: Bool) async throws -> Self {
    try await setToggle("vfrVisibilityUnder5Toggle", to: value)
  }

  @discardableResult
  func setVFRFlightPlan(_ value: Bool) async throws -> Self {
    try await setToggle("vfrFlightPlanToggle", to: value)
  }

  @discardableResult
  func setVFRFlightFollowing(_ value: Bool) async throws -> Self {
    try await setToggle("vfrFlightFollowingToggle", to: value)
  }

  // MARK: - IFR Toggles

  @discardableResult
  func setIFRLowCeiling(_ value: Bool) async throws -> Self {
    try await setToggle("ifrLowCeilingToggle", to: value)
  }

  @discardableResult
  func setIFRLowVisibility(_ value: Bool) async throws -> Self {
    try await setToggle("ifrLowVisibilityToggle", to: value)
  }

  // MARK: - Shared

  @discardableResult
  func setNoDestWx(_ value: Bool) async throws -> Self {
    try await setToggle("noDestWxToggle", to: value)
  }

  // MARK: - Approach Type

  @discardableResult
  func selectApproachPrecision() async throws -> Self {
    try await selectPickerOption(
      picker: "ifrApproachTypePicker",
      option: "approachPrecision"
    )
  }

  @discardableResult
  func selectApproachNonprecision() async throws -> Self {
    try await selectPickerOption(
      picker: "ifrApproachTypePicker",
      option: "approachNonprecision"
    )
  }

  @discardableResult
  func selectApproachCircling() async throws -> Self {
    try await selectPickerOption(
      picker: "ifrApproachTypePicker",
      option: "approachCircling"
    )
  }

  @discardableResult
  func selectApproachNone() async throws -> Self {
    try await selectPickerOption(
      picker: "ifrApproachTypePicker",
      option: "approachNone"
    )
  }

  // MARK: - Visibility Checks

  func isVFRToggleVisible() async -> Bool {
    await app.switches["vfrCeilingUnder3000Toggle"].wait(timeout: 2)
  }

  func isIFRToggleVisible() async -> Bool {
    await app.switches["ifrLowCeilingToggle"].wait(timeout: 2)
  }

  func isApproachPickerVisible() async -> Bool {
    await app.buttons["ifrApproachTypePicker"].wait(timeout: 2)
  }
}
