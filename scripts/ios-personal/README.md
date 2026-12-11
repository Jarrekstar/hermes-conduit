# Conduit Personal for one iPhone

Run `bash scripts/ios-personal-build.sh` from the checkout with Xcode 27.1 or later and XcodeGen installed. It creates `build/ios-personal/Conduit-Personal.ipa`. Conduit Personal has its own app ID, sign-in, and settings. Watch, widgets, the share extension, push notifications, CarPlay voice, and HealthKit require capabilities or extensions omitted from this build.

Set up [AltStore Classic on the Mac and iPhone](https://faq.altstore.io/altstore-classic/how-to-install-altstore-macos). Select only your iPhone in AltServer and enable Wi-Fi syncing for it in Finder. Copy the IPA to Files on that iPhone, then open AltStore → My Apps → **+** and select the IPA. AltStore signs it with your Apple Account for that device.

Enable **Launch at Login** in AltServer and leave it running while the Mac and iPhone share Wi-Fi. AltStore attempts background refresh before the signing expires. Tap **Refresh All** in **My Apps** to check that the Mac and iPhone can refresh together. [AltServer and background refresh](https://faq.altstore.io/altstore-classic/altserver).

For source updates, rebuild and import the new IPA through the same AltStore installation. Keep the same app ID and Apple Account so the update can replace the existing personal copy and retain its data. Background refresh renews the installed build's signing.
