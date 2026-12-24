# RYU Launcher — Native iOS App (`RYU-Launcher.ipa`)

Original SwiftUI iOS launcher connected directly to your `https://rosryu.com/api/launcher/*` API:
- Login + automatic token refresh + iOS Keychain storage (passwords never stored)
- Live server status & maintenance banner
- Announcements & patch notes feed
- Account profile, rank, diamonds & certificate status
- Settings & logout/account switching

## Option A — Build `RYU-Launcher.ipa` Without a Mac (GitHub Actions)

1. Push this repo folder to GitHub (private or public).
2. Open the **Actions** tab → select **Build RYU-Launcher.ipa (iOS)** → click **Run workflow**.
3. Wait ~2 minutes for the `macos-latest` runner to finish.
4. Download the **`RYU-Launcher-ipa`** artifact zip — inside is your real **`RYU-Launcher.ipa`**.

## Option B — Build on a Mac with Xcode

```bash
cd ios-launcher
chmod +x build-ipa.sh
./build-ipa.sh
```
Output: `ios-launcher/RYU-Launcher.ipa`

## Publish to Your ROS RYU Website

1. Open `https://rosryu.com/admin` → **Game & Launcher Management**.
2. Under **Resumable Chunked Upload**, choose Target **`App Package / IPA`** and upload `RYU-Launcher.ipa`.
3. Under **Publish App Package**, enter:
   - App Name: `RYU Launcher`
   - Version: `1.0.0`
   - Platform: `iOS (.ipa)`
   - File: `RYU-Launcher.ipa`
4. Click **Sign & Publish App Package**.
5. Customers on iPhone/iPad (iOS 16+ with **Developer Mode ON**) sign in at `https://rosryu.com/api/login`, provide their `.p12` + `.mobileprovision`, and install straight to their Home Screen via Safari (`itms-services://`).
