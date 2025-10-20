# Flutter Project: Quit Sugar

# Claude Operating Manual (claude.md)

## 0) Stack & Architecture

* **Stack:** Flutter + Riverpod + go\_router + Sqflite.
* **Architecture:** Simplified Architecture → Models → Services → Presentation.
* **Data Storage:** Fully local device-based app with no backend/API dependencies.

## 1) Folder Structure

```
lib/
  app/
  core/
  features/
    <feature_name>/
      models/
      services/
      presentation/
```

## 2) Layer Rules

* **Models:** Plain Dart classes with JSON serialization for local storage.
* **Services:** Handles local data operations and business logic.
  - **Structure:** Main public functions at top, supportive private functions at bottom after `// ===== SUPPORTIVE FUNCTIONS =====` separator.
  - **Exceptions:** Use generic exceptions only - avoid specific exception types for consistency. Don't wrap operations in try-catch if you're just going to throw an exception anyway.
* **Presentation:** Single controller + screens/widgets.
* UI Theme: All UI must strictly use the defined theme colors from app/theme.

## 3) State Management

* Riverpod (StateNotifier / AsyncNotifier).
* Providers local to feature.

## 4) Data Persistence

* All data stored locally using SQLite.
* No network dependencies or API calls.

## 5) Models

* Plain Dart classes.
* JSON serialization with JsonSerializable for local storage.
* **All model fields must be nullable** to prevent crashes on data changes.
* **Supporting Model Naming Convention:** All supporting/helper models must end with "Supporting" (e.g., `UserStatsSupporting`, `ConfigSupporting`) to distinguish them from main entity models.
* **Database Operations:** Models should contain their own SQLite database methods:
  - `save()` - Insert/update record
  - `toMap()` - Convert to database map
  - `static fromMap(map)` - Create from database map
  - **Null Safety:** All database operations must handle null values gracefully without throwing exceptions
  - **Table Schema:** Design tables to accept null values for all non-essential fields

**Example:**
```dart
class User {
  final String? id;
  final String? name;

  // Database table creation with null-safe schema
  static const String createTableQuery = '''
    CREATE TABLE users (
      id TEXT,
      name TEXT,
      createdAt TEXT,
      deleted INTEGER DEFAULT 0
    )
  ''';

  // Null-safe database methods
  Future<void> save() async {
    if (id == null) return; // Handle null gracefully, don't throw
    final db = await DatabaseHelper.database;
    await db.insert('users', toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id, // Can be null - SQLite handles it
      'name': name, // Can be null - SQLite handles it
      'createdAt': DateTime.now().toIso8601String(),
      'deleted': 0,
    };
  }

```

## 6) Local Storage

* **SQLite Database:** Use Sqflite for complex data storage, relationships, and queries.
  - Database queries should be implemented directly in the model classes.
  - Use for all app data, user records, and persistent storage.
* **SharedPreferences:** Use only for simple key-value pairs.
  - User preferences, settings, flags.
  - Simple state persistence.
  - **Never use for complex data structures or large datasets.**

## 7) Data Management

**Pattern:**

* All data operations are local to the device.
* Services handle SQLite database operations directly.

**Data Fields:**

* id
* createdAt
* updatedAt
* deleted

**Data Operations:**

* Direct database reads/writes
* No synchronization needed
* All changes persist locally only

## 8) Navigation

* go\_router with typed routes.
* Use AppRouteEndpoints.dart class with static variables for all route paths.


## 9) User Management

* All user data stored locally in SQLite.
* No authentication required (local app only).
* User preferences managed via local storage.


## 11) Service Organization

* **Function Order:**
  - Main public methods at the top
  - Supportive private methods at the bottom after separator
  - Use `// ===== SUPPORTIVE FUNCTIONS =====` separator line

* **Exception Handling:**
  - Use generic `Exception()` only
  - Avoid specific exception types (FirebaseAuthException, DioException, etc.)
  - Keep error messages descriptive but generic

**Example Service Structure:**
```dart
class AuthService {
  // Main public methods
  Future<User> signIn(String email, String password) async { ... }





  // ===== SUPPORTIVE FUNCTIONS ==========================================================================================





  User _mapFirebaseUser(FirebaseUser user) { ... }
}
```

## 12) Code Style

* final for locals, const widgets.
* Max 40 lines per method.
* **Current Task Only**: Create only what's needed for the current message/task. Don't add methods, components, classes, or variables for future features or "just in case" scenarios.

## 13) Security

* No secrets in repo.
* Validate inputs, sanitize outputs.
