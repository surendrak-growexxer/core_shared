# Core Shared Module

The `core_shared` package is the foundational module for the modular app suite. It provides essential utilities, extensions, and base architecture components designed to be "plug & play" for any Flutter application.

## 📦 Installation

To use this package in your Flutter app, add it to your `pubspec.yaml` dependencies.

### Local Path (Recommended for Monorepos)
If you are developing within the same workspace:
```yaml
dependencies:
  core_shared:
    path: ../core_shared  # Adjust path relative to your app
```

### Git Dependency
If you want to pull the latest version directly from a repository:
```yaml
dependencies:
  core_shared:
    git:
      url: https://github.com/your-username/modular_app_suite.git
      path: core_shared
      ref: main
```

Then run:
```bash
flutter pub get
```

---

## 🚀 Plug & Play Usage Guide

### 1. Unified Exports
Import everything with a single line:
```dart
import 'package:core_shared/core_shared.dart';
```

### 2. Logging
Use `AppLogger` for environment-aware logging. It wraps the powerful `logger` package.
```dart
AppLogger.i("Info message");
AppLogger.e("Error occurred", error, stackTrace);
```

### 3. Extensions (Syntactic Sugar)
Access common properties directly from `context` or types.

**BuildContext**:
```dart
// Theme & Colors
final color = context.colors.primary;
final style = context.textTheme.titleLarge;

// Screen Size
final width = context.screenWidth;
final height = context.screenHeight;

// Utilities
context.showSnackBar("Operation successful!");
```

**String & Collections**:
```dart
String? name;
if (name.isNullOrEmpty) { ... }

print("hello world".capitalize); // "Hello world"

final target = list.firstWhereOrNull((e) => e.id == 1);
```

### 4. Error Handling
Force explicit error handling using `Either<Failure, Success>`.

```dart
Future<Either<Failure, User>> getUser() async {
  try {
    // ... fetch data
    return Right(user);
  } catch (e) {
    return Left(ServerFailure(message: e.toString()));
  }
}

// Usage
final result = await getUser();
result.fold(
  (failure) => showError(failure.message),
  (user) => showUser(user),
);
```

### 5. Base Architecture
Standardize your ViewModels and UseCases.

**ViewModel**:
```dart
class LoginViewModel extends BaseViewModel {
  final LoginUseCase _loginUseCase;

  LoginViewModel(this._loginUseCase);

  Future<void> login(String email, String password) async {
    // Automatically sets 'isBusy', handles errors, and resets state
    await safeOperation(() => _loginUseCase(LoginParams(email, password)));
  }
}
```

### 6. Network Layer
Make HTTP requests with pluggable engines (HTTP or Dio).

**Setup**:
```dart
// HTTP Engine
final httpEngine = HttpHttpEngine(
  http.Client(),
  config: NetworkConfig(baseUrl: 'https://api.example.com'),
);

// Dio Engine (optional)
final dioEngine = DioHttpEngine(
  Dio(),
  config: NetworkConfig(baseUrl: 'https://api.example.com'),
);

NetworkService.instance.initialize(engine: httpEngine);
```

**Add Default Headers (Token)**:
```dart
class AuthInterceptor extends NetworkInterceptor {
  final String token;
  AuthInterceptor(this.token);

  @override
  void onRequest(String path, Map<String, dynamic> headers) {
    headers['Authorization'] = 'Bearer $token';
  }
}

// Use with interceptor
final engine = HttpHttpEngine(
  http.Client(),
  config: NetworkConfig(baseUrl: 'https://api.example.com'),
  interceptors: [AuthInterceptor('your_token_here')],
);
```

**Usage**:
```dart
final client = NetworkService.instance.client;

// GET request
final response = await client.get<User>(
  '/users/1',
  parser: (json) => User.fromJson(json),
);

if (response.isSuccess) {
  final user = response.data!;
} else {
  final error = response.error!;
}

// POST request
final createResponse = await client.post<User>(
  '/users',
  body: {'name': 'John', 'email': 'john@example.com'},
  parser: (json) => User.fromJson(json),
);
```

### 9. Environment Configuration

The `EnvironmentLoader` provides **environment-specific configuration management** with support for dev/stage/prod environments.

---

### 🔧 Setup

Create environment files in your `assets/env/` directory:

**assets/env/.env.dev**
```
API_BASE_URL=https://dev-api.example.com
DEBUG_MODE=true
LOG_LEVEL=debug
```

**assets/env/.env.stage**
```
API_BASE_URL=https://stage-api.example.com
DEBUG_MODE=false
LOG_LEVEL=info
```

**assets/env/.env.prod**
```
API_BASE_URL=https://api.example.com
DEBUG_MODE=false
LOG_LEVEL=error
```

### 🚀 Usage

```dart
// Initialize (usually in main())
await EnvironmentLoader.instance.initialize();

// Or specify environment explicitly
await EnvironmentLoader.instance.initialize(
  environment: Environment.prod,
);

// Read configuration values
final apiUrl = EnvironmentLoader.instance.getString('API_BASE_URL');
final isDebug = EnvironmentLoader.instance.getBool('DEBUG_MODE');
final timeout = EnvironmentLoader.instance.getInt('TIMEOUT', defaultValue: 30);

// Safe access with fallbacks
final baseUrl = EnvironmentLoader.instance.getStringOrDefault(
  'API_BASE_URL', 
  'https://fallback.example.com',
);
```

### 🛡️ Safe Failure Handling

```dart
// Check if config loaded successfully
if (EnvironmentLoader.instance.isLoaded) {
  // Use configuration
} else {
  // Handle missing config gracefully
}

// Check if specific key exists
if (EnvironmentLoader.instance.hasKey('FEATURE_FLAG')) {
  final enabled = EnvironmentLoader.instance.getBool('FEATURE_FLAG');
}
```

---

### 10. Utilities
- **Connectivity**: `await ConnectivityUtils.isConnected()`
- **Validators**: `Validators.isValidEmail(email)`
- **Debouncer**: Prevent spam clicks or API calls.
  ```dart
  final _debouncer = Debouncer(milliseconds: 500);
  _debouncer.run(() => searchApi(query));
  ```

---
### 10. Date & Time Utilities

The `DateTimeUtils` class provides **locale-aware date/time formatting, timezone conversion, and common helpers** for consistent date handling across your app.

> Built on top of the `intl` package.

---

### 📅 Formatting with Locale Support

```dart
DateTimeUtils.formatDate(DateTime(2025, 1, 15));
// Output: 2025-01-15

DateTimeUtils.formatDate(
  DateTime(2025, 1, 15),
  format: 'dd MMM yyyy',
  locale: 'en_US',
);
// Output: 15 Jan 2025

DateTimeUtils.formatDateTime(
  DateTime(2025, 1, 15, 14, 30),
  locale: 'es_ES',
);
// Output: 2025-01-15 14:30
```

### 🌍 Timezone Conversion

```dart
final utcTime = DateTimeUtils.toUtc(DateTime.now());
final localTime = DateTimeUtils.toLocal(utcTime);
```

### ⏰ Common Helpers

```dart
final now = DateTimeUtils.now;
final today = DateTimeUtils.today;
final tomorrow = DateTimeUtils.tomorrow;
final yesterday = DateTimeUtils.yesterday;

// Date comparisons
DateTimeUtils.isSameDay(date1, date2);
DateTimeUtils.isToday(someDate);
DateTimeUtils.daysBetween(startDate, endDate);

// Duration calculations
final diff = DateTimeUtils.diff(startTime, endTime);
```

### 🔍 Parsing

```dart
final date = DateTimeUtils.parseDate(
  '2025-01-15',
  format: 'yyyy-MM-dd',
  locale: 'en_US',
);
```

---

### 11. Formatters

The `Formatters` utility provides **null-safe, reusable formatting helpers** for currency, numbers, strings, and booleans to ensure consistent data presentation across the UI layer.

> Built on top of the `intl` package.

---

### 💰 Currency & Number Formatting

#### Currency

```dart
Formatters.formatCurrency(1234.5);
```

**Output**

```
$1,234.50
```

**With Locale Support:**

```dart
Formatters.formatCurrency(
  1234.5,
  symbol: '₹',
  locale: 'en_IN',
);
```

**Output**

```
₹1,234.50
```

```dart
Formatters.formatCurrency(
  1234.5,
  symbol: '€',
  locale: 'de_DE',
);
```

**Output**

```
€1.234,50
```

#### Decimal Numbers

```dart
Formatters.formatDecimal(12.34567);
```

**Output**

```
12.35
```

```dart
Formatters.formatDecimal(12.3, decimalPlaces: 3);
```

**Output**

```
12.300
```

#### Percentage

```dart
Formatters.formatPercentage(25);
```

**Output**

```
25%
```

```dart
Formatters.formatPercentage(12.345, decimalPlaces: 2);
```

**Output**

```
12.35%
```

---

### 🧵 String Formatting

#### Capitalize First Letter

```dart
Formatters.capitalize('hello world');
```

**Output**

```
Hello world
```

#### Capitalize Each Word

```dart
Formatters.capitalizeWords('john doe');
```

**Output**

```
John Doe
```

#### Lowercase / Uppercase (Null-safe)

```dart
Formatters.toLowerCaseSafe('HELLO'); // hello
Formatters.toUpperCaseSafe('hello'); // HELLO
```

#### Truncate Text

```dart
Formatters.truncate(
  'This is a very long description',
  10,
);
```

**Output**

```
This is a ...
```

```dart
Formatters.truncate(
  'Short text',
  20,
);
```

**Output**

```
Short text
```

---

### 🔘 Boolean Formatting

```dart
Formatters.formatBool(true);   // Yes
Formatters.formatBool(false);  // No
Formatters.formatBool(null);   // -
```

---

### 🧯 Null Safety & Fallbacks

All formatter methods are **null-safe by default**, preventing UI crashes.

```dart
Formatters.formatCurrency(null); // 0
Formatters.capitalize(null);     // ''
Formatters.formatDate(null);     // ''
```

Custom fallback values can be provided when required:

```dart
Formatters.formatCurrency(null, fallback: '-');
```

---

### 🧼 Clean UI Example

```dart
Text(Formatters.capitalizeWords(user.name))
Text(Formatters.formatCurrency(price, symbol: '₹'))
Text(DateTimeUtils.formatDate(orderDate))
Text(Formatters.formatPercentage(discount))
Text(Formatters.truncate(description, 40))
```

✔ No formatting logic inside widgets
✔ Consistent UI formatting across the app
✔ Fully plug-and-play

---

### 📌 Summary

The `Formatters` class includes:

* Currency formatting with locale support
* Decimal & percentage formatting
* String casing helpers
* Text truncation helpers
* Boolean-to-text formatting
* Null-safe defaults everywhere

The `DateTimeUtils` class includes:

* Date & DateTime formatting with locale support
* Timezone conversion helpers
* Common date helpers (today, now, diff)
* Date parsing utilities
* Date comparison utilities

This makes it an essential building block of the `core_shared` module.


## 🔄 Maintenance & Updates

### Fresh Checkout
If you are cloning this repository for the first time:

1. **Clone the repo**:
   ```bash
   git clone <repo-url>
   cd modular_app_suite/core_shared
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Verify setup**:
   Run the included test suite to ensure everything is working correctly on your machine.
   ```bash
   flutter test
   ```

### Making Updates
1. Modify code in `lib/`.
2. Add unit tests for new logic in `test/`.
3. Run `flutter test` to ensure no regressions.
4. Update `version` in `pubspec.yaml` if publishing.
