# FinWhiz - Personal Finance Tracker

Welcome to the **FinWhiz** project! This is a modern, cross-platform personal finance tracking application built with **Flutter**. 

This repository contains a full UI/UX prototype with working state management to track expenses, view asset portfolios, and manage category budgets.

![App Preview](https://img.shields.io/badge/Platform-Flutter-blue.svg)
![Build Status](https://img.shields.io/badge/Status-Prototype-success.svg)

---

## 📱 Features
- **Interactive Dashboard**: View real-time balance, spending charts, and recent activity.
- **Asset Tracker**: Monitor stock, fixed deposit, and crypto portfolios with line graphs.
- **Budget Manager**: Track monthly spending limits per category with progress bars.
- **Add Transactions**: A functional bottom sheet to add expenses or income on the fly.
- **Profile & Settings**: View user stats, adjust preferences, and manage security settings.

---

## 🛠️ Technology Stack
- **Framework**: [Flutter](https://flutter.dev/) (A UI toolkit by Google for building natively compiled applications for mobile, web, and desktop from a single codebase).
- **Language**: Dart
- **State Management**: Provider
- **Routing**: GoRouter
- **Charts**: fl_chart

---

## 🚀 Getting Started

If you have never worked with this application or Flutter before, follow these steps to get everything running from scratch on your local machine.

### 1. Prerequisites

Before running the application, you need to install the following software on your computer:
1. **Git**: To clone the repository. ([Download Git](https://git-scm.com/downloads))
2. **Flutter SDK**: The core framework required to run the app. ([Download & Install Flutter](https://docs.flutter.dev/get-started/install))
3. **An IDE / Code Editor**: We highly recommend installing **Android Studio** or **Visual Studio Code (VS Code)**.
   - *If using VS Code*: Make sure to install the official "Flutter" extension.
   - *If using Android Studio*: Make sure to install the "Flutter" plugin via the plugins menu.

### 2. Installation

1. Open your terminal (Command Prompt, PowerShell, or macOS/Linux Terminal).
2. Clone the repository to your local machine:
   ```bash
   git clone <YOUR_REPOSITORY_URL>
   ```
3. Navigate into the application's source directory:
   ```bash
   cd finwhiz_flutter/finwhiz
   ```
4. Install all the required packages and dependencies:
   ```bash
   flutter pub get
   ```

### 3. Running the Application

Flutter allows you to run this application on multiple platforms (Web, Android, iOS, Windows, macOS).

#### The Fastest Way (Web Browser)
You can run the app directly in your Google Chrome or Microsoft Edge browser without setting up complex phone emulators!
```bash
flutter run -d chrome
```

#### Running on an Android Emulator
1. Open **Android Studio**.
2. Go to the **Device Manager** and create a new Virtual Device (e.g., Pixel 7). 
   *(Note: Avoid experimental "16k" system images, stick to standard API 33 or 34 images).*
3. Start the emulator.
4. Once the emulator is booted up, run the following command in your terminal:
   ```bash
   flutter run
   ```

#### Running on a Physical Device
1. Connect your Android or iOS phone to your computer via USB.
2. Ensure **Developer Mode** and **USB Debugging** are enabled on your phone.
3. Run the app:
   ```bash
   flutter run
   ```

---

### 4. Running Without a Backend (Demo / Offline)

The app runs on its own — no backend services required.

**Demo account** — tap **Explore with demo account** on the login screen, or sign in with:

| Field    | Value              |
|----------|--------------------|
| Email    | `demo@finwhiz.app` |
| Password | `Demo@1234`        |

(The old `admin@email.com` / `admin123` login also still works.) Every request is answered locally with sample data, and anything you add (transactions, loan payments, contributions, stock buys/sells, FDs) is kept in memory until you log out.

**Fully offline build** — serve *every* request from sample data, any credentials sign in:

```bash
flutter run -d chrome --dart-define=DEMO_MODE=true
```

**Real account, backend down** — if a screen's GET request fails (offline, timeout, 5xx), it shows sample data instead of an error, with a banner saying so. Your profile/session is never faked. To also fill *empty* results (e.g. a brand-new account) add `--dart-define=PLACEHOLDER_ON_EMPTY=true`.

The sample data lives in `lib/core/demo/demo_data.dart`; the logic that serves it is in `lib/core/network/placeholder_interceptors.dart`.

## 📁 Project Structure

If you want to explore the code, here is where everything is located:
- `lib/main.dart` - The main entry point of the application.
- `lib/core/` - Contains app-wide configurations like Routing, Theming, and the `FinanceProvider` (state management).
- `lib/features/` - Contains all the screens and UI components divided by feature (e.g., `auth`, `home`, `budget`, `tracker`).
- `lib/shared/` - Reusable utility functions and components.

---

## 🤝 Need Help?
If you run into issues with the Flutter installation, try running:
```bash
flutter doctor
```
This command checks your environment and displays a report to the terminal, telling you exactly what software you might be missing or need to update.
