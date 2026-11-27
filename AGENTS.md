# Agenda Widget

Agenda Widget is a native macOS 14+ SwiftUI app with a WidgetKit extension. The widgets show upcoming events on the Mac desktop and in Notification Center. They read the calendars configured in Edit Widget via EventKit. Samples appear in the widget gallery preview.

Build with:

```sh
xcodebuild -project AgendaPilot.xcodeproj -scheme AgendaPilot -configuration Debug -destination 'platform=macOS' -derivedDataPath DerivedData build
```

Launch Agenda Widget.app from DerivedData/Build/Products/Debug. Choose Connect Calendar and approve macOS Calendar access, then add Agenda via Edit Widgets if it is not already placed. Right-click the placed widget and choose Edit Widget to select a calendar.

Verify that Agenda shows up to three events and Agenda Overview shows up to four, grouped by day with calendar-colored markers and time ranges. Check All Calendars, Selected Calendars with one or several calendars, and the unconfigured, no-upcoming-events, and access-needed states. Configure two widgets differently and confirm their timelines are independent. Check title truncation and contrast in light, dark, and system-tinted appearances. Verify VoiceOver includes the event time, title, and calendar.

Run the widget accessibility tests on a Mac with an active graphical session:

```sh
xcodebuild -project AgendaPilot.xcodeproj -scheme AgendaAccessibility -destination 'platform=macOS' -parallel-testing-enabled NO test
```

The test host renders the production widget view at small and medium sizes with sample events. It requires no Calendar permissions or installed widgets.
