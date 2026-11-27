import AppIntents
import EventKit
import SwiftUI
import WidgetKit

struct AgendaDay: Identifiable {
    let date: Date
    let events: [AgendaEvent]

    var id: Date { date }
}

struct AgendaEntry: TimelineEntry {
    let date: Date
    let message: LocalizedStringResource?
    let days: [AgendaDay]

    init(date: Date, state: AgendaState, calendar: Calendar) {
        self.date = date
        if case .ready(let events) = state, !events.isEmpty {
            let today = calendar.startOfDay(for: date)
            let byDay = Dictionary(grouping: events) {
                max(today, calendar.startOfDay(for: $0.startsAt))
            }
            days = byDay.map { AgendaDay(date: $0.key, events: $0.value) }
                .sorted { $0.date < $1.date }
            message = nil
        } else {
            days = []
            message = state.message ?? "No upcoming events"
        }
    }

    static func live(calendarIDs: [String]?, limit: Int, at date: Date) -> Self {
        let calendar = Calendar.current
        let state = AgendaCalendar.upcoming(
            in: EKEventStore(), calendarIDs: calendarIDs, limit: limit, now: date, calendar: calendar
        )
        return Self(date: date, state: state, calendar: calendar)
    }

    func timeline() -> Timeline<Self> {
        let refresh = date.addingTimeInterval(30 * 60)
        let midnight = Calendar.current.dateInterval(of: .day, for: date)?.end ?? refresh
        return Timeline(entries: [self], policy: .after(min(refresh, midnight)))
    }

    static func sample(for day: Date, calendar: Calendar) -> Self {
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: day) ?? day
        let personal = CGColor(red: 0.24, green: 0.47, blue: 0.85, alpha: 1)
        let work = CGColor(red: 0.60, green: 0.30, blue: 0.80, alpha: 1)
        let planning = calendar.date(bySettingHour: 10, minute: 30, second: 0, of: tomorrow) ?? tomorrow
        let pickup = calendar.date(bySettingHour: 16, minute: 15, second: 0, of: tomorrow) ?? tomorrow
        let events = [
            AgendaEvent(id: "travel", title: String(localized: "Travel day"), startsAt: day, isAllDay: true,
                        endsAt: nil, calendarName: String(localized: "Personal"), calendarColor: personal),
            AgendaEvent(id: "planning", title: String(localized: "Weekly planning"), startsAt: planning, isAllDay: false,
                        endsAt: planning.addingTimeInterval(3600), calendarName: String(localized: "Work"), calendarColor: work),
            AgendaEvent(id: "pickup", title: String(localized: "Pick up library books"), startsAt: pickup, isAllDay: false,
                        endsAt: pickup.addingTimeInterval(1800), calendarName: String(localized: "Personal"), calendarColor: personal)
        ]
        return Self(date: day, state: .ready(events), calendar: calendar)
    }
}

struct AgendaProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> AgendaEntry {
        .sample(for: .now, calendar: .current)
    }

    func snapshot(for configuration: AgendaConfiguration, in context: Context) async -> AgendaEntry {
        let now = Date.now
        if context.isPreview { return .sample(for: now, calendar: .current) }
        return .live(calendarIDs: configuration.selectedCalendarIDs, limit: 3, at: now)
    }

    func timeline(for configuration: AgendaConfiguration, in context: Context) async -> Timeline<AgendaEntry> {
        AgendaEntry.live(calendarIDs: configuration.selectedCalendarIDs, limit: 3, at: .now).timeline()
    }
}

struct AgendaWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: AgendaCalendar.widgetKind,
            intent: AgendaConfiguration.self,
            provider: AgendaProvider()
        ) { entry in
            GroupedAgendaView(entry: entry, family: .systemSmall)
        }
        .configurationDisplayName("Agenda")
        .description("See a compact agenda across your calendars.")
        .supportedFamilies([.systemSmall])
    }
}
