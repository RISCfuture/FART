import Testing
import XCUIAutomation
import XCUITestKit

@MainActor
@Suite(.terminatesApp)
struct ResultsTests {
  let tabBar: TabBarPage

  init() async {
    tabBar = await FARTApp.launch()
  }

  @Test
  func `Default score and risk level`() async throws {
    let results = try await tabBar.goToResults()
    try await results.assertResults(score: "0", riskLevel: "LOW RISK")

    let description = try await results.riskDescription()
    try #require(
      description.contains("in-the-green"),
      "Expected description to contain 'in-the-green'"
    )
  }

  @Test
  func `IFR approach types affect score`() async throws {
    // IFR >100h
    try await tabBar.goToPilotProfile()
      .selectIFR()
      .selectOver100Hours()

    let q = try await tabBar.goToQuestionnaire()
    try await q.pilotSection.setLessThan50InType(true)

    // Switch to IFR flight type (approach defaults to none +4)
    try await q.weatherSection.selectIFR()

    // Select precision(-2): 5 + (-2) = 3
    try await q.weatherSection.selectApproachPrecision()
    try await tabBar.goToResults()
      .assertResults(score: "3", riskLevel: "LOW RISK")

    // Select nonprecision(+3): 5 + 3 = 8
    _ = try await tabBar.goToQuestionnaire()
    try await q.weatherSection.selectApproachNonprecision()
    try await tabBar.goToResults()
      .assertResults(score: "8", riskLevel: "LOW RISK")

    // Select circling(+7): 5 + 7 = 12
    _ = try await tabBar.goToQuestionnaire()
    try await q.weatherSection.selectApproachCircling()
    try await tabBar.goToResults()
      .assertResults(score: "12", riskLevel: "LOW RISK")

    // Select none(+4): 5 + 4 = 9
    _ = try await tabBar.goToQuestionnaire()
    try await q.weatherSection.selectApproachNone()
    try await tabBar.goToResults()
      .assertResults(score: "9", riskLevel: "LOW RISK")
  }

  @Test
  func `Moderate risk shows correct description`() async throws {
    // VFR >100h, score 21 → MODERATE
    try await tabBar.goToPilotProfile()
      .selectVFR()
      .selectOver100Hours()

    let q = try await tabBar.goToQuestionnaire()
    try await q.pilotSection
      .setLessThan50InType(true)
      .setAfterWork(true)
      .setLessThan8HrSleep(true)
    try await q.conditionsSection.setNight(true)
    try await q.weatherSection.setVFRCeilingUnder3000(true)

    let results = try await tabBar.goToResults()
    try await results.assertResults(score: "21", riskLevel: "MODERATE RISK")

    let description = try await results.riskDescription()
    try #require(
      description.contains("yellow"),
      "Expected description to contain 'yellow'"
    )
  }

  @Test
  func `High risk shows correct description`() async throws {
    // VFR >100h, score 27 → HIGH
    try await tabBar.goToPilotProfile()
      .selectVFR()
      .selectOver100Hours()

    let q = try await tabBar.goToQuestionnaire()
    try await q.pilotSection
      .setLessThan50InType(true)
      .setAfterWork(true)
      .setLessThan8HrSleep(true)
    try await q.conditionsSection
      .setNight(true)
      .setStrongWinds(true)
      .setStrongCrosswinds(true)

    let results = try await tabBar.goToResults()
    try await results.assertResults(score: "27", riskLevel: "HIGH RISK")

    let description = try await results.riskDescription()
    try #require(
      description.contains("red zone"),
      "Expected description to contain 'red zone'"
    )
  }
}
