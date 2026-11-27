import AppIntents
import SwiftUI
import WidgetKit

struct MediumAgendaWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: AgendaCalendar.mediumWidgetKind,
            intent: MediumAgendaConfiguration.self,
            provider: MediumAgendaProvider()
        ) { entry in
            GroupedAgendaView(entry: entry, family: .systemMedium)
        }
        .configurationDisplayName("Agenda Overview")
        .description("See events grouped by day across your calendars.")
        .supportedFamilies([.systemMedium])
    }
}

struct MediumAgendaProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> AgendaEntry {
        .sample(for: .now, calendar: .current)
    }

    func snapshot(for configuration: MediumAgendaConfiguration, in context: Context) async -> AgendaEntry {
        if context.isPreview { return placeholder(in: context) }
        return entry(for: configuration, at: .now)
    }

    func timeline(for configuration: MediumAgendaConfiguration, in context: Context) async -> Timeline<AgendaEntry> {
        entry(for: configuration, at: .now).timeline()
    }

    private func entry(for configuration: MediumAgendaConfiguration, at date: Date) -> AgendaEntry {
        let ids = configuration.scope == .all ? nil : configuration.calendarIDs ?? []
        return .live(calendarIDs: ids, limit: 4, at: date)
    }
}

struct GroupedAgendaView: View {
    @Environment(\.calendar) private var calendar
    @Environment(\.locale) private var locale
    @Environment(\.timeZone) private var timeZone
    let entry: AgendaEntry
    let family: WidgetFamily

    var body: some View {
        VStack(alignment: .leading, spacing: spacing) {
            if !entry.days.isEmpty {
                ForEach(entry.days) { day in
                    VStack(alignment: .leading, spacing: spacing) {
                        Text(dayHeading(day.date))
                            .textCase(.uppercase)
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .accessibilityAddTraits(.isHeader)
                        ForEach(day.events) { event in
                            AgendaEventRow(event: event, isCompact: family == .systemSmall)
                        }
                    }
                }
                .privacySensitive()
            } else {
                Text(family == .systemSmall ? "Agenda" : "Agenda Overview")
                    .font(.subheadline.weight(.semibold))
                    .accessibilityAddTraits(.isHeader)
                Text(entry.message ?? "No upcoming events")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .containerBackground(.background, for: .widget)
    }

    private var spacing: CGFloat { family == .systemSmall ? 3 : 4 }

    private func dayHeading(_ day: Date) -> String {
        let today = calendar.startOfDay(for: entry.date)
        if day == today { return String(localized: "Today", locale: locale) }
        if day == calendar.date(byAdding: .day, value: 1, to: today) {
            return String(localized: "Tomorrow", locale: locale)
        }
        return day.formatted(
            Date.FormatStyle(locale: locale, calendar: calendar, timeZone: timeZone)
                .weekday(.abbreviated).month(.abbreviated).day()
        )
    }
}

private struct AgendaEventRow: View {
    @Environment(\.widgetRenderingMode) private var renderingMode
    @Environment(\.calendar) private var calendar
    @Environment(\.locale) private var locale
    @Environment(\.timeZone) private var timeZone
    let event: AgendaEvent
    let isCompact: Bool

    var body: some View {
        let marker = renderingMode == .fullColor ? event.calendarColor.map { Color(cgColor: $0) } : nil
        let time = timing
        return HStack(spacing: 5) {
            if event.isAllDay {
                Image(systemName: "calendar")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(marker ?? .primary)
                    .accessibilityHidden(true)
                title(event)
            } else if isCompact {
                stripe(marker, height: 18)
                VStack(alignment: .leading, spacing: 0) {
                    title(event)
                    timeLabel(time)
                }
            } else {
                stripe(marker, height: 12)
                title(event)
                Spacer(minLength: 2)
                timeLabel(time)
                    .fixedSize()
            }
        }
        .padding(.horizontal, 5)
        .padding(.vertical, 1)
        .frame(maxWidth: .infinity, minHeight: event.isAllDay ? 17 : 0, alignment: .leading)
        .background((marker ?? .primary).opacity(marker == nil ? 0.08 : 0.16),
                    in: RoundedRectangle(cornerRadius: 5))
        .accessibilityRepresentation {
            Text("\(event.title), \(time), \(event.calendarName)")
        }
    }

    private func stripe(_ marker: Color?, height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 1.5)
            .fill(marker ?? .primary)
            .frame(width: 3, height: height)
            .accessibilityHidden(true)
    }

    private func title(_ event: AgendaEvent) -> some View {
        Text(event.title)
            .font(.caption.weight(.semibold))
            .lineLimit(1)
    }

    private func timeLabel(_ time: String) -> some View {
        Text(time)
            .font(.caption2)
            .foregroundStyle(.secondary)
            .monospacedDigit()
            .lineLimit(1)
    }

    private var timing: String {
        if event.isAllDay { return String(localized: "All day", locale: locale) }
        guard let end = event.endsAt, end > event.startsAt else {
            return event.startsAt.formatted(
                Date.FormatStyle(locale: locale, calendar: calendar, timeZone: timeZone).hour().minute()
            )
        }
        let range = event.startsAt..<end
        let format = Date.IntervalFormatStyle(locale: locale, calendar: calendar, timeZone: timeZone)
            .hour().minute()
        if calendar.isDate(event.startsAt, inSameDayAs: end) {
            return range.formatted(format)
        }
        return range.formatted(format.month(.abbreviated).day())
    }
}
