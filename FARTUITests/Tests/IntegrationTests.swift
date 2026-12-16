import Testing
import XCUIAutomation
import XCUITestKit

@MainActor
@Suite(.terminatesApp)
struct IntegrationTests {
  let tabBar: TabBarPage

  init() async {
    tabBar = await FARTApp.launch()
  }

  // MARK: - VFR >100h (low ≤20, moderate 21-25, high >25)

  @Test
  func `VFR over 100 low risk`() async throws {
    // Score 11: lessThan50InType(5)+afterWork(4)+lessThan8HrSleep(5)+wingsInLast6Mo(-3)
    try await tabBar.goToPilotProfile()
      .selectVFR()
      .selectOver100Hours()

    let q = try await tabBar.goToQuestionnaire()
    try await q.pilotSection
      .setLessThan50InType(true)
      .setAfterWork(true)
      .setLessThan8HrSleep(true)
      .setWingsInLast6Mo(true)

    try await tabBar.goToResults()
      .assertResults(score: "11", riskLevel: "LOW RISK")
  }

  @Test
  func `VFR over 100 moderate risk`() async throws {
    // Score 24: lessThan50InType(5)+afterWork(4)+lessThan8HrSleep(5)+ifrCurrent(-3)
    //          +night(5)+strongWinds(4)+strongCrosswinds(4)
    try await tabBar.goToPilotProfile()
      .selectVFR()
      .selectOver100Hours()

    let q = try await tabBar.goToQuestionnaire()
    try await q.pilotSection
      .setLessThan50InType(true)
      .setAfterWork(true)
      .setLessThan8HrSleep(true)
      .setIFRCurrent(true)
    try await q.conditionsSection
      .setNight(true)
      .setStrongWinds(true)
      .setStrongCrosswinds(true)

    try await tabBar.goToResults()
      .assertResults(score: "24", riskLevel: "MODERATE RISK")
  }

  @Test
  func `VFR over 100 high risk`() async throws {
    // Score 40: lessThan50InType(5)+afterWork(4)+lessThan8HrSleep(5)
    //          +night(5)+strongWinds(4)+strongCrosswinds(4)+mountainous(4)
    //          +nontowered(5)+noDestWx(4)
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
      .setMountainous(true)
    try await q.airportSection.setNontowered(true)
    try await q.weatherSection.setNoDestWx(true)

    try await tabBar.goToResults()
      .assertResults(score: "40", riskLevel: "HIGH RISK")
  }

  // MARK: - VFR <100h (low ≤14, moderate 15-20, high >20)

  @Test
  func `VFR under 100 low risk`() async throws {
    // Score 0: dualInLast90(-1)+wingsInLast6Mo(-3)+ifrCurrent(-3) = -7, floored to 0
    let q = try await tabBar.goToQuestionnaire()
    try await q.pilotSection
      .setDualInLast90(true)
      .setWingsInLast6Mo(true)
      .setIFRCurrent(true)

    try await tabBar.goToResults()
      .assertResults(score: "0", riskLevel: "LOW RISK")
  }

  @Test
  func `VFR under 100 moderate risk`() async throws {
    // Score 18: lessThan50InType(5)+afterWork(4)+lessThan8HrSleep(5)+noDestWx(4)
    let q = try await tabBar.goToQuestionnaire()
    try await q.pilotSection
      .setLessThan50InType(true)
      .setAfterWork(true)
      .setLessThan8HrSleep(true)
    try await q.weatherSection.setNoDestWx(true)

    try await tabBar.goToResults()
      .assertResults(score: "18", riskLevel: "MODERATE RISK")
  }

  @Test
  func `VFR under 100 high risk`() async throws {
    // Score 27: lessThan50InType(5)+afterWork(4)+lessThan8HrSleep(5)
    //          +night(5)+strongWinds(4)+noDestWx(4)
    let q = try await tabBar.goToQuestionnaire()
    try await q.pilotSection
      .setLessThan50InType(true)
      .setAfterWork(true)
      .setLessThan8HrSleep(true)
    try await q.conditionsSection
      .setNight(true)
      .setStrongWinds(true)
    try await q.weatherSection.setNoDestWx(true)

    try await tabBar.goToResults()
      .assertResults(score: "27", riskLevel: "HIGH RISK")
  }

  // MARK: - IFR >100h (low ≤30, moderate 31-35, high >35)

  @Test
  func `IFR over 100 low risk`() async throws {
    // Score 12: lessThan50InType(5)+afterWork(4)+lessThan8HrSleep(5)+precision(-2)
    try await tabBar.goToPilotProfile()
      .selectIFR()
      .selectOver100Hours()

    let q = try await tabBar.goToQuestionnaire()
    try await q.pilotSection
      .setLessThan50InType(true)
      .setAfterWork(true)
      .setLessThan8HrSleep(true)
    try await q.weatherSection.selectIFR()
    try await q.weatherSection.selectApproachPrecision()

    try await tabBar.goToResults()
      .assertResults(score: "12", riskLevel: "LOW RISK")
  }

  @Test
  func `IFR over 100 moderate risk`() async throws {
    // Score 34: lessThan50InType(5)+lessThan15InLast90(3)+afterWork(4)+lessThan8HrSleep(5)
    //          +night(5)+strongWinds(4)+strongCrosswinds(4)+none(4)
    try await tabBar.goToPilotProfile()
      .selectIFR()
      .selectOver100Hours()

    let q = try await tabBar.goToQuestionnaire()
    try await q.pilotSection
      .setLessThan50InType(true)
      .setLessThan15InLast90(true)
      .setAfterWork(true)
      .setLessThan8HrSleep(true)
    try await q.conditionsSection
      .setNight(true)
      .setStrongWinds(true)
      .setStrongCrosswinds(true)
    try await q.weatherSection.selectIFR()

    try await tabBar.goToResults()
      .assertResults(score: "34", riskLevel: "MODERATE RISK")
  }

  @Test
  func `IFR over 100 high risk`() async throws {
    // Score 38: same as moderate + noDestWx(4)
    try await tabBar.goToPilotProfile()
      .selectIFR()
      .selectOver100Hours()

    let q = try await tabBar.goToQuestionnaire()
    try await q.pilotSection
      .setLessThan50InType(true)
      .setLessThan15InLast90(true)
      .setAfterWork(true)
      .setLessThan8HrSleep(true)
    try await q.conditionsSection
      .setNight(true)
      .setStrongWinds(true)
      .setStrongCrosswinds(true)
    try await q.weatherSection.selectIFR()
    try await q.weatherSection.setNoDestWx(true)

    try await tabBar.goToResults()
      .assertResults(score: "38", riskLevel: "HIGH RISK")
  }

  // MARK: - IFR <100h (low ≤20, moderate 21-30, high >30)

  @Test
  func `IFR under 100 low risk`() async throws {
    // Score 4: lessThan50InType(5)+afterWork(4)+ifrCurrent(-3)+precision(-2)
    try await tabBar.goToPilotProfile()
      .selectIFR()

    let q = try await tabBar.goToQuestionnaire()
    try await q.pilotSection
      .setLessThan50InType(true)
      .setAfterWork(true)
      .setIFRCurrent(true)
    try await q.weatherSection.selectIFR()
    try await q.weatherSection.selectApproachPrecision()

    try await tabBar.goToResults()
      .assertResults(score: "4", riskLevel: "LOW RISK")
  }

  @Test
  func `IFR under 100 moderate risk`() async throws {
    // Score 30: lessThan50InType(5)+lessThan15InLast90(3)+afterWork(4)+lessThan8HrSleep(5)
    //          +night(5)+strongWinds(4)+none(4)
    try await tabBar.goToPilotProfile()
      .selectIFR()

    let q = try await tabBar.goToQuestionnaire()
    try await q.pilotSection
      .setLessThan50InType(true)
      .setLessThan15InLast90(true)
      .setAfterWork(true)
      .setLessThan8HrSleep(true)
    try await q.conditionsSection
      .setNight(true)
      .setStrongWinds(true)
    try await q.weatherSection.selectIFR()

    try await tabBar.goToResults()
      .assertResults(score: "30", riskLevel: "MODERATE RISK")
  }

  @Test
  func `IFR under 100 high risk`() async throws {
    // Score 34: same as moderate + strongCrosswinds(4)
    try await tabBar.goToPilotProfile()
      .selectIFR()

    let q = try await tabBar.goToQuestionnaire()
    try await q.pilotSection
      .setLessThan50InType(true)
      .setLessThan15InLast90(true)
      .setAfterWork(true)
      .setLessThan8HrSleep(true)
    try await q.conditionsSection
      .setNight(true)
      .setStrongWinds(true)
      .setStrongCrosswinds(true)
    try await q.weatherSection.selectIFR()

    try await tabBar.goToResults()
      .assertResults(score: "34", riskLevel: "HIGH RISK")
  }
}
