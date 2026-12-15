import Testing
import XCUIAutomation
import XCUITestKit

class AboutPage: BasePage {

  func descriptionText() async throws -> String {
    let element = app.descendants(matching: .any)["aboutDescriptionText"]
    try #require(await element.wait(timeout: 10), "Description text not found")
    return element.label
  }

  func copyrightText() async throws -> String {
    let element = app.descendants(matching: .any)["aboutCopyrightText"]
    try #require(await element.wait(timeout: 10), "Copyright text not found")
    return element.label
  }

  func iconCreditsText() async throws -> String {
    let element = app.descendants(matching: .any)["aboutIconCreditsText"]
    try #require(await element.wait(timeout: 10), "Icon credits text not found")
    return element.label
  }

  func moreInfoButtonLabel() async throws -> String {
    let element = app.descendants(matching: .any)["moreInfoButton"]
    try #require(await element.wait(timeout: 10), "More info button not found")
    return element.label
  }

  func viewSourceCodeButtonLabel() async throws -> String {
    let element = app.descendants(matching: .any)["viewSourceCodeButton"]
    try #require(await element.wait(timeout: 10), "View source code button not found")
    return element.label
  }
}
