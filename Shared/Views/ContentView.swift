import Foundation
import SwiftUI

#if os(macOS)
  import Defaults

  /// Stable identifiers for the app's macOS scenes, used with `openWindow(id:)`.
  enum FARTWindowID {
    static let main = "main"
    static let about = "about"
    static let welcome = "welcome"
  }

  extension FocusedValues {
    /// The questionnaire belonging to the key window, so menu commands (Reset, Print,
    /// Export) act on the assessment the pilot is currently looking at.
    @Entry var questionnaire: Questionnaire?
  }
#endif

struct ContentView: View {
  #if os(macOS)
    @Environment(\.openWindow)
    private var openWindow

    @Default(.hasCompletedWelcome)
    private var hasCompletedWelcome
  #endif

  @State private var questionnaire = Questionnaire()

  #if !os(macOS)
    @State private var selectedTab = AppTab.pilot
    @State private var webLink: WebLink?
  #endif

  var body: some View {
    #if os(macOS)
      macOSLayout
        .restoringAnswers(of: questionnaire)
        .recomputingScore(for: questionnaire)
        .requestsAgeRangeOnce(isEnabled: isAgeRangeRequestEnabled)
    #else
      iOSLayout
        .sheet(item: $webLink) { link in
          WebLinkSheet(link: link) { webLink = nil }
        }
        .restoringAnswers(of: questionnaire)
        .recomputingScore(for: questionnaire)
        .requestsAgeRangeOnce(isEnabled: isAgeRangeRequestEnabled)
    #endif
  }

  /// Whether this launch is a real one, as opposed to a UI test, unit-test host or preview. The
  /// age-range entitlement exists only on iOS and macOS.
  private var isAgeRangeRequestEnabled: Bool {
    #if os(visionOS)
      false
    #else
      let info = ProcessInfo.processInfo
      return !info.arguments.contains("UI-TESTING")
        && info.environment["XCTestConfigurationFilePath"] == nil
        && info.environment["XCODE_RUNNING_FOR_PREVIEWS"] != "1"
    #endif
  }

  #if os(macOS)
    private var macOSLayout: some View {
      NavigationSplitView {
        InputColumn(questionnaire: questionnaire) { QuestionnaireView() }
          .navigationSplitViewColumnWidth(min: 320, ideal: 380)
          .navigationTitle("Questionnaire")
      } detail: {
        ResultsView()
          .environment(questionnaire)
          .navigationTitle("Results")
      }
      .focusedSceneValue(\.questionnaire, questionnaire)
      .task {
        if !hasCompletedWelcome { openWindow(id: FARTWindowID.welcome) }
      }
    }
  #endif

  #if !os(macOS)
    @Environment(\.horizontalSizeClass)
    var horizontalSizeClass

    @ViewBuilder private var iOSLayout: some View {
      if horizontalSizeClass == .regular {
        twoColumnLayout
      } else {
        oneColumnLayout
      }
    }

    private var oneColumnLayout: some View {
      TabView(selection: $selectedTab) {
        Tab("Pilot", image: "Pilot", value: AppTab.pilot) {
          NavigationStack {
            PilotProfileView()
              .environment(questionnaire)
              .navigationTitle("Pilot Profile")
          }
        }

        Tab("Questions", systemImage: "checklist.checked", value: AppTab.questions) {
          NavigationStack {
            QuestionnaireView()
              .environment(questionnaire)
              .navigationTitle("Questionnaire")
          }
        }

        Tab("Results", systemImage: "gauge.with.dots.needle.bottom.0percent", value: AppTab.results)
        {
          NavigationStack {
            ResultsView()
              .environment(questionnaire)
              .navigationTitle("Results")
          }
        }

        Tab("About", systemImage: "info.circle", value: AppTab.about) {
          NavigationStack {
            AboutView(webLink: $webLink).navigationTitle("About")
          }
        }
      }
      // Drop the accessory entirely on Results, where the gauge already shows the score and
      // risk; an empty accessory would still leave a stray capsule behind.
      .iPhoneTabBarChrome(questionnaire, hideScoreBadge: selectedTab == .results)
    }

    /// The sidebar's selection: `selectedTab`, with Results shown as Questions because the
    /// detail column always shows Results.
    private var sidebarTab: Binding<AppTab> {
      Binding(
        get: { selectedTab == .results ? .questions : selectedTab },
        set: { selectedTab = $0 }
      )
    }

    private var twoColumnLayout: some View {
      NavigationSplitView(preferredCompactColumn: .constant(.detail)) {
        TabView(selection: sidebarTab) {
          Tab("Pilot", image: "Pilot", value: AppTab.pilot) {
            PilotProfileView().environment(questionnaire)
          }
          Tab("Questions", systemImage: "checklist.checked", value: AppTab.questions) {
            QuestionnaireView().environment(questionnaire)
          }
          Tab("About", systemImage: "info.circle", value: AppTab.about) {
            NavigationStack {
              AboutView(webLink: $webLink).navigationTitle("About")
            }
          }
        }
      } detail: {
        NavigationStack {
          ResultsView().environment(questionnaire)
        }
      }
    }
  #endif
}

/// Keeps a questionnaire's answers in the scene's storage, so a window the system brings
/// back after terminating the app returns to the assessment it was showing rather than a
/// blank form. Each scene stores its own answers, so two windows restore independently.
private struct AnswerRestoration: ViewModifier {
  let questionnaire: Questionnaire

  @SceneStorage("answers")
  private var storedAnswers: Data?

  func body(content: Content) -> some View {
    content
      .task { questionnaire.restoreAnswers(from: storedAnswers) }
      .onChange(of: questionnaire.answers) { _, answers in
        storedAnswers = try? JSONEncoder().encode(answers)
      }
  }
}

private extension View {
  /// Ties `questionnaire` to the scene's storage, so its answers survive the scene being
  /// terminated and restored.
  func restoringAnswers(of questionnaire: Questionnaire) -> some View {
    modifier(AnswerRestoration(questionnaire: questionnaire))
  }

  /// Keeps `questionnaire`'s score and risk current for as long as this scene is on screen,
  /// and stops when it goes away.
  func recomputingScore(for questionnaire: Questionnaire) -> some View {
    task { await questionnaire.observeChanges() }
  }
}

#if !os(macOS)
  /// The selectable tabs, shared by the single-column layout's tab bar and the two-column
  /// layout's sidebar.
  private enum AppTab {
    case pilot, questions, results, about
  }

  private extension View {
    /// Applies the iPhone tab bar's chrome: auto-minimizing on scroll and the score-badge
    /// bottom accessory (hidden when `hideScoreBadge`). Both APIs exist only on iOS, so on
    /// visionOS the tab bar is shown without them.
    @ViewBuilder
    func iPhoneTabBarChrome(_ questionnaire: Questionnaire, hideScoreBadge: Bool) -> some View {
      #if os(iOS)
        tabBarMinimizeBehavior(.onScrollDown)
          .scoreBadgeAccessory(questionnaire, hidden: hideScoreBadge)
      #else
        self
      #endif
    }

    #if os(iOS)
      /// Attaches the risk-score badge as the tab bar's bottom accessory, hiding it when
      /// `hidden`. The modifier stays applied either way so the `TabView` keeps its identity —
      /// conditionally applying it would rebuild the tab bar and snap the selection highlight
      /// back to the first tab on every crossing.
      func scoreBadgeAccessory(_ questionnaire: Questionnaire, hidden: Bool) -> some View {
        tabViewBottomAccessory(isEnabled: !hidden) {
          RiskScoreBadge()
            .environment(questionnaire)
        }
      }
    #endif
  }
#endif

#if os(macOS)
  /// A scrolling input form column for the master/detail sidebar, with a soft scroll-edge
  /// glass effect at the top so content fades under the toolbar rather than clipping hard.
  private struct InputColumn<Content: View>: View {
    let questionnaire: Questionnaire
    @ViewBuilder let content: () -> Content

    var body: some View {
      ScrollView {
        content()
          .environment(questionnaire)
          .formStyle(.grouped)
          .scrollContentBackground(.hidden)
          .padding()
      }
      .scrollEdgeEffectStyle(.soft, for: .top)
    }
  }
#endif

#if os(iOS)
  /// A compact, live readout of the current FART score and risk level, shown in the tab
  /// bar's bottom accessory so the score stays visible across the Pilot and Questions tabs.
  private struct RiskScoreBadge: View {
    @Environment(Questionnaire.self)
    private var questionnaire

    // The score keeps its own colored, heavy, rounded styling by interpolating a pre-styled
    // AttributedString run into the localized phrase, so translators control the word order
    // (and right-to-left layout) around both the score and the risk descriptor.
    private var summary: AttributedString {
      var score = AttributedString(questionnaire.score.formatted(.number))
      score.foregroundColor = questionnaire.risk.color
      score.font = .system(.subheadline, design: .rounded, weight: .heavy)

      return AttributedString(localized: "\(score) pts., \(questionnaire.risk.inlineLabel)")
    }

    var body: some View {
      Text(summary)
        .font(.subheadline)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .contentTransition(.numericText())
        .padding(.horizontal)
        .animation(.default, value: questionnaire.score)
        .animation(.default, value: questionnaire.risk)
        .accessibilityIdentifier("scoreBadge")
    }
  }
#endif

#Preview {
  ContentView()
}
