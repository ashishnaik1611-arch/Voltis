# Voltis — iOS App

A productivity-focused iOS app built with SwiftUI.

## Requirements

- Xcode 15+
- iOS 17+
- A running instance of [voltis_backend](../voltis_backend)

## Getting Started

### 1. Configure the API base URL

The app reads the backend URL from a local Xcode configuration file that is **not committed to git**.

```bash
# From the repo root
cp Config.xcconfig.example Config.xcconfig
```

Open `Config.xcconfig` and set `API_BASE_URL` to the address where your backend is running:

```
API_BASE_URL = http://192.168.1.42:8000
```

> **Tip:** Use your machine's LAN IP (not `localhost`) so a physical device on the same Wi-Fi can reach the server.

### 2. Wire the xcconfig into Xcode (first-time setup)

1. In Xcode, select the **Voltis** project in the Navigator.
2. Go to **Project → Info → Configurations**.
3. For each configuration (Debug / Release) set the configuration file to **Config.xcconfig**.
4. Open `Voltis/Info.plist` and add a new key:
   - Key: `API_BASE_URL`
   - Value: `$(API_BASE_URL)`
5. Clean and rebuild (`⇧⌘K` then `⌘B`).

### 3. Run

Select a simulator or connected device and press **⌘R**.

## Project Structure

```
Voltis/
├── Components/        # Reusable SwiftUI components
├── Pages/             # Full-screen views
├── Services/          # Networking & caching (AppConfig, UserCache, …)
├── Theme/             # Design tokens
└── Assets.xcassets/   # Images & colours
```

## Environment Files

| File | Purpose | Committed? |
|---|---|---|
| `Config.xcconfig.example` | Template — safe to share | ✅ Yes |
| `Config.xcconfig` | Your local secrets | ❌ No (git-ignored) |

## License

Private / All rights reserved.
