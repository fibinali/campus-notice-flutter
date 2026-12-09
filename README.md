# CampusNotice 📱🎓

**CampusNotice** is a modern, feature-rich Student Notice Board mobile application built with **Flutter** for student assessment. It provides an intuitive platform for students to stay updated with campus announcements, class schedules, exam updates, fee notices, and events.

---

## 🚀 Key Features & Implementation Details

1. **State Management (Riverpod)**:
   - Built using `flutter_riverpod` and `riverpod_annotation` for reactive, robust, and scalable state management.
   - Manages asynchronous notice loading, filtering, pagination (10 items per page), and read/unread status updates.

2. **Internationalization (i18n)**:
   - Implemented with `easy_localization`.
   - Full multilingual support for **English (EN)** and **Bangla (বাংলা)** across the entire application (Splash screen, Notices screen, filters, unread badges, attachments, toast notifications, error views, and button labels with zero hardcoded user text).

3. **Pagination & Performance**:
   - Configured with **10 items per page** for optimized list performance.
   - Includes smooth skeleton loaders (`NoticeSkeletonCard`) and a "Load More" pagination handler.

4. **Persistent Read/Unread State & Swipe Gestures**:
   - Read states are persisted locally using `shared_preferences` so they survive app restarts.
   - **Swipe-to-Mark Read with Undo**: Users can swipe notice cards to instantly mark them as read, backed by a localized toast alert with an **"Undo"** action button.
   - Real-time unread counter badge in the app bar and filter chips, plus "Mark all read".

5. **Dark & Light Theme & Modern Typography (Inter)**:
   - Centralized theme architecture in [`app_theme.dart`](file:///C:/Users/fibin/StudioProjects/campus_notice/lib/core/theme/app_theme.dart) using `google_fonts` (`Inter` typography) for pristine legibility in both English and Bangla.
   - Dynamic theme switching between Light Mode (`#EBF8FC`) and Dark Mode (`#0B1922`) with Material 3 styling and color palette from design specs (`#0891B2`, `#E6F6FA`, `#0F2530`, `#E5484D`).

6. **Robust Error Handling & Initial Simulated Failure**:
   - **Initial Error State Demo**: The app intentionally simulates a network failure on the initial load to demonstrate the error UI screen, localized error messaging, and retryable custom toast notifications ([`custom_toast.dart`](file:///C:/Users/fibin/StudioProjects/campus_notice/lib/core/widgets/custom_toast.dart)). Tapping "Retry" successfully fetches and displays the notices.

---

## 🧠 Key Design & Architectural Decisions

- **Strict Feature-First Architecture (`{data, domain, presentation}`)**: Organized code under `lib/features/notices/` into `data/`, `domain/`, and `presentation/` layers to enforce clean separation of concerns and maintainability. Presentation layers never directly import data sources.
- **Optimistic UI Updates**: Tapping or swiping a notice instantly expands/updates it and marks it as read, updating the unread badge count immediately while asynchronously syncing with local storage and repository.
- **Robust Error Rollback**: If a save or update fails, the notice's read state gracefully rolls back to its original state and displays a friendly localized toast snackbar with a retry option.

---

## ✂️ What Was Cut (Scope Management)

- **Cloud Backend & Push Notifications**: Excluded real-time Firebase/APNS push notifications and remote server synchronization as mock local JSON storage and simulated repository delays fully fulfill assessment criteria.
- **Advanced Rich Text Formatting**: Excluded complex markdown/HTML rendering inside notice bodies as standard localized body text fully meets scannability requirements.

---

## 📦 APK Build Output

The build command has been executed. You can click the links below to directly open the output folder or APK file in your IDE/system:
- **Output Folder**: [build/app/outputs/flutter-apk/](file:///C:/Users/fibin/StudioProjects/campus_notice/build/app/outputs/flutter-apk/)
- **APK File**: [build/app/outputs/flutter-apk/app-release.apk](file:///C:/Users/fibin/StudioProjects/campus_notice/build/app/outputs/flutter-apk/app-release.apk)

---

## 📂 Project Architecture

```tree
lib/
├── core/
│   ├── theme/
│   │   └── app_theme.dart       # Centralized Light & Dark themes (Material 3)
│   └── widgets/
│       └── custom_toast.dart    # Custom animated toast overlay
├── features/
│   └── notices/
│       ├── data/
│       │   ├── models/          # Notice data model (JSON parsing)
│       │   └── repositories/    # Notice repository implementation & local storage sync
│       ├── domain/
│       │   └── repositories/    # Abstract repository contracts
│       └── presentation/
│           ├── notices_provider.dart # Riverpod StateNotifier for notices
│           ├── notices_screen.dart   # Main dashboard screen
│           ├── splash_screen.dart    # Animated branded splash screen
│           └── widgets/             # Notice cards & skeleton loaders
└── main.dart                     # App entry point & localization wrapper
```

---

## 🛠️ Tech Stack & Dependencies

- **Framework**: Flutter (Dart SDK `^3.13.7`)
- **State Management**: `flutter_riverpod`, `riverpod_annotation`
- **Navigation**: `go_router`
- **Localization**: `easy_localization`
- **Local Storage**: `shared_preferences`
- **Network / Parsing**: `dio`, `json_annotation`, `freezed`
- **UI Enhancements**: `shimmer`, `google_fonts`

---

## ⚙️ Getting Started & Installation

### Prerequisites
- Ensure you have **Flutter SDK** (`^3.13.7` or higher) installed.
- An active Android/iOS emulator or physical device.

### Steps to Run:
1. Clone the repository or open the project folder in Android Studio / VS Code.
2. Fetch dependencies:
   ```bash
   flutter pub get
   ```
3. Run the application:
   ```bash
   flutter run
   ```
