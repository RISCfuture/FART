import Testing
import XCUIAutomation
import XCUITestKit

@MainActor
@Suite(.terminatesApp)
struct AboutTests {
  let tabBar: TabBarPage

  init() async {
    tabBar = await FARTApp.launch()
  }

  @Test
  func `About view displays correct content`() async throws {
    let about = try await tabBar.goToAbout()

    let description = try await about.descriptionText()
    try #require(
      description.contains("FAA Safety Team"),
      "Expected description to mention FAA Safety Team"
    )
    try #require(
      description.contains("Flight Risk Assessment Tool"),
      "Expected description to mention Flight Risk Assessment Tool"
    )

    let copyright = try await about.copyrightText()
    try #require(
      copyright.contains("Tim Morgan"),
      "Expected copyright to mention Tim Morgan"
    )
    try #require(
      copyright.contains("MIT License"),
      "Expected copyright to mention MIT License"
    )

    let iconCredits = try await about.iconCreditsText()
    try #require(
      iconCredits.contains("Noun Project"),
      "Expected icon credits to mention Noun Project"
    )

    let moreInfo = try await about.moreInfoButtonLabel()
    try #require(
      moreInfo.contains("FAAST FRAT"),
      "Expected more info button to mention FAAST FRAT"
    )

    let sourceCode = try await about.viewSourceCodeButtonLabel()
    try #require(
      sourceCode.contains("source code"),
      "Expected source code button to mention source code"
    )
  }
}
