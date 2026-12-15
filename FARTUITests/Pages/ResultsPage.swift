import Testing
import XCUIAutomation
import XCUITestKit

class ResultsPage: BasePage {

  /// The score readout is one merged accessibility element, so its number is the element's
  /// value rather than its label.
  private var scoreElement: XCUIElement { app.descendants(matching: .any)["scoreText"] }

  func riskLevel() async throws -> String {
    let element = app.staticTexts["riskLevelText"]
    try #require(await element.wait(timeout: 5), "Risk level text not found")
    return element.label
  }

  func riskDescription() async throws -> String {
    let element = app.staticTexts["riskDescriptionText"]
    try #require(await element.wait(timeout: 5), "Risk description text not found")
    return element.label
  }

  func assertResults(score: String, riskLevel expectedRisk: String) async throws {
    try #require(await scoreElement.wait(timeout: 5), "Score gauge not found")
    let spokenScore = scoreElement.value as? String ?? ""
    try #require(
      digits(in: spokenScore) == score,
      "Expected score \(score) but got \(spokenScore)"
    )

    let riskElement = app.staticTexts["riskLevelText"]
    try #require(await riskElement.wait(timeout: 5), "Risk level text not found")
    try #require(
      riskElement.label == expectedRisk,
      "Expected \(expectedRisk) but got \(riskElement.label)"
    )
  }
}
