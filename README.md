# Scroll Timer

An iPhone timer that shows in the Dynamic Island how long you have had an app open.

- Counts while the app is open and disappears when you close it.
- Reopen within 10 minutes and it continues. After 10 minutes or more it restarts.
- Three bars fill at 10, 20 and 30 minutes.

Needs iOS 17 and an iPhone with a Dynamic Island. No account, no network, no tracking.

## Install from Windows with a free Apple ID

1. Open the latest passing run under **Actions**, download `ScrollTimer-ipa` and unzip it.
2. Install `ScrollTimer.ipa` with [Sideloadly](https://sideloadly.io) or [AltStore](https://altstore.io).
   If asked about app extensions, **keep them**: the Dynamic Island part is one.
3. On the iPhone, trust your Apple ID under Settings > General > VPN & Device Management,
   and turn on Settings > Privacy & Security > Developer Mode.

Free installs expire after 7 days and have to be refreshed.

## Set up the automations

In Shortcuts, on the Automation tab, make two **App** automations for the app you want to time.
Set both to **Run Immediately**.

| When | Action |
| --- | --- |
| Is Opened | Start Scroll Timer |
| Is Closed | Stop Scroll Timer |

## Known limit

The bars are animated by iOS and stay on time. The text color and size can only change by
themselves once per open, at the next milestone, because updating more often needs push
notifications, which free Apple accounts do not have.

## Build on a Mac

```sh
brew install xcodegen
xcodegen generate
open ScrollTimer.xcodeproj
```

Timer rules are in `App/Core/Session.swift`. Test them with `swift test`.
