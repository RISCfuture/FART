import Testing
import XCUIAutomation
import XCUITestKit

@MainActor
@Suite(.terminatesApp)
struct QuestionnaireTests {
  let tabBar: TabBarPage

  init() async {
    tabBar = await FARTApp.launch()
  }

  @Test
  func `Flight type switch shows correct fields`() async throws {
    let q = try await tabBar.goToQuestionnaire()

    // VFR by default — scroll to last VFR weather toggle to ensure all are loaded
    await q.scrollTo("vfrFlightFollowingToggle")

    let weather = q.weatherSection

    // VFR toggles visible
    await weather.vfrFlightFollowingToggle.assertExists()
    await weather.vfrFlightPlanToggle.assertExists()
    await weather.vfrVisibilityUnder5Toggle.assertExists()
    await weather.vfrCeilingUnder3000Toggle.assertExists()

    // IFR toggles not present
    await weather.ifrLowCeilingToggle.assertHidden()
    await weather.ifrLowVisibilityToggle.assertHidden()
    await weather.ifrApproachTypePicker.assertHidden()

    // Switch to IFR
    try await weather.selectIFR()

    // IFR toggles visible
    await weather.ifrLowCeilingToggle.assertExists()
    await weather.ifrLowVisibilityToggle.assertExists()
    await weather.ifrApproachTypePicker.assertExists()

    // VFR toggles gone
    await weather.vfrCeilingUnder3000Toggle.assertHidden()
    await weather.vfrVisibilityUnder5Toggle.assertHidden()
    await weather.vfrFlightPlanToggle.assertHidden()
    await weather.vfrFlightFollowingToggle.assertHidden()

    // Switch back to VFR
    try await weather.selectVFR()

    // VFR toggles back
    await weather.vfrCeilingUnder3000Toggle.assertExists()
    await weather.vfrVisibilityUnder5Toggle.assertExists()
    await weather.vfrFlightPlanToggle.assertExists()
    await weather.vfrFlightFollowingToggle.assertExists()

    // IFR toggles gone again
    await weather.ifrLowCeilingToggle.assertHidden()
    await weather.ifrLowVisibilityToggle.assertHidden()
    await weather.ifrApproachTypePicker.assertHidden()
  }

  @Test
  func `VFR to IFR clears VFR fields and resets score`() async throws {
    // VFR >100h
    try await tabBar.goToPilotProfile()
      .selectVFR()
      .selectOver100Hours()

    // Turn on vfrCeilingUnder3000(+2) + vfrFlightPlan(-2) → score 0
    var q = try await tabBar.goToQuestionnaire()
    try await q.weatherSection
      .setVFRCeilingUnder3000(true)
      .setVFRFlightPlan(true)

    try await tabBar.goToResults()
      .assertResults(score: "0", riskLevel: "LOW RISK")

    // Turn on lessThan50InType(+5), turn off vfrFlightPlan → score 7
    q = try await tabBar.goToQuestionnaire()
    try await q.pilotSection.setLessThan50InType(true)
    try await q.weatherSection.setVFRFlightPlan(false)

    try await tabBar.goToResults()
      .assertResults(score: "7", riskLevel: "LOW RISK")

    // Switch IFR (clears VFR fields) then back to VFR → score 5
    q = try await tabBar.goToQuestionnaire()
    try await q.weatherSection.selectIFR()
    try await q.weatherSection.selectVFR()

    try await tabBar.goToResults()
      .assertResults(score: "5", riskLevel: "LOW RISK")
  }

  @Test
  func `IFR to VFR clears IFR fields and resets score`() async throws {
    // VFR >100h
    try await tabBar.goToPilotProfile()
      .selectVFR()
      .selectOver100Hours()

    // Switch to IFR flight type → approach defaults to none(+4)
    var q = try await tabBar.goToQuestionnaire()
    try await q.weatherSection.selectIFR()
    try await q.weatherSection
      .setIFRLowCeiling(true)
      .setIFRLowVisibility(true)
    try await q.pilotSection.setLessThan50InType(true)

    // Score: 5 + 2 + 2 + 4(none) = 13
    try await tabBar.goToResults()
      .assertResults(score: "13", riskLevel: "LOW RISK")

    // Switch VFR (clears IFR fields) then back to IFR → score 9
    q = try await tabBar.goToQuestionnaire()
    try await q.weatherSection.selectVFR()
    try await q.weatherSection.selectIFR()

    // Only lessThan50InType(5) + none approach(4) = 9
    try await tabBar.goToResults()
      .assertResults(score: "9", riskLevel: "LOW RISK")
  }

  @Test
  func `Pilot toggles affect score`() async throws {
    // VFR >100h
    try await tabBar.goToPilotProfile()
      .selectVFR()
      .selectOver100Hours()

    // All 7 pilot toggles: 5+3+4+5-1-3-3 = 10
    let q = try await tabBar.goToQuestionnaire()
    try await q.pilotSection.setAllToggles(
      lessThan50InType: true,
      lessThan15InLast90: true,
      afterWork: true,
      lessThan8HrSleep: true,
      dualInLast90: true,
      wingsInLast6Mo: true,
      ifrCurrent: true
    )

    try await tabBar.goToResults()
      .assertResults(score: "10", riskLevel: "LOW RISK")
  }

  @Test
  func `Condition toggles affect score`() async throws {
    // VFR >100h
    try await tabBar.goToPilotProfile()
      .selectVFR()
      .selectOver100Hours()

    // All 4 condition toggles: 5+4+4+4 = 17
    let q = try await tabBar.goToQuestionnaire()
    try await q.conditionsSection.setAllToggles(
      night: true,
      strongWinds: true,
      strongCrosswinds: true,
      mountainous: true
    )

    try await tabBar.goToResults()
      .assertResults(score: "17", riskLevel: "LOW RISK")
  }

  @Test
  func `Airport toggles affect score`() async throws {
    // VFR >100h
    try await tabBar.goToPilotProfile()
      .selectVFR()
      .selectOver100Hours()

    // All 4 airport toggles: 5+3+3+3 = 14
    let q = try await tabBar.goToQuestionnaire()
    try await q.airportSection.setAllToggles(
      nontowered: true,
      shortRunway: true,
      wetOrSoftField: true,
      runwayObstacles: true
    )

    try await tabBar.goToResults()
      .assertResults(score: "14", riskLevel: "LOW RISK")
  }

  @Test
  func `Weather toggles affect score`() async throws {
    // VFR >100h
    try await tabBar.goToPilotProfile()
      .selectVFR()
      .selectOver100Hours()

    // VFR weather toggles + noDestWx: 2+2+4-2-3 = 3
    let q = try await tabBar.goToQuestionnaire()
    try await q.weatherSection
      .setVFRCeilingUnder3000(true)
      .setVFRVisibilityUnder5(true)
      .setNoDestWx(true)
      .setVFRFlightPlan(true)
      .setVFRFlightFollowing(true)

    try await tabBar.goToResults()
      .assertResults(score: "3", riskLevel: "LOW RISK")
  }
}
