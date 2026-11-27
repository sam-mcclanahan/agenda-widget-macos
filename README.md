# Agenda Widget

Agenda Widget shows upcoming calendar events on the macOS desktop and in Notification Center. Choose all calendars or select a different set for each widget. Agenda shows up to three events, and Agenda Overview shows up to four. Ongoing events remain visible until they end.

![Small Agenda and medium Agenda Overview widgets showing an all-day travel event today and two timed events tomorrow, grouped by day and marked with calendar colors.](docs/images/agenda-widgets.png)

## Install

Agenda Widget runs on Apple silicon and Intel Macs with macOS 14 or later.

### Homebrew

```sh
brew install --cask sam-mcclanahan/agenda-widget/agenda-widget
```

### CaskHub

In **CaskHub → Taps → Add Tap**, enter `sam-mcclanahan/agenda-widget`. Open the tap, choose **Install** on the **Agenda Widget** card, and confirm when prompted.

### Direct download

[Download Agenda Widget v0.3.0 for macOS (.dmg)](https://github.com/sam-mcclanahan/agenda-widget-macos/releases/download/v0.3.0/AgendaWidget-v0.3.0.dmg). Open the disk image, drag **Agenda Widget** to **Applications**, then eject the disk image.

### After installation

Open **Agenda Widget** from **Applications**, choose **Connect Calendar**, and approve calendar access. macOS requires full Calendar access to read events. Agenda Widget reads them locally and makes no calendar changes.

In **Edit Widgets**, search for **Agenda Widget** and add **Agenda** or **Agenda Overview**. Right-click the placed widget and choose **Edit Widget** to select its calendars.

## Build from source

The deployment target is macOS 14. The project builds with Xcode 27.2.

1. Open `AgendaPilot.xcodeproj` in Xcode, choose the **AgendaPilot** scheme and **My Mac**, then run the app.
2. In Agenda Widget, click **Connect Calendar** and approve the macOS prompt.
3. Open **Edit Widgets** from the desktop or Notification Center. Search for **Agenda Widget** and add either the small **Agenda** widget or the medium **Agenda Overview** widget.
4. Right-click the widget and choose **Edit Widget**. For either size, choose **All Calendars** or **Selected Calendars**, then choose calendars for the selected mode. Repeat for each widget you add. If a widget from v0.1.0 offers no edit option, remove it and add it again.

To build from the command line, run this from the repository root:

```sh
xcodebuild -project AgendaPilot.xcodeproj -scheme AgendaPilot \
  -configuration Debug -destination 'platform=macOS' \
  -derivedDataPath DerivedData build
open "DerivedData/Build/Products/Debug/Agenda Widget.app"
```

## Calendar access and refresh

Both sizes group upcoming events by day, with calendar-colored markers and time ranges. Agenda shows up to three events and Agenda Overview shows up to four. All Calendars includes event calendars available through macOS Calendar. The widget gallery uses sample events.

WidgetKit controls refresh timing. Agenda requests a new timeline after 30 minutes or at midnight, whichever comes first. You can also open Agenda Widget and click **Refresh Widget** to request an update. If you previously declined access, enable it under **System Settings → Privacy & Security → Calendars**.

## Feedback

[Open a GitHub issue](https://github.com/sam-mcclanahan/agenda-widget-macos/issues) to report a problem or suggest an improvement. For a bug, include your macOS version, widget size, what you expected, and what happened. Fictional event and calendar names are enough to describe the problem.

## License

[MIT License](LICENSE)
