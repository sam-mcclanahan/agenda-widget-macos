import AppIntents
import EventKit
import Foundation

struct AgendaCalendarOptions: DynamicOptionsProvider {
    func results() async throws -> IntentItemCollection<String> {
        guard EKEventStore.authorizationStatus(for: .event) == .fullAccess else { return .empty }
        let store = EKEventStore()
        let items = store.calendars(for: .event)
            .sorted { first, second in
                let byTitle = first.title.localizedStandardCompare(second.title)
                if byTitle != .orderedSame { return byTitle == .orderedAscending }
                return first.source.title.localizedStandardCompare(second.source.title) == .orderedAscending
            }
            .map { calendar in
                IntentItem(
                    calendar.calendarIdentifier,
                    title: "\(calendar.title)",
                    subtitle: "\(calendar.source.title)"
                )
            }
        return IntentItemCollection(sections: [IntentItemSection(items: items)])
    }
}

struct AgendaConfiguration: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Configure Agenda"

    // Retain the original parameter so existing widgets keep their selection.
    @Parameter(title: "Calendar", optionsProvider: AgendaCalendarOptions())
    var calendarID: String?

    @Parameter(title: "Show", default: .selected)
    var scope: AgendaCalendarScope

    @Parameter(title: "Calendars", optionsProvider: AgendaCalendarOptions())
    var calendarIDs: [String]?

    static var parameterSummary: some ParameterSummary {
        When(\.$scope, .equalTo, .selected) {
            Summary("Show \(\.$scope)") { \.$calendarIDs }
        } otherwise: {
            Summary("Show \(\.$scope)")
        }
    }

    var selectedCalendarIDs: [String]? {
        guard scope == .selected else { return nil }
        return calendarIDs ?? calendarID.map { [$0] } ?? []
    }
}

enum AgendaCalendarScope: String, AppEnum {
    case all
    case selected

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Calendar Scope"
    static let caseDisplayRepresentations: [Self: DisplayRepresentation] = [
        .all: "All Calendars",
        .selected: "Selected Calendars"
    ]
}

struct MediumAgendaConfiguration: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Configure Agenda"

    @Parameter(title: "Show", default: .selected)
    var scope: AgendaCalendarScope

    @Parameter(title: "Calendars", optionsProvider: AgendaCalendarOptions())
    var calendarIDs: [String]?

    static var parameterSummary: some ParameterSummary {
        When(\.$scope, .equalTo, .selected) {
            Summary("Show \(\.$scope)") { \.$calendarIDs }
        } otherwise: {
            Summary("Show \(\.$scope)")
        }
    }
}
