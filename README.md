# Caffeine Tracker

A beautiful and intuitive Flutter app to track your daily caffeine intake and maintain a healthy balance.

## Overview

Caffeine Tracker helps you monitor your caffeine consumption throughout the day, set custom limits, and receive timely reminders to stay within your healthy intake goals. With a clean, modern interface and smart notifications, managing your caffeine intake has never been easier.

## Features

### Core Functionality
- **Real-time Caffeine Tracking**: Log your drinks with precise caffeine amounts
- **Visual Progress**: Beautiful circular progress indicator showing your daily intake
- **Custom Daily Limits**: Set and adjust your personal caffeine limit (100-600 mg)
- **Smart Notifications**: Get alerts when approaching 80% of your limit
- **Daily Reminders**: Customizable reminder to review your intake

### Statistics & Insights
- **Weekly Overview**: Track your consumption patterns over 7 days
- **Monthly Trends**: Visualize your caffeine habits with bar charts
- **Consumption History**: Detailed log of all your drinks with timestamps
- **Safety Zones**: Color-coded indicators (Safe, Moderate, High) for your intake levels

### User Experience
- **Dark & Light Themes**: Seamless theme switching with system integration
- **Intuitive Interface**: Clean, modern design with smooth animations
- **Offline-First**: All data stored locally - works without internet
- **Quick Actions**: Easy drink logging with common beverages

## Tech Stack

- **Framework**: Flutter 3.x
- **State Management**: Riverpod 2.x
- **Local Database**: SQLite (sqflite)
- **Notifications**: flutter_local_notifications
- **Charts**: fl_chart
- **Icons**: Material Icons

## Architecture

The app follows a simplified Clean Architecture pattern:

```
lib/
├── app/                    # App-wide configuration
│   └── theme.dart         # Theme definitions
├── core/                   # Core utilities
├── features/              # Feature modules
│   ├── dashboard/         # Home screen & navigation
│   ├── statistics/        # Charts & analytics
│   ├── history/           # Drink history
│   ├── settings/          # App settings
│   └── notifications/     # Notification service
└── main.dart              # App entry point
```

### Layer Structure
- **Models**: Data classes with JSON serialization
- **Services**: Business logic and data operations
- **Presentation**: UI components and state management

## Getting Started

### Prerequisites
- Flutter SDK (3.0 or higher)
- Dart SDK (3.0 or higher)
- Android Studio / Xcode for mobile development

### Installation

1. Clone the repository:
```bash
git clone https://github.com/anand2026/Caffine-Tracker.git
cd caffeine-tracker
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

### Build Release APK

For Android:
```bash
flutter build apk --release
```

The APK will be available at: `build/app/outputs/flutter-apk/app-release.apk`

## Configuration

### Customizing Daily Limits
Navigate to Settings > Daily Caffeine Limit to adjust your personal limit between 100-600 mg.

### Setting Up Notifications
1. Grant notification permission when prompted
2. Enable "Alert me when nearing limit" for threshold warnings
3. Set a custom time for daily reminders
4. On Android 14+, grant exact alarm permission for precise scheduling

### Theme Preferences
Switch between light and dark themes in Settings > App Theme using the toggle switch.

## Data Storage

All data is stored locally using SQLite:
- **drinks**: Individual drink entries with caffeine amounts
- **settings**: User preferences and limits
- **No backend required**: Fully offline-capable

## Screenshots

<!-- Add screenshots here -->

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

### Development Guidelines
1. Follow the existing architecture pattern
2. Keep services organized with main functions at top
3. Use Riverpod for state management
4. Maintain null-safe code
5. Write descriptive commit messages

## Code Style

- **Services**: Public methods at top, supportive functions after `// ===== SUPPORTIVE FUNCTIONS =====`
- **Exceptions**: Use generic exceptions for consistency
- **Max Lines**: Keep methods under 40 lines
- **Current Task Only**: Build features as needed, avoid over-engineering

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- Material Design guidelines for UI/UX inspiration
- Flutter community for excellent packages
- Health organizations for caffeine intake recommendations

## Support

For issues, questions, or suggestions:
- Open an issue on GitHub
- Contact: [Your contact information]

## Roadmap

- [ ] Export consumption data as CSV
- [ ] Multiple user profiles
- [ ] Custom drink library
- [ ] Apple Watch integration
- [ ] Health app integration
- [ ] Weekly/Monthly reports

---

Made with ❤️ using Flutter
