import Combine
import EventKit
import SwiftUI
import WidgetKit

@main
struct AgendaPilotApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @State private var store = EKEventStore()
    @State private var status = EKEventStore.authorizationStatus(for: .event)
    @State private var requesting = false
    @State private var accessError = false

    var body: some Scene {
        Window("Agenda Widget", id: "setup") {
            VStack(alignment: .leading, spacing: 12) {
                Label("Agenda", systemImage: "calendar")
                    .font(.title2.bold())
                Text("Add Agenda for a compact view or Agenda Overview for more room.")
                if status == .fullAccess {
                    Text("Calendar connected. Right-click a widget and choose Edit Widget to configure its calendars.")
                        .foregroundStyle(.secondary)
                    Button("Refresh Widget", action: refreshWidget)
                } else if status == .denied || status == .restricted {
                    Text("Allow Calendar access in System Settings → Privacy & Security → Calendars.")
                        .foregroundStyle(.secondary)
                } else {
                    Button("Connect Calendar") {
                        Task { await connectCalendar() }
                    }
                    .disabled(requesting)
                }
                if accessError {
                    Text("Calendar access could not be requested. Try again or check System Settings.")
                        .foregroundStyle(.secondary)
                }
                Text("Add Agenda from Edit Widgets on your desktop or in Notification Center.")
                    .foregroundStyle(.secondary)
            }
            .padding(24)
            .frame(width: 380, alignment: .leading)
            .onChange(of: scenePhase) {
                if scenePhase == .active { updateAuthorization() }
            }
            .onReceive(
                NotificationCenter.default.publisher(for: .EKEventStoreChanged, object: store)
                    .debounce(for: .seconds(2), scheduler: RunLoop.main)
            ) { _ in
                refreshWidget()
            }
        }
        .windowResizability(.contentSize)
    }

    private func connectCalendar() async {
        guard !requesting else { return }
        requesting = true
        accessError = false
        defer { requesting = false }
        do {
            _ = try await store.requestFullAccessToEvents()
        } catch {
            accessError = true
        }
        updateAuthorization()
    }

    private func updateAuthorization() {
        let currentStatus = EKEventStore.authorizationStatus(for: .event)
        guard status != currentStatus else { return }
        status = currentStatus
        refreshWidget()
    }

    private func refreshWidget() {
        WidgetCenter.shared.reloadAllTimelines()
    }
}
