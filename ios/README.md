# Cashbook for iPhone and iPad

Cashbook version 1.8, bundle id `com.christeen.cashbook`, iOS 16 or above.

## Honest first point

An iPhone cannot install an APK. APK is the Android package format. Apple
uses IPA packages, and an IPA can only be built and signed with Xcode on a
Mac, using an Apple Developer account. No signed IPA is included in this
repository, and none can be produced from a Linux or Windows machine.

What is included here is the complete iOS project source, ready to open in
Xcode, plus a web version in `../web` that iPhone users can add to the home
screen today without a Mac.

## What this project is

A small SwiftUI app that shows the exact same Cashbook interface as Android,
bundled as `Cashbook/Resources/index.html`. That file is a copy of
`../assets/index.html`. When the interface changes, copy the new file over it
before building, so Android and iPhone stay in step.

Data is saved inside the app container, in Application Support, through a
small Swift bridge. Backup export uses the iOS share sheet. The app works
fully offline, has no account, no tracking and asks for no permissions.

## Build it on a Mac

1. Install Xcode from the Mac App Store.
2. Open `Cashbook.xcodeproj` in this folder.
3. Select the Cashbook target, open Signing and Capabilities, and choose your
   Apple ID team. A free Apple ID works for installing on your own iPhone,
   the app then needs reinstalling about every 7 days. A paid Apple Developer
   account removes that limit and is needed for TestFlight or the App Store.
4. Connect the iPhone, select it as the run destination, and press Run.
5. For an IPA to share, use Product, Archive, then Distribute App. Sharing an
   IPA outside TestFlight or the App Store needs the right developer programme
   membership, Apple does not allow plain IPA downloads like Android APK files.

## No Mac, use the web version

Open the Cashbook web version in Safari on the iPhone, tap Share, then Add to
Home Screen. It opens full screen with the Cashbook icon, works offline after
the first load, and saves data on that phone. See `../web/README.md`.

Note that the web version and the native app keep separate data on the same
phone. Use backup export and import in Reports to move data between them, or
between Android and iPhone.
