import Testing
import XCUIAutomation
import XCUITestKit

@MainActor
@Suite(.terminatesApp)
struct PilotProfileTests {
  let tabBar: TabBarPage

  init() async {
    tabBar = await FARTApp.launch()
  }

  @Test
  func `IFR conditional fields visibility`() async throws {
    let profile = try await tabBar.goToPilotProfile()

    // Select IFR — pickers should appear
    try await profile.selectIFR()
    try #require(await profile.isLowCeilingPickerVisible())
    try #require(await profile.isLowVisibilityPickerVisible())

    // Switch back to VFR — pickers should disappear
    try await profile.selectVFR()
    await profile.lowCeilingPicker.assertHidden()
    await profile.lowVisibilityPicker.assertHidden()

    // Switch to IFR again — pickers should reappear
    try await profile.selectIFR()
    try #require(await profile.isLowCeilingPickerVisible())
    try #require(await profile.isLowVisibilityPickerVisible())
  }

  /// The thresholds are the one place in the app a pilot types a number rather than tapping one,
  /// and each is bound to a preference that echoes the write back asynchronously. A field that
  /// rewrote itself from that lagging value would mangle what was being typed, and one that never
  /// wrote would leave the questionnaire asking about the old threshold — neither of which shows
  /// up anywhere but here.
  @Test
  func `Short runway threshold survives typing and navigation`() async throws {
    let profile = try await tabBar.goToPilotProfile()
    try await profile.enter("4550", into: profile.shortRunwayField)
    let typedNumber = await profile.enteredNumber(in: profile.shortRunwayField)
    try #require(typedNumber == "4550")

    // The threshold's whole purpose is the question it writes, so it has to have reached
    // preferences and not just the field it was typed into.
    let questionnaire = try await tabBar.goToQuestionnaire()
    let threshold = await questionnaire.airportSection.shortRunwayThreshold()
    try #require(threshold == "4550")

    let returnedNumber = try await tabBar.goToPilotProfile().enteredNumber(
      in: profile.shortRunwayField
    )
    try #require(returnedNumber == "4550")
  }

  @Test
  func `Rating affects risk categorization`() async throws {
    // VFR <100h (defaults). Score 18 → VFR<100h MODERATE (>14)
    let q = try await tabBar.goToQuestionnaire()
    try await q.pilotSection
      .setLessThan50InType(true)
      .setAfterWork(true)
      .setLessThan8HrSleep(true)
    try await q.weatherSection.setNoDestWx(true)

    try await tabBar.goToResults()
      .assertResults(score: "18", riskLevel: "MODERATE RISK")

    // Switch to IFR. Score stays 18 → IFR<100h LOW (≤20)
    try await tabBar.goToPilotProfile()
      .selectIFR()

    try await tabBar.goToResults()
      .assertResults(score: "18", riskLevel: "LOW RISK")
  }

  @Test
  func `Hours affects risk categorization`() async throws {
    // VFR <100h (defaults). Score 18 → VFR<100h MODERATE (>14)
    let q = try await tabBar.goToQuestionnaire()
    try await q.pilotSection
      .setLessThan50InType(true)
      .setAfterWork(true)
      .setLessThan8HrSleep(true)
    try await q.weatherSection.setNoDestWx(true)

    try await tabBar.goToResults()
      .assertResults(score: "18", riskLevel: "MODERATE RISK")

    // Switch to >100h. Score stays 18 → VFR>100h LOW (≤20)
    try await tabBar.goToPilotProfile()
      .selectOver100Hours()

    try await tabBar.goToResults()
      .assertResults(score: "18", riskLevel: "LOW RISK")
  }
}
