import CoreGraphics
import EventKit
import Foundation

struct AgendaEvent: Identifiable {
    let id: String
    let title: String
    let startsAt: Date
    let isAllDay: Bool
    let endsAt: Date?
    let calendarName: String
    let calendarColor: CGColor?
}

enum AgendaState {
    case needsAccess
    case calendarMissing
    case chooseCalendar
    case ready([AgendaEvent])

    var message: LocalizedStringResource? {
        switch self {
        case .needsAccess: "Open Agenda Widget to allow Calendar access."
        case .calendarMissing: "Calendar unavailable. Choose another in Edit Widget."
        case .chooseCalendar: "Choose a calendar in Edit Widget."
        case .ready: nil
        }
    }
}

enum AgendaCalendar {
    static let widgetKind = "AgendaPilot.Agenda"
    static let mediumWidgetKind = "AgendaPilot.CombinedAgenda"

    // nil means all calendars, while an empty list asks the user to make a selection.
    static func upcoming(
        in store: EKEventStore, calendarIDs: [String]?, limit: Int, now: Date, calendar: Calendar
    ) -> AgendaState {
        guard EKEventStore.authorizationStatus(for: .event) == .fullAccess else {
            return .needsAccess
        }

        let calendars: [EKCalendar]
        if let calendarIDs {
            let ids = Set(calendarIDs)
            guard !ids.isEmpty else { return .chooseCalendar }
            calendars = store.calendars(for: .event).filter { ids.contains($0.calendarIdentifier) }
            guard !calendars.isEmpty else { return .calendarMissing }
        } else {
            calendars = store.calendars(for: .event)
        }

        guard !calendars.isEmpty else { return .ready([]) }

        // EventKit limits a single predicate to four years. Expand the search
        // only when the nearer windows cannot fill the widget.
        let windows = [(Calendar.Component.day, 7), (.month, 3), (.year, 4)]
        var events: [EKEvent] = []
        var start = now
        for (component, length) in windows {
            guard let end = calendar.date(byAdding: component, value: length, to: now) else { break }
            let predicate = store.predicateForEvents(withStart: start, end: end, calendars: calendars)
            events += store.events(matching: predicate)
                .filter { event in
                    event.startDate < end
                        && (start == now || event.startDate >= start)
                        && (event.endDate > now || event.startDate >= now)
                }
                .sorted { first, second in
                    if first.startDate != second.startDate { return first.startDate < second.startDate }
                    return (first.title ?? "") < (second.title ?? "")
                }
                .prefix(limit)
            if events.count >= limit { break }
            start = end
        }

        let upcoming = events.prefix(limit).map { event in
            let title = event.title ?? ""
            return AgendaEvent(
                id: "\(event.calendarItemIdentifier)-\(event.startDate.timeIntervalSinceReferenceDate)",
                title: title.isEmpty ? String(localized: "Untitled event") : title,
                startsAt: event.startDate,
                isAllDay: event.isAllDay,
                endsAt: event.endDate,
                calendarName: event.calendar.title,
                calendarColor: event.calendar.cgColor
            )
        }
        return .ready(upcoming)
    }
}
