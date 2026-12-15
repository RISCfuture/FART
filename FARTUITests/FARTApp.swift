import XCUIAutomation
import XCUITestKit

/// Launches the app under test the way every UI test starts it.
@MainActor
enum FARTApp {

  /// Launches a fresh instance of the app and returns the tab bar the test navigates from.
  static func launch() async -> TabBarPage {
    let app = XCUIApplication()
    app.launchArguments = ["UI-TESTING"]
    await app.launchAndWaitUntilReady { $0.windows.firstMatch }
    return TabBarPage(app: app)
  }
}
