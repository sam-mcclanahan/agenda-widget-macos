import AppKit
import SwiftUI
import WidgetKit

@main
@MainActor
final class AgendaAccessibilityHostApp: NSObject, NSApplicationDelegate {
    private var window: NSWindow?

    static func main() {
        let app = NSApplication.shared
        let delegate = AgendaAccessibilityHostApp()
        app.setActivationPolicy(.regular)
        app.delegate = delegate
        withExtendedLifetime(delegate) {
            app.run()
        }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let family: WidgetFamily = CommandLine.arguments.contains("--medium") ? .systemMedium : .systemSmall
        let width: CGFloat = family == .systemSmall ? 164 : 344
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let sampleDate = Date(timeIntervalSince1970: 1_795_694_400)
        let content = GroupedAgendaView(entry: .sample(for: sampleDate, calendar: calendar), family: family)
            .environment(\.calendar, calendar)
            .environment(\.timeZone, calendar.timeZone)
            .environment(\.locale, Locale(identifier: "en_US"))
            .environment(\.widgetRenderingMode, .fullColor)
            .padding(16)
            .frame(width: width, height: 164)
            .background(.background)

        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: width, height: 164),
                              styleMask: [.titled, .closable], backing: .buffered, defer: false)
        window.title = "Agenda Accessibility Test"
        let hostingView = NSHostingView(rootView: content)
        hostingView.setAccessibilityLabel("Agenda widget preview")
        window.contentView = hostingView
        window.center()
        self.window = window
        window.makeKeyAndOrderFront(nil)
    }
}
