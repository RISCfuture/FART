import XCUIAutomation

class AirportSectionPage: BasePage {

  /// The runway length the short-runway question asks about, which is the pilot's own threshold
  /// written into the question.
  func shortRunwayThreshold() async -> String {
    guard let toggle = await scrollTo(app.switches["shortRunwayToggle"]) else { return "" }
    return digits(in: toggle.label)
  }

  @discardableResult
  func setNontowered(_ value: Bool) async throws -> Self {
    try await setToggle("nontoweredToggle", to: value)
  }

  @discardableResult
  func setShortRunway(_ value: Bool) async throws -> Self {
    try await setToggle("shortRunwayToggle", to: value)
  }

  @discardableResult
  func setWetOrSoftField(_ value: Bool) async throws -> Self {
    try await setToggle("wetOrSoftFieldToggle", to: value)
  }

  @discardableResult
  func setRunwayObstacles(_ value: Bool) async throws -> Self {
    try await setToggle("runwayObstaclesToggle", to: value)
  }

  @discardableResult
  func setAllToggles(
    nontowered: Bool = false,
    shortRunway: Bool = false,
    wetOrSoftField: Bool = false,
    runwayObstacles: Bool = false
  ) async throws -> Self {
    try await self
      .setNontowered(nontowered)
      .setShortRunway(shortRunway)
      .setWetOrSoftField(wetOrSoftField)
      .setRunwayObstacles(runwayObstacles)
  }
}
