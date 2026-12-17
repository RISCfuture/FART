import Defaults
import SwiftUI

#if canImport(DeclaredAgeRange)
  import DeclaredAgeRange
#endif

extension View {
  /// Asks the system once per install for the user's declared age range, as California's Digital
  /// Age Assurance Act (Civil Code § 1798.501) requires of apps distributed through the App Store.
  ///
  /// The app has no age-dependent behavior, so the response is discarded. Only the fact that a
  /// request was made is stored, in local defaults, so the prompt never repeats. Only one window
  /// asks at a time, and a request that ends before the system answers, such as one cancelled or
  /// made offline, is retried on a later launch.
  ///
  /// - Parameter isEnabled: Pass `false` in UI tests, unit-test hosts, previews, and any build
  ///   distributed outside the App Store.
  func requestsAgeRangeOnce(isEnabled: Bool = true) -> some View {
    #if canImport(DeclaredAgeRange)
      modifier(AgeRangeRequest(isEnabled: isEnabled))
    #else
      self
    #endif
  }
}

#if canImport(DeclaredAgeRange)
  private struct AgeRangeRequest: ViewModifier {
    /// Set while a request awaits an answer, so windows appearing meanwhile don't ask again.
    @MainActor private static var isRequestInFlight = false

    let isEnabled: Bool

    @Default(.ageRangeRequested)
    private var requested

    @Environment(\.requestAgeRange)
    private var requestAgeRange

    func body(content: Content) -> some View {
      content.task(id: isEnabled) { await requestIfNeeded() }
    }

    @MainActor
    private func requestIfNeeded() async {
      guard isEnabled, !requested, !Self.isRequestInFlight else { return }
      Self.isRequestInFlight = true
      defer { Self.isRequestInFlight = false }
      do {
        _ = try await requestAgeRange(ageGates: 13, 16, 18)
        requested = true
      } catch let error as AgeRangeService.Error {
        // The system's own answers end the request; anything else, such as a network failure, is
        // retried on a later launch.
        requested = [.notAvailable, .invalidAccount, .declinedOnboarding].contains(error)
      } catch {
        // Cancelled before the system answered: a later launch asks again.
      }
    }
  }
#endif
