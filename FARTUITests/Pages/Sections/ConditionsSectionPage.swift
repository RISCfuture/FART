class ConditionsSectionPage: BasePage {

  @discardableResult
  func setNight(_ value: Bool) async throws -> Self {
    try await setToggle("nightToggle", to: value)
  }

  @discardableResult
  func setStrongWinds(_ value: Bool) async throws -> Self {
    try await setToggle("strongWindsToggle", to: value)
  }

  @discardableResult
  func setStrongCrosswinds(_ value: Bool) async throws -> Self {
    try await setToggle("strongCrosswindsToggle", to: value)
  }

  @discardableResult
  func setMountainous(_ value: Bool) async throws -> Self {
    try await setToggle("mountainousToggle", to: value)
  }

  @discardableResult
  func setAllToggles(
    night: Bool = false,
    strongWinds: Bool = false,
    strongCrosswinds: Bool = false,
    mountainous: Bool = false
  ) async throws -> Self {
    try await self
      .setNight(night)
      .setStrongWinds(strongWinds)
      .setStrongCrosswinds(strongCrosswinds)
      .setMountainous(mountainous)
  }
}
